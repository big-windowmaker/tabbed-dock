#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Primeira execução em inglês (LANG=en_US.UTF-8): nomes das abas traduzidos
# pelo catálogo, janela do tipo DOCK.
. "$BTD_TESTS/lib.sh"
export RESULTS=$WORK/x11en-results.tsv; : >"$RESULTS"
big-wm-tabbed-dock >"$WORK/dock-x11en.log" 2>&1 & wait_for 10 state
labels=$(state | awk -F'"' '$1 ~ /^tab / { printf "%s;", $2 }')
check "x11 en_US: abas padrão em inglês" "$labels" test "$labels" = "General;Developer;Documents;Temporary;"
check "x11 en_US: tipo DOCK" "_NET_WM_WINDOW_TYPE_DOCK" bash -c 'xprop -name "Big Tabbed Dock" _NET_WM_WINDOW_TYPE | grep -q DOCK'
import -window root "$SHOTS/x11-en-US-first.png"
big-wm-tabbed-dock --quit
