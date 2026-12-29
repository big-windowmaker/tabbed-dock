<p align="center">
  <img src="data/icons/tabbed-dock.svg" width="96" alt="Ícone do Dock com Abas">
</p>

<h1 align="center">Big WM Tabbed Dock</h1>

<p align="center">
  <b>Um dock horizontal com abas, inspirado na prateleira do OPENSTEP 4.0 beta, e o seu controlador no Dock.</b><br>
  X11 (Window Maker) e Wayland (wlmaker). Parte do <a href="https://github.com/big-windowmaker">Big WindowMaker</a>.
</p>

<p align="center">
  <a href="https://github.com/big-windowmaker/tabbed-dock/actions/workflows/ci.yml"><img src="https://github.com/big-windowmaker/tabbed-dock/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/vers%C3%A3o-0.4.5-informational" alt="Versão 0.4.5">
  <img src="https://img.shields.io/badge/licen%C3%A7a-GPL--2.0--or--later-blue" alt="Licença GPL-2.0-or-later">
  <img src="https://img.shields.io/badge/sess%C3%B5es-X11%20%7C%20Wayland-555" alt="X11 e Wayland">
</p>

<p align="center">
  <img src="docs/screenshots/readme-x11.png" width="100%" alt="Big WindowMaker no X11 com o Dock com Abas de ponta a ponta na borda inferior: abas Geral, Desenvolvimento, Documentos e Temporário, os atalhos da aba Geral, o Terminal Ashy aberto e destacado e a Lixeira à direita; no Dock, à direita, o controlador do dock">
</p>
<p align="center"><sub>O Dock com Abas no X11, de ponta a ponta na borda inferior: o Terminal Ashy aberto fica destacado,
com o "pino" embaixo. No Dock, à direita, o controlador (a pasta com os botões ◀ ▶ ▲ ▼).</sub></p>

## 📑 Sumário

- [O que é](#-o-que-é)
- [Capturas](#-capturas)
- [X11 e Wayland](#-x11-e-wayland)
- [Instalar](#-instalar)
- [Compilar](#-compilar)
- [Usar](#-usar)
- [Ajuda e problemas](#-ajuda-e-problemas)
- [Contribuir](#-contribuir) · [Créditos](#-créditos) · [Licença](#-licença) · [In English](#-in-english)

## ✨ O que é

O **Big WM Tabbed Dock** (pacote `big-wm-tabbed-dock`) é a prateleira de aplicativos do Big WindowMaker: uma
faixa na borda da tela com abas, como as de uma pasta, onde ficam os atalhos, as pastas, os arquivos, os
aplicativos abertos e a lixeira. Ele convive com o Dock clássico do Window Maker e é o mesmo nas duas
sessões.

| Programa | O que faz |
|---|---|
| `big-wm-tabbed-dock` | O dock: abas (Geral, Desenvolvimento, Documentos, Temporário e as suas), aplicativos, pastas e arquivos, aplicativos abertos e lixeira. No X11 é uma janela EWMH do tipo DOCK; no Wayland, uma superfície layer-shell. Inclui a janela de Preferências. |
| `big-wm-tabbed-dock-dockapp` | O **controlador**: um ladrilho de 64 px no Dock do Window Maker (e, pelo XWayland, no do wlmaker), com botões no estilo OPENSTEP. |
| `big-wm-appicons` | Os appicons do Window Maker na sessão Wayland (uma fileira no canto inferior esquerdo, um por aplicativo aberto). No X11 ele sai na hora: lá quem desenha os appicons é o próprio Window Maker. |

- **Abas**: Geral, Desenvolvimento, Documentos e Temporário, com nomes traduzidos. Dá para criar, renomear,
  excluir (as criadas), reordenar (arrastando a aba ou pelo menu) e restaurar o padrão; não há limite de
  quatro.
- **Itens**: atalhos de aplicativos (`.desktop`, inclusive Flatpak e AppImage registrados), AppImages soltos,
  documentos, pastas e separadores, com ícone e rótulo próprios por item.
- **Aplicativos abertos**: um "pino" sob o ícone para cada janela (até três), ladrilho destacado para o
  aplicativo ativo e, à direita, os aplicativos abertos que não estão na aba (arraste um deles para
  fixá-lo). Um aplicativo instalado com o dock já rodando é reconhecido sem reiniciar o dock. Um aplicativo
  sem `.desktop` (um script, um jogo, um programa do Wine) aparece com o ícone do tema que tem o nome da
  janela e, no X11, com o ícone da própria janela.
- **Lixeira** pelo GIO: com o gvfs, conta a lixeira de todos os volumes montados; sem ele, a da pasta pessoal.
- **Posição**: de ponta a ponta (padrão) ou centro, esquerda ou direita; borda inferior ou superior; monitor
  principal, um monitor pelo nome ou índice, ou todos (espelhado ou cada um com as suas janelas); reserva de
  espaço e ocultação automática opcionais.
- **Coexistência com o Dock clássico**: só o Dock com Abas, só o Dock clássico, os dois ou nenhum, sem tocar
  no conteúdo do Dock clássico.
- **Sistema live**: "Instalar o sistema no HD" entra como primeiro ícone da aba Geral
  ([detalhes](docs/uso-e-configuracao.md#sistema-live-instalar-o-sistema-no-hd)).
- **Temas e idioma**: acompanha o tema claro e escuro do Big WindowMaker; interface traduzida para pt_BR
  (gettext).

## 📸 Capturas

<p align="center">
  <img src="docs/screenshots/readme-estilos.png" width="100%" alt="O mesmo dock nos estilos Clássico, Ladrilhos do Window Maker e Moderno">
  <br><sub>Os três estilos, de cima para baixo: <b>Clássico</b> (padrão: a prateleira do OPENSTEP 4.0 beta,
  com abas trapezoidais e corpo de mármore), <b>Ladrilhos do Window Maker</b> e <b>Moderno</b> (plano e
  escuro). Mesma aba, mesmos itens, só <code>Style=</code> trocado.</sub>
</p>

<p align="center">
  <img src="docs/screenshots/readme-preferencias.png" width="90%" alt="Janela Preferências do Dock com Abas: Posição (borda, alinhamento, monitor, reservar espaço, ocultar automaticamente e atraso), Aparência (estilo, tamanho e espaçamento dos ícones, animações, aplicativos em execução, nomes), Comportamento e Inicialização">
  <br><sub>As Preferências: Posição, Aparência, Comportamento e Inicialização. Embaixo (fora do recorte)
  ficam Importar…, Exportar…, Redefinir e Fechar.</sub>
</p>

<p align="center">
  <img src="docs/screenshots/readme-wayland.png" width="100%" alt="Big WindowMaker no Wayland (wlmaker) com o Dock com Abas na borda inferior, o menu Aplicativos aberto; à esquerda, o Clip com o controlador; à direita, o Dock com os dockapps pelo XWayland">
  <br><sub>No Wayland (wlmaker), o mesmo dock como superfície layer-shell; o controlador e os dockapps chegam
  ao Clip e ao Dock do wlmaker pelo XWayland.</sub>
</p>

A galeria das capturas dos testes de sessão (vários monitores, ocultação, arrastar e soltar, HiDPI) está em
[docs/README.md](docs/README.md).

## 💻 X11 e Wayland

O dock é o mesmo nas duas sessões, mas o que o compositor oferece muda o comportamento:

| Recurso | X11 (Window Maker) | Wayland (wlmaker do Big WindowMaker) |
|---|---|---|
| Janela do dock | tipo DOCK, sem foco, em todas as áreas de trabalho | superfície `zwlr_layer_shell_v1` (camada TOP) |
| Aplicativos abertos | `_NET_CLIENT_LIST`, WM_CLASS, `_GTK_APPLICATION_ID` | `ext-foreign-toplevel-list`; ativo/minimizado e ações com `wlr-foreign-toplevel` |
| Ativar, minimizar, fechar, alternar | sim | sim com o wlmaker empacotado (patches 0042 a 0044); sem eles, menu com as janelas e "Nova janela" |
| Ícone de aplicativo sem `.desktop` | do tema ou o da própria janela (`_NET_WM_ICON`) | do tema (o protocolo não traz os pixels) |
| Vários monitores | nome RandR, índice ou todos; cada dock pode mostrar só as janelas do seu monitor | nome do conector por xdg-output; cada dock pode mostrar só as janelas do seu monitor (wlmaker 0.8.r96-32 ou mais novo) |
| Arrastar arquivos do gerenciador | sim (XDND) | não: o wlmaker não tem arrastar e soltar entre clientes; use **Adicionar arquivos…** ou **Adicionar pastas…** no menu |
| Atalhos de teclado | `Super+Alt+1…9`, `Super+Alt+PgUp/PgDn` capturados pelo dock | os mesmos, ligados a `big-wm-tabbed-dock --tab …` no `Config.plist` do wlmaker |
| Menus de contexto | normais | o dock fecha o menu 1,5 s depois de o ponteiro sair (o wlmaker não fecha popups de camada ao clicar fora) |
| Appicons | do Window Maker | `big-wm-appicons` |
| Controlador | no Dock | no Dock do wlmaker, pelo XWayland |

A tabela completa, com o estado de cada item e os patches propostos ao wlmaker, está em
[docs/x11-wayland.md](docs/x11-wayland.md).

## 📥 Instalar

**No Big WindowMaker ele já vem instalado** pela ISO.

Em outro Manjaro ou BigLinux, ative o repositório assinado `[big-wm]` (o passo a passo completo está no
[README do repositório](https://github.com/big-windowmaker/repo#ativar)):

```sh
curl -fsSLO https://raw.githubusercontent.com/big-windowmaker/repo/main/keys/big-wm.asc
gpg --show-keys big-wm.asc      # 2F36 D64F 633B BA80 052F  4893 4AF5 FC29 61C2 E4AF
sudo pacman-key --add big-wm.asc
sudo pacman-key --lsign-key 2F36D64F633BBA80052F48934AF5FC2961C2E4AF
```

Em `/etc/pacman.conf`, **antes** do primeiro repositório (`[core]`, ou `[biglinux-priority]` no
BigLinux):

```ini
[big-wm]
SigLevel = Required
Server = https://github.com/big-windowmaker/repo/releases/download/$arch
```

Depois:

```sh
sudo pacman -Syu big-wm-keyring
sudo pacman -S big-wm-tabbed-dock
```

| Tipo | Pacotes |
|---|---|
| Depende de | `glibc`, `glib2`, `gtk3`, `gdk-pixbuf2`, `cairo`, `pango`, `librsvg`, `libx11`, `libxext`, `wayland`, `gtk-layer-shell`, `hicolor-icon-theme` |
| Opcionais | `big-wm-session` (sessão X11, com o controlador no Dock), `big-wm-wayland` (sessão Wayland), `windowmaker` (`wdwrite`, para escolher os docks), `wlmaker` (menu do controlador pelo botão direito), `gvfs` (lixeira de todos os volumes) |

O pacote instala o início automático em `/etc/xdg/autostart/` (`OnlyShowIn=WindowMaker;wlmaker;`, nunca em
Plasma, XFCE ou GNOME), o atalho das Preferências, o ícone no hicolor e a tradução. Nenhuma configuração
existente é alterada na instalação.

Remover: `big-wm-tabbed-dock --dock-mode=classic` (religa o Dock clássico onde ele foi desligado) e depois
`sudo pacman -R big-wm-tabbed-dock`. A configuração fica em `~/.config/big-tabbed-dock/`.

## 🔧 Compilar

Para compilar: `meson`, `gcc`, `pkgconf`, `gettext`, `wayland-protocols` e as bibliotecas de
[Instalar](#-instalar) (GTK 3 ≥ 3.24, GLib ≥ 2.74, librsvg ≥ 2.46, gtk-layer-shell ≥ 0.6,
wayland-protocols ≥ 1.36). Para os testes de sessão: `xorg-server-xvfb`, `dbus`, `python` e `xdotool`.

```sh
git clone https://github.com/big-windowmaker/tabbed-dock.git
cd tabbed-dock
meson setup build --prefix=/usr
meson compile -C build               # build/src/big-wm-tabbed-dock, -dockapp e big-wm-appicons
meson test -C build --print-errorlogs
meson install -C build --destdir "$PWD/destino"   # ou sudo meson install -C build
```

O `--prefix=/usr` importa: com o padrão (`/usr/local`), o início automático iria para
`/usr/local/etc/xdg/autostart`, que a sessão não lê.

| Opção do meson | Padrão | Efeito |
|---|---|---|
| `-Dx11=` | `auto` | rastreamento de janelas no X11 (EWMH) |
| `-Dwayland=` | `auto` | gtk-layer-shell e foreign-toplevel |
| `-Ddockapp=` | `true` | o controlador (precisa do X11) |
| `-Ddock=` | `true` | `false` compila só a biblioteca do núcleo e os testes dela |
| `-Dtests=` | `true` | os testes |

O `meson test` roda 15 conjuntos: o núcleo (`model`, `config`, `desktop`, `coexist`, `launch`, `wmattrs`,
`geometry`), o rastreador de janelas (`windows`), os ícones dos aplicativos abertos (`icons`), o controlador
(`dockapp` e `dockapp-draw`, este por pixels), a API de controle por D-Bus (`control`), a largura total com
os ícones do Window Maker em volta (`fullwidth`), regras estáticas (`static`: início automático só nas
sessões do Big WindowMaker, nenhum shell para abrir aplicativos, traduções completas, caminhos de instalação)
e o encerramento durante o início (`sigterm-startup`). Os de sessão sobem um Xvfb e um barramento D-Bus
próprios e são pulados sem `Xvfb`, `dbus-daemon` ou `python3` (a forma da janela e o SIGTERM com diálogo aberto, sem `xdotool`). Os roteiros de sessão completa (X11 e
wlmaker) ficam em [`tests/session/`](tests/session/) e estão descritos em [docs/testes.md](docs/testes.md).

**Pacote do Arch/Manjaro** ([`pkgbuild/PKGBUILD`](pkgbuild/PKGBUILD)). Sem `TABBED_DOCK_SOURCE`, ele
compila a tag da versão (`v0.4.5`). Para empacotar o que está no seu clone, aponte para o commit:

```sh
cd pkgbuild
TABBED_DOCK_SOURCE="git+file://$PWD/..#commit=$(git -C .. rev-parse HEAD)" makepkg -sif
```

O makepkg clona o repositório local, então o pacote leva só o que já foi **commitado**. O `#commit=` fixa o
commit atual mesmo com um espelho antigo em cache, e o `-f` refaz o pacote, que mantém a mesma versão. Se
antes você compilou com a fonte padrão, apague o espelho `pkgbuild/tabbed-dock/` (e `pkgbuild/src/`);
senão o makepkg para com "não é um clone de".
O pacote usa `epoch=1` (`1:0.4.5`), porque antes o dock vinha dentro do big-wm com versão por data. O CI
compila, testa, empacota e roda o `namcap` a cada push.

## 🚀 Usar

O dock abre sozinho no login. As **Preferências** abrem pelo clique duplo no controlador, por
`big-wm-tabbed-dock --preferences` ou pelo menu do Big WindowMaker: **Configurações > Preferências do Dock
com Abas**.

### No dock

| Gesto | O que faz |
|---|---|
| Clique num aplicativo | abre; com o aplicativo aberto, ativa a janela; outro clique minimiza (configurável); com várias janelas, alterna entre elas |
| Botão do meio ou Shift+clique | abre outra instância |
| Roda do mouse | sobre um aplicativo, alterna as janelas; sobre o resto, troca de aba |
| Arrastar um item | para outra aba move (com Ctrl, copia); dentro da aba, reordena |
| Arrastar um aplicativo aberto para a aba | fixa o aplicativo |
| Soltar arquivos e pastas do gerenciador (só X11) | cria os atalhos; um arquivo solto sobre um aplicativo abre com ele |
| Botão direito | menu do item ou da aba: **Adicionar aplicativo…**, **Adicionar arquivos…**, **Adicionar pastas…**, **Adicionar separador**, **Nova aba…**, **Mover aba para a esquerda** ou **direita**, **Restaurar conteúdo padrão…**, **Restaurar abas padrão…**, **Sobre o Dock com Abas**; num aplicativo aberto, **Manter em** e **Adicionar à aba** |
| `Super+Alt+1…9` | vai para a aba 1 a 9 |
| `Super+Alt+PgUp` / `Super+Alt+PgDn` | aba anterior / próxima |

**Tirar um atalho nunca apaga o arquivo.**

### O controlador no Dock

Um painel de instrumentos OPENSTEP de 64×64 px: o ícone do dock num visor escuro, com a prateleira em
miniatura na borda e no alinhamento atuais, e embaixo `[◀][▶] ● [▲][▼]`. No menu do Big WindowMaker, ele
fica em **Configurações > Dockapps > Ferramentas > Controlador do Dock com Abas**.

<p align="center">
  <img src="docs/screenshots/readme-controlador-estados.png" width="90%" alt="Cinco estados do controlador, ampliados três vezes: embaixo e de ponta a ponta, embaixo e no centro, em cima e no centro, oculto e parado">
  <br><sub>Ampliado 3×, da esquerda para a direita: embaixo e de ponta a ponta; embaixo e no centro;
  em cima e no centro (▲ afundado); oculto (lâmpada âmbar); parado (lâmpada apagada e visor escurecido).</sub>
</p>

| Ação | O que acontece |
|---|---|
| **◀ ▶** (ou a roda do mouse) | trocam o alinhamento: Largura total, Direita, Centro, Esquerda |
| **▲ ▼** | trocam a borda; a borda atual fica afundada |
| **●** | lâmpada: acesa com o dock rodando, âmbar se oculto, apagada se parado |
| Clique duplo no ícone | abre as Preferências (uma janela só) |
| Botão direito | o menu ao lado |

<img align="right" src="docs/screenshots/readme-controlador-menu.png" width="260" alt="Menu do botão direito do controlador no Window Maker: Mostrar o Dock com Abas, Preferências, Alinhamento, Borda, Monitor, Ocultar automaticamente, Reservar espaço na tela, Aparência, Inicialização, Opções do Window Maker e Sobre">

O menu traz Mostrar/ocultar, Preferências, Alinhamento, Borda, Monitor, Ocultar automaticamente, Reservar
espaço na tela, Aparência, Inicialização (iniciar, parar, reiniciar; docks da próxima sessão), as opções do
Window Maker e Sobre.

O controlador fala com o dock pelas ações dele no D-Bus: o que muda no controlador aparece nas Preferências,
e vice-versa. Com o dock parado, ele edita a configuração.

No **wlmaker**, o ladrilho chega pelo XWayland; o botão direito na borda do ladrilho abre o menu do próprio
wlmaker, com as mesmas opções (arquivo `Dockapps.d` instalado em `/usr/share/wlmaker/Dockapps.d/`).

<br clear="right">

### Escolher os docks da sessão

Em **Preferências > Inicialização** ("Iniciar o Dock com Abas automaticamente" e "Iniciar o Dock clássico")
ou pela linha de comando; vale a partir do próximo login. O conteúdo do Dock clássico nunca é tocado.

```sh
big-wm-tabbed-dock --dock-mode=status    # x11=both wayland=both
big-wm-tabbed-dock --dock-mode=tabbed    # só o Dock com Abas
big-wm-tabbed-dock --dock-mode=classic   # só o Dock clássico
big-wm-tabbed-dock --dock-mode=both      # os dois
big-wm-tabbed-dock --dock-mode=none
```

### Linha de comando

```sh
big-wm-tabbed-dock                     # inicia (o autostart já faz isso no login)
big-wm-tabbed-dock --preferences       # abre as Preferências
big-wm-tabbed-dock --tab next          # troca de aba: next, prev, um número (1…) ou o id da aba
big-wm-tabbed-dock --reload            # relê o arquivo de configuração (também: kill -HUP)
big-wm-tabbed-dock --quit              # grava e encerra
big-wm-tabbed-dock --config=ARQUIVO    # usa outro arquivo de configuração
big-wm-tabbed-dock --print-state       # estado em texto (usado pelos testes)
big-wm-tabbed-dock --version

big-wm-tabbed-dock-dockapp --set alignment=center   # também edge=, style=, monitor=, autohide=, reserve-space=
big-wm-tabbed-dock-dockapp --toggle | --start | --stop | --restart | --preferences
```

Com o dock já rodando, uma segunda chamada repassa as opções ao dock em execução (GApplication).
`BTD_TIMING=1` mostra o tempo até o primeiro quadro.

### Configuração

`~/.config/big-tabbed-dock/dock.conf` (respeita `XDG_CONFIG_HOME`), com gravação atômica e cópia `.bak` do
último arquivo bom. Dock, Preferências e controlador usam as mesmas chaves; o arquivo pode ser editado com o
dock fechado, ou seguido de `--reload`.

| Chave | Valores | Padrão |
|---|---|---|
| `Position` | `bottom`, `top` | `bottom` |
| `Alignment` | `fill`, `center`, `left`, `right` | `fill` |
| `Monitor` | `primary`, nome (`HDMI-A-1`…), índice, `all`, `all-independent` | `primary` |
| `IconSize` | 24 a 96 | 48 |
| `IconSpacing` | 0 a 32 | 0 |
| `Style` | `classic`, `tiles`, `modern` | `classic` |
| `AutoHide`, `StartHidden` | `true`, `false` | `false` |
| `HideDelay` | 0 a 5000 (ms) | 700 |
| `ReserveSpace`, `Animations`, `ShowRunning`, `ClickMinimizes`, `ShowLabels` | `true`, `false` | `true` |
| `GlobalShortcuts` | `true`, `false` (só X11) | `true` |

Um arquivo ilegível vira `dock.conf.broken-<data>` e o `.bak` é usado. Exemplo completo, recuperação, todos
os monitores e como reverter tudo à mão: [docs/uso-e-configuracao.md](docs/uso-e-configuracao.md).

## 🆘 Ajuda e problemas

- **O dock sumiu:** o controlador mostra o estado na lâmpada (apagada: parado). Clique nele com o botão
  direito, **Inicialização**, ou rode `big-wm-tabbed-dock`.
- **Quero o Dock clássico de volta:** `big-wm-tabbed-dock --dock-mode=classic` e entre de novo na sessão.
  Para reverter tudo à mão, veja [docs/uso-e-configuracao.md](docs/uso-e-configuracao.md#escolher-os-docks-da-sessão).
- **Arrastar arquivos para o dock não funciona no Wayland:** o wlmaker não tem arrastar e soltar entre
  clientes; use **Adicionar arquivos…** ou **Adicionar pastas…** no menu do dock.
- **`dock.conf` quebrado:** o dock guarda o arquivo como `dock.conf.broken-<data>` e usa o `.bak`, a última
  versão boa.
- **Um atalho `Super+Alt` não funciona no X11:** uma tecla já usada por outro programa é pulada e registrada
  no log; os atalhos podem ser desligados nas Preferências.

Ainda com problema? Abra uma [issue](https://github.com/big-windowmaker/tabbed-dock/issues) com a sessão
(X11 ou Wayland) e a saída de `big-wm-tabbed-dock --print-state`.

## 🤝 Contribuir

- Código: *pull request* com `meson test` passando; leia o
  [guia de contribuição](https://github.com/big-windowmaker/.github/blob/main/CONTRIBUTING.md).
- Tradução: os textos estão em `po/` (gettext); o teste `static` confere que os catálogos estão completos.
- Interface: os roteiros de [`tests/session/`](tests/session/) sobem um X próprio com o dock e mandam as entradas para ele.

| Documento | Conteúdo |
|---|---|
| [docs/README.md](docs/README.md) | Visão geral e galeria das capturas dos testes de sessão |
| [docs/uso-e-configuracao.md](docs/uso-e-configuracao.md) | Instalar, configurar, linha de comando, coexistência, reverter |
| [docs/x11-wayland.md](docs/x11-wayland.md) | Diferenças entre as sessões e o que falta no wlmaker |
| [docs/arquitetura.md](docs/arquitetura.md) | Arquitetura, decisões, segurança e desempenho |
| [docs/testes.md](docs/testes.md) | Como testar, o que cada suíte verifica e medições |
| [docs/referencias.md](docs/referencias.md) | Pesquisa histórica sobre a prateleira do OPENSTEP |
| `docs/01-…` a `docs/21-…`, [RELATORIO-FINAL.md](docs/RELATORIO-FINAL.md) | As etapas do controlador e do redesenho dele |
| [CHANGELOG.md](CHANGELOG.md) | Mudanças por versão |

## 🙏 Créditos

**Mantenedores do Big WindowMaker:** Rafael Ruscher <rruscher@gmail.com> e
Barnabé Di Kartola <barnabedikartola@gmail.com>.

Desenvolvido dentro do [big-wm](https://github.com/big-windowmaker/big-wm) (diretório `tabbed-dock/`) e
separado em novembro de 2026 com o histórico preservado (`git filter-repo`); veja
[docs/02-migracao-repositorio.md](docs/02-migracao-repositorio.md). O visual da prateleira é uma releitura
da prateleira do OPENSTEP 4.0 beta, desenhada em Cairo; nenhum arquivo da NeXT é usado. Agradecimentos e
origem da arte em [CREDITS.md](CREDITS.md).

## 📄 Licença

GPL-2.0-or-later. Veja [LICENSE](LICENSE).

## 🌐 In English

**Big WM Tabbed Dock** (package `big-wm-tabbed-dock`) is the application shelf of Big WindowMaker, inspired by
the OPENSTEP 4.0 beta shelf, for the X11 (Window Maker) and Wayland (wlmaker) sessions. It holds tabs of
launchers, folders and files, shows the running applications and the trash, and lives next to the classic
Window Maker Dock. A 64 px dock app on the Dock (the controller) changes its alignment and edge, shows
whether it runs and opens its preferences. On Wayland, `big-wm-appicons` draws the Window Maker appicons.

- **Install:** it ships with the Big WindowMaker ISO. On another Manjaro or BigLinux, enable the signed
  [`[big-wm]` repository](https://github.com/big-windowmaker/repo#ativar), then run
  `sudo pacman -S big-wm-tabbed-dock`.
- **Build:** `meson setup build --prefix=/usr && meson compile -C build && meson test -C build`; package
  with `pkgbuild/PKGBUILD`.
- **Use:** it starts at login. Double-click the controller or run `big-wm-tabbed-dock --preferences` for the
  preferences; `Super+Alt+1…9` switches tabs; `big-wm-tabbed-dock --dock-mode=classic` brings back only the
  classic Dock.

Maintainers: Rafael Ruscher and Barnabé Di Kartola. License: GPL-2.0-or-later.
