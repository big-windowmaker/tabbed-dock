#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# XWayland (XWAYLAND=1): nenhuma janela fica atrás do dock, do Wayland ou do X11, aberta antes ou depois
# dele, que cresce sozinha, livre ou organizada. Pede um wlmaker que encaixe as janelas na área útil.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/wlarea-results.tsv; : >"$RESULTS"
log=$WORK/dock-area.log; : >"$log"
rm -f "$WORK"/size-* "$WORK"/asked-*
declare -A pids
# open <wayland|x11> <título> <argumentos do area-window.py...>
open() { GDK_BACKEND=$1 python3 "$BTD_TESTS/area-window.py" "${@:2}" >>"$log" 2>&1 & pids[$2]=$!; }
close_all() { kill "${pids[@]}" 2>/dev/null; wait "${pids[@]}" 2>/dev/null; pids=(); rm -f "$WORK"/size-* "$WORK"/asked-*; sleep 0.5; }
opened() { [ "$(wmake-zones windows -l | grep -c .)" -ge "$1" ]; }
work_height() { wmake-zones status | sed -n 's/^monitor=.*work=[0-9]*x\([0-9]*\).*/\1/p'; }
work_is() { [ "$(work_height)" = "$1" ]; }
work_below() { [ "$(work_height)" -lt "$1" ]; }
# quantos px de cada janela passam da área: "x-alta:247", pelo lugar da
# moldura e pelo tamanho que o programa tem (33: barras e bordas)
behind() {
	local limit monitor zone box title own
	limit=$(work_height)
	while IFS=$'\t' read -r monitor _ zone box title _; do
		: "$monitor$zone"
		own=$(cat "$WORK/size-$title" 2>/dev/null)
		awk -v l="$limit" -v b="$box" -v o="${own#*x}" -v t="$title" 'BEGIN {
			split(b, g, /[x+]/); h = o + 33 > g[2] ? o + 33 : g[2]
			if (g[4] + h > l) printf "%s:%d ", t, g[4] + h - l }'
	done < <(wmake-zones windows -l)
}
clear_of_dock() { [ -z "$(behind)" ]; }
geometry() { wmake-zones windows -l | awk -F'\t' -v t="$1" '$5 == t { print $4 }'; }
own_size() { cat "$WORK/size-$1" 2>/dev/null; }
size_is() { [ "$(own_size "$1")" = "$2" ]; }
fills_area() { [ "$(geometry "$1")" = "$(wmake-zones status | sed -n "s/^monitor=.*work=\([0-9x+-]*\).*/\1/p")" ]; }
start_dock() { GDK_BACKEND=wayland big-wm-tabbed-dock >>"$log" 2>&1 & wait_for 15 state; }
fold() { wlpointer 1600 900 move 14 792 sleep 200 click 1; }
unfold() { wlpointer 1600 900 move 800 898 sleep 200 click 1; }

wmake-zones mode off
wlpointer 1600 900 move 800 300
full=$(work_height)
open wayland w-alta 700 1000 50
open x11 x-alta 700 1000 50
open wayland w-baixo 500 700 50
open x11 x-baixo 500 700 50
check "area: as janelas abriram (4)" "" wait_for 15 opened 4; sleep 1
start_dock
wait_for 8 work_below "$full"
area=$(work_height)
check "area: o dock reserva a altura dele" "$full -> $area" test "$area" -lt "$full"
check "area: janelas abertas antes do dock" "$(behind)" wait_for 5 clear_of_dock
open wayland w-depois 700 1000 50
open x11 x-depois 700 1000 50
check "area: as janelas abriram (6)" "" wait_for 15 opened 6; sleep 1
check "area: janelas abertas depois do dock" "$(behind)" wait_for 5 clear_of_dock
fold
check "area: recolhido, a área volta" "$full" wait_for 5 work_is "$full"
unfold
wait_for 5 work_is "$area"
check "area: desdobrado de novo" "$(behind)" wait_for 5 clear_of_dock
close_all

open wayland w-cresce 500 400 50 1000 1
open x11 x-cresce 500 400 50 1000 1
check "area: as janelas abriram (2)" "" wait_for 15 opened 2; sleep 2
check "area: a que cresce sozinha para no dock" "$(own_size w-cresce) $(own_size x-cresce) $(behind)" wait_for 5 clear_of_dock
close_all

# sem fim, seriam dezenas de pedidos por segundo
open wayland w-insiste 500 400 50 1000 1
open x11 x-insiste 500 400 50 1000 1
check "area: as janelas abriram (2)" "" wait_for 15 opened 2; sleep 3
before="$(cat "$WORK/asked-w-insiste") $(cat "$WORK/asked-x-insiste")"
sleep 2
after="$(cat "$WORK/asked-w-insiste") $(cat "$WORK/asked-x-insiste")"
check "area: a que insiste no tamanho não vira um vaivém sem fim" "$before; $after" test "$before" = "$after"
close_all

open wayland w-max 600 500 50
check "area: as janelas abriram (1)" "" wait_for 15 opened 1; sleep 0.7
kill -USR1 "${pids[w-max]}"; sleep 0.7
check "area: maximizada" "$(geometry w-max)" wait_for 3 fills_area w-max
fold; wait_for 5 work_is "$full"; unfold; wait_for 5 work_is "$area"
check "area: maximizada, dock recolhido e desdobrado" "$(geometry w-max)" wait_for 3 fills_area w-max
kill -USR1 "${pids[w-max]}"
check "area: restaurada, volta ao tamanho dela" "$(own_size w-max)" wait_for 3 size_is w-max 600x500
# pela barra de título, até o meio dela ficar no dock
read -r x y < <(geometry w-max | awk -F'[x+]' '{ print int($3 + $1 / 2), $4 + 10 }')
wlpointer 1600 900 move "$x" "$y" sleep 200 down sleep 100 move "$x" $((y + 60)) sleep 100 move "$x" 600 sleep 200 up
sleep 0.5
moved=$(geometry w-max)
check "area: arrastada para trás do dock de propósito, vai" "$moved" test -n "$(behind)"
sleep 1
check "area: e fica onde foi deixada" "$(geometry w-max)" test "$(geometry w-max)" = "$moved"
close_all

for mode in tiling scroll; do
	wmake-zones mode $mode
	open x11 "x-cresce-$mode" 500 400 50 1000 2
	open wayland "w-cresce-$mode" 500 400 50 1000 2
	open wayland "w-$mode" 700 1000 50
	open x11 "x-$mode" 700 1000 50
	open wayland "w-outra-$mode" 700 1000 50
	check "area: as janelas abriram (5)" "" wait_for 15 opened 5; sleep 3
	check "area: $mode, a que cresce fica no lugar dela" "$(behind)" wait_for 5 clear_of_dock
	fold; wait_for 5 work_is "$full"; sleep 1.5
	unfold; wait_for 5 work_is "$area"
	if [ $mode = scroll ]; then
		# cada coluna fica à vista e pode desenhar no tamanho novo
		wmake-zones scroll first; sleep 0.5
		for _ in 1 2 3 4; do wmake-zones scroll right; sleep 0.5; done
	fi
	check "area: $mode, dock recolhido e desdobrado" "$(behind)" wait_for 5 clear_of_dock
	close_all
done
wmake-zones mode off
check "area: nenhum erro do GTK" "$log" test -z "$(grep -E 'CRITICAL|assertion' "$log")"
