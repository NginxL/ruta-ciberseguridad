# =============================================================================
#  Aspecto y comodidad del shell (prompt, colores, git). Se carga desde ~/.zshrc
#  Sesiones de trabajo:  dev [proyecto]   ·   blue        (ver: dev -h, blue -h)
# =============================================================================

# --- Paleta Eva-Comando para las herramientas de terminal --------------------
export BAT_THEME="ansi"            # bat y delta usan los colores del terminal
export FZF_DEFAULT_OPTS="--height=50% --reverse --border=rounded --info=inline \
--color=bg+:#4a2a10,bg:#0a0907,spinner:#c586ff,hl:#ff7a1a,fg:#d9cbb8,header:#ff7a1a \
--color=info:#ffb000,pointer:#ffb000,marker:#8dfc7b,fg+:#f3e9dc,prompt:#c586ff,hl+:#ff7a1a,border:#4a3a28"
(( $+commands[fdfind] )) && export FZF_DEFAULT_COMMAND='fdfind --type f --hidden --exclude .git --exclude node_modules'

# --- Prompt ------------------------------------------------------------------
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
  RPROMPT=''
  bindkey '^P' up-line-or-history    # el .zshrc de Kali usa Ctrl+P para cambiar su prompt
fi

# --- Git ---------------------------------------------------------------------
(( $+commands[lazygit] )) && alias lg='lazygit'
alias gst='git status -sb'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --graph --decorate --date=relative --format="%C(auto)%h %C(blue)%ad%C(auto)%d %s %C(dim)%an" -25'

# --- kitty -------------------------------------------------------------------
if [[ $TERM == xterm-kitty ]]; then
  alias icat='kitty +kitten icat'              # ver imágenes en la terminal
  alias ssh='kitty +kitten ssh'                # lleva el terminfo al equipo remoto
fi

# --- Varios ------------------------------------------------------------------
alias puertos='ss -tulnp'
alias ip4='ip -4 -br addr'
mkcd() { mkdir -p "$1" && cd "$1" }
