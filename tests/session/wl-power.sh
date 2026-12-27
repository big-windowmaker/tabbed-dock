#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Três saídas (OUTPUTS=3) que se desligam todas e voltam, como quando a tela
# apaga por inatividade: cada monitor tem de ficar com o seu dock.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/wlpower${DOCK_BUILD:-}-results.tsv; : >"$RESULTS"
outs=(HEADLESS-1 HEADLESS-2 HEADLESS-3)
cfg=$XDG_CONFIG_HOME/big-tabbed-dock/dock.conf
log=$WORK/dock-power.log; : >"$log"
output_on() { wlr-randr --output "${outs[$1]}" --on --custom-mode 1600x900 --pos "$(($1 * 1600)),0" >/dev/null 2>&1; }
all_off() { local o; for o in "${outs[@]}"; do wlr-randr --output "$o" --off; done; sleep "$1"; }
all_on() { local i; for i in "${!outs[@]}"; do output_on "$i"; done; }
# pixel da borda de baixo diferente do fundo: o dock está desenhado na saída
has_dock() {
	grim -o "$1" "$WORK/power-$1.png" || return 1
	[ "$(pixel "$WORK/power-$1.png" 800 897)" != "$(pixel "$WORK/power-$1.png" 5 500)" ]
}
docks_on() { local o; for o in "$@"; do has_dock "$o" || return 1; done; }
names_match() {
	local i
	for i in "${!outs[@]}"; do state_has "^monitor=${outs[$i]} $((i * 1600)),0 1600x900" || return 1; done
}
start_dock() { big-wm-tabbed-dock >>"$log" 2>&1 & wait_for 15 state; }

all_on
sed -i 's/^Monitor=.*/Monitor=all-independent/' "$cfg"
start_dock
check "power: todos os monitores, um dock em cada" "${outs[*]}" wait_for 8 docks_on "${outs[@]}"
pid=$(dock_pid)
gnome-calculator >/dev/null 2>&1 &
wait_for 15 state_has '^ *item .*Calculator.*windows=1'
sleep 1
# minimizada: os appicons ficam atrás das janelas
big-wm-tabbed-dock --activate-item 3
big-wm-appicons >>"$log" 2>&1 &
appicons=$!
# a fileira começa no canto de baixo à esquerda, acima do dock reservado
appicons_shown() {
	local o y
	y=$((900 - $(state | awk -F'[=x ]' '/^geometry=/{print $3; exit}') - 32))
	for o in "${outs[@]}"; do
		grim -o "$o" "$WORK/icons-$o.png" || return 1
		# o ladrilho e o fundo logo acima dele
		[ "$(pixel "$WORK/icons-$o.png" 4 "$y")" = "$(pixel "$WORK/icons-$o.png" 4 $((y - 64)))" ] || return 0
	done
	return 1
}
check "power: a fileira de appicons aparece" "big-wm-appicons" wait_for 8 appicons_shown

for round in 1 2 3; do
	all_off 2
	check "power: sem monitor nenhum, o dock continua vivo ($round)" "PID $pid" kill -0 "$pid"
	all_on
	check "power: os três voltam com dock ($round)" "${outs[*]}" wait_for 8 docks_on "${outs[@]}"
done
for _ in 1 2 3; do kwrite >/dev/null 2>&1 & sleep 1.5; done
check "power: abre janelas depois que docks foram desfeitos" "PID $pid" kill -0 "$pid"
pkill -x kwrite
check "power: o nome de cada monitor confere com a posição" "print-state" wait_for 5 names_match
check "power: os appicons voltam" "PID $appicons" wait_for 8 appicons_shown
check "power: o mesmo dock do começo" "PID $pid" test "$(dock_pid)" = "$pid"

for i in 0 1 2; do
	wlr-randr --output "${outs[$i]}" --off; sleep 0.5
	rest=("${outs[@]}"); unset "rest[$i]"
	check "power: só ${outs[$i]} desligado, os outros dois com dock" "${rest[*]}" wait_for 8 docks_on "${rest[@]}"
	output_on "$i"
	check "power: ${outs[$i]} religado" "${outs[*]}" wait_for 8 docks_on "${outs[@]}"
done

big-wm-tabbed-dock --quit; sleep 1
sed -i 's/^Monitor=.*/Monitor=HEADLESS-2/' "$cfg"
start_dock
check "power: um monitor escolhido" "HEADLESS-2" wait_for 8 has_dock HEADLESS-2
all_off 2; all_on
check "power: o dock volta para o monitor escolhido" "HEADLESS-2" wait_for 8 has_dock HEADLESS-2

big-wm-tabbed-dock --quit; sleep 1
sed -i 's/^Monitor=.*/Monitor=all/' "$cfg"
kill "$appicons"
all_off 1
start_dock
big-wm-appicons >>"$log" 2>&1 &
sleep 2
all_on
check "power: aberto sem monitor, aparece quando eles ligam" "${outs[*]}" wait_for 8 docks_on "${outs[@]}"
check "power: appicons abertos sem monitor aparecem também" "PID $!" wait_for 8 appicons_shown
check "power: nenhum erro do GTK" "$log" test -z "$(grep -E 'CRITICAL|assertion' "$log")"
if [ "${DOCK_BUILD:-}" = asan ]; then
	dock=$(dock_pid)
	big-wm-tabbed-dock --quit
	# os relatórios saem no fim do processo
	wait_for 15 test ! -d "/proc/$dock"
	reports=$(cat "$WORK"/asan.* "$WORK"/ubsan.* 2>/dev/null)
	check "power: ASan, LSan e UBSan sem relatório" "$(grep -m1 -E 'ERROR|runtime error' <<<"$reports")" test -z "$reports"
fi
