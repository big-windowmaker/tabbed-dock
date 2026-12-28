#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Ambiente Wayland de teste: wlmaker headless (pixman). Por run-in.sh:
# wl-env.sh <comando> [args]; OUTPUTS=2 para duas saídas, WALLPAPER=1 para o
# papel de parede (os testes comparam pixels com o fundo liso), XWAYLAND=1 para
# os programas do X11.
. "$BTD_TESTS/common-env.sh" wl wlmaker big-wm-firstrun grim wlr-randr magick wayland-scanner gcc dbus-run-session kwrite
export XDG_CURRENT_DESKTOP=wlmaker XDG_SESSION_DESKTOP=wlmaker XDG_SESSION_TYPE=wayland GSK_RENDERER=cairo
xml=$BTD_SRC/protocols/wlr-virtual-pointer-unstable-v1.xml
if [ ! -x "$WORK/bin/wlpointer" ] || [ "$BTD_SRC/tests/tools/wlpointer.c" -nt "$WORK/bin/wlpointer" ]; then
	gen=$WORK/wlpointer-gen
	mkdir -p "$gen"
	wayland-scanner client-header "$xml" "$gen/wlr-virtual-pointer-unstable-v1-client-protocol.h"
	wayland-scanner private-code "$xml" "$gen/vp.c"
	gcc -O2 -I"$gen" -o "$WORK/bin/wlpointer" "$BTD_SRC/tests/tools/wlpointer.c" "$gen/vp.c" -lwayland-client
fi
big-wm-firstrun wayland >/dev/null 2>&1
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_HEADLESS_OUTPUTS=${OUTPUTS:-1} WLR_LIBINPUT_NO_DEVICES=1
xwl=()
if [ "${XWAYLAND:-0}" = 1 ]; then xwl=(--start_xwayland); fi
wlmaker "${xwl[@]}" --root_menu_file="$XDG_CONFIG_HOME/wlmaker/RootMenu.plist" >"$WORK/wlmaker.log" 2>&1 &
for _ in $(seq 100); do
	s=$(find "$XDG_RUNTIME_DIR" -maxdepth 1 -name 'wayland-[0-9]*' ! -name '*.lock' -printf '%f\n' | head -n1)
	[ -n "$s" ] && break
	sleep 0.2
done
if [ -z "$s" ]; then
	echo "o wlmaker não subiu ($WORK/wlmaker.log)" >&2
	exit 1
fi
export WAYLAND_DISPLAY=$s
if [ "${XWAYLAND:-0}" = 1 ]; then
	for _ in $(seq 50); do
		x=$(find /tmp/.X11-unix -name 'X*' -printf '%f\n' | head -n1)
		[ -n "$x" ] && break
		sleep 0.2
	done
	export DISPLAY=:${x#X}
fi
sleep 1
W=${W:-1600} H=${H:-900}
for o in $(wlr-randr | awk '/^[A-Z]/{print $1}'); do wlr-randr --output "$o" --custom-mode "${W}x${H}" >/dev/null 2>&1; done
sleep 1
# o Autostart do wlmaker já roda big-wm-wallpaper --restore -> swaybg
if [ "${WALLPAPER:-0}" = 1 ]; then
	pgrep -x swaybg >/dev/null || { swaybg -i /usr/share/backgrounds/big-wm/default.jpg -m fill >/dev/null 2>&1 & sleep 1; }
else
	sleep 1
	pkill -x swaybg
	sleep 0.5
fi
exec timeout "${TEST_TIMEOUT:-420}" dbus-run-session -- "$@"
