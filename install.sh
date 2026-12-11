#!/usr/bin/env bash
# name v1.0.0 - Auto OS-Detecting Installer
# Owner: https://github.com/Prekarshamaxx123

set -euo pipefail

VERSION="1.0.0"
OWNER_URL="https://github.com/Prekarshamaxx123"
TOOL_NAME="name"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

info()  { echo -e "${CYAN}[INFO]${NC} $*"; }
ok()    { echo -e "${GREEN}[OK]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
err()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

echo -e "${BOLD}${CYAN}"
echo "============================================"
echo "  name v${VERSION} - System Tool Finder"
echo "  Owner: ${OWNER_URL}"
echo "============================================"
echo -e "${NC}"

# 1. Detect OS & Package Manager
OS_TYPE="$(uname -s)"
DISTRO="unknown"
PKG_MGR="none"

if [[ "$OS_TYPE" == "Darwin" ]]; then
    DISTRO="macos"
    if command -v brew >/dev/null 2>&1; then
        PKG_MGR="brew"
    fi
elif [[ "$OS_TYPE" == "Linux" ]]; then
    if [[ -f /etc/os-release ]]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        DISTRO="${ID:-linux}"
        ID_LIKE_VAL="${ID_LIKE:-}"
    fi

    if command -v pacman >/dev/null 2>&1 || [[ "$DISTRO" =~ ^(arch|omarchy|manjaro|endeavouros|blackarch)$ ]] || [[ "${ID_LIKE_VAL:-}" == *"arch"* ]]; then
        PKG_MGR="pacman"
    elif command -v apt-get >/dev/null 2>&1 || [[ "$DISTRO" =~ ^(debian|ubuntu|kali|parrot|linuxmint|pop)$ ]] || [[ "${ID_LIKE_VAL:-}" == *"debian"* ]]; then
        PKG_MGR="apt"
    elif command -v dnf >/dev/null 2>&1; then
        PKG_MGR="dnf"
    elif command -v yum >/dev/null 2>&1; then
        PKG_MGR="yum"
    elif command -v zypper >/dev/null 2>&1; then
        PKG_MGR="zypper"
    elif command -v apk >/dev/null 2>&1; then
        PKG_MGR="apk"
    fi
else
    err "Unsupported OS: $OS_TYPE"
    exit 1
fi

info "Detected OS: ${BOLD}${DISTRO}${NC} (Package Manager: ${BOLD}${PKG_MGR}${NC})"

# 2. Helper to run with sudo when needed
run_priv() {
    if [[ "$(id -u)" -eq 0 ]]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        warn "sudo not found; cannot install system packages automatically: $*"
        return 1
    fi
}

# 3. Auto-install required & helpful tools (python3, apropos/man-db, fzf)
install_pkg() {
    local pkg="$1"
    case "$PKG_MGR" in
        pacman) run_priv pacman -S --noconfirm --needed "$pkg" ;;
        apt)    run_priv apt-get update -qq && run_priv apt-get install -y -qq "$pkg" ;;
        dnf)    run_priv dnf install -y -q "$pkg" ;;
        yum)    run_priv yum install -y -q "$pkg" ;;
        zypper) run_priv zypper install -y "$pkg" ;;
        apk)    run_priv apk add --no-cache "$pkg" ;;
        brew)   brew install "$pkg" ;;
        *)      return 1 ;;
    esac
}

if ! command -v python3 >/dev/null 2>&1; then
    info "python3 not found. Installing python3..."
    case "$PKG_MGR" in
        pacman) install_pkg python ;;
        *)      install_pkg python3 ;;
    esac
else
    ok "python3 is already installed ($(python3 --version 2>&1))."
fi

if ! command -v apropos >/dev/null 2>&1; then
    info "apropos (man-db) not found. Installing man-db..."
    case "$PKG_MGR" in
        pacman|apt|dnf|yum|zypper) install_pkg man-db || warn "Could not install man-db (optional)." ;;
        apk) install_pkg mandoc || warn "Could not install mandoc (optional)." ;;
        *) warn "Skipping man-db install." ;;
    esac
else
    ok "apropos is available."
fi

if ! command -v fzf >/dev/null 2>&1; then
    info "fzf not found (used for -i interactive mode). Installing fzf..."
    install_pkg fzf || warn "Could not install fzf (optional, -i mode disabled)."
else
    ok "fzf is available."
fi

# 4. Install the 'name' executable
RAW_URL="https://raw.githubusercontent.com/Prekarshamaxx123/LocalToolFinder/main/${TOOL_NAME}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || pwd)"
SOURCE_BIN="${SCRIPT_DIR}/${TOOL_NAME}"
TMP_BIN=""

if [[ ! -f "$SOURCE_BIN" ]]; then
    info "Downloading '${TOOL_NAME}' from GitHub..."
    TMP_BIN="$(mktemp)"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$RAW_URL" -o "$TMP_BIN"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$TMP_BIN" "$RAW_URL"
    else
        err "Neither curl nor wget found to download '${TOOL_NAME}'."
        rm -f "$TMP_BIN"
        exit 1
    fi
    SOURCE_BIN="$TMP_BIN"
fi

if [[ "$(id -u)" -eq 0 ]]; then
    INSTALL_DIR="/usr/local/bin"
else
    INSTALL_DIR="${HOME}/.local/bin"
fi

mkdir -p "$INSTALL_DIR"
cp "$SOURCE_BIN" "${INSTALL_DIR}/${TOOL_NAME}"
chmod 755 "${INSTALL_DIR}/${TOOL_NAME}"
[[ -n "$TMP_BIN" ]] && rm -f "$TMP_BIN"
ok "Installed '${TOOL_NAME}' to ${INSTALL_DIR}/${TOOL_NAME}"

# 5. Add INSTALL_DIR to user shell PATH if not already configured
add_to_shell_rc() {
    local rc_file="$1"
    local export_line="$2"
    if [[ -f "$rc_file" ]] || [[ "$rc_file" == "$3" ]]; then
        mkdir -p "$(dirname "$rc_file")"
        touch "$rc_file"
        if ! grep -Fq "$INSTALL_DIR" "$rc_file"; then
            {
                echo ""
                echo "# Added by name v${VERSION} (${OWNER_URL})"
                echo "$export_line"
            } >> "$rc_file"
            ok "Added ${INSTALL_DIR} to ${rc_file}"
        else
            ok "${INSTALL_DIR} already configured in ${rc_file}"
        fi
    fi
}

if [[ "$INSTALL_DIR" == "${HOME}/.local/bin" ]]; then
    USER_SHELL="$(basename "${SHELL:-bash}")"
    EXPORT_POSIX='export PATH="$HOME/.local/bin:$PATH"'

    case "$USER_SHELL" in
        zsh)
            add_to_shell_rc "${HOME}/.zshrc" "$EXPORT_POSIX" "${HOME}/.zshrc"
            ;;
        bash)
            add_to_shell_rc "${HOME}/.bashrc" "$EXPORT_POSIX" "${HOME}/.bashrc"
            ;;
        fish)
            add_to_shell_rc "${HOME}/.config/fish/config.fish" 'fish_add_path "$HOME/.local/bin"' "${HOME}/.config/fish/config.fish"
            ;;
        *)
            add_to_shell_rc "${HOME}/.profile" "$EXPORT_POSIX" "${HOME}/.profile"
            ;;
    esac
fi

echo ""
ok "Installation complete!"
echo -e "Try running: ${BOLD}${GREEN}name xss${NC}  or  ${BOLD}${GREEN}name --help${NC}"
if [[ ":$PATH:" != *":${INSTALL_DIR}:"* ]]; then
    warn "Restart your terminal or run: source ~/.${USER_SHELL:-bashrc}rc"
fi
