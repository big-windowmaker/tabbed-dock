#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Roda um teste de sessão do Big Tabbed Dock nesta máquina, isolado dela.
#
#   run-in.sh <ambiente> <teste> [args]      ambiente: x11-env.sh | wl-env.sh
#
# Namespaces próprios (usuário, PIDs, rede, montagens; sem root): o pkill dos
# testes só alcança os processos do teste. O /tmp é privado: o X de teste não vê
# o processo dono de /tmp/.X0-lock, toma a trava por abandonada e trocaria o
# socket do X da sessão. Sem /dev/input ele não lê o teclado da máquina, e sem o
# barramento do sistema nada chega ao logind. Usa o Window Maker, o wlmaker e o big-wm instalados; o dock vem de
# build-dock.sh. Laboratório em $BTD_LAB (padrão $XDG_CACHE_HOME/tabbed-dock):
# prefix-<build>/ (o dock instalado), build/, shots/, work/.
# Variáveis repassadas: W, H, LANG, OUTPUTS=2, WALLPAPER=1, DOCK_BUILD=asan.
set -u
here=$(cd "$(dirname "$0")" && pwd)
export BTD_TESTS=$here
BTD_SRC=$(cd "$here/../.." && pwd)
export BTD_SRC
export BTD_LAB=${BTD_LAB:-${XDG_CACHE_HOME:-$HOME/.cache}/tabbed-dock}
mkdir -p "$BTD_LAB/shots" "$BTD_LAB/work"
# root no namespace só para montar; o teste roda com o usuário de sempre
# shellcheck disable=SC2016 # os argumentos são expandidos pelo bash de dentro
exec unshare --user --map-root-user --mount --pid --fork --mount-proc --net --kill-child -- bash -ec '
	for dir in /tmp /run/dbus /dev/input; do
		[ ! -d "$dir" ] || mount -t tmpfs -o mode=1777 tmpfs "$dir"
	done
	mkdir -m 1777 /tmp/.X11-unix
	exec unshare --user --map-user="$1" --map-group="$2" -- bash "${@:3}"
' run-in "$(id -u)" "$(id -g)" "$here/$1" bash "$here/$2" "${@:3}"
