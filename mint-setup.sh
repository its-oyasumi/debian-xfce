#!/usr/bin/env bash
# ============================================================
# Linux Mint 27 "Adrien" Cinnamon — Automated Setup
# Debloat + Software + Dev + Audio/Bluetooth + Theming + Arabic
#
# Usage:
#   curl -fsSL <RAW_URL> | bash
#   bash mint-setup.sh
#
# Must be run as a normal user (not root) with sudo access.
# ============================================================

if [ -z "${BASH_VERSION:-}" ]; then
    echo "ERROR: This script requires bash. Run with 'bash', not 'sh'." >&2
    echo "Try:  curl -fsSL <URL> | bash" >&2
    exit 1
fi

if [ "$(id -u)" -eq 0 ]; then
    echo "ERROR: Do not run as root. Run as your normal user." >&2
    exit 1
fi

set -uo pipefail

LOG_FILE="$HOME/mint-setup.log"
exec > >(tee -a "$LOG_FILE") 2>&1

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC} $*"; }
ok()    { echo -e "${GREEN}[ OK ]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERR ]${NC} $*"; }

SUDO="sudo"
export DEBIAN_FRONTEND=noninteractive
APT_OPTS=(-y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)

declare -a SUCCEEDED=()
declare -a FAILED=()

run_step() {
    local desc="$1"; shift
    info "▶ $desc"
    local rc=0
    ( set -e; "$@" ) || rc=$?
    if [ "$rc" -eq 0 ]; then
        ok "$desc"
        SUCCEEDED+=("$desc")
    else
        warn "FAILED: $desc (continuing)"
        FAILED+=("$desc")
    fi
}

apt_install() {
    $SUDO apt-get install "${APT_OPTS[@]}" "$@"
}

# ============================================================
# 1. DEBLOAT
# ============================================================
debloat() {
    info "Removing unwanted pre-installed apps..."

    local pkgs=(
        # Pre-installed user apps
        thunderbird hexchat transmission rhythmbox hypnotix gimp
        # Mint 27 new defaults
        velocitty superlight clockenstein clocks unfold xepub thingy
        # Legacy GNOME defaults replaced by Mint 27
        gnome-calendar gnome-terminal gnome-system-monitor file-roller baobab
    )

    local installed=()
    for pkg in "${pkgs[@]}"; do
        if dpkg -l "$pkg" 2>/dev/null | grep -q '^ii'; then
            installed+=("$pkg")
        fi
    done

    if [ "${#installed[@]}" -gt 0 ]; then
        $SUDO apt-get remove "${APT_OPTS[@]}" "${installed[@]}" || true
    fi

    info "Removing all LibreOffice packages..."
    $SUDO apt-get remove "${APT_OPTS[@]}" 'libreoffice*' || true
    $SUDO apt-get autoremove --purge "${APT_OPTS[@]}" || true
}

# ============================================================
# 2. APT UPDATE + CORE PACKAGES
# ============================================================
update_and_install_core() {
    $SUDO apt-get update "${APT_OPTS[@]}"

    # LibreOffice Writer + Calc only
    apt_install libreoffice-writer libreoffice-calc

    # Core apps
    apt_install \
        alacritty fish btop strawberry xarchiver atril celluloid mpv \
        papirus-icon-theme \
        git curl wget openssh-client build-essential \
        python3 python3-pip python3-venv \
        fonts-noto-core fonts-noto-extra fonts-noto-color-emoji fontconfig

    # Fastfetch (try apt, fall back to PPA)
    if ! apt_install fastfetch; then
        warn "fastfetch not in repos, trying PPA..."
        $SUDO add-apt-repository -y ppa:zhangsongcui3371/fastfetch
        $SUDO apt-get update "${APT_OPTS[@]}"
        apt_install fastfetch
    fi
}

# ============================================================
# 3. AUDIO / BLUETOOTH
# ============================================================
setup_audio_bluetooth() {
    apt_install pipewire wireplumber pipewire-pulse pipewire-audio pipewire-alsa
    apt_install bluez

    # Blueman WITHOUT recommends to avoid pulling PulseAudio
    $SUDO apt-get install "${APT_OPTS[@]}" --no-install-recommends blueman

    # Safety check: ensure pipewire-audio is still present
    if ! dpkg -l pipewire-audio 2>/dev/null | grep -q '^ii'; then
        warn "pipewire-audio missing, reinstalling..."
        apt_install pipewire-audio
    fi

    $SUDO systemctl enable bluetooth.service || true
    $SUDO systemctl start bluetooth.service || true
}

# ============================================================
# 4. NODE.JS 24 LTS + PNPM
# ============================================================
install_node() {
    if ! command -v node >/dev/null 2>&1 || ! node --version | grep -q '^v24'; then
        curl -fsSL https://deb.nodesource.com/setup_24.x | $SUDO -E bash -
        apt_install nodejs
    fi
    $SUDO npm install -g pnpm
}

# ============================================================
# 5. ZED
# ============================================================
install_zed() {
    curl -f https://zed.dev/install.sh -o /tmp/zed-install.sh
    sh /tmp/zed-install.sh
    rm -f /tmp/zed-install.sh
}

# ============================================================
# 6. DBEAVER CE
# ============================================================
install_dbeaver() {
    $SUDO install -d /usr/share/keyrings
    curl -fsSL https://dbeaver.io/debs/dbeaver.gpg.key \
        | $SUDO gpg --dearmor -o /usr/share/keyrings/dbeaver.gpg.key
    echo "deb [signed-by=/usr/share/keyrings/dbeaver.gpg.key] https://dbeaver.io/debs/dbeaver-ce /" \
        | $SUDO tee /etc/apt/sources.list.d/dbeaver.list > /dev/null
    $SUDO apt-get update "${APT_OPTS[@]}"
    apt_install dbeaver-ce
}

# ============================================================
# 7. BRUNO (from GitHub releases .deb)
# ============================================================
install_bruno() {
    local url
    url=$(curl -fsSL "https://api.github.com/repos/usebruno/bruno/releases/latest" \
          | grep '"browser_download_url"' \
          | grep -E '(amd64|x86_64).*\.deb' \
          | head -1 \
          | cut -d '"' -f 4)
    if [ -z "$url" ]; then
        warn "Could not find Bruno .deb download URL"
        return 1
    fi
    curl -fsSL "$url" -o /tmp/bruno.deb
    apt_install /tmp/bruno.deb
    rm -f /tmp/bruno.deb
}

# ============================================================
# 8. LEGCORD (.deb from GitHub)
# ============================================================
install_legcord() {
    local url
    url=$(curl -fsSL "https://api.github.com/repos/Legcord/Legcord/releases/latest" \
          | grep '"browser_download_url"' \
          | grep -E 'amd64\.deb' \
          | head -1 \
          | cut -d '"' -f 4)
    if [ -z "$url" ]; then
        warn "Could not find Legcord .deb download URL"
        return 1
    fi
    curl -fsSL "$url" -o /tmp/legcord.deb
    apt_install /tmp/legcord.deb
    rm -f /tmp/legcord.deb
}

# ============================================================
# 9. OPENCODE
# ============================================================
install_opencode() {
    curl -fsSL https://raw.githubusercontent.com/opencode-ai/opencode/refs/heads/main/install \
        -o /tmp/opencode-install.sh
    bash /tmp/opencode-install.sh
    rm -f /tmp/opencode-install.sh
}

# ============================================================
# 10. STARSHIP
# ============================================================
install_starship() {
    curl -fsSL https://starship.rs/install.sh -o /tmp/starship-install.sh
    $SUDO sh /tmp/starship-install.sh -y
    rm -f /tmp/starship-install.sh
}

# ============================================================
# 11. FIREFOX HARDENING (arkenfox + Sync + Safe Browsing)
# ============================================================
setup_firefox() {
    local profile_dir
    profile_dir=$(find "$HOME/.mozilla/firefox" -maxdepth 1 -type d -name '*.default-release' 2>/dev/null | head -1)
    [ -z "$profile_dir" ] && profile_dir=$(find "$HOME/.mozilla/firefox" -maxdepth 1 -type d -name '*.default*' 2>/dev/null | head -1)

    if [ -z "$profile_dir" ]; then
        warn "Firefox profile not found, skipping hardening"
        return 1
    fi

    info "Applying arkenfox user.js to $profile_dir"
    curl -fsSL https://raw.githubusercontent.com/arkenfox/user.js/master/user.js \
        -o "$profile_dir/user.js"

    cat > "$profile_dir/user-overrides.js" <<'EOF'
// ===== User Overrides (applied after arkenfox) =====

// Enable Firefox Sync (bookmarks, passwords, etc.)
user_pref("identity.fxaccounts.enabled", true);
user_pref("services.sync.enabled", true);

// Keep Safe Browsing enabled for security
user_pref("browser.safebrowsing.malware.enabled", true);
user_pref("browser.safebrowsing.phishing.enabled", true);
user_pref("browser.safebrowsing.downloads.enabled", true);
user_pref("browser.safebrowsing.downloads.remote.enabled", true);
EOF

    # Append overrides so they win over the arkenfox defaults on first run
    cat "$profile_dir/user-overrides.js" >> "$profile_dir/user.js"
}

# ============================================================
# 12. ARABIC FONTCONFIG
# ============================================================
setup_arabic() {
    $SUDO tee /etc/fonts/conf.d/99-arabic.conf > /dev/null <<'EOF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "fonts.dtd">
<fontconfig>
  <match>
    <test name="lang" compare="contains">
      <string>ar</string>
    </test>
    <edit mode="prepend" name="family">
      <string>Noto Sans Arabic</string>
    </edit>
  </match>
</fontconfig>
EOF
    fc-cache -fv > /dev/null
}

# ============================================================
# 13. THEMING (Mint-Y GTK + Qt via Kvantum-Mint-Y)
# ============================================================
setup_theming() {
    apt_install qt6ct qt5ct kvantum qt6-style-kvantum qt5-style-kvantum

    # Try to clone Kvantum-Mint-Y
    local tmpdir
    tmpdir=$(mktemp -d)
    if git clone --depth=1 https://github.com/lnoxsian/Kvantum-Mint-Y.git "$tmpdir/kminty" 2>/dev/null; then
        mkdir -p "$HOME/.config/Kvantum"
        if cp -r "$tmpdir"/kminty/Mint-Y* "$HOME/.config/Kvantum/" 2>/dev/null; then
            ok "Kvantum-Mint-Y installed"
        else
            warn "Kvantum-Mint-Y theme folders not found in clone"
        fi
    else
        warn "Kvantum-Mint-Y clone failed; Qt apps will use default Kvantum theme"
    fi
    rm -rf "$tmpdir"

    # GTK settings
    gsettings set org.gnome.desktop.interface gtk-theme 'Mint-Y-Dark' || true
    gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' || true
    gsettings set org.gnome.desktop.interface cursor-theme 'Adwaita' || true

    mkdir -p "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"
    cat > "$HOME/.config/gtk-3.0/settings.ini" <<'EOF'
[Settings]
gtk-theme-name=Mint-Y-Dark
gtk-icon-theme-name=Papirus-Dark
gtk-cursor-theme-name=Adwaita
EOF
    cat > "$HOME/.config/gtk-4.0/settings.ini" <<'EOF'
[Settings]
gtk-theme-name=Mint-Y-Dark
gtk-icon-theme-name=Papirus-Dark
gtk-cursor-theme-name=Adwaita
EOF

    # Qt environment
    mkdir -p "$HOME/.config/environment.d"
    cat > "$HOME/.config/environment.d/10-qt.conf" <<'EOF'
QT_QPA_PLATFORMTHEME=qt6ct
QT_STYLE_OVERRIDE=kvantum
EOF

    mkdir -p "$HOME/.config/qt6ct" "$HOME/.config/qt5ct"
    cat > "$HOME/.config/qt6ct/qt6ct.conf" <<'EOF'
[Appearance]
style=kvantum
icon_theme=Papirus-Dark
EOF
    cat > "$HOME/.config/qt5ct/qt5ct.conf" <<'EOF'
[Appearance]
style=kvantum
icon_theme=Papirus-Dark
EOF

    if [ -d "$HOME/.config/Kvantum/Mint-Y-Dark" ]; then
        cat > "$HOME/.config/Kvantum/kvantum.conf" <<'EOF'
[General]
theme=Mint-Y-Dark
EOF
    fi

    # Flatpak overrides (only if flatpak is present)
    if command -v flatpak >/dev/null 2>&1; then
        flatpak override --user --filesystem="$HOME/.themes":ro 2>/dev/null || true
        flatpak override --user --filesystem="$HOME/.icons":ro 2>/dev/null || true
        flatpak override --user --env=GTK_THEME=Mint-Y-Dark 2>/dev/null || true
    fi
}

# ============================================================
# 14. DEFAULT APPLICATIONS
# ============================================================
setup_default_apps() {
    # Terminal
    $SUDO update-alternatives --set x-terminal-emulator /usr/bin/alacritty || true
    gsettings set org.cinnamon.desktop.default-applications.terminal exec 'alacritty' || true

    # Music: Strawberry
    xdg-mime default strawberry.desktop \
        audio/mpeg audio/flac audio/ogg audio/wav \
        audio/x-vorbis+ogg audio/x-wav audio/mp4 || true

    # Video: Celluloid
    xdg-mime default celluloid.desktop \
        video/mp4 video/x-matroska video/x-msvideo video/webm || true

    # PDF: Atril
    xdg-mime default atril.desktop application/pdf || true
}

# ============================================================
# 15. KEYBOARD SHORTCUTS
# ============================================================
setup_shortcuts() {
    # Close active window: Super+Q (keep Alt+F4 as fallback)
    gsettings set org.cinnamon.desktop.keybindings.wm close \
        "['<Alt>F4', '<Super>q']" || true

    # Ensure our custom keybindings are registered
    local list
    list=$(gsettings get org.cinnamon.desktop.keybindings custom-list 2>/dev/null || echo "[]")
    if ! echo "$list" | grep -q "'custom-terminal'"; then
        if [ "$list" = "[]" ] || [ "$list" = "@as []" ]; then
            gsettings set org.cinnamon.desktop.keybindings custom-list \
                "['custom-terminal', 'custom-music']" || true
        else
            local stripped="${list%]}"
            gsettings set org.cinnamon.desktop.keybindings custom-list \
                "${stripped}, 'custom-terminal', 'custom-music']" || true
        fi
    fi

    # Terminal: Super+Return
    local term_schema="org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom-terminal/"
    gsettings set "$term_schema" name    'Terminal'        || true
    gsettings set "$term_schema" command 'alacritty'       || true
    gsettings set "$term_schema" binding "['<Super>Return']" || true

    # Music: Super+M
    local music_schema="org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/custom-music/"
    gsettings set "$music_schema" name    'Strawberry'   || true
    gsettings set "$music_schema" command 'strawberry'   || true
    gsettings set "$music_schema" binding "['<Super>m']" || true
}

# ============================================================
# 16. FISH + STARSHIP INTEGRATION
# ============================================================
setup_fish() {
    local fish_path
    fish_path=$(command -v fish)
    if [ -z "$fish_path" ]; then
        warn "fish not installed"
        return 1
    fi

    if ! grep -qx "$fish_path" /etc/shells 2>/dev/null; then
        echo "$fish_path" | $SUDO tee -a /etc/shells > /dev/null
    fi
    chsh -s "$fish_path" || warn "Could not change default shell"

    mkdir -p "$HOME/.config/fish"
    if ! grep -q "starship init fish" "$HOME/.config/fish/config.fish" 2>/dev/null; then
        echo 'starship init fish | source' >> "$HOME/.config/fish/config.fish"
    fi
}

# ============================================================
# 17. GIT CONFIG (interactive — the ONLY prompt)
# ============================================================
setup_git() {
    local current_name current_email
    current_name=$(git config --global user.name 2>/dev/null || true)
    current_email=$(git config --global user.email 2>/dev/null || true)

    if [ -z "$current_name" ]; then
        read -rp "Git user.name:  " git_name < /dev/tty
        git config --global user.name "$git_name"
    fi
    if [ -z "$current_email" ]; then
        read -rp "Git user.email: " git_email < /dev/tty
        git config --global user.email "$git_email"
    fi

    git config --global init.defaultBranch main || true
    git config --global pull.rebase false || true
}

# ============================================================
# MAIN
# ============================================================
main() {
    info "=========================================="
    info " Linux Mint 27 Cinnamon — Automated Setup"
    info "=========================================="

    if [ -f /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        info "Detected: ${PRETTY_NAME:-Unknown}"
        if ! echo "${ID:-}" | grep -qi mint; then
            warn "Not Linux Mint (ID=${ID:-unknown}). Continuing anyway."
        fi
    fi

    # Validate sudo up front
    if ! $SUDO -v; then
        error "sudo authentication failed"
        exit 1
    fi

    run_step "Debloat"                debloat
    run_step "Update + Core packages" update_and_install_core
    run_step "Audio / Bluetooth"      setup_audio_bluetooth
    run_step "Node.js LTS + pnpm"     install_node
    run_step "Zed"                    install_zed
    run_step "DBeaver CE"             install_dbeaver
    run_step "Bruno"                  install_bruno
    run_step "Legcord"                install_legcord
    run_step "opencode"               install_opencode
    run_step "Starship"               install_starship
    run_step "Firefox hardening"      setup_firefox
    run_step "Arabic fontconfig"      setup_arabic
    run_step "Theming (Mint-Y + Qt)"  setup_theming
    run_step "Default applications"   setup_default_apps
    run_step "Keyboard shortcuts"     setup_shortcuts
    run_step "Fish shell + Starship"  setup_fish

    info "Configuring Git (interactive)..."
    setup_git || warn "Git config interrupted"

    echo ""
    info "=========================================="
    info " Summary"
    info "=========================================="
    echo -e "${GREEN}Succeeded (${#SUCCEEDED[@]}):${NC}"
    for s in "${SUCCEEDED[@]}"; do echo "  ✓ $s"; done
    if [ "${#FAILED[@]}" -gt 0 ]; then
        echo -e "${YELLOW}Failed (${#FAILED[@]}):${NC}"
        for f in "${FAILED[@]}"; do echo "  ✗ $f"; done
    fi

    echo ""
    info "Log file: $LOG_FILE"
    info "Please reboot (or log out and back in) for PipeWire,"
    info "Bluetooth, theming, and Firefox changes to take effect."
}

main "$@"
