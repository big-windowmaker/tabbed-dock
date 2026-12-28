#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Window Maker: nenhuma janela fica atrás do dock, aberta antes ou depois dele, que cresce sozinha,
# maximizada ou restaurada. Pede um Window Maker que encaixe as janelas na área útil.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/x11area-results.tsv; : >"$RESULTS"
log=$WORK/dock-x11area.log; : >"$log"
rm -f "$WORK"/size-* "$WORK"/asked-*
declare -A pids
open() { python3 "$BTD_TESTS/area-window.py" "$@" >>"$log" 2>&1 & pids[$1]=$!; }
close_all() { kill "${pids[@]}" 2>/dev/null; wait "${pids[@]}" 2>/dev/null; pids=(); rm -f "$WORK"/size-* "$WORK"/asked-*; sleep 0.5; }
window() { xdotool search --onlyvisible --name "^$1\$" 2>/dev/null | tail -1; }
opened() { local t; for t in "$@"; do [ -n "$(window "$t")" ] || return 1; done; }
work_height() { xprop -root _NET_WORKAREA | awk -F'[=,]' '{ print $5 + 0 }'; }
work_is() { [ "$(work_height)" = "$1" ]; }
# y e altura da moldura
frame() {
	local id top bottom
	id=$(window "$1")
	read -r top bottom < <(xprop -id "$id" _NET_FRAME_EXTENTS | awk -F'[=,]' '{ print $4 + 0, $5 + 0 }')
	xwininfo -id "$id" | awk -v t="$top" -v b="$bottom" '
		/Absolute upper-left Y/ { y = $NF - t } /^  Height/ { h = $NF + t + b } END { print y, h }'
}
# quantos px cada janela passa da área: "alta:247"
behind() {
	local limit title y h
	limit=$(work_height)
	for title in "${!pids[@]}"; do
		read -r y h < <(frame "$title")
		((y + h <= limit)) || printf '%s:%d ' "$title" $((y + h - limit))
	done
}
clear_of_dock() { [ -z "$(behind)" ]; }
size_is() { [ "$(cat "$WORK/size-$1")" = "$2" ]; }
fold() { local x y; read -r x y _ < <(dock_box); xdotool mousemove $((x + 14)) $((y + 6)) sleep 0.2 click 1; }

full=$(work_height)
open alta 700 1000 50
open baixo 500 830 50
open maximizada 600 500 50
check "x11 area: as janelas abriram (alta baixo maximizada)" "" wait_for 15 opened alta baixo maximizada; sleep 1
kill -USR1 "${pids[maximizada]}"; sleep 0.5
big-wm-tabbed-dock >>"$log" 2>&1 &
wait_for 15 state; sleep 1.5
area=$(work_height)
check "x11 area: o dock reserva a altura dele" "$full -> $area" test "$area" -lt "$full"
check "x11 area: janelas abertas antes do dock" "$(behind)" wait_for 3 clear_of_dock
open depois 700 1000 50
check "x11 area: as janelas abriram (depois)" "" wait_for 15 opened depois; sleep 1
check "x11 area: janela aberta depois do dock" "$(behind)" wait_for 3 clear_of_dock
fold
check "x11 area: recolhido, a área volta" "$(work_height)" wait_for 5 work_is "$full"
sleep 0.5
check "x11 area: a maximizada ocupa a área de novo" "$(frame maximizada)" test "$(frame maximizada)" = "0 $full"
# recolhido, só a seta fica à vista, no canto
xdotool mousemove 800 $((full - 2)) sleep 0.2 click 1
wait_for 5 work_is "$area"; sleep 0.5
check "x11 area: desdobrado de novo" "$(behind)" wait_for 3 clear_of_dock
kill -USR1 "${pids[maximizada]}"
check "x11 area: restaurada, volta ao tamanho dela" "$(cat "$WORK/size-maximizada")" wait_for 3 size_is maximizada 600x500
close_all

open cresce 500 400 50 1000 1
check "x11 area: as janelas abriram (cresce)" "" wait_for 15 opened cresce; sleep 2
check "x11 area: a que cresce sozinha para no dock" "$(cat "$WORK/size-cresce")" wait_for 3 clear_of_dock
close_all
open insiste 500 400 50 1000 1
check "x11 area: as janelas abriram (insiste)" "" wait_for 15 opened insiste; sleep 3
before=$(cat "$WORK/asked-insiste"); sleep 2; after=$(cat "$WORK/asked-insiste")
check "x11 area: a que insiste no tamanho não vira um vaivém sem fim" "$before; $after" test "$before" = "$after"
close_all

open arrastada 600 500 50
check "x11 area: as janelas abriram (arrastada)" "" wait_for 15 opened arrastada; sleep 0.7
read -r x y < <(xdotool getwindowgeometry "$(window arrastada)" | awk -F'[:, ]+' '/Position/ { print $3, $4 }')
xdotool mousemove $((x + 300)) $((y - 10)) sleep 0.2 mousedown 1 sleep 0.1 mousemove_relative 0 40 sleep 0.1 mousemove $((x + 300)) 600 sleep 0.2 mouseup 1
sleep 0.5
moved=$(frame arrastada)
check "x11 area: arrastada para trás do dock de propósito, fica" "$moved" test -n "$(behind)"
close_all
check "x11 area: nenhum erro do GTK" "$log" test -z "$(grep -E 'CRITICAL|assertion' "$log")"
