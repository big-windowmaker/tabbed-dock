#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Ambiente X11 de teste: Xvfb + Window Maker com a configuração do Big
# WindowMaker. Por run-in.sh: x11-env.sh <comando> [args]; OUTPUTS=2 para
# dois monitores lado a lado.
. "$BTD_TESTS/common-env.sh" x11 Xvfb wmaker big-wm-firstrun xdotool xprop xrandr xwininfo cvt magick xterm python3 dbus-run-session
export XDG_CURRENT_DESKTOP=WindowMaker
xdg-user-dirs-update >/dev/null 2>&1
mkdir -p "$HOME/Documents" "$HOME/Downloads" "$HOME/Pictures"
# os dockapps do Big WindowMaker que faltarem viram stubs: sem eles o
# Window Maker abre diálogos de erro nas capturas
for p in wmclock wmsystemtray wmcpuload wmmemload wmnet wmix; do
	command -v "$p" >/dev/null || printf '#!/bin/sh\nexec sleep 100000\n' >"$WORK/bin/$p"
	[ -e "$WORK/bin/$p" ] && chmod +x "$WORK/bin/$p"
done
W=${W:-1600} H=${H:-900}
if [ "${OUTPUTS:-1}" = 2 ]; then
	# O GTK 3 só vê monitores pelo RandR, e o Xvfb tem uma saída só: o Xorg com
	# o driver dummy (16 saídas virtuais) roda sem root e sem a configuração do host.
	if [ ! -e /usr/lib/xorg/modules/drivers/dummy_drv.so ]; then
		echo "falta o pacote xf86-video-dummy" >&2
		exit 1
	fi
	printf 'Section "Device"\n\tIdentifier "dummy"\n\tDriver "dummy"\n\tVideoRam 65536\nEndSection\n' >"$WORK/xorg-dummy.conf"
	printf 'Section "Screen"\n\tIdentifier "screen"\n\tDevice "dummy"\n\tSubSection "Display"\n\t\tVirtual %d %d\n\tEndSubSection\nEndSection\n' \
		"$W" "$H" >>"$WORK/xorg-dummy.conf"
	mkdir -p "$WORK/xorg.conf.d"
	exec 3< <(/usr/lib/Xorg -displayfd 1 -noreset -nolisten tcp -config "$WORK/xorg-dummy.conf" \
		-configdir "$WORK/xorg.conf.d" -logfile "$WORK/xorg.log" 2>"$WORK/xvfb.log")
else
	exec 3< <(Xvfb -displayfd 1 -screen 0 "${W}x${H}x24" +extension RANDR -nolisten tcp 2>"$WORK/xvfb.log")
fi
read -r -t 15 display <&3 || { echo "o servidor X não subiu ($WORK/xvfb.log)" >&2; exit 1; }
export DISPLAY=:$display
if [ "${OUTPUTS:-1}" = 2 ]; then
	half=$((W / 2))
	read -r -a mode < <(cvt "$half" "$H" 60 | awk '/^Modeline/ { $1 = ""; $2 = ""; print }')
	xrandr --newmode "${half}x$H" "${mode[@]}"
	xrandr --addmode DUMMY0 "${half}x$H"
	xrandr --addmode DUMMY1 "${half}x$H"
	xrandr --output DUMMY0 --mode "${half}x$H" --pos 0x0 --primary --output DUMMY1 --mode "${half}x$H" --pos "${half}x0"
	# a saída ligada só passa a "connected", que o GDK exige, numa nova consulta
	xrandr >/dev/null
fi
big-wm-firstrun x11 >/dev/null 2>&1
wmaker >"$WORK/wmaker.log" 2>&1 &
sleep 4
exec timeout "${TEST_TIMEOUT:-420}" dbus-run-session -- "$@"
