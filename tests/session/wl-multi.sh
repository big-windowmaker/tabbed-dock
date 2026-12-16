#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Duas saídas (WLR_HEADLESS_OUTPUTS=2): escolha de monitor e saída desligada.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/wlmulti-results.tsv; : >"$RESULTS"
S=$SHOTS
wlr-randr --output HEADLESS-1 --pos 0,0 >/dev/null 2>&1; wlr-randr --output HEADLESS-2 --pos 1600,0 >/dev/null 2>&1; sleep 1
wlr-randr | grep -E '^[A-Z]|Position'
big-wm-tabbed-dock >"$WORK/dock-multi.log" 2>&1 &
wait_for 10 state; sleep 1
state | grep -E '^monitor'
grim -o HEADLESS-1 "$WORK/o1.png"; grim -o HEADLESS-2 "$WORK/o2.png"
has_dock() { local p bg; p=$(pixel "$1" 800 897); bg=$(pixel "$1" 5 500); [ "$p" != "$bg" ]; }
check "multi: dock na saída principal (1)" "HEADLESS-1" has_dock "$WORK/o1.png"
check "multi: nada na saída 2" "HEADLESS-2" test "$(pixel "$WORK/o2.png" 800 897)" = "$(pixel "$WORK/o2.png" 5 500)"
cfg=$XDG_CONFIG_HOME/big-tabbed-dock/dock.conf
big-wm-tabbed-dock --quit; sleep 1
sed -i 's/^Monitor=.*/Monitor=HEADLESS-2/' "$cfg"
big-wm-tabbed-dock >>"$WORK/dock-multi.log" 2>&1 & wait_for 10 state; sleep 1.5
state | grep -E '^monitor'
grim -o HEADLESS-2 "$WORK/o2b.png"; grim -o HEADLESS-1 "$WORK/o1b.png"
check "multi: Monitor=HEADLESS-2 (nome xdg-output) põe o dock na saída 2" "HEADLESS-2" has_dock "$WORK/o2b.png"
cp "$WORK/o2b.png" "$S/wl-multi-output2.png"
# saída 2 desligada (hotplug): o dock não pode sumir
dpid=$(dock_pid)
wlr-randr --output HEADLESS-2 --off; sleep 2.5
state | grep -E '^monitor|^surface'
grim -o HEADLESS-1 "$WORK/o1c.png"
check "multi: saída desligada -> dock volta para a saída restante" "HEADLESS-1" has_dock "$WORK/o1c.png"
cp "$WORK/o1c.png" "$S/wl-multi-after-unplug.png"
if wlr-randr --output HEADLESS-2 --on 2>/dev/null; then
	sleep 2.5; grim -o HEADLESS-2 "$WORK/o2d.png"
	check "multi: saída religada -> dock volta para a saída configurada" "HEADLESS-2" has_dock "$WORK/o2d.png"
else
	record "multi: saída religada -> dock volta para a saída configurada" SKIP "o backend headless do wlroots remove a saída desligada (não dá para religar)"
fi
check "multi: dock sobreviveu ao hotplug" "PID $dpid" kill -0 "$dpid"
tail -5 "$WORK/dock-multi.log"
