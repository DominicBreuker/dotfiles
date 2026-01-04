#!/usr/bin/env bash
set -euo pipefail

eval "$(pyenv init -)"  # <-- Move this to the top

### bash
echo "[+] Linking bash_profile"
ln -sf "$HOME/dotfiles/shell/.bash_profile" "$HOME/.bash_profile"

### tmux
echo "[+] Linking tmux.conf"
ln -sf "$HOME/dotfiles/tmux/tmux.conf" "$HOME/.tmux.conf"

### python for nvim
PYTHON_VERSION="3.13.3"
VENV_NAME="nvim"

echo "[+] Ensuring pyenv is installed..."
if ! command -v pyenv >/dev/null; then
  echo "[-] pyenv not found. Please install pyenv manually." >&2
  exit 1
fi

echo "[+] Installing Python $PYTHON_VERSION via pyenv (if missing)..."
if ! pyenv versions --bare | grep -qx "$PYTHON_VERSION"; then
  pyenv install --skip-existing "$PYTHON_VERSION"
fi

echo "[+] Creating virtualenv $VENV_NAME (if missing)..."
if ! pyenv virtualenvs --bare | grep -qx "$VENV_NAME"; then
  pyenv virtualenv "$PYTHON_VERSION" "$VENV_NAME"
fi

echo "[+] Activating virtualenv and installing pynvim..."
pyenv activate "$VENV_NAME"
pip install --upgrade pip pynvim

PYTHON_PATH="$(pyenv which python)"
LUA_CONFIG_PATH="$HOME/dotfiles/nvim/init.lua"

echo "[+] Ensuring python3_host_prog is set in init.lua..."
if ! grep -q "python3_host_prog" "$LUA_CONFIG_PATH"; then
  echo "vim.g.python3_host_prog = \"$PYTHON_PATH\"" >> "$LUA_CONFIG_PATH"
  echo "[+] Added python3_host_prog to init.lua"
else
  echo "[✓] python3_host_prog already set"
fi

echo "[✓] Python environment setup complete."

### nvim setup
echo "[+] Running Lazy plugin installation"
nvim --headless "+Lazy! install" +qa

echo "[+] Running vim-go post-install (GoUpdateBinaries)"
nvim --headless -c "autocmd User VimGoReady GoUpdateBinaries" -c "e main.go" -c "qa"

echo "[+] Updating Treesitter parsers"
nvim --headless -c "TSUpdateSync" -c "qa"

echo "[+] Updating remote plugins (e.g. semshi)"
nvim --headless -c "UpdateRemotePlugins" -c "qa"

