#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Três saídas e o XWayland (OUTPUTS=3 XWAYLAND=1) com Monitor=all-independent: cada dock mostra só as
# janelas do seu monitor. Pede um wlmaker que diga em que saída cada janela está.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/wlwindows${DOCK_BUILD:-}-results.tsv; : >"$RESULTS"
export LAYOUT_W=4800
cfg=$XDG_CONFIG_HOME/big-tabbed-dock/dock.conf
log=$WORK/dock-windows.log; : >"$log"
calc=org.gnome.Calculator
output_on() { wlr-randr --output "HEADLESS-$1" --on --custom-mode 1600x900 --pos "$((($1 - 1) * 1600)),0" >/dev/null 2>&1; }
pointer_to() { wlpointer 4800 900 move $((($1 - 1) * 1600 + 800)) 400; }
start_dock() { GDK_BACKEND=wayland big-wm-tabbed-dock >>"$log" 2>&1 & wait_for 15 state; }
# janelas do programa em cada dock, na ordem HEADLESS-1, 2 e 3: "0 1 0" (o
# item dele pode estar em mais de uma aba)
per_dock() {
	state | awk -v app="$1" '
		/^monitor=/ { m = substr($1, 18) + 0; seen[m] = 1 }
		(/^  item/ || /^running/) && index($0, app) { sub(/.*windows=/, ""); if ($0 > n[m]) n[m] = $0 + 0 }
		END { for (i = 1; i <= 3; i++) printf "%s%s", seen[i] ? n[i] + 0 : "-", i < 3 ? " " : "\n" }'
}
docks_show() { [ "$(per_dock "$1")" = "$2" ]; }
# onde o wlmaker diz que a janela está, pelo centro dela
window_output() {
	wmake-zones windows -l | awk -F'\t' -v app="$1" '
		index(tolower($5), tolower(app)) { split($4, b, /[x+]/); print int((b[3] + b[1] / 2) / 1600) + 1; exit }'
}
# num dock só, o do monitor em que ela está
follows() {
	local o
	for o in "$@"; do
		[ "$(per_dock "$o" | tr -d ' 0-')" = 1 ] || return 1
		[ "$(per_dock "$o" | cut -d' ' -f"$(window_output "$o")")" = 1 ] || return 1
	done
}
window_on() { [ "$(window_output "$1")" = "$2" ]; }

for i in 1 2 3; do output_on "$i"; done
sed -i 's/^Monitor=.*/Monitor=all-independent/' "$cfg"
start_dock
check "windows: um dock em cada monitor" "0 0 0" wait_for 8 docks_show $calc "0 0 0"
pid=$(dock_pid)

pointer_to 1
xterm >/dev/null 2>&1 &
wait_for 20 docks_show xterm "1 0 0"
check "windows: janela do X11 só no dock do monitor dela" "$(per_dock xterm)" docks_show xterm "1 0 0"
pointer_to 2
gnome-calculator >/dev/null 2>&1 &
elsewhere=0
for _ in $(seq 40); do
	read -r a _ c < <(per_dock $calc)
	((a + c)) && elsewhere=1
	docks_show $calc "0 1 0" && break
	sleep 0.1
done
check "windows: a janela aparece só no dock do monitor dela" "$(per_dock $calc)" docks_show $calc "0 1 0"
check "windows: nem de passagem nos outros docks, ao abrir" "janela ainda sem monitor" test $elsewhere = 0

wmake-zones monitor move-window right
wait_for 5 window_on $calc 3
check "windows: mandada para o monitor à direita" "$(per_dock $calc)" wait_for 5 docks_show $calc "0 0 1"
# pela barra de título, até o monitor 1
read -r x y < <(wmake-zones windows -l | awk -F'\t' -v app=$calc 'index($5, app) { split($4, b, /[x+]/); print int(b[3] + b[1] / 2), b[4] + 10 }')
wlpointer 4800 900 move "$x" "$y" sleep 200 down sleep 100 move $((x - 40)) $((y + 20)) sleep 100 move 2400 300 sleep 100 move 700 300 sleep 200 up
wait_for 5 window_on $calc 1
check "windows: arrastada até o primeiro monitor" "$(per_dock $calc)" wait_for 5 docks_show $calc "1 0 0"

pointer_to 3
gnome-calculator >/dev/null 2>&1 &
check "windows: duas janelas do programa, cada uma no seu dock" "1 0 1" wait_for 15 docks_show $calc "1 0 1"
pointer_to 2
kwrite >/dev/null 2>&1 &
check "windows: programa não fixado na seção em execução de um dock só" "0 1 0" wait_for 15 docks_show kwrite "0 1 0"

wlr-randr --output HEADLESS-2 --off
check "windows: monitor desligado, a janela vai para o dock de onde caiu" "$(per_dock kwrite)" \
	wait_for 8 follows kwrite
output_on 2
check "windows: monitor religado, a janela segue num dock só" "$(per_dock kwrite)" wait_for 8 follows kwrite
for i in 1 2 3; do wlr-randr --output "HEADLESS-$i" --off; done
sleep 2
for i in 1 2 3; do output_on "$i"; done
check "windows: os três desligados e religados" "$(per_dock kwrite), $(per_dock xterm)" \
	wait_for 8 follows kwrite xterm

big-wm-tabbed-dock --quit; sleep 1
start_dock
check "windows: dock reaberto com as janelas já na tela" "$(per_dock kwrite)" wait_for 8 follows kwrite xterm
pid=$(dock_pid)
set_monitor() { sed -i "s/^Monitor=.*/Monitor=$1/" "$cfg"; kill -HUP "$pid"; }
set_monitor all
sleep 1
check "windows: espelhado, em todos os docks" "1 1 1" wait_for 8 docks_show kwrite "1 1 1"
set_monitor all-independent
check "windows: de volta a cada um com as suas" "0 e 1" wait_for 8 follows kwrite
big-wm-tabbed-dock-dockapp --set monitor=all
check "windows: a opção do controlador, espelhado" "1 1 1" wait_for 8 docks_show kwrite "1 1 1"
big-wm-tabbed-dock-dockapp --set monitor=all-independent
check "windows: a opção do controlador, cada um com as suas" "$(per_dock kwrite)" wait_for 8 follows kwrite
check "windows: o mesmo dock até o fim" "PID $pid" test "$(dock_pid)" = "$pid"
check "windows: nenhum erro do GTK" "$log" test -z "$(grep -E 'CRITICAL|assertion' "$log")"
if [ "${DOCK_BUILD:-}" = asan ]; then
	big-wm-tabbed-dock --quit
	wait_for 15 test ! -d "/proc/$pid"
	reports=$(cat "$WORK"/asan.* "$WORK"/ubsan.* 2>/dev/null)
	check "windows: ASan, LSan e UBSan sem relatório" "$(grep -m1 -E 'ERROR|runtime error' <<<"$reports")" test -z "$reports"
fi
