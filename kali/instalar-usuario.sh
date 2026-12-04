#!/usr/bin/env bash
# =============================================================================
#  Instala lo que vive en tu carpeta personal. No necesita root.
#
#    bash kali/instalar-usuario.sh                    instala
#    bash kali/instalar-usuario.sh --sin-escritorio   solo los comandos bt-* y la sesión `blue`
#    bash kali/instalar-usuario.sh --restaurar <carpeta-de-respaldo>   deshace una instalación
#
#  Qué instala:
#    - los comandos bt-*             en  $BT_HOME/shell/blue-team.zsh  (por defecto ~/blue-team)
#    - las sesiones `blue` y `dev`   en  ~/.local/bin
#    - kitty, tmux, starship, lazygit y los atajos de zsh   en  ~/.config
#    - dos líneas al final de ~/.zshrc para cargar todo
#    - una ficha de alcance (ALCANCE.md) en $BT_HOME, si no hay una
#
#  Antes de pisar un archivo guarda el anterior en $BT_HOME/setup/respaldo-<fecha>/
# =============================================================================
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BT_HOME="${BT_HOME:-$HOME/blue-team}"
ok() { printf '\e[32m[ok]\e[0m %s\n' "$*"; }

# ---------- Deshacer ---------------------------------------------------------
if [[ ${1:-} == --restaurar ]]; then
  R="${2:-}"
  [[ -n $R && -d $R ]] || { echo "Indicá la carpeta de respaldo: --restaurar $BT_HOME/setup/respaldo-<fecha>"; exit 1; }
  if [[ -f $R/nuevos.txt ]]; then
    while IFS= read -r f; do [[ -n $f ]] && rm -f -- "$f"; done < "$R/nuevos.txt"
  fi
  if [[ -d $R/raiz ]]; then
    (cd "$R/raiz" && find . -type f -print0) | while IFS= read -r -d '' f; do
      install -D -m "$(stat -c %a "$R/raiz/$f")" "$R/raiz/$f" "/${f#./}"
    done
  fi
  ok "Restaurado desde $R. Abrí una terminal nueva."
  exit 0
fi

ESCRITORIO=1
case "${1:-}" in
  --sin-escritorio) ESCRITORIO=0 ;;
  -h|--help) sed -n '2,16p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
  "") ;;
  *) echo "Opción desconocida: $1 (probá con --help)"; exit 2 ;;
esac

RESPALDO="$BT_HOME/setup/respaldo-$(date +%F-%H%M%S)"
mkdir -p "$RESPALDO"

# Guarda lo que hubiera en el destino (o anota que el archivo es nuevo).
respaldar() {  # respaldar <destino>
  if [[ -e $1 ]]; then install -D -m "$(stat -c %a "$1")" "$1" "$RESPALDO/raiz$1"
  else printf '%s\n' "$1" >> "$RESPALDO/nuevos.txt"; fi
}
# Copia un archivo del repositorio a su destino, salvo que ya sea idéntico.
poner() {  # poner <origen> <destino> [permisos]
  cmp -s "$1" "$2" 2>/dev/null && return 0
  respaldar "$2"
  install -D -m "${3:-644}" "$1" "$2"
}

# ---------- Comandos bt-* y sesión blue --------------------------------------
mkdir -p "$BT_HOME"/{shell,redes,host,informes,setup}
poner "$REPO/blue-team/herramientas/blue-team.zsh" "$BT_HOME/shell/blue-team.zsh"
poner "$REPO/kali/sesiones/blue" "$HOME/.local/bin/blue" 755
[[ -e $BT_HOME/ALCANCE.md ]] || poner "$REPO/kali/plantillas/ALCANCE.md" "$BT_HOME/ALCANCE.md"
ok "Comandos bt-* en $BT_HOME/shell y sesión blue en ~/.local/bin"

# ---------- Terminal, prompt y sesión dev ------------------------------------
if [[ $ESCRITORIO -eq 1 ]]; then
  D="$REPO/kali/dotfiles"
  poner "$D/kitty/kitty.conf"     "$HOME/.config/kitty/kitty.conf"
  poner "$D/tmux/tmux.conf"       "$HOME/.config/tmux/tmux.conf"
  poner "$D/starship.toml"        "$HOME/.config/starship.toml"
  poner "$D/lazygit/config.yml"   "$HOME/.config/lazygit/config.yml"
  poner "$D/zsh/escritorio.zsh"   "$HOME/.config/zsh/escritorio.zsh"
  poner "$REPO/kali/sesiones/dev" "$HOME/.local/bin/dev" 755
  ok "kitty, tmux, starship, lazygit, atajos de zsh y sesión dev"
fi

# ---------- ~/.zshrc ---------------------------------------------------------
Z="$HOME/.zshrc"
agregar_a_zshrc() {  # agregar_a_zshrc <marca> <comentario> <línea>
  grep -qF -- "$1" "$Z" 2>/dev/null && return 0
  [[ -n ${ZSHRC_RESPALDADO:-} ]] || { respaldar "$Z"; ZSHRC_RESPALDADO=1; }
  printf '\n# %s\n%s\n' "$2" "$3" >> "$Z"
}
# shellcheck disable=SC2016  # las variables tienen que quedar sin expandir en ~/.zshrc
{
  agregar_a_zshrc 'shell/blue-team.zsh' 'Blue team: comandos bt-* (ayuda: bt-ayuda)' \
    '[ -f "${BT_HOME:-$HOME/blue-team}/shell/blue-team.zsh" ] && . "${BT_HOME:-$HOME/blue-team}/shell/blue-team.zsh"'
  if [[ $ESCRITORIO -eq 1 ]]; then
    agregar_a_zshrc '.config/zsh/escritorio.zsh' 'Prompt, colores y atajos de desarrollo' \
      '[ -f "$HOME/.config/zsh/escritorio.zsh" ] && . "$HOME/.config/zsh/escritorio.zsh"'
  fi
}
ok "El archivo .zshrc carga los comandos"

# Si no hubo nada que respaldar ni archivos nuevos, la carpeta de respaldo sobra
rmdir "$RESPALDO" 2>/dev/null && echo "No hubo cambios: ya estaba todo instalado." && exit 0

case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "Nota: agregá ~/.local/bin a tu PATH para usar \`blue\` y \`dev\`." ;; esac
echo "Para deshacer esta instalación:  bash kali/instalar-usuario.sh --restaurar $RESPALDO"
