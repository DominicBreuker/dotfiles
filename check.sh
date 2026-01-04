#!/usr/bin/env bash
set -euo pipefail

echo "[~] Running dependency check..."

MISSING=0

check_bin() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "[-] Missing: $1"
    MISSING=1
  fi
}

# Binaries
check_bin go
check_bin node
check_bin npm
check_bin pyenv
check_bin rg
check_bin tmux
check_bin hostname
check_bin fzf
check_bin rg
check_bin bat
check_bin eza
check_bin dust
check_bin gpg
check_bin pass
check_bin pbcopy || check_bin wl-copy || check_bin xclip || check_bin xsel

# Python linters/formatters
check_bin black
check_bin pylint
check_bin bandit
check_bin prospector

# JavaScript linters/formatters
check_bin eslint
check_bin prettier

# npm-based LSPs
check_bin pyright

# Go LSP
check_bin gopls

# Neovim-specific command
check_bin nvim

echo
if [ "$MISSING" -eq 0 ]; then
  echo "[✓] All required tools found."
else
  echo "[!] Some tools are missing. Please install the above before using full Neovim functionality."
fi

