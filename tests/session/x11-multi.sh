#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Dois monitores (Xorg dummy, RandR): monitor configurado e volta ao principal.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/x11m-results.tsv; : >"$RESULTS"
cfg=$XDG_CONFIG_HOME/big-tabbed-dock/dock.conf
half=$((${W:-1600} / 2))
big-wm-tabbed-dock >"$WORK/dock-x11m.log" 2>&1 & wait_for 10 state; sleep 1
state | grep -E '^monitor'
read -r dx _ dw _ < <(dock_box)
check "x11 multi: dock no monitor principal" "x=$dx largura=$dw" test $((dx + dw)) -le "$half"
big-wm-tabbed-dock --quit; sleep 0.5
sed -i 's/^Monitor=.*/Monitor=1/' "$cfg"
big-wm-tabbed-dock >>"$WORK/dock-x11m.log" 2>&1 & wait_for 10 state; sleep 1
read -r dx dy dw dh < <(dock_box)
check "x11 multi: Monitor=1 põe o dock no 2º monitor" "x=$dx y=$dy" test "$dx" -ge "$half" -a $((dy + dh)) -eq "${H:-900}"
strut=$(xprop -name 'Big Tabbed Dock' _NET_WM_STRUT_PARTIAL | cut -d= -f2)
check "x11 multi: strut parcial só sob o dock" "$strut" test "$strut" = " 0, 0, 0, $dh, 0, 0, 0, 0, 0, 0, $dx, $((dx + dw - 1))"
import -window root "$SHOTS/x11-12-second-monitor.png"
big-wm-tabbed-dock --quit; sleep 0.5
sed -i 's/^Monitor=.*/Monitor=7/' "$cfg"
big-wm-tabbed-dock >>"$WORK/dock-x11m.log" 2>&1 & wait_for 10 state; sleep 1
read -r dx _ dw _ < <(dock_box)
check "x11 multi: monitor inexistente -> principal (nunca fora da tela)" "x=$dx" test $((dx + dw)) -le "$half"
big-wm-tabbed-dock --quit; sleep 0.5
sed -i 's/^Monitor=.*/Monitor=all-independent/' "$cfg"
big-wm-tabbed-dock >>"$WORK/dock-x11m.log" 2>&1 & wait_for 10 state
xterm >/dev/null 2>&1 &
wait_for 10 xdotool search --onlyvisible --class xterm
window=$(xdotool search --onlyvisible --class xterm | head -n1)
# janelas do xterm em cada dock, da esquerda para a direita: "1 0"
per_dock() {
	state | awk -v half="$half" '
		/^monitor=/ { m = $2 + 0 >= half }
		/^  item 1 app xterm/ { sub(/.*windows=/, ""); n[m] = $0 }
		END { print n[0] + 0, n[1] + 0 }'
}
docks_show() { [ "$(per_dock)" = "$1" ]; }
xdotool windowmove "$window" 100 100
check "x11 multi: cada um com as suas janelas, no 1º monitor" "1 0" wait_for 8 docks_show "1 0"
xdotool windowmove "$window" $((half + 100)) 100
check "x11 multi: cada um com as suas janelas, movida para o 2º" "0 1" wait_for 8 docks_show "0 1"
big-wm-tabbed-dock --quit
