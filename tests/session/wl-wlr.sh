#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Dock com o wlr-foreign-toplevel-management do wlmaker: estado, minimizar,
# restaurar e ciclo entre as janelas de um app.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/wlr-results.tsv; : >"$RESULTS"
S=$SHOTS
G_MESSAGES_DEBUG=big-wm-tabbed-dock big-wm-tabbed-dock >"$WORK/dock-wlr.log" 2>&1 &
wait_for 10 state
check "wlr: backend wlr-foreign-toplevel" "$(state | head -1)" state_has 'backend=wayland-wlr-foreign-toplevel caps=31'
calc_windows_are() { [ "$(state | grep -c 'app_id=org.gnome.Calculator')" = "$1" ]; }
wl_click item 3
wait_for 15 calc_windows_are 1
sleep 2
check "wlr: estado ativo da janela" "active=1" state_has 'app_id=org.gnome.Calculator.*active=1'
wl_click item 3; sleep 1.5
check "wlr: clique no app ativo minimiza" "minimized=1" state_has 'app_id=org.gnome.Calculator.*minimized=1'
grim "$S/wlr-01-minimized.png"
wl_click item 3; sleep 1.5
check "wlr: clique restaura e ativa" "active=1 minimized=0" state_has 'app_id=org.gnome.Calculator.*active=1 minimized=0'
wl_click item 3 2
wait_for 10 calc_windows_are 2
# a janela nova (a 2ª da lista) recebe o foco um pouco depois de aparecer
active_window() { state | grep 'app_id=org.gnome.Calculator' | grep -n 'active=1' | cut -d: -f1; }
active_is() { [ "$(active_window)" = "$1" ]; }
wait_for 10 active_is 2
a1=$(active_window)
wl_click item 3
wait_for 5 active_is 1
a2=$(active_window)
check "wlr: ciclo entre janelas do app" "ativa $a1 -> $a2" test "$a1/$a2" = 2/1
grim "$S/wlr-02-two-windows.png"
# menu do item com duas janelas
read -r x y < <(wl_slot_xy item 3)
wlpointer 1600 900 move "$x" "$y" sleep 150 click 3; sleep 1
grim "$S/wlr-03-menu.png"
state >"$WORK/wlr-state.txt"
