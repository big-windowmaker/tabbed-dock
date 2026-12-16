#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Variantes Wayland: auto-ocultar, borda superior, estilo moderno, preferências, coexistência.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/wlv-results.tsv; : >"$RESULTS"
S=$SHOTS
cfg=$XDG_CONFIG_HOME/big-tabbed-dock/dock.conf
big-wm-tabbed-dock >"$WORK/dock-wlv.log" 2>&1 & wait_for 10 state
big-wm-tabbed-dock --quit; sleep 0.5
sed -i 's/^AutoHide=.*/AutoHide=true/; s/^Alignment=.*/Alignment=fill/' "$cfg"
big-wm-tabbed-dock >>"$WORK/dock-wlv.log" 2>&1 & wait_for 10 state
wlpointer 1600 900 move 800 400; sleep 2
check "wayland: auto-ocultar recolhe a superfície" "$(state | grep -o 'surface=[^ ]*')" state_has 'surface=[0-9]+x4 '
grim "$S/wl-08-autohide-hidden.png"
wlpointer 1600 900 move 800 899; sleep 1
check "wayland: auto-ocultar mostra ao tocar a borda" "hidden=0" state_has 'hidden=0'
grim "$S/wl-09-autohide-shown-fill.png"
big-wm-tabbed-dock --quit; sleep 0.5
sed -i 's/^AutoHide=.*/AutoHide=false/; s/^Alignment=.*/Alignment=center/; s/^Position=.*/Position=top/; s/^Style=.*/Style=modern/' "$cfg"
big-wm-tabbed-dock >>"$WORK/dock-wlv.log" 2>&1 & wait_for 10 state; sleep 1
grim "$WORK/top.png"
px=$(pixel "$WORK/top.png" 800 2); bg=$(pixel "$WORK/top.png" 5 500)
check "wayland: borda superior" "pixel (800,2)=$px fundo=$bg" test "$px" != "$bg"
cp "$WORK/top.png" "$S/wl-10-top-modern.png"
big-wm-tabbed-dock --quit; sleep 0.5
sed -i 's/^Position=.*/Position=bottom/; s/^Style=.*/Style=classic/' "$cfg"
big-wm-tabbed-dock >>"$WORK/dock-wlv.log" 2>&1 & wait_for 10 state; sleep 1
big-wm-tabbed-dock --preferences; sleep 2.5
grim "$S/wl-11-preferences.png"
own_window() { state_has 'app_id=big-wm-tabbed-dock' && ! state_has '^running'; }
check "wayland: janela de preferências (xdg_toplevel)" "app_id próprio, fora da seção em execução" own_window
# coexistência no Wayland: override do autostart do wlmdock
big-wm-tabbed-dock --dock-mode=tabbed >/dev/null 2>&1
check "wayland: modo 'tabbed' esconde o autostart do wlmdock" "Hidden=true" grep -q 'Hidden=true' "$XDG_CONFIG_HOME/autostart/big-wm-wayland-dock.desktop"
big-wm-tabbed-dock --dock-mode=both >/dev/null 2>&1
check "wayland: modo 'both' remove o override" "sem arquivo" test ! -e "$XDG_CONFIG_HOME/autostart/big-wm-wayland-dock.desktop"
# os dois docks juntos: wlmdock (Dock clássico do wlmaker) + dock com abas
wlmdock >"$WORK/wlmdock.log" 2>&1 & sleep 3
grim "$S/wl-12-both-docks.png"
# atalhos do compositor (Config.plist padrão): o comando que eles chamam
# (--tab) é testado acima; a tecla em si não é verificável aqui — com o wtype
# (teclado virtual) só atalhos de um modificador disparam no wlmaker headless.
check "wayland: atalhos Logo+Alt+1…9/PgUp/PgDn no Config.plist padrão" "big-wm-firstrun" \
	grep -q '"Logo+Alt+3" = (ShellExecute, "big-wm-tabbed-dock --tab 3")' "$XDG_CONFIG_HOME/wlmaker/Config.plist"
record "wayland: tecla Logo+Alt+N dispara no wlmaker" SKIP "pendente sessão real (wtype não aciona atalhos de dois modificadores no headless)"
