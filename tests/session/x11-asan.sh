#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Uso real do dock compilado com sanitizers (DOCK_BUILD=asan): abas, lançar,
# menu, arrastar, recarregar, preferências, sair; relata o que o ASan, o
# LSan e o UBSan acharem.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/x11asan-results.tsv; : >"$RESULTS"
big-wm-tabbed-dock >"$WORK/dock-asan.log" 2>&1 &
dock=$!
wait_for 30 state; sleep 2
check "x11 asan: dock com sanitizers responde" "--print-state" state
for t in 2 3 4 1; do big-wm-tabbed-dock --tab $t; sleep 0.7; done
click_slot item 1; sleep 3
read -r x y < <(slot_xy item 1)
xdotool mousemove "$x" "$y" sleep 0.5 click 3; sleep 1.5; xdotool key Escape; sleep 1
read -r sx sy < <(slot_xy item 0)
read -r tx ty < <(slot_xy tab 3)
xdotool mousemove "$sx" "$sy" sleep 0.3 mousedown 1 sleep 0.3 mousemove_relative 12 0 sleep 0.3 \
	mousemove "$tx" "$ty" sleep 1 mousemove_relative 2 0 sleep 0.3 mouseup 1; sleep 1
big-wm-tabbed-dock --tab 1; big-wm-tabbed-dock --reload; sleep 1
big-wm-tabbed-dock --preferences; sleep 2
pkill xterm; sleep 1
check "x11 asan: dock vivo até o fim" "--print-state" state
big-wm-tabbed-dock --quit
# o LSan relata na saída do processo
wait "$dock"
status=$?
check "x11 asan: dock sai com 0" "status $status" test "$status" = 0
reports=$(cat "$WORK"/asan.* "$WORK"/ubsan.* 2>/dev/null)
check "x11 asan: ASan, LSan e UBSan sem relatório" "${reports:+$(grep -m1 -E 'ERROR|runtime error' <<<"$reports")}" test -z "$reports"
if [ -n "$reports" ]; then
	grep -E 'ERROR|SUMMARY|runtime error|#[0-9] .*btd' <<<"$reports" | head -40
fi
