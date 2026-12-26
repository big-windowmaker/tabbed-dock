#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Compila o dock (também com sanitizers), roda o meson test com sanitizers e
# todas as suítes de sessão; junta os resultados em $BTD_LAB/work/ALL-RESULTS.tsv
# e sai com erro se algum teste falhou ou alguma suíte não terminou.
set -u
cd "$(dirname "$0")" || exit 1
export BTD_LAB=${BTD_LAB:-${XDG_CACHE_HOME:-$HOME/.cache}/tabbed-dock}
lab=$BTD_LAB
mkdir -p "$lab/shots" "$lab/work"
rm -f "$lab"/shots/*.png "$lab"/work/*-results.tsv
./build-dock.sh >"$lab/work/build.log" 2>&1 || { echo "o build falhou ($lab/work/build.log)" >&2; exit 1; }
DOCK_BUILD=asan ./build-dock.sh >"$lab/work/build-asan.log" 2>&1 ||
	{ echo "o build com sanitizers falhou ($lab/work/build-asan.log)" >&2; exit 1; }
broken=()
# os testes do meson com sanitizers; o "static" confere os caminhos de um
# prefixo de pacote, não o do laboratório
mapfile -t unit < <(meson test -C "$lab/build/asan" --list 2>/dev/null | grep -vxE '(big-wm-tabbed-dock:)?static')
if ! LSAN_OPTIONS=suppressions=$PWD/lsan.supp:print_suppressions=0 UBSAN_OPTIONS=halt_on_error=1:print_stacktrace=1 \
	meson test -C "$lab/build/asan" --print-errorlogs "${unit[@]}" >"$lab/work/run-meson-asan.log" 2>&1; then
	broken+=(meson-asan)
fi
# suite <nome> <ambiente> <teste> [VAR=valor...]: registro em work/run-<nome>.log
suite() {
	local name=$1 env=$2 test=$3
	shift 3
	if ! env "$@" ./run-in.sh "$env" "$test" >"$lab/work/run-$name.log" 2>&1; then
		broken+=("$name")
	fi
}
suite x11-func x11-env.sh x11-func.sh
suite x11-variants x11-env.sh x11-variants.sh
suite x11-multi x11-env.sh x11-multi.sh OUTPUTS=2
suite x11-area x11-env.sh x11-area.sh
suite wl-func wl-env.sh wl-func.sh
suite wl-variants wl-env.sh wl-variants.sh
suite wl-multi wl-env.sh wl-multi.sh OUTPUTS=2
suite wl-power wl-env.sh wl-power.sh OUTPUTS=3
suite wl-windows wl-env.sh wl-windows.sh OUTPUTS=3 XWAYLAND=1
suite wl-area wl-env.sh wl-area.sh XWAYLAND=1
suite wl-wlr wl-env.sh wl-wlr.sh
suite x11-en x11-env.sh x11-smoke.sh LANG=en_US.UTF-8
suite wl-shots wl-env.sh wl-shots.sh WALLPAPER=1
suite x11-shots x11-env.sh x11-shots.sh
suite x11-asan x11-env.sh x11-asan.sh DOCK_BUILD=asan
suite wl-asan wl-env.sh wl-power.sh OUTPUTS=3 DOCK_BUILD=asan
suite wl-windows-asan wl-env.sh wl-windows.sh OUTPUTS=3 XWAYLAND=1 DOCK_BUILD=asan
all=$lab/work/ALL-RESULTS.tsv
cat "$lab"/work/*-results.tsv >"$all"
fail=$(grep -c $'\tFAIL\t' "$all")
printf 'PASS=%s FAIL=%s SKIP/XFAIL/INFO=%s\n' "$(grep -c $'\tPASS\t' "$all")" "$fail" \
	"$(grep -cE $'\t(SKIP|XFAIL|INFO)\t' "$all")"
if [ ${#broken[@]} -gt 0 ]; then
	printf 'suítes que não terminaram: %s (registros em %s/work/run-<nome>.log)\n' "${broken[*]}" "$lab"
fi
[ "$fail" -eq 0 ] && [ ${#broken[@]} -eq 0 ]
