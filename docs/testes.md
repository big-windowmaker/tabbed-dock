# Testes

Duas camadas: o `meson test`, que roda em qualquer build e no CI, e os testes
de sessão de `tests/session/`, que sobem um Window Maker ou um wlmaker de
verdade com o dock e o usam pelo mouse e pelo teclado.

## `meson test`

Os conjuntos estão listados no [README](../README.md#-compilar). Os de sessão
curta (`control`, `fullwidth`, `sigterm-startup`) sobem um Xvfb e um
barramento D-Bus próprios e são pulados sem `Xvfb`, `dbus-daemon` ou
`python3`.

## Testes de sessão (`tests/session/`)

Rodam nesta máquina, isolados dela: `run-in.sh` abre namespaces próprios de
usuário, PIDs, rede e montagens (`unshare`, sem root), com `HOME`,
`XDG_RUNTIME_DIR` e barramento D-Bus do teste. O `pkill` dos roteiros só
alcança os processos do teste. O `/tmp` é privado (o X de teste não toca o
socket do X da sessão); `/dev/input`, `/run/dbus` e `/run/user` ficam vazios
(o teste não lê o teclado da máquina nem alcança o logind ou o barramento da
sessão); a pasta pessoal fica só para leitura, menos o laboratório. Por isso o
clone e o laboratório não podem estar em `/tmp`, e só uma suíte por vez usa o
mesmo laboratório.

Usam o Window Maker, o wlmaker e o big-wm instalados no sistema; o dock vem do
clone, compilado por `build-dock.sh` num prefixo do laboratório. Cada sessão
começa com o `big-wm-firstrun` e o [`dock.conf`](../tests/session/dock.conf)
dos testes, de itens fixos: os índices não dependem dos programas instalados.

```sh
cd tests/session
./run-all.sh                                   # compila, meson test com ASan e todas as suítes
./run-in.sh x11-env.sh x11-func.sh             # uma suíte
OUTPUTS=2 ./run-in.sh wl-env.sh wl-multi.sh    # duas saídas
./run-in.sh x11-env.sh measure.sh x11          # medições
./run-in.sh wl-env.sh measure.sh wayland
```

O laboratório fica em `$BTD_LAB` (padrão `~/.cache/tabbed-dock`): `build/`,
`prefix-dock/` e `prefix-asan/`, `work/` (contas, registros e
`ALL-RESULTS.tsv`) e `shots/` (capturas).

Além do Window Maker, do wlmaker e do big-wm, as suítes pedem: `xorg-server`
e `xorg-server-xvfb`, `xf86-video-dummy` (dois monitores no X11), `xdotool`,
`xorg-xprop`, `xorg-xrandr`, `xorg-xwininfo`, `imagemagick`, `grim`,
`wlr-randr`, `xterm`, `kate` (o `kwrite`, app Qt nativo no Wayland),
`gnome-calculator` (app GTK 4 no Wayland), `swaybg` (capturas com papel de
parede), `python-gobject` e `gcc` (o `wlpointer`, ponteiro virtual do
Wayland, é compilado na hora). Falta de
ferramenta interrompe a suíte no início, com o nome dela.

| Suíte | Ambiente | O que verifica |
|---|---|---|
| `x11-func` | Xvfb + Window Maker | tipo DOCK e strut parcial; de ponta a ponta menos as colunas do Dock e do Clip; abas por clique, rolagem, `Super+Alt+1`, `Super+Alt+PgDn` e `--tab`; a seta recolhe e a borda traz de volta; lançar o xterm, janela ativa, clique minimiza e restaura, botão do meio abre a 2ª janela, clique alterna entre elas; app não fixado na seção "em execução"; arrastar item para outra aba; nova aba pelo "+"; persistência; arquivo corrompido guardado à parte e `.bak` usado; reposicionar em 1280×720 |
| `x11-variants` | Xvfb + Window Maker | soltar arquivo e pasta vindos de uma fonte XDND (nunca MOVE, original intacto); borda superior, alinhamento à direita, estilo moderno e strut no topo; auto-ocultar; preferências; `GDK_SCALE=2`; `--dock-mode=tabbed` grava `DisableDock` sem tocar o WMState e `both` reverte |
| `x11-multi` | Xorg com o driver dummy, duas saídas RandR | monitor principal, `Monitor=1`, strut só sob o dock, monitor inexistente volta ao principal |
| `x11-area` | Xvfb + Window Maker | o mesmo que o `wl-area`, com as janelas livres e maximizadas. Pede o windowmaker 0.96.0.r130-30 |
| `x11-smoke` | Xvfb, `LANG=en_US.UTF-8` | abas padrão em inglês, tipo DOCK |
| `x11-asan` | Xvfb, dock com ASan e UBSan | abas, lançar, menu, arrastar, recarregar, preferências e sair sem relatório do ASan, do LSan ou do UBSan |
| `wl-func` | wlmaker headless (pixman) | cliente layer-shell nativo; rastreamento por foreign-toplevel; ancorado e de ponta a ponta; recolher e mostrar; abas; lançar a calculadora (GTK 4) com indicador por app_id; minimizar, restaurar e ativar sem segunda instância; app Qt nativo rastreado; a superfície encolhe quando a seção some; o menu fecha quando o ponteiro sai; arrastar entre abas e reordenar; zona exclusiva ao maximizar; persistência; reposicionar em 1280×720 |
| `wl-variants` | wlmaker headless | auto-ocultar; borda superior e estilo moderno; preferências fora da seção "em execução"; override do autostart do `wlmdock`; atalhos `Logo+Alt+…` no `Config.plist` padrão |
| `wl-multi` | wlmaker headless, duas saídas | saída principal, `Monitor=HEADLESS-2` (nome por xdg-output), saída desligada e religada, o dock sobrevive |
| `wl-power` | wlmaker headless, três saídas | com todos os monitores: as três se desligam e voltam (três vezes) e cada uma fica com o seu dock, o mesmo processo e o nome certo; janelas abertas depois disso não derrubam o dock; uma por vez; monitor escolhido; dock aberto sem monitor nenhum; os appicons voltam. Roda também com ASan e UBSan (`wl-asan`) |
| `wl-windows` | wlmaker headless com XWayland, três saídas | com `Monitor=all-independent`, cada janela (Wayland e X11) aparece só no dock do monitor dela: ao abrir, mandada para outro monitor, arrastada, com o monitor desligado e religado, depois de reabrir o dock e ao trocar para o espelhado e voltar. Pede o wlmaker 0.8.r96-32. Roda também com ASan e UBSan (`wl-windows-asan`) |
| `wl-area` | wlmaker headless com XWayland | nenhuma janela (Wayland e X11) fica atrás do dock: aberta antes ou depois dele, que cresce sozinha, maximizada e restaurada, com o dock recolhido e desdobrado, livre, no Mosaico e na Rolagem; a que insiste no próprio tamanho não vira um vaivém sem fim, e a arrastada para lá de propósito fica. Pede o wlmaker 0.8.r96-33 |
| `wl-wlr` | wlmaker headless | backend `wlr-foreign-toplevel-management`: estado ativo, minimizar, restaurar, alternar entre duas janelas |
| `x11-shots`, `wl-shots` | com o papel de parede | as capturas de [README.md](README.md) |

Fica de fora a tecla `Logo+Alt+N` no wlmaker: o teclado virtual do `wtype` só
dispara atalhos de um modificador no headless. O comando que ela chama
(`--tab`) é testado, e o atalho está no `Config.plist` padrão.

## Medições

`measure.sh`, o mesmo método nas duas sessões: PSS/USS de
`/proc/<pid>/smaps_rollup`; CPU de `/proc/<pid>/stat` (utime+stime) em 60 s
sem interação; tempo até o primeiro quadro com `BTD_TIMING=1` (do `main()`
ao primeiro `draw`, relógio monotônico), em 3 execuções; soma do PSS de todos
os processos do teste antes e 5 s depois de iniciar o dock; para
comparação, o mínimo equivalente em Python + GTK 3
(`tests/fixtures/python-baseline.py`: a janela, a área desenhada com cairo e
6 ícones do tema). As medições partem das abas padrão da máquina, não do
`dock.conf` dos testes.

Numa máquina de 16 núcleos:

| | X11 | Wayland |
|---|---|---|
| Primeiro quadro: 1ª execução na sessão / seguintes | 158 ms / 81 e 86 ms | 164 ms / 81 e 81 ms |
| PSS / USS / RSS do dock | 10,7 / 8,3 / 42,9 MB | 10,6 / 8,8 / 40,4 MB |
| Threads | 5 | 6 |
| CPU ociosa em 60 s | 0 ticks | 0 ticks |
| Python + GTK 3: primeiro quadro / PSS | 155–162 ms / 24,8 MB | 156–158 ms / 25,4 MB |

A 1ª execução numa sessão nova inclui a ativação pelo D-Bus do
xdg-desktop-portal, que o GTK consulta ao iniciar (com o portal já ativo, 81
e 83 ms); numa sessão de verdade ele já está rodando. A lixeira
(`trash:///`) é consultada sem bloquear o início: no primeiro acesso da
sessão o gvfs sobe o gvfsd-trash, cerca de 270 ms aqui.
