#!/usr/bin/env bash
set -euo pipefail

# ==========================================================
# tmux-nvim setup script
# ==========================================================
# Usage:
#   ./setup.sh               Full install (brew deps + config)
#   ./setup.sh --config-only Skip dependency installation

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${SCRIPT_DIR}/config"
BACKUP_SUFFIX=".backup.$(date +%Y%m%d_%H%M%S)"

CONFIG_ONLY=false
if [[ "${1:-}" == "--config-only" ]]; then
  CONFIG_ONLY=true
fi

# ----------------------------------------------------------
# Helpers
# ----------------------------------------------------------
info()  { printf "\033[1;34m[INFO]\033[0m  %s\n" "$1"; }
ok()    { printf "\033[1;32m[OK]\033[0m    %s\n" "$1"; }
warn()  { printf "\033[1;33m[WARN]\033[0m  %s\n" "$1"; }
error() { printf "\033[1;31m[ERROR]\033[0m %s\n" "$1"; exit 1; }

backup_and_link() {
  local src="$1"
  local dest="$2"

  if [[ -e "$dest" || -L "$dest" ]]; then
    # Skip if already linked to the correct target
    if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
      ok "Already linked: $dest"
      return
    fi
    warn "Backing up existing $dest → ${dest}${BACKUP_SUFFIX}"
    mv "$dest" "${dest}${BACKUP_SUFFIX}"
  fi

  # Ensure parent directory exists
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  ok "Linked: $dest → $src"
}

# ----------------------------------------------------------
# 1. Install dependencies via Homebrew
# ----------------------------------------------------------
if [[ "$CONFIG_ONLY" == false ]]; then
  info "Installing dependencies..."

  if ! command -v brew &>/dev/null; then
    error "Homebrew is not installed. Install it first: https://brew.sh"
  fi

  BREW_PACKAGES=(
    neovim
    tmux
    fzf
    fd
    ripgrep
  )

  for pkg in "${BREW_PACKAGES[@]}"; do
    if brew list "$pkg" &>/dev/null; then
      ok "Already installed: $pkg"
    else
      info "Installing $pkg..."
      brew install "$pkg"
      ok "Installed: $pkg"
    fi
  done

  # Ghostty (cask)
  if brew list --cask ghostty &>/dev/null; then
    ok "Already installed: ghostty"
  else
    info "Installing ghostty..."
    brew install --cask ghostty
    ok "Installed: ghostty"
  fi
else
  info "Skipping dependency installation (--config-only)"
fi

# ----------------------------------------------------------
# 2. Link configuration files
# ----------------------------------------------------------
info "Linking configuration files..."

# Neovim: ~/.config/nvim → config/nvim
backup_and_link "${CONFIG_DIR}/nvim" "${HOME}/.config/nvim"

# tmux: ~/.tmux.conf → config/tmux/tmux.conf
backup_and_link "${CONFIG_DIR}/tmux/tmux.conf" "${HOME}/.tmux.conf"

# Ghostty: ~/Library/Application Support/com.mitchellh.ghostty/config
GHOSTTY_DIR="${HOME}/Library/Application Support/com.mitchellh.ghostty"
backup_and_link "${CONFIG_DIR}/ghostty/config" "${GHOSTTY_DIR}/config"

# ----------------------------------------------------------
# 3. Install IDE launcher
# ----------------------------------------------------------
info "Installing IDE launcher..."

BIN_DIR="${HOME}/.local/bin"
mkdir -p "$BIN_DIR"
backup_and_link "${SCRIPT_DIR}/bin/ide" "${BIN_DIR}/ide"

# Add ~/.local/bin to PATH if not already there
SHELL_RC=""
if [[ -n "${ZSH_VERSION:-}" ]] || [[ "$SHELL" == */zsh ]]; then
  SHELL_RC="${HOME}/.zshrc"
elif [[ -n "${BASH_VERSION:-}" ]] || [[ "$SHELL" == */bash ]]; then
  SHELL_RC="${HOME}/.bashrc"
fi

if [[ -n "$SHELL_RC" ]]; then
  if ! grep -q '\.local/bin' "$SHELL_RC" 2>/dev/null; then
    echo '' >> "$SHELL_RC"
    echo '# tmux-nvim IDE launcher' >> "$SHELL_RC"
    echo 'export PATH="${HOME}/.local/bin:${PATH}"' >> "$SHELL_RC"
    ok "Added ~/.local/bin to PATH in $SHELL_RC"
  else
    ok "PATH already includes ~/.local/bin"
  fi
fi

# ----------------------------------------------------------
# 4. Summary
# ----------------------------------------------------------
echo ""
info "Setup complete!"
echo ""
echo "  Neovim config  → ~/.config/nvim"
echo "  tmux config    → ~/.tmux.conf"
echo "  Ghostty config → ~/Library/Application Support/com.mitchellh.ghostty/config"
echo "  IDE launcher   → ~/.local/bin/ide"
echo ""
echo "  Start the IDE:  ide [directory]"
echo "  Or open a new shell and run:  ide"
echo ""
