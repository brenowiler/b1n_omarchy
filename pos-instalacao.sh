#!/usr/bin/env bash
# Pós-instalação do Omarchy: temas Hakr e Europa, Claude Desktop, apps, sem suspensão,
# janelas flutuantes com minimizar, dock que minimiza como no GNOME, botão
# direito como no GNOME (menu da janela na barra de título, touchpad com dois
# dedos), notas adesivas, fontes de documentos e teclado ABNT2. As várias
# áreas de trabalho do Omarchy continuam.
#
#   bash <(curl -fsSL https://raw.githubusercontent.com/brenowiler/b1n_omarchy/main/pos-instalacao.sh)
#
# Instalação completa, sem perguntas:
#   bash <(curl -fsSL https://raw.githubusercontent.com/brenowiler/b1n_omarchy/main/pos-instalacao.sh) --tudo
#
# Opções (sem opção, pergunta o que fazer):
#   --tudo        instala tudo sem perguntar (= --claude --apps)
#   --flutuante   sem tiling: todas as áreas de trabalho com janelas flutuantes e
#                 barra de título com minimizar, maximizar e fechar (padrão)
#   --tiling      volta ao tiling padrão do Omarchy (dwindle) em todas as áreas
#   --manter      não mexe no layout
#   --sem-tema    não reinstala os temas
#   --europa      aplica o Europa (padrão: grafite, destaque branco-gelo)
#   --hakr        aplica o Hakr (Gruvbox escuro, papéis de parede 6K com
#                 animação de abertura) no lugar do Europa
#
# Temas: os dois são instalados (trocar: Super+Ctrl+Shift+Espaço); o
# escolhido é aplicado por último e fica ativo.
#   --claude      instala o Claude Desktop sem perguntar
#   --sem-claude  não instala o Claude Desktop
#   --apps        instala os apps abaixo sem perguntar
#   --sem-apps    não instala os apps
#   --sem-sefaz   não instala o Monitor SEFAZ (instalado por padrão)
#   --sem-spotify não instala o Omarchy Spotify (instalado por padrão)
#   --sem-omapager não instala o Omapager (instalado por padrão)
#   --borda-original  volta a borda da janela em foco à cor do tema
#                     (por padrão ela fica discreta: branco-gelo a 35%)
#   --com-suspensao   devolve a suspensão/hibernação padrão do Omarchy
#                     (por padrão o script as desliga; o bloqueio por
#                     inatividade continua de qualquer jeito)
#   --dock-gnome      dock no visual do Omarchy que minimiza no clique como no GNOME (padrão)
#   --sem-dock-gnome  deixa a dock do Omarchy como veio (sem minimizar pelo
#                     clique, sem contador de não lidas e sem os pontinhos)
#   --manter-touchpad não deixa o touchpad como o do GNOME (rolagem natural,
#                     toque duplo arrasta; dois dedos = botão direito já é do Omarchy)
#   --sem-menu-janela sem o menu da janela no Alt + Espaço
#   --sem-notas       não instala as notas adesivas (Sticky Notes)
#   --sem-fontes      não instala as fontes de documentos (Microsoft e Google)
#   --manter-teclado  não troca o teclado para português (ABNT2)
#   --manter-tela     não mexe na tela (padrão: escala 1x, texto 12px, brilho 100%)
#
# Dock (padrão): embaixo, sempre visível, no visual do Omarchy (cantos do tema,
# contorno fino), com pontinhos por janela. Clicar no ícone do app em foco minimiza, como no GNOME;
# clicar de novo traz de volta. Minimizar também pelo − da barra de título,
# Super+H ou Super+M. WhatsApp, Discord e afins mostram as não lidas no ícone.
# É um clone da dock oficial (omarchy-plugin-clone), refeito sozinho depois
# de cada omarchy-update.
#
# Notas adesivas: Sticky Notes (Flatpak). Super+N abre uma nota nova a
# qualquer momento; Super+Alt+N mostra todas.
#
# Monitor SEFAZ: plugin da barra com a disponibilidade dos webservices de
# NF-e, NFC-e, CT-e, MDF-e, NFS-e e outros documentos por estado
# (github.com/brenowiler/omarchy-monitor-sefaz). Instalado por padrão; se já
# estiver instalado, só é atualizado.
#
# Omarchy Spotify: plugin com o Spotify dentro do shell do Omarchy (cerca de
# 60 MB de memória, contra uns 950 MB do app oficial), mini player na barra e
# cores do tema (github.com/stappmus/Omarchy-Spotify). Precisa de Spotify
# Premium. Super+Shift+M passa a abrir o player dele no lugar do app Música.
#
# Omapager: notificações agrupadas por app, botões de copiar código/telefone,
# soneca por app, histórico e soneca sugerida ao compartilhar a tela
# (github.com/njpatel/omapager). Substitui o serviço de notificações do Omarchy.
#
# Sempre grava o atalho Super+Shift+V, que digita o que está copiado
# (para apps e campos que não aceitam colar).
#
# Apps: qBittorrent, Firefox, DBeaver, Wireshark e Telegram (repositório oficial);
#       OpenCode Desktop (repositório do Omarchy); VS Code do AUR;
#       Whilo Trace, monitor do caminho da rede (pacote feito do .deb oficial,
#       com versão e SHA-256 fixos em pacotes/whilo-trace/PKGBUILD);
#       Chrome Remote Desktop como web app (acesso remoto com copiar/colar);
#       WhatsApp Trabalho: um segundo WhatsApp, com conta separada do
#       WhatsApp do Omarchy (Super+Shift+Alt+G pessoal, Super+Shift+Alt+W trabalho);
#       Outlook e Teams (Microsoft 365) de cada empresa em CONTAS_365, cada
#       empresa com o próprio login.
#       Nesses apps de login separado, links para fora do site abrem no
#       navegador padrão (já logado) e notificações, microfone, câmera e área
#       de transferência vêm liberados. Corretor em português em todos.
#
# Usa só os comandos do próprio Omarchy (4.x), então sobrevive às atualizações:
#   omarchy-theme-install                   clona o tema em ~/.config/omarchy/themes e aplica
#   omarchy-hyprland-workspace-layout-default  layout padrão das áreas de trabalho
# No modo flutuante as janelas têm barra de título com minimizar, maximizar e
# fechar (o script instala o plugin e religa a dock, se preciso).
# Depois, cada área de trabalho ainda pode trocar de layout com Super+L
# (tiling → flutuante → rolagem).
set -euo pipefail

# nome (o do omarchy-theme-install) → repositório
declare -A THEME_URLS=(
    [europa]="https://github.com/donnes/omarchy-europa-theme.git"
    [hakr]="https://github.com/bjarneo/omarchy-hakr-theme.git"
)
# descrição e cor da borda discreta (o texto de cada tema a 35%)
declare -A THEME_DESC=(
    [europa]="Europa (grafite, destaque branco-gelo)"
    [hakr]="Hakr (Gruvbox escuro, papéis de parede 6K com animação)"
)
declare -A THEME_BORDER=(
    [europa]="rgba(e1ebf759)"
    [hakr]="rgba(d4be9859)"
)

c_ok=$'\e[32m' c_warn=$'\e[33m' c_err=$'\e[31m' c_dim=$'\e[2m' c_off=$'\e[0m'
step() { printf '\n\e[1m==> %s\e[0m\n' "$*"; }
ok()   { printf '  %s✔%s %s\n' "$c_ok" "$c_off" "$*"; }
warn() { printf '  %s!%s %s\n' "$c_warn" "$c_off" "$*"; }
die()  { printf '  %s✖%s %s\n' "$c_err" "$c_off" "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# Lê a resposta do teclado mesmo quando o script vem por pipe (curl | bash).
ask() {
    local prompt=$1 default=$2 reply
    if [[ -r /dev/tty ]]; then
        read -r -p "$prompt" reply </dev/tty || reply=""
    else
        reply=""
    fi
    printf '%s' "${reply:-$default}"
}

# Arquivos auxiliares do repositório (bin/, lib/): da pasta do script, se ele
# foi baixado com git clone; senão, do GitHub.
RAW="https://raw.githubusercontent.com/brenowiler/b1n_omarchy/main"
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd || true)
b1n_arquivo() { # caminho-no-repo destino modo
    local rel=$1 dest=$2 modo=$3 tmp
    mkdir -p "$(dirname "$dest")"
    tmp=$(mktemp)
    if [[ -n $SCRIPT_DIR && -f $SCRIPT_DIR/$rel ]]; then
        cp "$SCRIPT_DIR/$rel" "$tmp"
    elif ! curl -fsSL --max-time 30 -o "$tmp" "$RAW/$rel"; then
        rm -f "$tmp"
        return 1
    fi
    install -m "$modo" "$tmp" "$dest"
    rm -f "$tmp"
}

LAYOUT=floating THEME=1 THEME_NAME=europa CLAUDE="" APPS="" BORDER=1 SLEEP=0 SEFAZ=1 SPOTIFY=1 OMAPAGER=1
DOCK_GNOME=1 NOTAS=1 FONTES=1 TECLADO=1 TELA=1 TOUCHPAD=1 MENU_JANELA=1
for arg in "$@"; do
    case $arg in
        --tudo)                 CLAUDE=${CLAUDE:-1} APPS=${APPS:-1} ;;
        --flutuante|--floating) LAYOUT=floating ;;
        --tiling)               LAYOUT=dwindle ;;
        --manter)               LAYOUT=keep ;;
        --sem-tema)             THEME=0 ;;
        --hakr)                 THEME_NAME=hakr ;;
        --europa)               THEME_NAME=europa ;;
        --borda-original)       BORDER=0 ;;
        --com-suspensao)        SLEEP=1 ;;
        --claude)               CLAUDE=1 ;;
        --sem-claude)           CLAUDE=0 ;;
        --apps)                 APPS=1 ;;
        --sem-apps)             APPS=0 ;;
        --sem-sefaz)            SEFAZ=0 ;;
        --sem-spotify)          SPOTIFY=0 ;;
        --sem-omapager)         OMAPAGER=0 ;;
        --dock-gnome)           DOCK_GNOME=1 ;;
        --sem-dock-gnome)       DOCK_GNOME=0 ;;
        --sem-notas)            NOTAS=0 ;;
        --sem-fontes)           FONTES=0 ;;
        --manter-teclado)       TECLADO=0 ;;
        --manter-tela)          TELA=0 ;;
        --manter-touchpad)      TOUCHPAD=0 ;;
        --sem-menu-janela)      MENU_JANELA=0 ;;
        -h|--help)
            echo "uso: pos-instalacao.sh [--tudo] [--flutuante | --tiling | --manter] [--sem-tema] [--europa | --hakr] [--claude | --sem-claude] [--apps | --sem-apps] [--sem-sefaz] [--sem-spotify] [--sem-omapager] [--borda-original] [--com-suspensao] [--dock-gnome | --sem-dock-gnome] [--sem-notas] [--sem-fontes] [--manter-teclado] [--manter-tela] [--manter-touchpad] [--sem-menu-janela]"
            exit 0 ;;
        *) die "opção desconhecida: $arg (use --help)" ;;
    esac
done

# ------------------------------------------------------------------ checagens
step "Verificando o Omarchy"
[[ $EUID -ne 0 ]] || die "rode como seu usuário, sem sudo (o tema fica na sua pasta pessoal)"
have omarchy-theme-install || die "Omarchy não encontrado: este script é para uma instalação do Omarchy"
have git || die "git não encontrado"
version=$(omarchy-version 2>/dev/null || true)
ok "Omarchy ${version:-(versão desconhecida)}"
if have omarchy-hyprland-workspace-layout-default; then
    LAYOUT_CMD=1
else
    LAYOUT_CMD=0
    warn "este Omarchy não tem o layout flutuante nativo (precisa do 4.x): atualize com omarchy-update"
fi
IN_SESSION=0
[[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] && have hyprctl && IN_SESSION=1

# ---------------------------------------------------------------------- tema
install_theme() {
    local t=$1
    printf '  %s%s%s\n' "$c_dim" "${THEME_URLS[$t]}" "$c_off"
    if omarchy-theme-install "${THEME_URLS[$t]}"; then
        ok "tema '$t' instalado"
    else
        die "falha ao instalar o tema '$t' (veja a mensagem acima; conexão com o GitHub?)"
    fi
}
if (( THEME )); then
    step "Temas: Hakr e Europa (ativo: ${THEME_DESC[$THEME_NAME]})"
    # omarchy-theme-install reclona (atualiza) e aplica com omarchy-theme-set;
    # o tema escolhido vai por último e fica aplicado
    for t in hakr europa; do
        [[ $t == "$THEME_NAME" ]] || install_theme "$t"
    done
    install_theme "$THEME_NAME"
    ok "tema '$THEME_NAME' aplicado · trocar: Super + Ctrl + Shift + Espaço"
    if [[ $THEME_NAME == hakr ]]; then
        ok "Hakr: próxima cena com omarchy-theme-bg-next (as animações precisam das animações do Hyprland ligadas)"
    fi
fi

# --------------------------------------------------------------------- borda
# Instalado pelo omarchy-theme-install, o tema não traz o hyprland.lua dele
# (o Omarchy não carrega Lua de tema instalado): a borda da janela em foco sai
# na cor de destaque cheia. O bloco abaixo, em ~/.config/hypr/looknfeel.lua
# (carregado depois do tema e preservado pelas atualizações), deixa a borda no
# texto do tema ativo a 35% (branco-gelo no Europa, bege no Hakr). Fica
# entre marcas para poder ser trocado ou removido sem tocar no resto do arquivo.
# Com --sem-tema, vale a cor do tema que está aplicado.
if (( ! THEME )) && have omarchy-theme-current; then
    cur=$(omarchy-theme-current 2>/dev/null | tr '[:upper:] ' '[:lower:]-' || true)
    [[ -n ${THEME_BORDER[$cur]:-} ]] && THEME_NAME=$cur
fi
BORDER_COLOR="${THEME_BORDER[$THEME_NAME]}"
LOOKNFEEL="$HOME/.config/hypr/looknfeel.lua"
MARK_BEGIN="-- >>> b1n_omarchy: borda da janela em foco"
MARK_END="-- <<< b1n_omarchy: borda da janela em foco"

step "Borda da janela em foco"
if [[ -f $LOOKNFEEL ]]; then
    # tira o bloco antigo (se houver) antes de gravar o novo
    sed -i "/^$MARK_BEGIN\$/,/^$MARK_END\$/d" "$LOOKNFEEL"
fi
if (( BORDER )); then
    mkdir -p "$(dirname "$LOOKNFEEL")"
    cat >> "$LOOKNFEEL" <<BORDA
$MARK_BEGIN
-- Mais discreta que a cor cheia: troque os dois últimos dígitos (33 sutil, 80 forte)
hl.config({
  general = { col = { active_border = "$BORDER_COLOR" } },
  group = { col = { border_active = "$BORDER_COLOR" } },
})
$MARK_END
BORDA
    ok "borda discreta ($BORDER_COLOR) em $LOOKNFEEL"
else
    ok "borda na cor original do tema"
fi

# ------------------------------------------------------------ colar digitando
# Alguns apps X11 não recebem o que foi copiado em apps
# Wayland. Super+Shift+V digita o conteúdo copiado com o wtype, então funciona
# em qualquer campo, inclusive o de ID e senha. O sleep espera você soltar as
# teclas, senão o Super/Shift seguros se misturam ao texto digitado.
BINDINGS="$HOME/.config/hypr/bindings.lua"
PASTE_BEGIN="-- >>> b1n_omarchy: colar digitando"
PASTE_END="-- <<< b1n_omarchy: colar digitando"

step "Colar digitando (Super + Shift + V)"
if [[ -f $BINDINGS ]]; then
    sed -i "/^$PASTE_BEGIN\$/,/^$PASTE_END\$/d" "$BINDINGS"
fi
mkdir -p "$(dirname "$BINDINGS")"
cat >> "$BINDINGS" <<COLAR
$PASTE_BEGIN
-- Digita o que está copiado, para apps que não aceitam colar
o.bind("SUPER + SHIFT + V", "Colar digitando", "sleep 0.4; wl-paste --no-newline | wtype -")
$PASTE_END
COLAR
if have wtype && have wl-paste; then
    ok "atalho em $BINDINGS"
else
    warn "atalho gravado, mas falta wtype/wl-clipboard (omarchy-pkg-add wtype wl-clipboard)"
fi

if (( IN_SESSION )); then hyprctl reload >/dev/null 2>&1 || true; fi

# ------------------------------------------------------------------- teclado
# Português do Brasil (ABNT2, com Ç). O Omarchy lê o layout escolhido em
# ~/.config/omarchy/keyboard-layouts (o mesmo arquivo do omarchy-setup-keyboard)
# e, sem ele, o da instalação. Para ter mais de um layout depois, use
# omarchy-setup-keyboard.
if (( TECLADO )); then
    step "Teclado português (ABNT2)"
    KB_FILE="$HOME/.config/omarchy/keyboard-layouts"
    atual=""
    if [[ -f $KB_FILE ]]; then
        atual=$(sed -n 's/^XKBLAYOUT=//p' "$KB_FILE" | tr -d '"')
    elif [[ -f /etc/vconsole.conf ]]; then
        atual=$(sed -n 's/^XKBLAYOUT=//p' /etc/vconsole.conf | tr -d '"')
    fi
    if [[ ${atual%%,*} == br ]]; then
        ok "já está em português ($atual)"
    else
        mkdir -p "$(dirname "$KB_FILE")"
        printf 'XKBLAYOUT=br\nXKBVARIANT=\n' >"$KB_FILE"
        ok "teclado: português (ABNT2)${atual:+, no lugar de $atual} · outros layouts: omarchy-setup-keyboard"
        if (( IN_SESSION )); then hyprctl reload >/dev/null 2>&1 || true; fi
    fi
fi

# ------------------------------------------------------------------ touchpad
# Igual ao b1n no GNOME: dois dedos = botão direito, rolagem natural e toque
# duplo para arrastar. Gravado em ~/.config/hypr/input.lua, como no manual do
# Omarchy; o teclado fica em outro arquivo e não é tocado.
TP_BEGIN="-- >>> b1n_omarchy: touchpad"
TP_END="-- <<< b1n_omarchy: touchpad"
INPUT_LUA="$HOME/.config/hypr/input.lua"
if (( TOUCHPAD )); then
    step "Touchpad como no GNOME"
    mkdir -p "$(dirname "$INPUT_LUA")"
    touch "$INPUT_LUA"
    sed -i "/^$TP_BEGIN\$/,/^$TP_END\$/d" "$INPUT_LUA"
    cat >> "$INPUT_LUA" <<TOUCHPAD
$TP_BEGIN
-- Como no GNOME: clicar com dois dedos = botão direito, rolagem natural e
-- toque duplo para arrastar
hl.config({ input = { touchpad = {
  clickfinger_behavior = true,
  natural_scroll = true,
  tap_and_drag = true,
} } })
$TP_END
TOUCHPAD
    if (( IN_SESSION )); then hyprctl reload >/dev/null 2>&1 || true; fi
    ok "dois dedos (clique ou toque) = botão direito · rolagem natural · toque duplo arrasta"
elif [[ -f $INPUT_LUA ]]; then
    sed -i "/^$TP_BEGIN\$/,/^$TP_END\$/d" "$INPUT_LUA"
fi

# -------------------------------------------------------------------- fontes
# Fontes que documentos do Office e PDFs costumam pedir, para não saírem com
# letra trocada: as da Microsoft (Arial, Times New Roman, Verdana… do AUR) e
# as métricas compatíveis (Liberation = Arial/Times/Courier, Carlito = Calibri,
# Caladea = Cambria), mais as do Google mais comuns.
if (( FONTES )); then
    step "Fontes para documentos (Microsoft e Google)"
    FONTES_REPO=(ttf-liberation ttf-carlito ttf-caladea noto-fonts noto-fonts-emoji
                 ttf-roboto ttf-opensans ttf-lato ttf-montserrat)
    faltam=()
    for pkg in "${FONTES_REPO[@]}"; do pacman -Q "$pkg" >/dev/null 2>&1 || faltam+=("$pkg"); done
    if (( ${#faltam[@]} )); then
        echo "  ${faltam[*]} (pede a senha do sudo)…"
        if have omarchy-pkg-add; then
            omarchy-pkg-add "${faltam[@]}" || true
        else
            sudo pacman -S --needed --noconfirm "${faltam[@]}" || true
        fi
    fi
    if ! pacman -Q ttf-ms-fonts >/dev/null 2>&1; then
        echo "  AUR: ttf-ms-fonts (Arial, Times New Roman, Verdana, Georgia…)…"
        if have omarchy-pkg-aur-add; then
            omarchy-pkg-aur-add ttf-ms-fonts || true
        elif have yay; then
            yay -S --needed --noconfirm ttf-ms-fonts || true
        fi
    fi
    nao=()
    for pkg in "${FONTES_REPO[@]}" ttf-ms-fonts; do pacman -Q "$pkg" >/dev/null 2>&1 || nao+=("$pkg"); done
    if (( ${#nao[@]} )); then
        warn "não instalou: ${nao[*]} (o resto continua)"
    else
        ok "fontes instaladas"
    fi
fi

# --------------------------------------------------------------------- notas
# Sticky Notes (Flatpak): notas adesivas soltas na tela, várias ao mesmo tempo.
# Super+N abre uma nota nova (com o app aberto ou fechado); Super+Alt+N mostra
# todas. As notas flutuam mesmo numa área de trabalho em tiling.
NOTAS_BEGIN="-- >>> b1n_omarchy: notas adesivas"
NOTAS_END="-- <<< b1n_omarchy: notas adesivas"
STICKY=com.vixalien.sticky
if (( NOTAS )); then
    step "Notas adesivas (Sticky Notes)"
    if ! have flatpak; then
        echo "  instalando o Flatpak (pede a senha do sudo)…"
        if have omarchy-pkg-add; then omarchy-pkg-add flatpak || true
        else sudo pacman -S --needed --noconfirm flatpak || true; fi
    fi
    if have flatpak; then
        if ! flatpak info "$STICKY" >/dev/null 2>&1; then
            flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
            flatpak install --user -y --noninteractive flathub "$STICKY" || true
        fi
    fi
    if have flatpak && flatpak info "$STICKY" >/dev/null 2>&1; then
        if b1n_arquivo bin/b1n-nota "$HOME/.local/bin/b1n-nota" 0755; then
            sed -i "/^$NOTAS_BEGIN\$/,/^$NOTAS_END\$/d" "$BINDINGS"
            cat >> "$BINDINGS" <<NOTAS
$NOTAS_BEGIN
o.bind("SUPER + N", "Nota adesiva nova", "$HOME/.local/bin/b1n-nota")
o.bind("SUPER + ALT + N", "Todas as notas adesivas", "$HOME/.local/bin/b1n-nota todas")
o.window("^com\\\\.vixalien\\\\.sticky\$", { tag = "+floating-window" })
$NOTAS_END
NOTAS
            ok "Sticky Notes · Super + N nota nova · Super + Alt + N todas"
            if (( IN_SESSION )); then hyprctl reload >/dev/null 2>&1 || true; fi
        else
            warn "Sticky Notes instalado, mas não baixou o b1n-nota (sem atalhos)"
        fi
    else
        warn "Sticky Notes não instalou (veja a mensagem acima)"
    fi
fi

# ------------------------------------------------------------ Claude Desktop
# App oficial da Anthropic para Linux (beta). No Arch ele vem do pacote
# claude-desktop, que reempacota o .deb oficial de downloads.claude.ai.
if pacman -Q claude-desktop >/dev/null 2>&1; then
    step "Claude Desktop"
    ok "já instalado ($(pacman -Q claude-desktop | cut -d' ' -f2)) — atualiza junto com o sistema"
else
    if [[ -z $CLAUDE ]]; then
        step "Claude Desktop"
        case $(ask "  Instalar o Claude Desktop (app oficial da Anthropic)? [S/n] " s) in
            [nN]*) CLAUDE=0 ;;
            *)     CLAUDE=1 ;;
        esac
    else
        step "Claude Desktop"
    fi
    if (( CLAUDE )); then
        echo "  instalando (pede a senha do sudo)…"
        if have omarchy-install-ai-claude; then
            installer=(omarchy-install-ai-claude)        # instalador do próprio Omarchy
        elif have omarchy-pkg-aur-add; then
            installer=(omarchy-pkg-aur-add claude-desktop)
        elif have yay; then
            installer=(yay -S --needed --noconfirm claude-desktop)
        else
            installer=()
        fi
        if (( ${#installer[@]} == 0 )); then
            warn "sem yay para instalar do AUR: instale com 'yay -S claude-desktop'"
        elif "${installer[@]}" && pacman -Q claude-desktop >/dev/null 2>&1; then
            ok "Claude Desktop instalado — abra pelo menu de apps (Super + Espaço)"
        else
            warn "o Claude Desktop não instalou (veja a mensagem acima); o resto continua"
        fi
    else
        ok "pulado"
    fi
fi

# ---------------------------------------------------------------------- apps
# repositório oficial: pacote → nome que aparece
REPO_APPS=(qbittorrent firefox dbeaver wireshark-qt telegram-desktop)
# AUR: "pacote|nome"
# do repositório do Omarchy: à parte, para que a falta de um não impeça os outros
OMARCHY_APPS=("opencode-desktop|OpenCode Desktop")
AUR_APPS=("visual-studio-code-bin|Visual Studio Code")
# removido se ainda estiver instalado por uma versão anterior do script
HOP_ID="com.hoptodesk.HopToDesk"

installed() { pacman -Q "$1" >/dev/null 2>&1; }

# Contas Microsoft 365 empresariais: Outlook e Teams de cada uma, com login
# separado. O Outlook e o Teams da mesma empresa dividem o login.
CONTAS_365=(Teknisa Sodexo)
ICONES_WEB="https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png"

# Ícone com um selo quadrado no canto: "maleta" ou uma letra.
icone_com_selo() { # origem destino selo
    local origem=$1 destino=$2 selo=$3 im fonte
    im=$(command -v magick || command -v convert || true)
    [[ -n $im && -f $origem ]] || return 1
    if [[ $selo == maleta ]]; then
        "$im" "$origem" -resize 256x256 \
            \( -size 112x112 xc:'#1c1c1e' -fill none -stroke '#e1ebf7' -strokewidth 6 \
               -draw 'rectangle 3,3 108,108' -fill '#e1ebf7' -stroke none \
               -draw 'rectangle 20,44 92,90' -fill none -stroke '#e1ebf7' -strokewidth 7 \
               -draw 'rectangle 40,30 72,44' -stroke '#1c1c1e' -strokewidth 5 \
               -draw 'line 20,63 92,63' \) \
            -gravity southeast -composite "$destino" 2>/dev/null
    else
        fonte=$(fc-match -f '%{file}' 'JetBrainsMono Nerd Font:bold' 2>/dev/null || true)
        "$im" "$origem" -resize 256x256 \
            \( -size 120x120 xc:'#1c1c1e' -fill none -stroke '#e1ebf7' -strokewidth 6 \
               -draw 'rectangle 3,3 116,116' -stroke none -fill '#e1ebf7' \
               ${fonte:+-font "$fonte"} -pointsize 92 -gravity center -annotate +0+4 "$selo" \) \
            -gravity southeast -composite "$destino" 2>/dev/null
    fi
}

# Web app com dados próprios do navegador (login separado, o jeito que o
# manual do Omarchy indica) e um perfil com nome, que dá à janela uma classe
# própria: dock e barra de título distinguem os apps iguais.
# Regras de cada site para o lançador (bin/b1n-webapp → lib/webapp_launcher.py):
# hosts que ficam no app (o resto abre no navegador padrão) e permissões
# liberadas por origem.
P_BASE="notifications,clipboardReadWrite,clipboardSanitizedWrite"
P_VOZ="$P_BASE,audioCapture,videoCapture"
regras_de() { # url → REGRAS=(...)
    case $1 in
        *web.whatsapp.com*)
            REGRAS=(--manter web.whatsapp.com --origem https://web.whatsapp.com --permitir "$P_VOZ") ;;
        *outlook.* | *teams.*)
            # Outlook e Teams de uma empresa dividem o perfil e rodam no mesmo
            # Chrome, vigiado pelo que abriu primeiro: as regras são iguais nos
            # dois. Documentos do Microsoft 365 também ficam no perfil dela.
            REGRAS=(--manter outlook.office.com,outlook.live.com,teams.microsoft.com,teams.live.com,cloud.microsoft,office.com,office365.com,microsoft365.com,sharepoint.com
                    --origem https://outlook.office.com --permitir "$P_BASE"
                    --origem https://outlook.cloud.microsoft --permitir "$P_BASE"
                    --origem https://teams.cloud.microsoft --permitir "$P_VOZ"
                    --origem https://teams.microsoft.com --permitir "$P_VOZ") ;;
        *)
            REGRAS=() ;;
    esac
}

# Comando que abre o app de login separado (vai no Exec= e nos atalhos)
webapp_exec() { # url pasta-de-dados perfil
    regras_de "$1"
    local marca=${2##*/}
    REGRAS+=(--marca "${marca,,}")   # diz ao Omapager de qual conta é a notificação
    if [[ -x $HOME/.local/bin/b1n-webapp ]]; then
        printf '%s ' "$HOME/.local/bin/b1n-webapp" "${REGRAS[@]}" -- "$1" "--user-data-dir=$2" "--profile-directory=$3"
    else
        printf '%s ' omarchy-launch-webapp "$1" "--user-data-dir=$2" "--profile-directory=$3"
    fi
}

# Corretor em português e idiomas preferidos num perfil do Chrome/Chromium.
# Só mexe com o navegador daquele perfil fechado (aberto, ele regrava o arquivo).
chrome_ptbr() { # pasta-de-dados perfil
    local dados=$1 perfil=$2
    pgrep -f -- "--user-data-dir=$dados( |$)" >/dev/null 2>&1 && return 1
    mkdir -p "$dados/$perfil"
    python3 -I - "$dados/$perfil/Preferences" <<'PREFS'
import json, sys
caminho = sys.argv[1]
try:
    with open(caminho) as f:
        prefs = json.load(f)
except (OSError, ValueError):
    prefs = {}
def pega(d, k):
    v = d.get(k)
    if not isinstance(v, dict):
        v = d[k] = {}
    return v
sc = pega(prefs, "spellcheck")
sc["dictionaries"] = ["pt-BR"]
sc["use_spelling_service"] = False
pega(prefs, "browser")["enable_spellchecking"] = True
intl = pega(prefs, "intl")
intl["accept_languages"] = "pt-BR,pt,en-US,en"
intl["selected_languages"] = "pt-BR,pt,en-US,en"
with open(caminho + ".b1n", "w") as f:
    json.dump(prefs, f)
import os
os.replace(caminho + ".b1n", caminho)
PREFS
}

webapp_conta() { # nome url icone(caminho, URL ou nome) pasta-de-dados perfil selo
    local nome=$1 url=$2 icone=$3 dados=$4 perfil=$5 selo=$6
    local desktop="$HOME/.local/share/applications/$nome.desktop" tmp origem="" classe comando
    comando=$(webapp_exec "$url" "$dados" "$perfil")
    comando=${comando% }
    chrome_ptbr "$dados" "$perfil" || true
    if [[ -f $desktop ]]; then
        # já existe: só atualiza o comando (lançador com links e permissões)
        sed -i "s|^Exec=.*|Exec=$comando|" "$desktop"
        return 0
    fi
    have omarchy-webapp-install || return 1
    echo "  Web app: $nome…"
    mkdir -p "$dados"
    tmp=$(mktemp -d)
    if [[ $icone =~ ^https?:// ]]; then
        curl -fsSL --max-time 15 -o "$tmp/origem.png" "$icone" 2>/dev/null && origem="$tmp/origem.png"
    elif [[ -f $icone ]]; then
        origem=$icone
    else
        for f in /usr/share/icons/hicolor/{512x512,256x256,48x48}/apps/"$icone".png; do
            [[ -f $f ]] && { origem=$f; break; }
        done
    fi
    if [[ -n $origem ]] && icone_com_selo "$origem" "$tmp/icone.png" "$selo"; then
        icone="$tmp/icone.png"
    fi
    if omarchy-webapp-install "$nome" "$url" "$icone" "$comando" >/dev/null 2>&1; then
        classe=$(omarchy-webapp-window-class "$url" 2>/dev/null || true)
        if [[ -n $classe ]]; then
            sed -i "s|^StartupWMClass=.*|StartupWMClass=${classe%-Default}-$perfil|" "$desktop"
        fi
        if [[ -f $desktop ]]; then sed -i "s|^Exec=.*|Exec=$comando|" "$desktop"; fi
        rm -rf "$tmp"
        return 0
    fi
    rm -rf "$tmp"
    return 1
}

# Ícone de um app web de login separado, igual ao do app no Omarchy e com um
# selo no canto ("maleta" ou a inicial da empresa). O Omarchy desenha os ícones
# nas cores do tema a partir de modelos (omarchy-theme-set-icons) e aceita
# modelos seus em ~/.config/omarchy/icons: cada conjunto ganha o seu, então
# todos mudam de cor juntos. No conjunto "original" vale o PNG com o selo.
icone_tema() { # nome-do-app modelo selo [PNG de reserva...]
    local app=$1 origem=$2 selo=$3 nome desktop modelo conjunto destino f png feito=1
    local base="${OMARCHY_PATH:-/usr/share/omarchy}"
    shift 3
    desktop="$HOME/.local/share/applications/$app.desktop"
    [[ -f $desktop ]] || return 1
    nome=${app,,}; nome=${nome// /-}
    for modelo in "$base"/icons/*/"$origem.svg.tpl"; do
        [[ -f $modelo ]] || continue
        conjunto=$(basename "$(dirname "$modelo")")
        destino="$HOME/.config/omarchy/icons/$conjunto"
        mkdir -p "$destino"
        python3 -I - "$modelo" "$destino/$nome.svg.tpl" "$selo" <<'SELO' && feito=0
import sys, unicodedata
# letras 5x7: uma linha por número, bit mais alto à esquerda
LETRAS = dict(zip("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", (
    "0E11111F111111 1E11111E11111E 0E11101010110E 1E11111111111E 1F10101E10101F 1F10101E101010 "
    "0E11101713110F 1111111F111111 0E04040404040E 0702020202120C 11121418141211 1010101010101F "
    "111B1515111111 11191915131311 0E11111111110E 1E11111E101010 0E11111115120D 1E11111E141211 "
    "0F10100E01011E 1F040404040404 1111111111110E 11111111110A04 11111115151B11 11110A040A1111 "
    "11110A04040404 1F01020408101F 0E11131519110E 040C040404040E 0E11010204081F 1F02040201110E "
    "02060A121F0202 1F101E0101110E 0608101E11110E 1F010204080808 0E11110E11110E 0E11110F01020C").split()))
svg, selo = open(sys.argv[1], encoding="utf-8").read(), sys.argv[3]
if selo == "maleta":
    d = "M330 366h132v32h-132zM330 408h54v14h24v-14h54v46h-132zM366 338h60v28h-14v-14h-32v14h-14z"
else:
    letra = unicodedata.normalize("NFD", selo.upper())[0]
    linhas = bytes.fromhex(LETRAS[letra])
    p = 20   # lado do quadradinho; a letra (5x7) fica centrada no selo
    d = "".join(f"M{346 + c * p} {326 + l * p}h{p}v{p}h-{p}z"
                for l, bits in enumerate(linhas) for c in range(5) if bits >> (4 - c) & 1)
fim = svg.rindex("</svg>")
marca = f"""  <!-- b1n_omarchy: selo -->
  <g shape-rendering="crispEdges">
    <rect x="300" y="300" width="192" height="192" fill="{{{{ icon_shadow }}}}" stroke="{{{{ icon_paper }}}}" stroke-width="12"/>
    <path fill="{{{{ icon_paper }}}}" d="{d}"/>
  </g>
"""
open(sys.argv[2], "w", encoding="utf-8").write(svg[:fim] + marca + svg[fim:])
SELO
    done
    png="$HOME/.local/share/icons/hicolor/256x256/apps/$nome.png"
    for f in "$@"; do
        [[ -f $f ]] || continue
        mkdir -p "${png%/*}"
        icone_com_selo "$f" "$png" "$selo" && feito=0
        break
    done
    (( feito == 0 )) || return 1
    sed -i "s|^Icon=.*|Icon=$nome|" "$desktop"
}

# Permissões dos apps web, por política do navegador (o mesmo mecanismo que o
# Omarchy usa para a cor do Chrome). Vale para todos os perfis, os de login
# separado e o principal, e só para os endereços desta lista; nos outros sites
# o navegador continua perguntando. Escolher a tela a compartilhar não é uma
# permissão do Chrome: quem pergunta é o Hyprland, a cada vez.
politica_webapps() {
    local tmp dir feito=1
    tmp=$(mktemp)
    python3 -I - > "$tmp" <<'POLITICA' || { rm -f "$tmp"; return 1; }
import json
TEAMS = ["https://teams.cloud.microsoft", "https://teams.microsoft.com", "https://teams.live.com"]
OUTLOOK = ["https://outlook.office.com", "https://outlook.office365.com",
           "https://outlook.cloud.microsoft", "https://outlook.live.com"]
CHAMADAS = TEAMS + ["https://web.whatsapp.com", "https://discord.com"]
IA = ["https://claude.ai", "https://chatgpt.com"]
REMOTO = ["https://remotedesktop.google.com"]
GMSG = ["https://messages.google.com"]
SPOTIFY = ["https://open.spotify.com"]
TODOS = CHAMADAS + OUTLOOK + IA + REMOTO + GMSG
rede = CHAMADAS + REMOTO          # chamadas e acesso remoto direto na rede local
print(json.dumps({
    "NotificationsAllowedForUrls": TODOS,
    "ClipboardAllowedForUrls": TODOS,
    "PopupsAllowedForUrls": TODOS,
    "AutomaticDownloadsAllowedForUrls": TODOS,
    "AudioCaptureAllowedUrls": CHAMADAS + IA,
    "VideoCaptureAllowedUrls": CHAMADAS + IA,
    "AutoplayAllowlist": TODOS + SPOTIFY,
    "WindowManagementAllowedForUrls": CHAMADAS + REMOTO,
    "IdleDetectionAllowedForUrls": CHAMADAS,
    # os três nomes: o Chrome trocou o primeiro pelos outros dois
    "LocalNetworkAccessAllowedForUrls": rede,
    "LocalNetworkAllowedForUrls": rede,
    "LoopbackNetworkAllowedForUrls": rede,
}, indent=2))
POLITICA
    for dir in /etc/opt/chrome /etc/chromium /etc/brave /etc/opt/edge; do
        # Chrome e Chromium sempre; os outros só se já estiverem no sistema
        [[ -d $dir || $dir == /etc/opt/chrome || $dir == /etc/chromium ]] || continue
        dir+=/policies/managed
        if ! cmp -s "$tmp" "$dir/b1n-webapps.json"; then
            { [[ -d $dir ]] || sudo install -d -m 0755 "$dir"; } &&
                sudo install -m 0644 -o root -g root -T "$tmp" "$dir/b1n-webapps.json" || { feito=0; continue; }
        fi
    done
    rm -f "$tmp"
    (( feito ))
}

# Whilo Trace (github.com/Whilo-Labs/whilo-trace): não existe no Arch nem no
# AUR. O makepkg baixa o .deb oficial, confere o SHA-256 e instala como pacote,
# então "sudo pacman -Rns whilo-trace-bin" tira tudo. O download fica em
# ~/.cache/b1n_omarchy/whilo-trace (pode ser apagado).
whilo_trace() {
    local pasta="$HOME/.cache/b1n_omarchy/whilo-trace" versao faixa
    if ! b1n_arquivo pacotes/whilo-trace/PKGBUILD "$pasta/PKGBUILD" 0644; then
        installed whilo-trace-bin   # sem internet: serve o que já está instalado
        return
    fi
    versao=$(sed -n 's/^pkgver=//p' "$pasta/PKGBUILD")-$(sed -n 's/^pkgrel=//p' "$pasta/PKGBUILD")
    if [[ $(pacman -Q whilo-trace-bin 2>/dev/null) != "whilo-trace-bin $versao" ]]; then
        have makepkg || return 1
        echo "  Whilo Trace $versao (76 MB, pede a senha do sudo)…"
        # -c limpa a área de montagem; -f refaz se uma tentativa parou no meio
        (cd "$pasta" && PKGDEST=$pasta SRCDEST=$pasta BUILDDIR=$pasta/montagem \
            makepkg -sicf --needed --noconfirm) || true
        [[ $(pacman -Q whilo-trace-bin 2>/dev/null) == "whilo-trace-bin $versao" ]] || return 1
    fi
    whilo_trace_ingles || true
    # As sondas usam ICMP sem root. O Arch já libera; se algo restringiu, abre.
    faixa=$(sysctl -n net.ipv4.ping_group_range 2>/dev/null || true)
    if [[ -n $faixa ]] && ! awk -v g="$(id -g)" '{exit !($1 <= g && g <= $2)}' <<<"$faixa"; then
        echo 'net.ipv4.ping_group_range = 0 2147483647' |
            sudo tee /etc/sysctl.d/90-b1n-ping.conf >/dev/null &&
            sudo sysctl -q -p /etc/sysctl.d/90-b1n-ping.conf ||
            warn "Whilo Trace instalado, mas sem permissão de ping (net.ipv4.ping_group_range)"
    fi
    return 0
}

# O app abre em russo e só tem inglês como alternativa: na primeira instalação
# deixa o inglês gravado. Depois disso vale o que você escolher nele.
whilo_trace_ingles() {
    local banco="${XDG_DATA_HOME:-$HOME/.local/share}/whilo-trace/${1:-history.db}"
    [[ ! -e $banco ]] || return 0
    mkdir -p "${banco%/*}"
    python3 -I - "$banco" <<'BANCO'
import sqlite3, sys
with sqlite3.connect(sys.argv[1]) as db:
    db.execute("CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)")
    db.execute("INSERT INTO settings (key, value) VALUES ('lang', '\"en\"')")
BANCO
}

step "Apps"
echo "  qBittorrent, Firefox, DBeaver, Wireshark, Telegram, OpenCode Desktop, VS Code, Whilo Trace, Chrome Remote Desktop, WhatsApp Trabalho"
echo "  e Outlook + Teams de: ${CONTAS_365[*]}"
if [[ -z $APPS ]]; then
    case $(ask "  Instalar os que faltarem? [S/n] " s) in
        [nN]*) APPS=0 ;;
        *)     APPS=1 ;;
    esac
fi

if (( APPS )); then
    failed=()

    # lançador dos apps web de login separado
    if have python3 &&
        b1n_arquivo lib/webapp_launcher.py "$HOME/.local/share/b1n_omarchy/webapp-launcher.py" 0644 &&
        b1n_arquivo bin/b1n-webapp "$HOME/.local/bin/b1n-webapp" 0755; then
        ok "lançador dos apps web: links no navegador, permissões liberadas"
    else
        warn "sem o lançador dos apps web (falta python3 ou não baixou): abrem do jeito padrão"
    fi

    missing=()
    for pkg in "${REPO_APPS[@]}"; do installed "$pkg" || missing+=("$pkg"); done
    if (( ${#missing[@]} )); then
        echo "  repositório oficial: ${missing[*]} (pede a senha do sudo)…"
        if have omarchy-pkg-add; then
            omarchy-pkg-add "${missing[@]}" || true
        else
            sudo pacman -S --needed --noconfirm "${missing[@]}" || true
        fi
        for pkg in "${missing[@]}"; do installed "$pkg" || failed+=("$pkg"); done
    fi

    for entry in "${OMARCHY_APPS[@]}"; do
        pkg=${entry%%|*} name=${entry#*|}
        installed "$pkg" && continue
        echo "  repositório do Omarchy: $name…"
        if have omarchy-pkg-add; then
            omarchy-pkg-add "$pkg" || true
        else
            sudo pacman -S --needed --noconfirm "$pkg" || true
        fi
        installed "$pkg" || failed+=("$name")
    done

    for entry in "${AUR_APPS[@]}"; do
        pkg=${entry%%|*} name=${entry#*|}
        # VS Code também pode estar instalado como "code" (versão open source do repositório)
        if installed "$pkg" || { [[ $pkg == visual-studio-code-bin ]] && installed code; }; then
            continue
        fi
        echo "  AUR: $name…"
        if [[ $pkg == visual-studio-code-bin ]] && have omarchy-install-editor-vscode; then
            # instalador do Omarchy: também liga o chaveiro e o tema do Omarchy no VS Code
            omarchy-install-editor-vscode >/dev/null 2>&1 || true
        elif have omarchy-pkg-aur-add; then
            omarchy-pkg-aur-add "$pkg" || true
        elif have yay; then
            yay -S --needed --noconfirm "$pkg" || true
        fi
        installed "$pkg" || failed+=("$name")
    done

    whilo_trace || failed+=("Whilo Trace")

    # HopToDesk saiu do projeto (o Chrome Remote Desktop o substitui): remove
    # o que versões anteriores deste script instalaram
    if have flatpak && flatpak info "$HOP_ID" >/dev/null 2>&1; then
        pkill -f hoptodesk 2>/dev/null || true
        if flatpak uninstall --user -y --noninteractive "$HOP_ID" >/dev/null 2>&1; then
            flatpak override --user --reset "$HOP_ID" 2>/dev/null || true
            ok "HopToDesk (Flatpak) removido"
        fi
    fi
    if installed hoptodesk-bin; then
        pkill -x hoptodesk 2>/dev/null || true
        if sudo pacman -Rns --noconfirm hoptodesk-bin; then ok "HopToDesk (AUR) removido"; fi
    fi

    # Chrome Remote Desktop: web app do Omarchy (abre no Chromium, nativo no
    # Wayland, então copiar e colar funciona nos dois sentidos)
    if [[ ! -f $HOME/.local/share/applications/Chrome\ Remote\ Desktop.desktop ]] &&
        have omarchy-webapp-install; then
        echo "  Web app: Chrome Remote Desktop…"
        omarchy-webapp-install "Chrome Remote Desktop" "https://remotedesktop.google.com/access" \
            "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png/chrome-remote-desktop.png" \
            >/dev/null 2>&1 || failed+=("Chrome Remote Desktop (web app)")
    fi

    # WhatsApp Trabalho: segundo WhatsApp, com conta separada do WhatsApp do
    # Omarchy. Selo de maleta no ícone.
    webapp_conta "WhatsApp Trabalho" "https://web.whatsapp.com/" whatsapp \
        "$HOME/.local/share/b1n_omarchy/whatsapp-trabalho" Trabalho maleta ||
        failed+=("WhatsApp Trabalho (web app)")

    # Outlook e Teams de cada empresa (Microsoft 365), com a inicial dela no ícone
    for conta in "${CONTAS_365[@]}"; do
        dados="$HOME/.local/share/b1n_omarchy/m365-${conta,,}"
        webapp_conta "Outlook $conta" "https://outlook.office.com/mail/" \
            "$ICONES_WEB/microsoft-outlook.png" "$dados" "$conta" "${conta:0:1}" ||
            failed+=("Outlook $conta (web app)")
        webapp_conta "Teams $conta" "https://teams.cloud.microsoft/" \
            "$ICONES_WEB/microsoft-teams.png" "$dados" "$conta" "${conta:0:1}" ||
            failed+=("Teams $conta (web app)")
    done

    # Ícones iguais aos do Omarchy, nas cores do tema, com o selo de cada um
    icones_ok=0
    icone_tema "WhatsApp Trabalho" whatsapp maleta \
        /usr/share/icons/hicolor/{512x512,256x256,128x128,48x48}/apps/{whatsapp,WhatsApp}.png \
        "${OMARCHY_PATH:-/usr/share/omarchy}/applications/icons/WhatsApp.png" && icones_ok=1
    for conta in "${CONTAS_365[@]}"; do
        icone_tema "Outlook $conta" microsoft-outlook "${conta:0:1}" && icones_ok=1
        icone_tema "Teams $conta" microsoft-teams "${conta:0:1}" && icones_ok=1
    done
    if (( icones_ok )); then
        if have omarchy-theme-set-icons; then omarchy-theme-set-icons >/dev/null 2>&1 || true; fi
        gtk-update-icon-cache "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
        ok "ícones do WhatsApp Trabalho, Outlook e Teams nas cores do tema"
    fi

    if politica_webapps; then
        ok "apps web com tudo liberado: notificações, microfone, câmera, área de transferência, pop-ups, downloads e rede local"
    else
        warn "não gravou a política de permissões dos apps web (precisa do sudo): o navegador pode perguntar"
    fi

    # Corretor em português também no navegador principal, onde rodam os apps
    # web do Omarchy (WhatsApp, Discord…). Só com o navegador fechado.
    ptbr_ok=0 ptbr_aberto=0
    for nav in google-chrome chromium; do
        [[ -d $HOME/.config/$nav/Default ]] || continue
        if pgrep -x "${nav/google-/}" >/dev/null 2>&1; then
            ptbr_aberto=1
        elif chrome_ptbr "$HOME/.config/$nav" Default; then
            ptbr_ok=1
        fi
    done
    (( ptbr_ok )) && ok "corretor em português no navegador"
    (( ptbr_aberto )) && warn "navegador aberto: feche e rode de novo para ligar o corretor em português nele"

    # Wireshark: capturar tráfego sem sudo exige o grupo wireshark
    if installed wireshark-qt && ! id -nG 2>/dev/null | grep -qw wireshark; then
        if sudo usermod -aG wireshark "$USER"; then
            ok "Wireshark: você entrou no grupo wireshark (vale após sair e entrar de novo)"
        fi
    fi

    if (( ${#failed[@]} )); then
        warn "não instalou: ${failed[*]} — tente de novo com --apps (o resto continua)"
    else
        ok "apps instalados — abra pelo menu (Super + Espaço)"
    fi
else
    ok "pulado"
fi

# Dois WhatsApp: cada atalho abre (ou traz para a frente) o seu, procurando
# pela classe da janela. O atalho padrão do Omarchy procura pelo título
# "WhatsApp", que os dois têm, então ele é refeito para achar só o pessoal.
WA_BEGIN="-- >>> b1n_omarchy: dois whatsapp"
WA_END="-- <<< b1n_omarchy: dois whatsapp"
sed -i "/^$WA_BEGIN\$/,/^$WA_END\$/d" "$BINDINGS"
if [[ -f "$HOME/.local/share/applications/WhatsApp Trabalho.desktop" ]]; then
    cat >> "$BINDINGS" <<WHATS
$WA_BEGIN
o.rebind("SUPER + SHIFT + ALT + G", "WhatsApp", "omarchy-launch-or-focus chrome-web.whatsapp.com__-Default -- omarchy-launch-webapp https://web.whatsapp.com/")
o.bind("SUPER + SHIFT + ALT + W", "WhatsApp Trabalho", "omarchy-launch-or-focus chrome-web.whatsapp.com__-Trabalho -- $(webapp_exec https://web.whatsapp.com/ "$HOME/.local/share/b1n_omarchy/whatsapp-trabalho" Trabalho)")
$WA_END
WHATS
fi
if (( IN_SESSION )); then hyprctl reload >/dev/null 2>&1 || true; fi

# ------------------------------------------------------------- Monitor SEFAZ
SEFAZ_URL="https://github.com/brenowiler/omarchy-monitor-sefaz.git"
SEFAZ_ID="b1n.monitor-sefaz"
SEFAZ_DIR="$HOME/.config/omarchy/plugins/$SEFAZ_ID"
# instalado fora da sessão gráfica: fica para pôr na barra na próxima vez
SEFAZ_PENDENTE="${XDG_STATE_HOME:-$HOME/.local/state}/b1n_omarchy/sefaz-fora-da-barra"

# Põe o widget na barra (lado direito, o padrão do plugin) sem mexer no que
# já está lá. Só funciona com o shell do Omarchy rodando.
sefaz_na_barra() {
    if (( IN_SESSION )) && omarchy-bar put "$SEFAZ_ID" >/dev/null 2>&1; then
        rm -f "$SEFAZ_PENDENTE"
        return 0
    fi
    mkdir -p "${SEFAZ_PENDENTE%/*}" && : > "$SEFAZ_PENDENTE"
    return 1
}

if (( SEFAZ )); then
    step "Monitor SEFAZ (disponibilidade dos documentos fiscais na barra)"
    printf '  %s%s%s\n' "$c_dim" "$SEFAZ_URL" "$c_off"
    if ! have omarchy-plugin-add; then
        warn "este Omarchy não tem plugins da barra (precisa do 4.x): atualize com omarchy-update"
    elif [[ -d $SEFAZ_DIR/.git ]]; then
        antes=$(git -C "$SEFAZ_DIR" rev-parse HEAD 2>/dev/null || true)
        if omarchy-plugin-update "$SEFAZ_ID" --yes >/dev/null 2>&1; then
            if [[ $(git -C "$SEFAZ_DIR" rev-parse HEAD 2>/dev/null) != "$antes" ]]; then
                # o painel só carrega o código novo com o shell reiniciado
                if (( IN_SESSION )) && have omarchy-restart-shell; then
                    omarchy-restart-shell >/dev/null 2>&1 || true
                fi
                ok "atualizado para a versão $(jq -r .version "$SEFAZ_DIR/manifest.json" 2>/dev/null)"
            else
                ok "já instalado e em dia (versão $(jq -r .version "$SEFAZ_DIR/manifest.json" 2>/dev/null))"
            fi
        else
            warn "não atualizou (sem internet ou com alterações locais): omarchy plugin update $SEFAZ_ID"
        fi
        if [[ -e $SEFAZ_PENDENTE ]]; then
            if sefaz_na_barra; then ok "colocado na barra"
            else warn "abra a sessão gráfica e rode de novo para pôr na barra"; fi
        fi
    elif omarchy-plugin-add "$SEFAZ_URL" --yes >/dev/null 2>&1; then
        # --yes não liga o plugin sozinho: põe na barra (no lado direito, o
        # padrão do plugin) sem mexer em nada que já esteja lá
        if sefaz_na_barra; then
            ok "instalado e na barra — clique na bandeira para ver os documentos e estados"
        else
            ok "instalado; vai para a barra quando o script rodar dentro da sessão gráfica"
        fi
    else
        warn "não instalou (veja se há internet); tente: omarchy plugin add $SEFAZ_URL --enable"
    fi
fi

# ----------------------------------------------------------- Omarchy Spotify
# Pelo próprio comando de plugins do Omarchy, como o README do projeto manda.
# O widget vai para o centro da barra, logo depois da previsão do tempo (se o
# tempo não estiver na barra, fica no lugar padrão dele); no primeiro clique
# ele pede "Set up and continue" e o login do Spotify termina no navegador.
SPOT_URL="https://github.com/stappmus/Omarchy-Spotify.git"
SPOT_ID="quickshell.spotify"
SPOT_DIR="$HOME/.config/omarchy/plugins/$SPOT_ID"
SPOT_PENDENTE="${XDG_STATE_HOME:-$HOME/.local/state}/b1n_omarchy/spotify-fora-da-barra"
SPOT_BEGIN="-- >>> b1n_omarchy: spotify"
SPOT_END="-- <<< b1n_omarchy: spotify"

spotify_na_barra() {
    if (( IN_SESSION )) && omarchy-bar put "$SPOT_ID" --after omarchy.weather >/dev/null 2>&1; then
        # put não mexe num widget que já está na barra: move para o lado do tempo
        omarchy-bar move "$SPOT_ID" --after omarchy.weather >/dev/null 2>&1 || true
        rm -f "$SPOT_PENDENTE"
        return 0
    fi
    mkdir -p "${SPOT_PENDENTE%/*}" && : > "$SPOT_PENDENTE"
    return 1
}

if (( SPOTIFY )); then
    step "Omarchy Spotify (Spotify leve dentro do Omarchy, precisa de Premium)"
    printf '  %s%s%s\n' "$c_dim" "$SPOT_URL" "$c_off"
    instalado=0
    if ! have omarchy-plugin-add; then
        warn "este Omarchy não tem plugins (precisa do 4.x): atualize com omarchy-update"
    elif [[ -d $SPOT_DIR/.git ]]; then
        instalado=1
        antes=$(git -C "$SPOT_DIR" rev-parse HEAD 2>/dev/null || true)
        if omarchy-plugin-update "$SPOT_ID" --yes >/dev/null 2>&1; then
            if [[ $(git -C "$SPOT_DIR" rev-parse HEAD 2>/dev/null) != "$antes" ]]; then
                # o serviço do plugin só carrega o código novo com o shell reiniciado
                if (( IN_SESSION )) && have omarchy-restart-shell; then
                    omarchy-restart-shell >/dev/null 2>&1 || true
                fi
                ok "atualizado para a versão $(jq -r .version "$SPOT_DIR/manifest.json" 2>/dev/null)"
            else
                ok "já instalado e em dia (versão $(jq -r .version "$SPOT_DIR/manifest.json" 2>/dev/null))"
            fi
        else
            warn "não atualizou (sem internet ou com alterações locais): omarchy plugin update $SPOT_ID"
        fi
        if spotify_na_barra; then ok "na barra, ao lado da previsão do tempo"
        else warn "abra a sessão gráfica e rode de novo para pôr na barra"; fi
    elif omarchy-plugin-add "$SPOT_URL" --yes >/dev/null 2>&1; then
        instalado=1
        if spotify_na_barra; then
            ok "instalado e na barra, ao lado da previsão do tempo"
        else
            ok "instalado; vai para a barra quando o script rodar dentro da sessão gráfica"
        fi
    else
        warn "não instalou (veja se há internet); tente: omarchy plugin add $SPOT_URL --enable"
    fi

    # O plugin só aceita o tocador pronto se conferir a assinatura com o GitHub
    # CLI logado; senão compila no próprio PC com o Rust (cargo), que o Omarchy
    # não traz. Sem nenhum dos dois o login falha ("sign-in support could not
    # be installed"). Com o Rust instalado, a compilação sempre funciona.
    if (( instalado )) && ! have cargo; then
        echo "  instalando o Rust para o tocador do Spotify (pede a senha do sudo)…"
        if have omarchy-pkg-add && omarchy-pkg-add rust; then
            ok "Rust instalado (o tocador é compilado no primeiro Set up, leva alguns minutos)"
        else
            warn "não instalou o Rust: sem ele o login do Spotify falha (omarchy-pkg-add rust)"
        fi
    fi

    # Super + Shift + M abre o player completo dele, no lugar do app Música
    if (( instalado )) && [[ -f $BINDINGS ]]; then
        sed -i "/^$SPOT_BEGIN\$/,/^$SPOT_END\$/d" "$BINDINGS"
        cat >> "$BINDINGS" <<SPOTIFY
$SPOT_BEGIN
hl.unbind("SUPER + SHIFT + M") -- antes: Música
o.bind("SUPER + SHIFT + M", "Omarchy Spotify", "omarchy shell -q quickshell.spotify.player toggleFullPlayer")
$SPOT_END
SPOTIFY
        if (( IN_SESSION )); then hyprctl reload >/dev/null 2>&1 || true; fi
        ok "Super + Shift + M abre o Spotify"
    fi
elif [[ -f $BINDINGS ]]; then
    # sem o plugin, o atalho volta ao app Música do Omarchy
    sed -i "/^$SPOT_BEGIN\$/,/^$SPOT_END\$/d" "$BINDINGS"
fi

# ----------------------------------------------------------------- Omapager
# Como manda o README do projeto: instala o plugin, desliga o serviço de
# notificações do Omarchy (só um pode rodar) e liga o Omapager no centro da
# barra, depois dos indicadores. Ligar e trocar o serviço precisa do shell
# rodando: fora da sessão fica para quando o script rodar de novo nela.
OMAP_URL="https://github.com/njpatel/omapager.git"
OMAP_ID="njpatel.omapager"
OMAP_DIR="$HOME/.config/omarchy/plugins/$OMAP_ID"

if (( OMAPAGER )); then
    step "Omapager (notificações agrupadas, copiar código, soneca ao compartilhar a tela)"
    printf '  %s%s%s\n' "$c_dim" "$OMAP_URL" "$c_off"
    omap_ok=0
    if ! have omarchy-plugin-add; then
        warn "este Omarchy não tem plugins (precisa do 4.x): atualize com omarchy-update"
    elif [[ -d $OMAP_DIR/.git ]]; then
        omap_ok=1
        antes=$(git -C "$OMAP_DIR" rev-parse HEAD 2>/dev/null || true)
        # os ajustes do b1n-omapager impediriam a atualização: saem e voltam depois
        omap_b1n=(Markup.js Store.js Service.qml Toast.qml)
        if grep -qs 'b1n:' "$OMAP_DIR/B1n.js"; then
            git -C "$OMAP_DIR" checkout -q HEAD -- "${omap_b1n[@]}" 2>/dev/null || true
        fi
        if omarchy-plugin-update "$OMAP_ID" --yes >/dev/null 2>&1; then
            if [[ $(git -C "$OMAP_DIR" rev-parse HEAD 2>/dev/null) != "$antes" ]]; then
                ok "atualizado para a versão $(jq -r .version "$OMAP_DIR/manifest.json" 2>/dev/null)"
            else
                ok "já instalado e em dia (versão $(jq -r .version "$OMAP_DIR/manifest.json" 2>/dev/null))"
            fi
        else
            warn "não atualizou (sem internet ou com alterações locais): omarchy plugin update $OMAP_ID"
        fi
    elif omarchy-plugin-add "$OMAP_URL" --yes >/dev/null 2>&1; then
        omap_ok=1
        ok "instalado"
    else
        warn "não instalou (veja se há internet); tente: omarchy plugin add $OMAP_URL"
    fi

    if (( omap_ok )); then
        # ícones de sites e imagens das mensagens (Pillow); copiar códigos (wl-clipboard)
        faltam=()
        for pkg in python-pillow wl-clipboard; do
            pacman -Q "$pkg" >/dev/null 2>&1 || faltam+=("$pkg")
        done
        if (( ${#faltam[@]} )) && have omarchy-pkg-add; then
            echo "  instalando ${faltam[*]} (pede a senha do sudo)…"
            omarchy-pkg-add "${faltam[@]}" && ok "${faltam[*]} instalado" ||
                warn "não instalou ${faltam[*]}: sem ícones de sites nas notificações"
        fi
        # cada conta com nome, ícone, soneca e janela próprios nas notificações
        if b1n_arquivo bin/b1n-omapager "$HOME/.local/bin/b1n-omapager" 0755 &&
            "$HOME/.local/bin/b1n-omapager" --sem-reiniciar >/dev/null; then
            ok "notificações dos apps web separadas por conta, com o ícone da dock"
        else
            warn "notificações dos apps web sem a separação por conta (o Omapager funciona normalmente)"
        fi
        if (( IN_SESSION )); then
            omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
            omarchy-plugin-disable omarchy.notifications >/dev/null 2>&1 || true
            if omarchy-plugin-enable "$OMAP_ID" --section center --after omarchy.indicators >/dev/null 2>&1; then
                omarchy-restart-shell >/dev/null 2>&1 || true
                ok "ligado no lugar das notificações do Omarchy (shell reiniciado)"
            else
                # não ficar sem notificação nenhuma
                omarchy-plugin-enable omarchy.notifications >/dev/null 2>&1 || true
                warn "não ligou; as notificações do Omarchy continuam (omarchy plugin enable $OMAP_ID)"
            fi
        else
            warn "ligar o Omapager precisa da sessão gráfica: rode o script de novo depois de entrar"
        fi
    fi
fi

# ------------------------------------------------------------------- energia
# Sem suspensão nem hibernação: o computador nunca dorme sozinho. O bloqueio
# por inatividade do Omarchy (~/.config/omarchy/shell.json) continua valendo.
#  - /etc/systemd/sleep.conf.d/omarchy-sleep-disabled.conf: o mesmo arquivo que
#    o Omarchy usa nas máquinas sem suspensão; o sistema recusa suspender e o
#    Omarchy tira Suspender/Hibernar do menu (Super + Esc).
#  - /etc/systemd/logind.conf.d/b1n-sem-suspensao.conf: fechar a tampa e as
#    teclas de suspender não fazem nada (o Omarchy já bloqueia ao fechar a tampa).
#  - perfil de energia "desempenho" na tomada (na bateria fica o que estiver).
SLEEP_CONF="/etc/systemd/sleep.conf.d/omarchy-sleep-disabled.conf"
LOGIND_CONF="/etc/systemd/logind.conf.d/b1n-sem-suspensao.conf"

step "Energia: sem suspensão (o bloqueio por inatividade continua)"
if (( SLEEP )); then
    if [[ -f $SLEEP_CONF ]] || [[ -f $LOGIND_CONF ]]; then
        sudo rm -f "$SLEEP_CONF" "$LOGIND_CONF" || true
        sudo systemctl kill -s HUP systemd-logind 2>/dev/null || true
        ok "suspensão de volta ao padrão do Omarchy"
    else
        ok "suspensão no padrão do Omarchy (nada a fazer)"
    fi
else
    echo "  grava a configuração em /etc/systemd (pede a senha do sudo)…"
    if sudo install -d "$(dirname "$SLEEP_CONF")" "$(dirname "$LOGIND_CONF")" &&
        sudo tee "$SLEEP_CONF" >/dev/null <<'SONO' &&
# b1n_omarchy: o computador não suspende nem hiberna
[Sleep]
AllowSuspend=no
AllowHibernation=no
AllowSuspendThenHibernate=no
AllowHybridSleep=no
SONO
        sudo tee "$LOGIND_CONF" >/dev/null <<'LOGIND'
# b1n_omarchy: tampa e teclas de suspender não suspendem
[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
HandleSuspendKey=ignore
HandleHibernateKey=ignore
IdleAction=ignore
LOGIND
    then
        # HUP faz o logind reler a configuração sem derrubar a sessão
        sudo systemctl kill -s HUP systemd-logind 2>/dev/null || true
        ok "suspensão e hibernação desligadas (tampa fechada só bloqueia a tela)"
    else
        warn "não consegui gravar em /etc/systemd — rode de novo para tentar"
    fi

    if have omarchy-powerprofiles-list && omarchy-powerprofiles-list 2>/dev/null | grep -qx performance; then
        if [[ $(busctl get-property org.freedesktop.UPower /org/freedesktop/UPower \
                org.freedesktop.UPower OnBattery 2>/dev/null) == "b true" ]]; then
            # na bateria agora: só guarda a escolha para quando ligar na tomada
            pp_dir="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy/powerprofiles"
            mkdir -p "$pp_dir" && echo performance >"$pp_dir/ac"
        else
            omarchy-powerprofiles-set ac performance >/dev/null 2>&1 || true
        fi
        ok "perfil de energia na tomada: desempenho"
    fi
fi

# -------------------------------------------------------------------- layout
# Padrão: janelas flutuantes (com barra de título e minimizar) em todas as
# áreas de trabalho; --tiling volta ao tiling e --manter não mexe.

# Janelas flutuantes ganham barra de título com minimizar, maximizar e fechar
# (plugin omarchy-hyprland-titlebars). Minimizar guarda a janela na dock do
# Omarchy, que a traz de volta: com a dock desligada o botão não faz nada.
if [[ $LAYOUT == floating ]]; then
    step "Barra de título com minimizar, maximizar e fechar"
    if [[ -f /usr/lib/omarchy-hyprland-titlebars/titlebars.so ]]; then
        ok "plugin de barra de título já instalado"
    elif have omarchy-pkg-add; then
        echo "  instalando omarchy-hyprland-titlebars (pede a senha do sudo)…"
        if omarchy-pkg-add omarchy-hyprland-titlebars; then
            ok "plugin de barra de título instalado"
        else
            warn "não instalou o plugin: as janelas flutuam, mas sem barra de título"
        fi
    else
        warn "instale o pacote omarchy-hyprland-titlebars para ter a barra de título"
    fi
    if have omarchy-dock && [[ $(omarchy-dock visibility 2>/dev/null) == off ]]; then
        omarchy-dock visibility first-app && ok "dock religada (é onde ficam as janelas minimizadas)"
    fi
fi

if [[ $LAYOUT != keep ]]; then
    step "Layout padrão: $([[ $LAYOUT == floating ]] && echo 'flutuante (sem tiling)' || echo 'tiling')"
    (( LAYOUT_CMD )) || die "sem o comando de layout do Omarchy 4.x: rode omarchy-update e tente de novo"
    dir="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy/workspace-layouts"
    if (( IN_SESSION )); then
        # O comando do Omarchy muda o padrão, mas guarda o layout atual das áreas
        # que já têm janelas (em $dir/N.lua) para não mexer nelas. Aqui o pedido é
        # "todas": cada uma dessas passa para o novo layout e volta a seguir o padrão.
        omarchy-hyprland-workspace-layout-default "$LAYOUT"
        converted=0
        for f in "$dir"/[0-9]*.lua; do
            [[ -f $f ]] || continue
            ws=$(basename "$f" .lua)
            mode=$(sed -n 's/.*mode = "\([a-z]*\)".*/\1/p' "$f")
            [[ $mode == "$LAYOUT" ]] && { rm -f "$f"; continue; }
            if hyprctl eval "o.workspace_mode({ workspace = \"$ws\", mode = \"$LAYOUT\" })" >/dev/null 2>&1; then
                rm -f "$f"
                converted=$((converted + 1))
            else
                warn "área $ws não mudou (troque nela com Super + L)"
            fi
        done
        if (( converted )); then
            if have omarchy-shell; then omarchy-shell -q omarchy.workspaces refresh 2>/dev/null || true; fi
            ok "aplicado em todas as áreas de trabalho ($converted já tinham janelas abertas)"
        else
            ok "aplicado em todas as áreas de trabalho"
        fi
    else
        # fora do Hyprland (ex.: TTY): grava a escolha, que vale no próximo login,
        # e tira os layouts próprios de áreas antigas para todas seguirem o padrão
        mkdir -p "$dir"
        rm -f "$dir"/[0-9]*.lua
        printf 'o.workspace_mode({ default = "%s" })\n' "$LAYOUT" > "$dir/default.lua"
        ok "salvo em $dir/default.lua — vale a partir do próximo login"
    fi
fi

# ---------------------------------------------------------------------- tela
# Tela integrada em escala 1x (o Omarchy escolhe uma escala maior pela
# densidade da tela), texto em 12px (o padrão do Omarchy, em barra, apps GTK
# e terminal) e brilho em 100%. Os mesmos comandos do painel de tela do
# Omarchy; a escala fica salva (omarchy-hyprland-monitor-persist).
if (( TELA )); then
    step "Tela: escala 1x, texto 12px, brilho 100%"
    if have omarchy-display-text-size; then
        omarchy-display-text-size 12 >/dev/null 2>&1 && ok "texto em 12px" || warn "não mudou o tamanho do texto"
    fi
    if (( IN_SESSION )) && have omarchy-hyprland-monitor-scaling; then
        tela=$(omarchy-hyprland-monitor-laptop 2>/dev/null || true)
        if [[ -n $tela ]]; then
            omarchy-hyprland-monitor-scaling --monitor "$tela" 1 >/dev/null 2>&1 &&
                ok "escala 1x na tela integrada ($tela)" || warn "não mudou a escala (painel de tela: Escala 1x)"
        else
            omarchy-hyprland-monitor-scaling 1 >/dev/null 2>&1 &&
                ok "escala 1x na tela em foco" || warn "não mudou a escala (painel de tela: Escala 1x)"
        fi
        if have omarchy-brightness-display; then
            if [[ -n $tela ]]; then
                omarchy-brightness-display --no-osd --monitor "$tela" 100% >/dev/null 2>&1 || true
            else
                omarchy-brightness-display --no-osd 100% >/dev/null 2>&1 || true
            fi
            ok "brilho em 100%"
        fi
    elif (( ! IN_SESSION )); then
        warn "escala e brilho só mudam dentro da sessão: rode o script de novo depois de entrar"
    fi
fi

# ------------------------------------------------------------ menu da janela
# Alt + Espaço abre o menu da janela em foco, como no GNOME (minimizar,
# maximizar, encaixar ou soltar do tiling, fixar, mover de área, fechar).
# Antes era o botão direito na barra de título, mas o plugin de barra do
# Omarchy só trata o botão esquerdo e um atalho global no botão direito
# atrapalhava o botão direito dos apps, do Files e do touchpad. O bloco antigo
# é apagado abaixo (mesmas marcas). Com o ditado do Omarchy instalado (ele usa
# Alt + Espaço), o menu fica em Alt + F3.
MJ_BEGIN="-- >>> b1n_omarchy: menu da janela"
MJ_END="-- <<< b1n_omarchy: menu da janela"
if [[ -f $BINDINGS ]]; then sed -i "/^$MJ_BEGIN\$/,/^$MJ_END\$/d" "$BINDINGS"; fi
if (( MENU_JANELA )); then
    step "Alt + Espaço: menu da janela"
    if b1n_arquivo bin/b1n-menu-janela "$HOME/.local/bin/b1n-menu-janela" 0755 && [[ -f $BINDINGS ]]; then
        antes=""
        if (( IN_SESSION )); then antes=$(hyprctl configerrors 2>/dev/null || true); fi
        cat >> "$BINDINGS" <<MENUJANELA
$MJ_BEGIN
if o.dictation_installed and o.dictation_installed() then
  o.bind("ALT + F3", "Menu da janela", "$HOME/.local/bin/b1n-menu-janela --ativa")
else
  o.bind("ALT + SPACE", "Menu da janela", "$HOME/.local/bin/b1n-menu-janela --ativa")
end
$MJ_END
MENUJANELA
        if (( IN_SESSION )); then
            hyprctl reload >/dev/null 2>&1 || true
            depois=$(hyprctl configerrors 2>/dev/null || true)
            if [[ $depois != "$antes" && -n ${depois//[[:space:]]/} ]]; then
                sed -i "/^$MJ_BEGIN\$/,/^$MJ_END\$/d" "$BINDINGS"
                hyprctl reload >/dev/null 2>&1 || true
                warn "o Hyprland recusou o atalho do menu da janela; ficou de fora (rode b1n-menu-janela --ativa)"
            else
                ok "Alt + Espaço: minimizar, maximizar, encaixar, fixar, mover de área, fechar"
                ok "botão direito livre para os apps, o Files e o touchpad"
            fi
        else
            ok "vale no próximo login: Alt + Espaço abre o menu da janela"
        fi
    else
        warn "não baixou o b1n-menu-janela; fica sem o menu da janela"
    fi
fi

# ---------------------------------------------------------------------- dock
# Dock no visual do Omarchy (embaixo, sempre visível) com o clique do GNOME:
# clicar no ícone do app em foco minimiza, clicar de novo traz de volta.
# O b1n-dock-gnome clona a dock oficial (omarchy-plugin-clone) e ajusta a
# cópia; os ganchos refazem a cópia depois de cada omarchy-update (ela acompanha
# a dock nova) e no primeiro login, se o script rodou fora da sessão.
MIN_BEGIN="-- >>> b1n_omarchy: minimizar"
MIN_END="-- <<< b1n_omarchy: minimizar"
HOOKS="$HOME/.config/omarchy/hooks"
DOCK_MARCA='$HOME/.config/omarchy/plugins/${USER:-$(id -un)}.dock/.b1n-dock-gnome'
if (( DOCK_GNOME )); then
    step "Dock: minimizar e avisos como no GNOME, visual do Omarchy"
    if have omarchy-dock; then
        omarchy-dock position bottom >/dev/null 2>&1 || true
        omarchy-dock visibility always >/dev/null 2>&1 || true
        # fundo do Omarchy: vidro com janela na área, transparente na área vazia
        omarchy-dock background auto >/dev/null 2>&1 || true
        ok "embaixo, sempre visível, fundo no padrão do Omarchy"
    fi

    sed -i "/^$MIN_BEGIN\$/,/^$MIN_END\$/d" "$BINDINGS"
    cat >> "$BINDINGS" <<MINIMIZAR
$MIN_BEGIN
-- Super + H minimiza, como no GNOME (Super + M, do Omarchy, também)
o.bind("SUPER + H", "Minimizar janela", "omarchy-hyprland-window-minimize")
$MIN_END
MINIMIZAR
    if (( IN_SESSION )); then hyprctl reload >/dev/null 2>&1 || true; fi
    ok "Super + H (ou Super + M) minimiza"

    if b1n_arquivo bin/b1n-dock-gnome "$HOME/.local/bin/b1n-dock-gnome" 0755; then
        mkdir -p "$HOOKS/post-update.d" "$HOOKS/post-boot.d"
        cat > "$HOOKS/post-update.d/b1n-dock-gnome" <<HOOK
# b1n_omarchy: refaz a dock b1n sobre a dock nova do Omarchy
[[ -f $DOCK_MARCA ]] || exit 0
"\$HOME/.local/bin/b1n-dock-gnome"
HOOK
        cat > "$HOOKS/post-boot.d/b1n-dock-gnome" <<HOOK
# b1n_omarchy: aplica a dock b1n no primeiro login depois da instalação
[[ -f $DOCK_MARCA ]] && exit 0
[[ -f \$HOME/.local/state/b1n_omarchy/dock-pedida ]] || exit 0
sleep 8
"\$HOME/.local/bin/b1n-dock-gnome"
HOOK
        mkdir -p "$HOME/.local/state/b1n_omarchy"
        touch "$HOME/.local/state/b1n_omarchy/dock-pedida"
        if (( IN_SESSION )); then
            if "$HOME/.local/bin/b1n-dock-gnome"; then
                ok "dock b1n ativa (clique no app em foco minimiza · não lidas no ícone)"
            else
                warn "a dock b1n não foi aplicada (mensagem acima); a dock oficial continua"
            fi
        else
            ok "a dock b1n entra no próximo login"
        fi
    else
        warn "não baixou o b1n-dock-gnome; a dock oficial continua"
    fi
else
    rm -f "$HOME/.local/state/b1n_omarchy/dock-pedida"
    if [[ -x $HOME/.local/bin/b1n-dock-gnome ]]; then
        step "Dock oficial do Omarchy (sem minimizar pelo clique)"
        "$HOME/.local/bin/b1n-dock-gnome" --remover || true
    fi
    if [[ -f $BINDINGS ]]; then sed -i "/^$MIN_BEGIN\$/,/^$MIN_END\$/d" "$BINDINGS"; fi
fi

step "Pronto"
cat <<EOF
  Trocar de tema:            Super + Ctrl + Shift + Espaço
  Spotify:                   Super + Shift + M · ícone no centro da barra (primeiro clique: login)
  Notificações (Omapager):   clique direito numa notificação = soneca do app
                             · painel: Não perturbe, retidas e histórico
  Notas adesivas:            Super + N nota nova · Super + Alt + N todas
  Áreas de trabalho:         Super + 1…9 vai · Super + Shift + 1…9 leva a janela
  Menu da janela:            Alt + Espaço (como no GNOME); botão direito fica com os apps
                             · touchpad: clique ou toque com dois dedos
  Layout só desta área:      Super + L  (tiling → flutuante → rolagem)
  Uma janela solta/encaixa:  Super + T
  Bloqueio por inatividade:  tempos em ~/.config/omarchy/shell.json ("idle")
                             · Super + Ctrl + I pausa o bloqueio
  Suspensão de volta:        rode o script com --com-suspensao
EOF
if [[ $LAYOUT == floating ]]; then
    cat <<EOF
  Botões da janela:          −  minimizar (vai para a dock)  □  maximizar
                             ◫  encaixar no tiling  ×  fechar  · duplo clique na barra maximiza
  Tiling só nesta área:      Super + Alt + L  (organiza as janelas lado a lado)
  Religar o tiling geral:    omarchy-hyprland-workspace-layout-default dwindle
EOF
else
    cat <<EOF
  Sem tiling:                rode o script com --flutuante
EOF
fi
if (( DOCK_GNOME )); then
    cat <<EOF
  Minimizar:                 clique no ícone do app em foco na dock · Super + H
                             (clicar no ícone de novo traz de volta)
  Dock oficial de volta:     b1n-dock-gnome --remover  (ou o script com --sem-dock-gnome)
EOF
else
    cat <<EOF
  Minimizar pela dock:       rode o script sem --sem-dock-gnome
EOF
fi
