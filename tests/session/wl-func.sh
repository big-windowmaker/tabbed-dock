#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Teste funcional Wayland (wlmaker headless): layer-shell, abas, lançamento,
# rastreamento (ext-foreign-toplevel-list), ativação sem wlr-foreign-toplevel
# (Activate por D-Bus + token), reserva de espaço, arrasto no dock,
# persistência, mudança de modo da saída.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/wl-results.tsv; : >"$RESULTS"
S=$SHOTS
t0=$(date +%s%N)
big-wm-tabbed-dock >"$WORK/dock-wl.log" 2>&1 &
wait_for 10 state; t1=$(date +%s%N)
check "wayland: inicia" "$(( (t1 - t0) / 1000000 )) ms até responder --print-state" state
st=$(state); echo "$st" >"$WORK/wl-state-0.txt"
check "wayland: cliente nativo (sem X11)" "$(head -1 <<<"$st")" grep -q 'session=wayland layer_shell=1' "$WORK/wl-state-0.txt"
check "wayland: rastreamento de janelas (foreign-toplevel)" "$(grep -o 'backend=[^ ]*' "$WORK/wl-state-0.txt")" grep -q 'backend=wayland-.*foreign-toplevel' "$WORK/wl-state-0.txt"
wlr=0; grep -q 'backend=wayland-wlr-foreign-toplevel' "$WORK/wl-state-0.txt" && wlr=1
gh=$(awk -F'[=x ]' '/^geometry=/{print $3}' <<<"$st")
grim "$WORK/wl0.png"
px=$(pixel "$WORK/wl0.png" 800 897); bg=$(pixel "$WORK/wl0.png" 5 500)
check "wayland: ancorado na borda inferior" "pixel (800,897)=$px fundo=$bg" test "$px" != "$bg"
cp "$WORK/wl0.png" "$S/wl-01-start.png"
x0=$(wl_dock_x0); sw=$(awk -F'[=x ]' '/^surface=/{print $2}' "$WORK/wl-state-0.txt")
check "wayland: de ponta a ponta por padrão (âncora esquerda+direita)" "x0=$x0 largura=$sw" test $((x0 + sw)) -eq 1600 -a "$sw" -ge 1400
wl_click hide -1; sleep 1
check "wayland: seta recolhe a prateleira" "$(state | grep -o 'surface=[^ ]*')" state_has 'hidden=1'
wlpointer 1600 900 move 800 400 sleep 200 move 800 899; sleep 1
check "wayland: tocar a borda mostra de novo" "hidden=0" state_has 'hidden=0'
wlpointer 1600 900 move 800 400; sleep 1.5

wl_click tab 1
check "wayland: troca de aba (clique)" "developer" test "$(active_tab)" = developer
read -r x y < <(wl_slot_xy tab 1)
wlpointer 1600 900 move "$x" "$y" scroll 1; sleep 0.6
check "wayland: troca de aba (rolagem)" "documents" test "$(active_tab)" = documents
big-wm-tabbed-dock --tab next; sleep 0.5
check "wayland: --tab remoto (atalho do compositor)" "temporary" test "$(active_tab)" = temporary
big-wm-tabbed-dock --tab 1; sleep 0.5
grim "$S/wl-02-tabs.png"

# calculadora (GTK 4, Wayland nativo)
wl_click item 3
wait_for 15 item_windows_are org.gnome.Calculator.desktop 1
check "wayland: lançar app e indicador (app_id)" "org.gnome.Calculator windows=1" test "$(item_windows org.gnome.Calculator.desktop)" = 1
sleep 2; grim "$S/wl-03-running.png"
# sem wlr-foreign-toplevel-management e sem nome D-Bus: o clique abre o menu de janelas (não duplica)
wl_click item 3; sleep 2
check "wayland: clique em app sem ativação não duplica janela" "continua 1 janela" test "$(item_windows org.gnome.Calculator.desktop)" = 1
if [ "$wlr" = 0 ]; then
	check "wayland: ...e abre o menu com as janelas" "menu_open=1" state_has 'menu_open=1'
	grim "$S/wl-03b-window-menu-fallback.png"
fi
wlpointer 1600 900 move 300 300; sleep 2.5

# app DBusActivatable em execução: Activate por D-Bus com token xdg-activation
big-wm-tabbed-dock --quit; sleep 1; G_MESSAGES_DEBUG=big-wm-tabbed-dock big-wm-tabbed-dock >>"$WORK/dock-wl.log" 2>&1 & sleep 2
rm -f "$WORK/probe.log"; python3 "$BTD_SRC/tests/fixtures/btd-probe.py" >/dev/null 2>&1 &
wait_for 10 state_has '^running org.btd.Probe.desktop'
ri=$(state | awk '/^running /{n++} /^running org.btd.Probe.desktop/{print n-1; exit}')
if [ "$wlr" = 1 ]; then
	# wlmaker com wlr-foreign-toplevel-management: o dock minimiza e ativa direto
	wl_click running "${ri:-0}"; sleep 1.5
	check "wayland: clique no app ativo minimiza (wlr-foreign-toplevel)" "minimized=1" state_has 'app_id=org.btd.Probe.*minimized=1'
	wl_click running "${ri:-0}"; sleep 1.5
	check "wayland: clique restaura e ativa (wlr-foreign-toplevel)" "active=1 minimized=0" state_has 'app_id=org.btd.Probe.*active=1 minimized=0'
else
	wl_click running "${ri:-0}"; sleep 2
	check "wayland: ativar app DBusActivatable (Activate + token xdg-activation)" "$(tail -1 "$WORK/probe.log" 2>/dev/null)" grep -q "activate 2 token=." "$WORK/probe.log"
fi
check "wayland: sem segunda instância" "1 janela btd-probe" test "$(state | grep -c 'app_id=org.btd.Probe')" = 1

# Qt nativo (kwrite) fora da aba: seção em execução
QT_QPA_PLATFORM=wayland kwrite >/dev/null 2>&1 &
wait_for 10 state_has 'app_id=org.kde.kwrite'
check "wayland: app Qt nativo rastreado" "kwrite" state_has 'app_id=org.kde.kwrite'
sleep 1; grim "$S/wl-04-running-section.png"
read -r x y < <(wl_slot_xy item 3)
wlpointer 1600 900 move "$x" "$y" sleep 150 click 3; sleep 1
grim "$S/wl-05-context-menu.png"
wlpointer 1600 900 move 300 300; sleep 2.5

# arrastar item 0 da aba General para a aba Temporary (arrasto dentro do dock)
pkill -x kwrite; sleep 1.5
check "wayland: superfície encolhe quando a seção em execução some" "surface == geometry" surface_matches
grim "$WORK/before-drag.png"
no_menu() { ! state_has 'menu_open=1'; }
check "wayland: menu fecha sozinho quando o ponteiro sai" "sem popup aberto" no_menu
read -r sx sy < <(wl_slot_xy item 0)
read -r dx dy < <(wl_slot_xy tab 3)
wlpointer 1600 900 move "$sx" "$sy" sleep 150 down 1 sleep 100 move $((sx+8)) "$sy" sleep 100 move $((sx+20)) $((sy-5)) sleep 150 move "$dx" "$dy" sleep 300 move $((dx+2)) "$dy" sleep 300 up 1
sleep 1
check "wayland: arrastar item para outra aba" "temporary items=1" state_has '^tab \*?temporary "[^"]*" items=1'
# reordenar dentro da aba: item 0 para depois do item 1
big-wm-tabbed-dock --tab 1; sleep 0.5
read -r sx sy < <(wl_slot_xy item 0)
read -r dx dy < <(wl_slot_xy item 1)
first=$(state | awk '$1=="item" && $2==0 {print $4; exit}')
wlpointer 1600 900 move "$sx" "$sy" sleep 150 down 1 sleep 100 move $((sx+10)) "$sy" sleep 100 move $((dx+24)) "$dy" sleep 200 move $((dx+25)) "$dy" sleep 300 up 1
sleep 1
now=$(state | awk '$1=="item" && $2==1 {print $4; exit}')
check "wayland: reordenar item por arrasto" "$first agora na posição 1" test "$first" = "$now"

# reserva de espaço: uma janela maximizada para acima do dock
pkill -f btd-probe.py; sleep 1; rm -f "$WORK/probe.log"
BTD_PROBE_MAXIMIZE=1 python3 "$BTD_SRC/tests/fixtures/btd-probe.py" >/dev/null 2>&1 &
wait_for 10 grep -q '^size' "$WORK/probe.log"
mh=$(awk '/^size/{print $3}' "$WORK/probe.log")
if [ "${mh:-200}" -le 200 ]; then
	record "wayland: zona exclusiva respeitada ao maximizar" XFAIL "o wlmaker não maximizou a janela de teste (altura ${mh:-?})"
else
	check "wayland: zona exclusiva respeitada ao maximizar" "altura maximizada=$mh, dock=$gh" test "$mh" -le $((900 - gh + 4))
fi
grim "$S/wl-07-maximized.png"
pkill -f btd-probe.py

# lixeira pelo gvfs (trash:///): -1 até ser encontrada depois do início, depois
# seguida pelo monitor
wait_for 5 bash -c '! big-wm-tabbed-dock --print-state | grep -qx trash=-1'
check "wayland: lixeira vazia" "$(state | grep '^trash=')" state_has '^trash=0$'
echo x >"$HOME/descartado.txt"
gio trash "$HOME/descartado.txt"
wait_for 5 state_has '^trash=1$'
check "wayland: arquivo enviado à lixeira contado (gvfs)" "$(state | grep '^trash=')" state_has '^trash=1$'

# persistência
big-wm-tabbed-dock --quit; sleep 1
G_MESSAGES_DEBUG=big-wm-tabbed-dock big-wm-tabbed-dock >>"$WORK/dock-wl.log" 2>&1 & sleep 2
check "wayland: persistência após reinício" "item na Temporary" state_has '^tab \*?temporary "[^"]*" items=1'

# mudança de resolução da saída
o=$(wlr-randr | awk '/^[A-Z]/{print $1; exit}')
wlr-randr --output "$o" --custom-mode 1280x720; sleep 2
grim "$WORK/wl-720.png"
px=$(pixel "$WORK/wl-720.png" 640 717); bg=$(pixel "$WORK/wl-720.png" 5 400)
check "wayland: reposiciona após mudança de resolução" "pixel (640,717)=$px fundo=$bg" test "$px" != "$bg"
cp "$WORK/wl-720.png" "$S/wl-06-resolution-1280x720.png"
wlr-randr --output "$o" --custom-mode 1600x900; sleep 1

# CPU ocioso e memória
dpid=$(dock_pid)
c0=$(awk '{print $14+$15}' "/proc/$dpid/stat"); sleep 10; c1=$(awk '{print $14+$15}' "/proc/$dpid/stat")
record "wayland: CPU ocioso (10 s)" INFO "$((c1 - c0)) ticks"
record "wayland: PSS do dock" INFO "$(pss_kb "$dpid") kB"
grep -v '^$' "$WORK/dock-wl.log" | grep -v 'window tracking' | tail -5
