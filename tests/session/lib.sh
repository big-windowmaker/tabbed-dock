# shellcheck shell=bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Funções comuns dos testes do Big Tabbed Dock.
results() { echo "${RESULTS:-$WORK/results.tsv}"; }
record() { printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}" >>"$(results)"; printf '[%s] %s %s\n' "$2" "$1" "${3:-}"; }
check() { local n=$1 d=$2; shift 2; if "$@" >/dev/null 2>&1; then record "$n" PASS "$d"; else record "$n" FAIL "$d"; fi; }
wait_for() { local t=$1; shift; local end=$((SECONDS + t)); while ((SECONDS < end)); do "$@" >/dev/null 2>&1 && return 0; sleep 0.3; done; return 1; }
state() { big-wm-tabbed-dock --print-state 2>/dev/null; }
# a saída de --print-state tem uma linha que casa com a expressão (ERE)
state_has() { grep -qE -- "$1" <<<"$(state)"; }
# X11: o dock fica dentro de uma janela da largura do monitor, offset_x para
# dentro e, na borda inferior, a sobra de altura acima dele.
# dock_box: x y largura altura do dock na tela
dock_box() {
	state | awk '
		/^origin=/ { split(substr($1, 8), o, ",") }
		/^x11_area / { split($2, a, "=") }
		/^geometry=/ { split(substr($1, 10), g, "x"); top = $3 == "edge=top" }
		/^surface=/ { split(substr($1, 9), w, "x") }
		END { print o[1] + a[2], top ? o[2] : o[2] + w[2] - g[2], g[1], g[2] }'
}
# centro de um slot na tela: slot_xy <tipo> <índice>
slot_xy() {
	local box
	box=$(dock_box)
	state | awk -v k="$1" -v i="$2" -v box="$box" '
		BEGIN { split(box, b, " ") }
		$1 == "slot" && $2 == k && $3 == i { printf "%d %d\n", b[1] + $4 + $6 / 2, b[2] + $5 + $7 / 2; exit }'
}
click_slot() { # tipo índice [botão]
	local x y
	read -r x y < <(slot_xy "$1" "$2")
	[ -n "$y" ] || return 1
	xdotool mousemove "$x" "$y" sleep 0.3 click "${3:-1}"; sleep 0.8
}
item_windows() { state | awk -v t="$1" '$1=="item" && $4==t {sub("windows=","",$5); print $5; exit}'; }
item_windows_are() { [ "$(item_windows "$1")" = "$2" ]; }
active_tab() { state | awk '$1=="tab" && $2 ~ /^\*/ {sub("^\\*","",$2); print $2}'; }
# o dono do nome D-Bus do dock: pgrep -x não serve, o comm do controlador
# (big-wm-tabbed-dock-dockapp) também é truncado em big-wm-tabbed-d
dock_pid() {
	gdbus call --session --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus \
		--method org.freedesktop.DBus.GetConnectionUnixProcessID io.github.big_windowmaker.TabbedDock |
		awk '{ print $2 + 0 }'
}
pss_kb() { awk '/^Pss:/{s+=$2} END{print s}' "/proc/$1/smaps_rollup"; }
# Wayland: o layer-shell não informa a posição do dock; o y vem da âncora na
# borda inferior e o x é medido na tela (wl_dock_x0).
wl_slot_xy() { # tipo índice
	local s x0; s=$(state); x0=$(wl_dock_x0)
	awk -v k="$1" -v i="$2" -v H="${LAYOUT_H:-900}" -v X0="${x0:-0}" '
		/^geometry=/{split(substr($1,10),g,"x"); gh=g[2]}
		$1=="slot" && $2==k && $3==i {sx=$4; sy=$5; sw=$6; sh=$7}
		END{printf "%d %d\n", X0+sx+sw/2, H-gh+sy+sh/2}' <<<"$s"
}
wl_click() { # tipo índice [botão]
	local x y
	read -r x y < <(wl_slot_xy "$1" "$2")
	[ -n "$y" ] || return 1
	wlpointer "${LAYOUT_W:-1600}" "${LAYOUT_H:-900}" move "$x" "$y" sleep 150 click "${3:-1}"; sleep 0.8
}
pixel() { magick "$1" -format "%[hex:u.p{$2,$3}]" info: 2>/dev/null; }
surface_matches() { local s; s=$(state); [ "$(awk -F'[= ]' '/^surface=/{print $2}' <<<"$s")" = "$(awk -F'[= ]' '/^geometry=/{print $2}' <<<"$s")" ]; }
# x real do dock na tela (Wayland): primeiro pixel diferente do fundo na linha H-3
wl_dock_x0() {
	grim "$WORK/x0.png" 2>/dev/null
	local bg; bg=$(magick "$WORK/x0.png" -format "%[hex:u.p{1,$((${LAYOUT_H:-900} - 3))}]" info:)
	magick "$WORK/x0.png" -crop "${LAYOUT_W:-1600}"x1+0+$((${LAYOUT_H:-900} - 3)) +repage txt:- |
		awk -v bg="#$bg" 'NR>1 && index($0, bg)==0 {split($1,a,","); print a[1]; exit}'
}
