#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Compila o dock e o instala em $BTD_LAB/prefix-<build>, de onde run-in.sh o usa.
#   build-dock.sh            build "dock", debugoptimized
#   DOCK_BUILD=asan build-dock.sh    build "asan", debug com ASan e UBSan
set -euo pipefail
src=$(cd "$(dirname "$0")/../.." && pwd)
lab=${BTD_LAB:-${XDG_CACHE_HOME:-$HOME/.cache}/tabbed-dock}
name=${DOCK_BUILD:-dock}
build=$lab/build/$name
# um build de outro clone (ou dos antigos contêineres) não serve: refaz
info=$build/meson-info/meson-info.json
if [ -e "$info" ] && ! grep -qF "\"source\": \"$src\"" "$info"; then
	rm -rf "$build"
fi
if [ ! -d "$build" ]; then
	if [ "$name" = asan ]; then
		opts=(-Dbuildtype=debug "-Db_sanitize=address,undefined")
	else
		opts=(-Dbuildtype=debugoptimized)
	fi
	meson setup "$build" "$src" --prefix="$lab/prefix-$name" "${opts[@]}"
fi
meson compile -C "$build"
meson install -C "$build" --quiet
