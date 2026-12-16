# shellcheck shell=bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Parte comum de x11-env.sh e wl-env.sh (dentro dos namespaces de run-in.sh):
# conta própria no laboratório, o dock de build-dock.sh à frente no PATH.
#   . common-env.sh SESSÃO FERRAMENTA...
set -u
session=$1
shift
missing=()
for tool in "$@"; do command -v "$tool" >/dev/null || missing+=("$tool"); done
if [ ${#missing[@]} -gt 0 ]; then
	echo "faltam: ${missing[*]}" >&2
	exit 1
fi
prefix=$BTD_LAB/prefix-${DOCK_BUILD:-dock}
if [ ! -x "$prefix/bin/big-wm-tabbed-dock" ]; then
	echo "rode antes: DOCK_BUILD=${DOCK_BUILD:-dock} $BTD_TESTS/build-dock.sh" >&2
	exit 1
fi
export WORK=$BTD_LAB/work SHOTS=$BTD_LAB/shots
export HOME=$WORK/home-$session XDG_RUNTIME_DIR=$WORK/run-$session
export BTD_PROBE_LOG=$WORK/probe.log BTD_DRAG_LOG=$WORK/drag-action.txt
export PATH=$prefix/bin:$WORK/bin:$PATH
export XDG_DATA_DIRS=$prefix/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}
export LANG=${LANG:-pt_BR.UTF-8} LANGUAGE='' NO_AT_BRIDGE=1 GTK_USE_PORTAL=0
export XDG_CONFIG_HOME=$HOME/.config XDG_DATA_HOME=$HOME/.local/share XDG_CACHE_HOME=$HOME/.cache
unset DISPLAY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS XDG_SESSION_ID TMPDIR
rm -rf "$HOME" "$XDG_RUNTIME_DIR"
mkdir -p "$HOME" "$XDG_RUNTIME_DIR" "$WORK/bin"
install -Dm600 "$BTD_TESTS/dock.conf" "$XDG_CONFIG_HOME/big-tabbed-dock/dock.conf"
mkdir -p "$XDG_DATA_HOME/applications"
sed "s|@FIXTURES@|$BTD_SRC/tests/fixtures|" "$BTD_SRC/tests/fixtures/org.btd.Probe.desktop" \
	>"$XDG_DATA_HOME/applications/org.btd.Probe.desktop"
chmod 700 "$XDG_RUNTIME_DIR"
if [ "${DOCK_BUILD:-}" = asan ]; then
	export ASAN_OPTIONS=detect_leaks=1:log_path=$WORK/asan LSAN_OPTIONS=suppressions=$BTD_TESTS/lsan.supp:print_suppressions=0
	export UBSAN_OPTIONS=print_stacktrace=1:log_path=$WORK/ubsan
	rm -f "$WORK"/asan.* "$WORK"/ubsan.*
fi
