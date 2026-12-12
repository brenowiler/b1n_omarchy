#!/usr/bin/env bash
# Pós-instalação do Omarchy: tema Europa, Claude Desktop, apps, sem suspensão e tiling opcional.
#
#   bash <(curl -fsSL https://raw.githubusercontent.com/brenowiler/b1n_omarchy/main/pos-instalacao.sh)
#
# Opções (sem opção, pergunta o que fazer):
#   --flutuante   desliga o tiling: todas as áreas de trabalho com janelas flutuantes
#   --tiling      volta ao tiling padrão do Omarchy (dwindle)
#   --manter      não mexe no layout, só instala o tema
#   --sem-tema    não reinstala o tema
#   --claude      instala o Claude Desktop sem perguntar
#   --sem-claude  não instala o Claude Desktop
#   --apps        instala os apps abaixo sem perguntar
#   --sem-apps    não instala os apps
#   --borda-original  volta a borda da janela em foco à cor do tema
#                     (por padrão ela fica discreta: branco-gelo a 35%)
#   --com-suspensao   devolve a suspensão/hibernação padrão do Omarchy
#                     (por padrão o script as desliga; o bloqueio por
#                     inatividade continua de qualquer jeito)
#
# Sempre grava o atalho Super+Shift+V, que digita o que está copiado
# (para apps que não aceitam colar, como o HopToDesk).
#
# Apps: qBittorrent, Firefox, DBeaver, Wireshark e Telegram (repositório oficial);
#       VS Code e Teams (teams-for-linux, cliente não oficial) do AUR;
#       HopToDesk pelo Flatpak (Flathub), com acesso liberado a todos os arquivos;
#       Chrome Remote Desktop como web app (acesso remoto com copiar/colar).
#
# Usa só os comandos do próprio Omarchy (4.x), então sobrevive às atualizações:
#   omarchy-theme-install                   clona o tema em ~/.config/omarchy/themes e aplica
#   omarchy-hyprland-workspace-layout-default  layout padrão das áreas de trabalho
# No modo flutuante as janelas têm barra de título com minimizar, maximizar e
# fechar (o script instala o plugin e religa a dock, se preciso).
# Depois, cada área de trabalho ainda pode trocar de layout com Super+L
# (tiling → flutuante → rolagem).
set -euo pipefail

THEME_URL="https://github.com/donnes/omarchy-europa-theme.git"
THEME_NAME="europa"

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

LAYOUT="" THEME=1 CLAUDE="" APPS="" BORDER=1 SLEEP=0
for arg in "$@"; do
    case $arg in
        --flutuante|--floating) LAYOUT=floating ;;
        --tiling)               LAYOUT=dwindle ;;
        --manter)               LAYOUT=keep ;;
        --sem-tema)             THEME=0 ;;
        --borda-original)       BORDER=0 ;;
        --com-suspensao)        SLEEP=1 ;;
        --claude)               CLAUDE=1 ;;
        --sem-claude)           CLAUDE=0 ;;
        --apps)                 APPS=1 ;;
        --sem-apps)             APPS=0 ;;
        -h|--help)
            echo "uso: pos-instalacao.sh [--flutuante | --tiling | --manter] [--sem-tema] [--claude | --sem-claude] [--apps | --sem-apps] [--borda-original] [--com-suspensao]"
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
if (( THEME )); then
    step "Tema Europa (grafite, destaque branco-gelo)"
    printf '  %s%s%s\n' "$c_dim" "$THEME_URL" "$c_off"
    # omarchy-theme-install reclona (atualiza) e aplica com omarchy-theme-set
    if omarchy-theme-install "$THEME_URL"; then
        ok "tema '$THEME_NAME' instalado e aplicado"
    else
        die "falha ao instalar o tema (veja a mensagem acima; conexão com o GitHub?)"
    fi
fi

# --------------------------------------------------------------------- borda
# Instalado pelo omarchy-theme-install, o tema não traz o hyprland.lua dele
# (o Omarchy não carrega Lua de tema instalado): a borda da janela em foco sai
# na cor de destaque cheia. O bloco abaixo, em ~/.config/hypr/looknfeel.lua
# (carregado depois do tema e preservado pelas atualizações), deixa a borda no
# branco-gelo do Europa a 35%. Fica entre marcas para poder ser
# trocado ou removido sem tocar no resto do arquivo.
BORDER_COLOR="rgba(e1ebf759)"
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
# Alguns apps X11 (como o HopToDesk) não recebem o que foi copiado em apps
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
-- Digita o que está copiado, para apps que não aceitam colar (ex.: HopToDesk)
o.bind("SUPER + SHIFT + V", "Colar digitando", "sleep 0.4; wl-paste --no-newline | wtype -")
$PASTE_END
COLAR
if have wtype && have wl-paste; then
    ok "atalho em $BINDINGS"
else
    warn "atalho gravado, mas falta wtype/wl-clipboard (omarchy-pkg-add wtype wl-clipboard)"
fi
if (( IN_SESSION )); then hyprctl reload >/dev/null 2>&1 || true; fi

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
AUR_APPS=("visual-studio-code-bin|Visual Studio Code" "teams-for-linux-bin|Teams (teams-for-linux)")
# Flatpak (Flathub)
HOP_ID="com.hoptodesk.HopToDesk"

installed() { pacman -Q "$1" >/dev/null 2>&1; }

step "Apps"
echo "  qBittorrent, Firefox, DBeaver, Wireshark, Telegram, VS Code, HopToDesk, Teams e Chrome Remote Desktop"
if [[ -z $APPS ]]; then
    case $(ask "  Instalar os que faltarem? [S/n] " s) in
        [nN]*) APPS=0 ;;
        *)     APPS=1 ;;
    esac
fi

if (( APPS )); then
    failed=()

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

    # HopToDesk pelo Flatpak do Flathub, com acesso amplo a arquivos para a cópia funcionar
    echo "  Flatpak: HopToDesk…"
    if ! have flatpak; then
        if have omarchy-pkg-add; then omarchy-pkg-add flatpak || true
        else sudo pacman -S --needed --noconfirm flatpak || true; fi
    fi
    if have flatpak; then
        flatpak remote-add --user --if-not-exists flathub \
            https://dl.flathub.org/repo/flathub.flatpakrepo || true
        if ! flatpak info "$HOP_ID" >/dev/null 2>&1; then
            flatpak install --user -y --noninteractive flathub "$HOP_ID" || true
        fi
    fi
    if have flatpak && flatpak info "$HOP_ID" >/dev/null 2>&1; then
        # o pacote do Flathub só enxerga a home; libera o disco todo, pendrives
        # (/run/media, /mnt), dispositivos (entrada remota) e Wayland
        flatpak override --user "$HOP_ID" \
            --filesystem=host --filesystem=/run/media --filesystem=/mnt \
            --device=all --socket=wayland --socket=x11 --share=network \
            --talk-name=org.kde.StatusNotifierWatcher \
            --talk-name=org.freedesktop.Notifications || true
        # a versão antiga do AUR sai; o ID e a senha dela passam para o Flatpak
        if installed hoptodesk-bin; then
            hop_new="$HOME/.var/app/$HOP_ID/config/hoptodesk"
            if [[ -d $HOME/.config/hoptodesk && ! -e $hop_new ]]; then
                mkdir -p "$hop_new" && cp -a "$HOME/.config/hoptodesk/." "$hop_new/"
            fi
            pkill -x hoptodesk 2>/dev/null || true
            if sudo pacman -Rns --noconfirm hoptodesk-bin; then
                ok "HopToDesk do AUR removido (configuração copiada para o Flatpak)"
            fi
        fi
    else
        failed+=("HopToDesk (Flatpak)")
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
if [[ -z $LAYOUT ]]; then
    step "Tiling"
    echo "  Com o tiling desligado, toda janela abre flutuando (em cascata, com barra de"
    echo "  título para arrastar), como no macOS/Windows. Dá para religar quando quiser."
    case $(ask "  Desligar o tiling em todas as áreas de trabalho? [S/n] " s) in
        [nN]*) LAYOUT=keep ;;
        *)     LAYOUT=floating ;;
    esac
fi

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

step "Pronto"
cat <<EOF
  Trocar de tema:            Super + Ctrl + Shift + Espaço
  Botões da janela:          −  minimizar (vai para a dock)  □  maximizar
                             ◫  encaixar no tiling  ×  fechar  · duplo clique na barra maximiza
  Layout só desta área:      Super + L  (tiling → flutuante → rolagem)
  Uma janela ainda em tiling: Super + T solta/encaixa só ela
  Religar o tiling geral:    omarchy-hyprland-workspace-layout-default dwindle
  Desligar de novo:          omarchy-hyprland-workspace-layout-default floating
  Bloqueio por inatividade:  tempos em ~/.config/omarchy/shell.json ("idle")
                             · Super + Ctrl + I pausa o bloqueio
  Suspensão de volta:        rode o script com --com-suspensao
EOF
