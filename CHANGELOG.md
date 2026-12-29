# Changelog

Formato livre, uma seção por versão; datas no fuso de Brasília. O pacote
`big-wm-tabbed-dock` usa `epoch=1` desde 0.2.0 (antes, vinha no big-wm com
versão por data).

## 0.4.5 — 2026-12-29

- Preferências em telas pequenas: o conteúdo rola, os textos quebram a linha e
  Importar, Exportar, Redefinir e Fechar ficam sempre à vista. A janela cabe
  entre o Dock e o Clip em 1024×768; antes pedia 1121 pixels de largura.

## 0.4.4 — 2026-12-25

- Wayland: "Todos os monitores, cada um com as suas janelas" funciona. Cada
  dock mostra só as janelas do seu monitor, e a janela movida, redimensionada
  ou que perdeu o monitor troca de dock na hora. Pede o wlmaker 0.8.r96-32,
  que diz em que saída cada janela está; com um anterior, cada dock continua
  mostrando todas.
- `kill -HUP` aplica também a troca de monitor, como `--reload`.
- Suíte de sessão nova, `wl-windows`, também com ASan e UBSan.
- As janelas não ficam mais atrás do dock com o wlmaker 0.8.r96-33 e o
  windowmaker 0.96.0.r130-30, que encaixam as já abertas quando ele aparece
  ou se desdobra, e as que crescem sozinhas. Suítes novas, `wl-area` e
  `x11-area`.
- Sem um gerenciador de arquivos escolhido no sistema, a aba Geral de um dock
  novo começa com o Big WM FileViewer.

## 0.4.3 — 2026-12-25

- Wayland: "Todos os monitores" volta a mostrar um dock em cada monitor
  depois que todos eles se desligam (tela apagada por inatividade). O dock
  do primeiro monitor perdia a janela enquanto não havia saída nenhuma e não
  a refazia, nem escolhendo a opção de novo. Com um monitor só, o dock
  sumia do mesmo jeito.
- Os appicons (`big-wm-appicons`) voltam pelo mesmo caminho.
- O dock não cai mais quando um monitor é religado depois que o dock dele
  foi desfeito: o aviso do nome da saída chegava a um dock já liberado.
- O dock não fecha mais ao abrir uma janela depois que um monitor foi
  desligado, ou depois de trocar "Todos os monitores" por um só ("Error
  reading events from display"). O rastreador de janelas do dock desfeito
  era descartado sem avisar o compositor.
- O nome de cada saída acompanha o monitor certo quando ele sai e volta;
  antes, `Monitor=DP-2` podia escolher outra saída.
- Monitores que saem e voltam juntos são tratados de uma vez só, e só o dock
  cujo monitor mudou é refeito.
- Suíte de sessão nova, `wl-power`, também com ASan e UBSan.

## 0.4.2 — 2026-12-16

- X11 sem compositor: sumiu a faixa preta de 2 px acima das abas inativas
  nos estilos Ladrilhos e Moderno. A forma da janela cobria a caixa inteira
  da aba, e a aba inativa é desenhada 2 px mais baixa.
- O dock não trava mais ao salvar a configuração com o disco ocupado: a
  gravação continua atômica (arquivo temporário e troca), sem `fsync`
  (`src/core/btd-file.c`).
- A Lixeira é consultada sem bloquear o início. No primeiro acesso da
  sessão o gvfs sobe o `gvfsd-trash`, e o dock esperava por ele.
- `--print-state` mostra a Lixeira (`trash=N`, -1 enquanto ela não foi
  encontrada, e `slot trash`); a lista de
  nomes não tinha esse tipo, e a leitura passava do fim dela.
- Os testes de sessão (`tests/session/`) rodam na própria máquina, em
  namespaces isolados, em vez de contêineres, e incluem o `meson test` com
  ASan e UBSan. `docs/testes.md` foi reescrito.

## 0.4.1 — 2026-12-14

- Capturas do X11 e do Wayland no README refeitas com o dock da 0.4.0.
  Nenhuma mudança no programa além do número da versão.

## 0.4.0 — 2026-12-14

- Estilo Clássico refeito sobre o quadro do OPENSTEP 4.0 beta: abas
  verde-azuladas #4a7f8a com linha branca no lado iluminado e no topo e
  preta no da sombra, laterais com a inclinação medida (a preta anda 1 px a
  cada 3, a branca um pouco mais deitada), fileira de 23 px e rótulos em
  Helvetica Bold 12. Entre as abas voltam as fendas em V mostrando a área
  de trabalho: a sobreposição da 0.3.1 encobria o que a referência mostra.
  No corpo, colunas de 85 px (eram 100, com ícones de 48 px) e ícones mais
  abaixo da borda; a prateleira fica 2 px mais alta.
- Seta (recolher a prateleira) e documento (nova aba) com desenho próprio
  em pixel art, na mesma área dos da referência, junto às pontas da
  fileira; antes saíam do lugar e as abas se empilhavam umas sobre as
  outras. No estilo Ladrilhos, as peças das pontas seguem os chanfros da
  prateleira; no Moderno, ficam mais estreitas, com os mesmos glifos.
- Parar o dock (systemd, SIGTERM) com um diálogo aberto o deixava vivo até
  o SIGKILL; agora sai na hora (`tests/test-control.sh`, precisa de
  xdotool).
- A Lixeira não aparece mais apagada numa pasta pessoal nova.
- Correções apontadas por análise estática (scan-build, clang-tidy) e
  shellcheck nos testes.

## 0.3.3 — 2026-11-27

- Aplicativo aberto sem `.desktop` (zenity, um script, um jogo, um
  programa do Wine) aparecia com o ícone genérico "exec", enquanto o
  appicon do Window Maker ao lado mostrava o dele. Agora vem primeiro um
  ícone do tema com o nome da janela (app ID, classe ou instância do
  `WM_CLASS`, também em minúsculas, ou o programa) e, no X11, o ícone da
  própria janela (`_NET_WM_ICON`). No Wayland vale o do tema (o protocolo
  não traz os pixels). Teste `tests/test-icons.c`.

## 0.3.2 — 2026-11-20

- Aplicativo instalado com o dock já rodando: a janela aberta aparecia sem
  ícone e o menu do botão direito não trazia “Manter em” nem “Adicionar à
  aba” até o dock ser reiniciado (visto com o Big Remote Play). O
  `GAppInfoMonitor` do GIO só observa as pastas de aplicativos depois de uma
  consulta ao banco de aplicativos do GIO, e para depois de cada aviso até a
  próxima consulta; o dock lê os `.desktop` por conta própria e nunca
  consultava. Agora consulta ao iniciar e a cada aviso, e refaz o índice a
  cada instalação, remoção ou atualização.

## 0.3.1 — 2026-11-14

- Abas sem os "triângulos" de papel de parede entre elas: as abas vizinhas
  se sobrepõem por uma inclinação (a da esquerda na frente, como abas de
  pasta), nos estilos clássico e tiles. Lado a lado, as laterais inclinadas
  deixavam um vão em V entre cada duas abas. O clique segue o que está
  desenhado na frente.
- Corrigida a queda do dock (SIGSEGV em `g_str_hash` dentro do desenho)
  quando uma janela sumia ou trocava de `WM_CLASS` enquanto o dock se
  redesenhava, por exemplo ao abrir e fechar o instalador na ISO live: a
  janela era liberada antes de o dock refazer seus grupos. Agora o
  rastreador só a libera depois do aviso (`tests/test-windows.c`).

## 0.3.0 — 2026-11-11

- Controlador: novo visual, um painel de instrumentos OPENSTEP. O
  `tabbed-dock.svg` passa a 44 px (eram 22) num visor escuro, com a prateleira
  em miniatura na borda e no alinhamento atuais; botões `[◀][▶] ● [▲][▼]`; a
  borda atual fica afundada; lâmpada de estado (rodando, oculto, parado).
  Desenho em `btd-dockapp-draw.c`, testado sem X11 (`dockapp-draw`); o SVG é
  rasterizado uma vez (≈ 40 % menos CPU sob uso). Docs 16 a 21.
- Janela **Sobre** no menu do dock (nova) e no do controlador: versão,
  mantenedores (Rafael Ruscher, Barnabé Di Kartola), agradecimentos (Window
  Maker, wlmaker, BigLinux, BigCommunity), licença e repositório.
- PKGBUILD: mantenedores.

## 0.2.1 — 2026-11-10

- Largura total: um appicon do Window Maker sobre a prateleira não tira mais
  a largura de um ícone.
- Autostart: o dock que cai volta mesmo com aplicativos abertos
  (`ExitType=main`).
- Docs: o controlador que nunca iniciava no Wayland (nome de 15 caracteres
  do processo).

## 0.2.0 — 2026-11-09

- Repositório próprio (antes dentro do big-wm), com README, LICENSE, CREDITS,
  PKGBUILD e CI.
- Controlador DockApp: alinhamento, borda, monitor e inicialização pelo Dock
  do Window Maker e do wlmaker; API de controle por D-Bus.
