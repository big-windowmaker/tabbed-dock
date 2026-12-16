#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Teste funcional X11 (Window Maker): abas, lançamento, indicador, ativar,
# minimizar, ciclo, DnD entre abas, menu, persistência, recuperação, xrandr.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/x11-results.tsv; : >"$RESULTS"
S=$SHOTS
cfg=$XDG_CONFIG_HOME/big-tabbed-dock/dock.conf
t0=$(date +%s%N)
big-wm-tabbed-dock >"$WORK/dock-x11.log" 2>&1 &
wait_for 10 state; t1=$(date +%s%N)
check "x11: inicia" "$(( (t1 - t0) / 1000000 )) ms até responder --print-state" state
check "x11: tipo DOCK" "_NET_WM_WINDOW_TYPE_DOCK" bash -c 'xprop -name "Big Tabbed Dock" _NET_WM_WINDOW_TYPE | grep -q DOCK'
check "x11: reserva de espaço" "_NET_WM_STRUT_PARTIAL" bash -c 'xprop -name "Big Tabbed Dock" _NET_WM_STRUT_PARTIAL | grep -q "= 0, 0, 0, [1-9]"'
st=$(state); echo "$st" >"$WORK/x11-state-0.txt"
read -r dx dy dw dh < <(dock_box)
check "x11: encostado na borda inferior" "y=$dy h=$dh" test $((dy + dh)) -eq 900
# de ponta a ponta, menos as colunas do Dock e do Clip que descem até a prateleira
read -r wm_left wm_right < <(awk '/^x11_area /{sub("wm_left=", "", $3); sub("wm_right=", "", $4); print $3, $4}' <<<"$st")
check "x11: de ponta a ponta por padrão" "x=$dx largura=$dw (colunas do WM: $wm_left + $wm_right)" \
	test "$dx" -eq "$wm_left" -a "$dw" -eq $((1600 - wm_left - wm_right))
strut=$(xprop -name 'Big Tabbed Dock' _NET_WM_STRUT_PARTIAL | cut -d= -f2)
check "x11: reserva na largura do dock" "$strut" test "${strut##*, }" -eq $((dx + dw - 1))
check "x11: abas iniciais" "general developer documents temporary" test "$(grep -c '^tab ' <<<"$st")" = 4
import -window root "$S/x11-01-start.png"

# troca de aba pelo mouse
click_slot tab 1
check "x11: troca de aba (clique)" "developer" test "$(active_tab)" = developer
import -window root "$S/x11-02-developer-tab.png"
# rolagem na faixa de abas
read -r x y < <(slot_xy tab 1)
xdotool mousemove "$x" "$y" click 5; sleep 0.6
check "x11: troca de aba (rolagem)" "documents" test "$(active_tab)" = documents
# atalhos globais Super+Alt+N
xdotool key super+alt+1; sleep 0.6
check "x11: atalho Super+Alt+1" "general" test "$(active_tab)" = general
xdotool key super+alt+Next; sleep 0.6
check "x11: atalho Super+Alt+PgDn" "developer" test "$(active_tab)" = developer
big-wm-tabbed-dock --tab 1; sleep 0.5
check "x11: --tab remoto" "general" test "$(active_tab)" = general

# seta da ponta esquerda: recolhe a prateleira; volta ao tocar a borda
click_slot hide -1
check "x11: seta recolhe a prateleira" "hidden=1" state_has 'hidden=1'
check "x11: recolhida não reserva espaço" "sem strut" bash -c '! xprop -name "Big Tabbed Dock" _NET_WM_STRUT_PARTIAL | grep -q "= 0, 0, 0, [1-9]"'
xdotool mousemove 800 400 sleep 0.3 mousemove 800 899; sleep 1
check "x11: tocar a borda mostra de novo" "hidden=0" state_has 'hidden=0'
xdotool mousemove 800 400; sleep 1.2
check "x11: sem auto-ocultar continua visível" "hidden=0" state_has 'hidden=0'

# lançar app real (xterm, item 1 da aba General)
click_slot item 1
wait_for 10 item_windows_are xterm.desktop 1
check "x11: lançar xterm pelo dock" "item xterm windows=1" test "$(item_windows xterm.desktop)" = 1
sleep 1; import -window root "$S/x11-03-running.png"
check "x11: janela ativa" "active=1" state_has 'class=XTerm.*active=1'
click_slot item 1   # clique no app ativo: minimiza
sleep 1
check "x11: clique no app ativo minimiza" "minimized=1" state_has 'class=XTerm.*minimized=1'
import -window root "$S/x11-04-minimized.png"
click_slot item 1   # restaura e ativa
sleep 1
check "x11: clique restaura e ativa" "active=1 minimized=0" state_has 'class=XTerm.*active=1 minimized=0'
click_slot item 1 2  # botão do meio: nova instância
wait_for 10 item_windows_are xterm.desktop 2
check "x11: botão do meio abre 2ª janela" "2 xterm" test "$(item_windows xterm.desktop)" = 2
a1=$(state | grep 'class=XTerm' | grep -n 'active=1' | cut -d: -f1)
click_slot item 1; sleep 1
a2=$(state | grep 'class=XTerm' | grep -n 'active=1' | cut -d: -f1)
check "x11: ciclo entre janelas do app" "ativa $a1 -> $a2" test -n "$a2" -a "$a1" != "$a2"
# app fora da aba aparece na seção "em execução"
python3 "$BTD_SRC/tests/fixtures/btd-probe.py" >/dev/null 2>&1 &
wait_for 10 state_has '^running org.btd.Probe.desktop'
check "x11: app não fixado na seção em execução" "btd-probe" state_has '^running org.btd.Probe.desktop'
import -window root "$S/x11-05-running-section.png"

# menu de contexto do item
read -r x y < <(slot_xy item 1)
xdotool mousemove "$x" "$y" sleep 0.3 click 3; sleep 1
import -window root "$S/x11-06-context-menu.png"
xdotool key Escape; sleep 0.5

# arrastar item da aba General para a aba Temporary (mover)
before=$(state | awk '$1=="tab" && $2 ~ /temporary/{print $4}')
src=$(slot_xy item 0); dst=$(slot_xy tab 3)
# shellcheck disable=SC2086
xdotool mousemove $src sleep 0.3 mousedown 1 sleep 0.3 mousemove_relative 10 0 sleep 0.3 mousemove_relative 10 0 sleep 0.3 mousemove $dst sleep 0.5 mousemove_relative 2 0 sleep 0.5 mouseup 1
sleep 1.5
after=$(state | awk '$1=="tab" && $2 ~ /temporary/{print $4}')
check "x11: arrastar item para outra aba" "temporary $before -> $after" test "$after" = "items=1"
import -window root "$S/x11-07-after-dnd.png"

# nova aba pelo botão "+" (diálogo)
click_slot add-tab -1 ; sleep 1.5
xdotool type --delay 40 "Projetos"; xdotool key Return; sleep 1
check "x11: nova aba pelo +" "custom-1 Projetos" state_has 'custom-1 "Projetos"'
import -window root "$S/x11-08-new-tab.png"

# persistência após reinício
sleep 1; big-wm-tabbed-dock --quit; sleep 1
check "x11: configuração gravada" "$cfg" grep -q 'Label=Projetos' "$cfg"
big-wm-tabbed-dock >>"$WORK/dock-x11.log" 2>&1 & sleep 2
persisted() { state_has 'Projetos' && state_has '^tab \*?temporary "[^"]*" items=1'; }
check "x11: persistência após reinício" "aba Projetos e item movido" persisted

# arquivo corrompido: guardado à parte, .bak usado
big-wm-tabbed-dock --tab 2; sleep 1; big-wm-tabbed-dock --quit; sleep 1
printf '\x00\x01 lixo [[[' >"$cfg"
big-wm-tabbed-dock >>"$WORK/dock-x11.log" 2>&1 & sleep 2.5
recovered() { compgen -G "$cfg.broken-*" >/dev/null && state_has 'Projetos'; }
check "x11: recuperação de config corrompida" ".broken + .bak" recovered
import -window root "$S/x11-09-recovered-notice.png"
xdotool key Return; sleep 0.5

# mudança de resolução (Xvfb + RandR)
xrandr --fb 1280x720 2>/dev/null || xrandr -s 1280x720 2>/dev/null
sleep 2
read -r _ dy _ dh < <(dock_box)
mh=$(state | awk '/^monitor=/{split($3,a,"x"); print a[2]}')
check "x11: reposiciona após mudança de resolução" "monitor h=$mh, y+h=$((dy + dh))" test "$((dy + dh))" -eq "$mh" -a "$mh" -ne 900
import -window root "$S/x11-10-resolution-1280x720.png"
xrandr --fb 1600x900 2>/dev/null || xrandr -s 1600x900 2>/dev/null; sleep 2

# CPU ocioso e memória
dpid=$(dock_pid)
c0=$(awk '{print $14+$15}' "/proc/$dpid/stat"); sleep 10; c1=$(awk '{print $14+$15}' "/proc/$dpid/stat")
record "x11: CPU ocioso (10 s)" INFO "$((c1 - c0)) ticks (1 tick = 10 ms)"
record "x11: PSS do dock" INFO "$(pss_kb "$dpid") kB"
cat "$WORK/dock-x11.log" | grep -v -E '^$' | tail -5
pkill xterm; pkill -f btd-probe.py
