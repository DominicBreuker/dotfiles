# Append to history (zsh-compatible fallback)
setopt append_history 2>/dev/null || true

# Platform detection
OS="$(uname -s | tr '[:upper:]' '[:lower:]')"

# Extend PATH
if [[ "$OS" == "darwin" ]]; then
  HOMEBREW_PREFIX="$(brew --prefix openssh 2>/dev/null || echo '')"
  [[ -n "$HOMEBREW_PREFIX" ]] && export PATH="$HOMEBREW_PREFIX/bin:$PATH"
fi

export PATH=$HOME/go/bin:$PATH
export PATH=/usr/local/bin:$PATH

# Editor
export EDITOR='nvim'
export VISUAL='nvim'

# Aliases
alias vim='nvim'
alias ll='ls -lah'
alias cat='bat'
alias ls='eza'
alias du='dust'

# macOS: remap CAPS to Home for tmux prefix
if [[ "$OSTYPE" == "darwin"* ]]; then
  command -v hidutil >/dev/null && \
    hidutil property --set '{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x70000004A}]}' >/dev/null
fi

# Random password generators
random-password() {
  local n="${1:-20}"
  LC_ALL=C tr -dc '[:alnum:]' < /dev/urandom | fold -w "$n" | head -n1
}

random-password-complex() {
  local n="${1:-20}"
  LC_ALL=C tr -dc 'a-zA-Z0-9#$%&()+,-./:;<=>?@^_`{|}~[]*' < /dev/urandom | fold -w "$n" | head -n1
}

# Git: delete all merged branches (except main/master)
git-delete-merged-branches() {
  git branch --merged | grep -vE '^\*|main|master' | xargs -r git branch -D
}

# Grep helpers using ripgrep
alias grep-ips="rg -o '(([0-9]{1,3}\.){3}[0-9]{1,3}(/([0-9]{1,2}))?)'"
alias grep-ips-strict="rg -o -r '\$2' '(?-u)(^|[^0-9])((?:(?:25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(?:25[0-5]|2[0-4]\d|1?\d?\d)(?:/(?:3[0-2]|[12]?\d))?)([^0-9]|$)'"
# alias grep-urls="rg -o '(http|https)://[a-zA-Z0-9./?=_-]*'"
alias grep-urls='rg -o "https?://(?:[A-Za-z0-9._~!$&()*+,;=:%-]+@)?(?:\[[A-Fa-f0-9:.]+\]|(?:[A-Za-z0-9\p{L}\p{N}-]{1,63}\.)+[A-Za-z\p{L}]{2,63}|localhost|(?:\d{1,3}\.){3}\d{1,3})(?::\d{1,5})?(?:/[A-Za-z0-9._~!$&()*+,;=:@%/-]*)?(?:\?[A-Za-z0-9._~!$&()*+,;=:@%/?-]*)?(?:#[A-Za-z0-9._~!$&()*+,;=:@%/?-]*)?"'

alias grep-domains="rg -o '(([a-zA-Z](-?[a-zA-Z0-9])*)\.)+[a-zA-Z]{2,}'"
alias grep-emails="rg -o '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,6}'"

alias grep-aws-key="rg -o 'AKIA[0-9A-Z]{16}'"
alias grep-secrets-aws="rg -o '\\b[A-Za-z0-9/+=]{40}\\b' | grep '[0-9]+'"
alias grep-secrets-private-key="rg '\\-\\-\\-\\-\\-BEGIN (EC|RSA|DSA|OPENSSH|PGP) PRIVATE KEY'"

# Sorting helpers
alias sort-ips='sort -u -t . -k 1,1n -k 2,2n -k 3,3n -k 4,4n'
alias sort-domains='rev | sort -u | rev'
alias histogram='sort | uniq -c | sort'

# Port scanning
if [[ "$OS" == "darwin" ]]; then
  alias netstat-ports="netstat -anvp tcp | awk 'NR<3 || /LISTEN/'"
else
  alias netstat-ports="ss -tuln"
fi
alias lsof-ports="sudo lsof -PiTCP -sTCP:LISTEN"

# FZF clipboard integration (macOS)
if command -v pbcopy >/dev/null; then
  export FZF_DEFAULT_OPTS='--bind "ctrl-y:execute-silent(printf {} | cut -f 2- | pbcopy)"'
elif command -v wl-copy >/dev/null; then
  export FZF_DEFAULT_OPTS='--bind "ctrl-y:execute-silent(printf {} | cut -f 2- | wl-copy)"'
elif command -v xclip >/dev/null; then
  export FZF_DEFAULT_OPTS='--bind "ctrl-y:execute-silent(printf {} | cut -f 2- | xclip -selection clipboard)"'
elif command -v xsel >/dev/null; then
  export FZF_DEFAULT_OPTS='--bind "ctrl-y:execute-silent(printf {} | cut -f 2- | xsel --clipboard --input)"'
fi

# fzf open files
fe() {
  local files
  IFS=$'\n' read -rd '' -a files < <(fzf-tmux --query="$1" --multi --select-1 --exit-0 && printf '\0')
  [[ -n "${files[*]}" ]] && "${EDITOR:-vim}" "${files[@]}"
}

# fzf change dir
fd() {
  local dir
  dir=$(find "${1:-.}" -type d 2>/dev/null | fzf +m) && cd "$dir"
}

# Source from pass (generic), then:
# alias source-my-api-key='_source-from-pass tokens/api-key API_KEY_ENV_VAR'
_source-from-pass() {
  local secret_name="${1:-secret}"
  local env_name="${2:-MY_SECRET_ENV_VAR}"
  echo "[+] Loading secret '$secret_name' into '$env_name'"
  IFS= read -r "$env_name" <<EOF
$(pass show "$secret_name" | head -n 1)
EOF
  export "$env_name"
  echo "[+] Exported '$env_name'"
}

# File encryption helpers
encrypt-file() {
  local infile="${1}"
  local recipient="${2:-you@example.com}"
  [[ -z "$infile" ]] && echo "[!] Specify a file to encrypt" && return 1
  echo "[+] Encrypting $infile for $recipient"
  gpg --encrypt --recipient "$recipient" --no-throw-keyids "$infile"
}

decrypt-file() {
  local infile="${1}"
  [[ -z "$infile" ]] && echo "[!] Specify a file to decrypt" && return 1
  [[ "$infile" != *.gpg && "$infile" != *.asc ]] && echo "[!] File must end in .gpg or .asc" && return 1
  local outfile="${infile%.gpg}"
  outfile="${outfile%.asc}"
  echo "[+] Decrypting $infile to $outfile"
  gpg --output "$outfile" --decrypt "$infile"
}

# WHOIS for AS number
routes-asn-whois() {
  whois -h whois.radb.net -- "-i origin AS$1" | grep 'route:'
}
