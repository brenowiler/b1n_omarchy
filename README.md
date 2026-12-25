# b1n_omarchy

Pós-instalação para o [Omarchy](https://omarchy.org) 4.x: deixa a instalação pronta para o
dia a dia com um comando só. Tudo é opcional e o script só instala o que ainda falta, então
dá para rodar de novo sem medo.

Por padrão as janelas flutuam com barra de título e **minimizar**, a dock minimiza no clique como
no GNOME e o touchpad tem **botão direito com dois dedos**. As várias áreas de trabalho do Omarchy
continuam (`Super + 1…9`).

| Parte | O que faz |
|---|---|
| **Temas** | instala o [Europa](https://github.com/donnes/omarchy-europa-theme) (grafite com destaque branco-gelo, painéis translúcidos), aplicado por padrão, e o [Hakr](https://github.com/bjarneo/omarchy-hakr-theme) (Gruvbox escuro, sete papéis de parede 6K com animação de abertura). Os dois ficam no seletor de temas |
| **Claude Desktop** | app oficial da Anthropic (pacote `claude-desktop`, pelo instalador do Omarchy) |
| **Apps** | qBittorrent, Firefox, DBeaver, Wireshark e Telegram (repositório oficial); OpenCode Desktop (repositório do Omarchy); VS Code do AUR; [Whilo Trace](https://github.com/Whilo-Labs/whilo-trace), que mostra em que ponto da rota a rede perde pacotes; Chrome Remote Desktop como web app (acesso remoto); **WhatsApp Trabalho**, um segundo WhatsApp com conta separada; **Outlook e Teams** (Microsoft 365) da Teknisa e da Sodexo, cada empresa com o próprio login |
| **Monitor SEFAZ** | plugin da barra com a disponibilidade dos webservices de NF-e, NFC-e, CT-e, MDF-e, NFS-e e outros documentos por estado ([omarchy-monitor-sefaz](https://github.com/brenowiler/omarchy-monitor-sefaz)). Instalado por padrão; se já estiver, só é atualizado |
| **Omarchy Spotify** | o [Spotify dentro do shell do Omarchy](https://github.com/stappmus/Omarchy-Spotify): cerca de 60 MB de memória (o app oficial usa uns 950 MB), cores do tema, mini player no centro da barra, ao lado da previsão do tempo, e `Super + Shift + M` abrindo o player. Precisa de **Spotify Premium**. Instalado por padrão |
| **Omapager** | [notificações melhores](https://github.com/njpatel/omapager) no lugar das do Omarchy: agrupadas por app, botões de **copiar código** e telefone, soneca por app, histórico e, ao **compartilhar a tela**, oferece silenciar tudo por um tempo. Segue o tema. Instalado por padrão |
| **Borda discreta** | a borda da janela em foco fica na cor do texto do tema a 35% (branco-gelo no Europa, bege no Hakr), em vez da cor cheia |
| **Colar digitando** | `Super + Shift + V` digita o que está copiado, para apps que não aceitam colar |
| **Sem suspensão** | o computador nunca suspende nem hiberna (nem ao fechar a tampa); o bloqueio por inatividade continua; perfil de energia *desempenho* na tomada |
| **Sem tiling** | todas as janelas abrem flutuando, em cascata, com barra de título e botões de **minimizar, maximizar e fechar** |
| **Dock do GNOME no visual do Omarchy** | clicar no ícone do app em foco **minimiza**, clicar de novo traz de volta; `Super + H` também minimiza; **não lidas** e pedidos de atenção no ícone, pontinhos por janela (vazados = minimizada), como no GNOME; dock embaixo e sempre visível, com os cantos e o contorno do tema do Omarchy |
| **Apps web melhores** | nos apps de login separado (WhatsApp Trabalho, Outlook e Teams), links para fora do site abrem no navegador já logado e notificações, microfone, câmera e área de transferência vêm liberados; corretor em português em todos |
| **Notas adesivas** | [Sticky Notes](https://github.com/vixalien/sticky) (Flatpak): `Super + N` abre uma nota nova a qualquer momento, `Super + Alt + N` mostra todas |
| **Fontes para documentos** | as da Microsoft (Arial, Times New Roman, Verdana…, `ttf-ms-fonts` do AUR), as compatíveis (Liberation, Carlito = Calibri, Caladea = Cambria) e as do Google mais comuns (Roboto, Open Sans, Lato, Montserrat, Noto) |
| **Botão direito como no GNOME** | **`Alt + Espaço`** abre o menu da janela em foco (minimizar, maximizar, encaixar, fixar em todas as áreas, mover para outra área, fechar); o **botão direito** fica com os apps e o Files (Abrir com, Recortar, Copiar, Colar, Propriedades); no touchpad, clicar ou tocar com **dois dedos** é o botão direito, com rolagem natural e toque duplo para arrastar, como no b1n do GNOME |
| **Teclado ABNT2** | português do Brasil, com Ç (`~/.config/omarchy/keyboard-layouts`) |
| **Tela** | tela integrada em escala **1x**, texto em **12px** e brilho em **100%** (o mesmo que o painel de tela do Omarchy) |

## Do zero: Omarchy + b1n_omarchy

1. Baixe a ISO do Omarchy em [omarchy.org](https://omarchy.org) e grave num pendrive
   (Balena Etcher, Ventoy ou `dd`).
2. Dê boot pelo pendrive (Secure Boot desligado) e siga o instalador. No teclado, escolha
   **Portuguese (Brazil)**; se escolher outro, o script troca para ABNT2 depois.
3. Entre na sessão, conecte a internet (`Super + Ctrl + N` abre a rede) e rode a instalação
   completa abaixo.

## Instalação completa

Abra o terminal do Omarchy (`Super + Enter`) e cole o comando abaixo. Ele instala **tudo** da
tabela acima, sem fazer perguntas:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/brenowiler/b1n_omarchy/main/pos-instalacao.sh) --tudo
```

- Rode como seu usuário, **sem `sudo`**. A senha é pedida quando precisa.
- Leva alguns minutos (baixa os apps). No fim aparece **==> Pronto** com os atalhos.
- Depois, saia e entre de novo na sessão para tudo valer (por exemplo, o
  grupo do Wireshark).
- Pode rodar de novo quando quiser: o que já está instalado é pulado e o Monitor SEFAZ é
  atualizado.

## Instalação escolhendo as partes

Sem `--tudo`, o script pergunta antes de cada parte opcional (Claude Desktop e apps):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/brenowiler/b1n_omarchy/main/pos-instalacao.sh)
```

Ou escolha direto com as opções:

| Opção | Efeito |
|---|---|
| `--tudo` | instala tudo sem perguntar (o mesmo que `--claude --apps`) |
| `--flutuante` | janelas flutuantes com barra de título em todas as áreas *(padrão)* |
| `--tiling` | volta ao tiling padrão do Omarchy em todas as áreas |
| `--manter` | não mexe no layout |
| `--sem-tema` | não reinstala os temas |
| `--europa` | aplica o Europa *(padrão)* |
| `--hakr` | aplica o Hakr no lugar do Europa (os dois continuam instalados) |
| `--claude` / `--sem-claude` | instala / pula o Claude Desktop |
| `--apps` / `--sem-apps` | instala / pula os apps |
| `--sem-sefaz` | não instala o Monitor SEFAZ |
| `--sem-omapager` | não instala o Omapager (as notificações do Omarchy continuam) |
| `--sem-spotify` | não instala o Omarchy Spotify (e devolve `Super + Shift + M` ao app Música) |
| `--borda-original` | volta a borda da janela em foco à cor do tema |
| `--com-suspensao` | devolve a suspensão/hibernação padrão do Omarchy |
| `--sem-dock-gnome` | deixa a dock do Omarchy como veio (e desfaz a dock b1n, se já estava) |
| `--manter-touchpad` | não deixa o touchpad como o do GNOME (rolagem natural, toque duplo arrasta) |
| `--sem-menu-janela` | sem o menu da janela no `Alt + Espaço` |
| `--sem-notas` | não instala as notas adesivas |
| `--sem-fontes` | não instala as fontes de documentos |
| `--manter-teclado` | não troca o teclado para português |
| `--manter-tela` | não mexe na escala, no texto nem no brilho da tela |

Exemplo, só os apps:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/brenowiler/b1n_omarchy/main/pos-instalacao.sh) --apps --sem-tema --sem-claude --manter
```

## Omarchy Spotify

Instalado pelo comando de plugins do próprio Omarchy (`omarchy plugin add`) e atualizado sempre
que o script roda de novo. Para começar:

1. Clique no **ícone do Spotify** no centro da barra, ao lado da previsão do tempo (ou `Super + Shift + M`).
2. Escolha **Set up and continue** e depois **Log in with Spotify**: o login termina no navegador,
   na página do próprio Spotify.

O script também instala o **Rust** (`rust`), porque o plugin compila no próprio PC a parte que
toca o áudio (o download pronto só é aceito com o GitHub CLI logado). Sem ele, o login para em
*"Spotify sign-in support could not be installed"*. A compilação acontece no primeiro
**Set up and continue** e leva alguns minutos.

`Super + Shift + M` abre o player completo, no lugar do app Música do Omarchy. A senha fica só no
site do Spotify; a sessão salva vai para o chaveiro do GNOME.

Remover por completo (o desinstalador do próprio plugin):

```bash
cd "$HOME" && "$HOME/.config/omarchy/plugins/quickshell.spotify/scripts/uninstall.sh"
```

Depois, rode o script com `--sem-spotify` para devolver o atalho ao app Música.

## Omapager: notificações

Instalado pelo comando de plugins do Omarchy, liga no lugar do serviço de notificações do Omarchy
(só um pode rodar) e fica no centro da barra, depois dos indicadores. Precisa da sessão gráfica: se
o script rodou fora dela, rode de novo depois de entrar.

| Onde | O que faz |
|---|---|
| Notificação | botões de copiar código, copiar telefone, abrir link e as ações do app |
| Clique na notificação | vai para a janela do app (ou do site, no navegador) |
| Clique direito | soneca daquele app |
| Painel (ícone na barra) | Não perturbe, soneca geral, retidas, recentes, histórico e engrenagem de ajustes |
| Compartilhar a tela | oferece silenciar por 30 min, 1 h ou 4 h; nada é silenciado sem você escolher |

**Apps web por conta.** O `b1n-omapager` ajusta o Omapager para separar os apps de login próprio
(Teams e Outlook de cada empresa, WhatsApp Trabalho): o cartão mostra "Fulano · Teams Sodexo", com o
mesmo ícone da dock no lugar da foto, soneca só daquela conta, e o clique vai para a janela certa
(traz de volta a minimizada, abre a fechada). Para atualizar o Omapager, use:

```bash
b1n-omapager --atualizar
```

`b1n-omapager --remover` volta ao Omapager original.

Voltar às notificações do Omarchy:

```bash
omarchy plugin disable njpatel.omapager && omarchy plugin remove njpatel.omapager && omarchy plugin enable omarchy.notifications && omarchy restart shell
```

## Dock: minimizar como no GNOME

O Omarchy 4 já guarda janelas minimizadas na dock (botão − da barra de título e `Super + M`).
O que faltava era o clique do GNOME: aqui, **clicar no ícone do app que está em foco minimiza**
as janelas dele nesta área de trabalho, e clicar de novo traz todas de volta. Num app que não
está em foco, o clique continua trazendo a janela para a frente.

| | |
|---|---|
| Clique no ícone do app em foco | minimiza (de novo: traz de volta) |
| `Super + H` ou `Super + M` | minimiza a janela em foco |
| Botão − da barra de título | minimiza |
| Número vermelho no ícone | mensagens não lidas (lido do título da janela, ex.: “(3) WhatsApp”) |
| Marcas debaixo do ícone | uma por janela aberta (até 4); na cor de destaque quando o app está em foco; **vazada = minimizada**. Retas como o resto do Omarchy (redondas se você arredondar as janelas no Hyprland) |
| Marca vermelha sem número | o app está **pedindo atenção** (chegou algo), mesmo minimizado |

Os avisos seguem o jeito do GNOME (Dash to Dock): o número vem do título da janela (“(3) WhatsApp”,
como fazem os apps web) **ou** do sinal de contadores que o GNOME usa (`com.canonical.Unity.LauncherEntry`,
enviado por Telegram, Thunderbird, Signal e outros), e aparece mesmo com o app minimizado. Os
balões de notificação continuam chegando normalmente pelo Omapager.

Como funciona: o script instala `~/.local/bin/b1n-dock-gnome`, que usa o mecanismo oficial de
plugins do Omarchy (`omarchy-plugin-clone omarchy.dock`) e ajusta a cópia em
`~/.config/omarchy/plugins/$USER.dock`. Um gancho em `~/.config/omarchy/hooks/post-update.d/`
refaz a cópia a partir da dock nova depois de cada `omarchy-update`, então as melhorias da dock
oficial continuam chegando. Se uma versão nova mudar a dock a ponto de o ajuste não encaixar, a
cópia é removida sozinha e a dock oficial volta (com um aviso).

Quando a dock muda, o script reinicia a barra e a dock (`omarchy-restart-shell`; as janelas ficam
abertas): sem isso o Omarchy continua com o código antigo em memória, e o clique não minimiza nem a
grade de apps mostra os apps.

Trazer uma janela pela dock não leva a seta do mouse até ela: a seta fica onde você clicou.

Para saber qual dock está em uso: `b1n-dock-gnome --estado`. Para voltar à dock oficial:
`b1n-dock-gnome --remover` (ou rode o script com `--sem-dock-gnome`).

> **Segundo plano:** no Omarchy não há bandeja para segurar o WhatsApp/Discord/Outlook ao
> fechar a janela. O jeito equivalente é **minimizar** (clique no ícone, `Super + H` ou −): o
> app continua aberto, com notificações e contador de não lidas, e volta com um clique.

## Dois WhatsApp (pessoal e trabalho)

O Omarchy já traz o WhatsApp (web app). O script acrescenta o **WhatsApp Trabalho**: o mesmo
WhatsApp Web, mas com um diretório de dados próprio do navegador
(`~/.local/share/b1n_omarchy/whatsapp-trabalho`), que é o jeito indicado no manual do Omarchy
para separar logins. Cada um fica conectado numa conta, com as próprias notificações, e os dois
abrem ao mesmo tempo. O ícone do de trabalho é o mesmo do
WhatsApp do Omarchy, nas cores do tema, com uma maleta no canto.

| Atalho | |
|---|---|
| `Super + Shift + Alt + G` | WhatsApp pessoal (o do Omarchy) |
| `Super + Shift + Alt + W` | WhatsApp Trabalho |

Na primeira vez que abrir o WhatsApp Trabalho, leia o QR code com o celular da conta de
trabalho (*Aparelhos conectados*). Para remover: menu do Omarchy, *Remove > Web App*, e apague a
pasta acima.

## Permissões dos apps web

O script libera sozinho o que os apps web precisam, sem o navegador perguntar, em todos os perfis:

| Liberado | Onde |
|---|---|
| Notificações, área de transferência, pop-ups, downloads e som automático | Teams, Outlook, WhatsApp, Discord, Claude, ChatGPT, Google Messages e Chrome Remote Desktop |
| Microfone e câmera | Teams, WhatsApp, Discord, Claude e ChatGPT |
| Rede local e janelas em outros monitores | Teams, WhatsApp, Discord e Chrome Remote Desktop |
| Detecção de inatividade (status ausente) | Teams, WhatsApp e Discord |

É uma política do navegador (`/etc/opt/chrome/policies/managed/b1n-webapps.json` e a pasta equivalente do
Chromium), só para esses endereços; nos outros sites o navegador continua perguntando. Ao
compartilhar a tela, o Hyprland sempre pergunta qual tela ou janela mostrar. Para desfazer, apague
o arquivo `b1n-webapps.json` com `sudo` e reabra o navegador.

## Outlook e Teams de cada empresa (Microsoft 365)

Para cada empresa da lista `CONTAS_365` no script (hoje **Teknisa** e **Sodexo**) são criados
dois web apps, com os ícones do Omarchy nas cores do tema e a inicial da empresa no canto:

| App | Endereço |
|---|---|
| **Outlook Teknisa** / **Outlook Sodexo** | `outlook.office.com/mail` |
| **Teams Teknisa** / **Teams Sodexo** | `teams.cloud.microsoft` |

Cada empresa tem um diretório de dados próprio do navegador
(`~/.local/share/b1n_omarchy/m365-teknisa`, `…/m365-sodexo`). O Outlook e o Teams da mesma
empresa dividem o login, mas as duas empresas nunca se misturam, nem com o seu Chrome pessoal.
Abra pelo menu de apps (`Super + Espaço`) e entre com o e-mail de cada empresa na primeira vez.

Links do Teams, do Outlook e de documentos (SharePoint, OneDrive, Office) abertos num deles ficam
no perfil da mesma empresa; os outros links abrem no seu navegador padrão.

Para outra empresa, acrescente o nome em `CONTAS_365` e rode o script de novo. Para remover um
app: menu do Omarchy, *Remove > Web App*.

## Energia: sem suspensão

O script grava dois arquivos (pede a senha do sudo):

- `/etc/systemd/sleep.conf.d/omarchy-sleep-disabled.conf`: o mesmo que o próprio Omarchy usa em
  máquinas sem suspensão. O sistema recusa suspender/hibernar e o Omarchy tira essas opções do
  menu `Super + Esc`.
- `/etc/systemd/logind.conf.d/b1n-sem-suspensao.conf`: fechar a tampa e as teclas de suspender
  não fazem nada. O Omarchy continua bloqueando a tela quando a tampa fecha.

O bloqueio por inatividade não muda: protetor de tela aos 2,5 min e bloqueio aos 5 min por
padrão, ajustáveis no bloco `"idle"` de `~/.config/omarchy/shell.json` (em segundos).
`Super + Ctrl + I` pausa o bloqueio quando precisar.

Na tomada, o perfil de energia fica em **desempenho**; na bateria, fica o que você escolher
(`omarchy powerprofiles set battery performance` para desempenho também).

Para voltar ao padrão: rode o script com `--com-suspensao`.

> Com a tampa fechada, o notebook segue ligado: não o guarde na mochila sem desligar.

## Janelas sem tiling

`Alt + Espaço` abre o menu da janela em foco, como no GNOME (com o ditado do Omarchy instalado,
que já usa `Alt + Espaço`, o menu fica em `Alt + F3`):

| Item | |
|---|---|
| Minimizar | vai para a dock |
| Maximizar / Restaurar | o mesmo que □ ou o duplo clique na barra |
| Encaixar no tiling / Soltar do tiling | o mesmo que ◫ / `Super + T` |
| Fixar em todas as áreas | a janela fica visível em todas as áreas de trabalho, por cima |
| Mover para a área N | leva a janela para outra área sem trocar de área |
| Fechar | o mesmo que × |

O menu é o `~/.local/bin/b1n-menu-janela --ativa`. Ele não fica mais no botão direito da barra
de título: o plugin de barra do Omarchy só trata o botão esquerdo, e o atalho global de botão
direito que fazia isso atrapalhava o botão direito dos apps, do Files e do touchpad. Agora o
botão direito é todo dos apps: no Files, botão direito num arquivo dá Abrir com, Recortar,
Copiar, Colar, Renomear e Propriedades (`Alt + Enter`), como nas outras distros.

O modo flutuante é o do próprio Omarchy, então continua funcionando após `omarchy-update`.

| Na janela | |
|---|---|
| `−` | minimiza para a dock (clique na dock traz de volta) |
| `□` | maximiza (duplo clique na barra também) |
| `◫` | encaixa a janela no tiling |
| `×` | fecha |

| Atalho | |
|---|---|
| `Super + Alt + L` | **liga o tiling só na área atual** e já organiza as janelas lado a lado (de flutuante, um toque) |
| `Super + L` | troca o layout só da área atual (tiling → flutuante → rolagem) |
| `Super + T` | solta/encaixa só a janela atual |
| `Super + Ctrl + Shift + Espaço` | troca de tema |

Religar o tiling em tudo: `omarchy-hyprland-workspace-layout-default dwindle`
(e `floating` para desligar de novo).

Chrome e outros navegadores Chromium não ganham a barra: eles desenham os próprios botões.

## Sobre os temas

O script instala os dois temas pelo `omarchy-theme-install`, o jeito padrão do Omarchy: vêm as
cores, a barra, os menus e os papéis de parede. O escolhido (Europa, ou Hakr com `--hakr`) é
instalado por último e fica aplicado; o outro fica no seletor (`Super + Ctrl + Shift + Espaço`).

- **Europa:** o `hyprland.lua` do tema (cantos arredondados de 14 px, sombras e espaçamentos
  maiores) não é carregado, porque o Omarchy não executa Lua de temas instalados; as janelas
  ficam com cantos retos. Para o visual completo, veja o
  [README do Europa](https://github.com/donnes/omarchy-europa-theme#install).
- **Hakr:** paleta Gruvbox escura com sete cenas. Para passar à próxima cena:
  `omarchy-theme-bg-next`. Cada cena abre com uma animação curta; se ela não aparecer, ligue com
  `omarchy-theme-bg-intro enable` (as animações do Hyprland também precisam estar ligadas). Os
  papéis de parede são grandes (6K, com vídeos 4K), então o download demora mais que o do Europa.

Trocar de tema pelo script, sem reinstalar o resto (`--europa` ou `--hakr`):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/brenowiler/b1n_omarchy/main/pos-instalacao.sh) --europa --sem-claude --sem-apps --manter
```

## Borda da janela em foco

Fica em `~/.config/hypr/looknfeel.lua`, entre as linhas `-- >>> b1n_omarchy` e `-- <<< b1n_omarchy`,
e segue o tema aplicado pelo script (`rgba(e1ebf759)` no Europa, `rgba(d4be9859)` no Hakr). Se
você trocar de tema pelo seletor, a borda continua na cor anterior: rode o script de novo com
`--sem-tema` para ela acompanhar o tema ativo. Para mudar a intensidade, troque os dois últimos dígitos
nas duas linhas (`33` sutil, `80` forte) e rode `hyprctl reload`.

## Observações

- **Teams**: a Microsoft não tem app oficial para Linux; o script usa o web app (Teams de cada empresa).
- **Wireshark**: o script põe seu usuário no grupo `wireshark` (captura sem sudo após sair e entrar de novo).
- **Claude Desktop**: se já estiver instalado (por exemplo pelo menu do Omarchy), o script só avisa.
- Os apps do AUR são compilados na hora: a instalação pode levar alguns minutos.
- Acesso remoto: **Chrome Remote Desktop** (web app no menu). Ele roda
  no Chromium, nativo no Wayland, então Ctrl+C/Ctrl+V funciona nos dois sentidos; arquivos vão pelo
  painel lateral da sessão. Na máquina acessada, instale o host em remotedesktop.google.com/access.
- **Super + Shift + V** *digita* o que está copiado (com `wtype`): serve em qualquer app ou campo
  que não aceita colar. Solte as teclas logo após apertar.
- O HopToDesk saiu do projeto: se uma versão anterior do script o instalou, ela é removida.

## Licença

MIT
