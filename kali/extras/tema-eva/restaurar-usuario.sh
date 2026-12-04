#!/usr/bin/env bash
# Deshace el tema Eva-Comando a nivel de usuario: vuelve al estado que guardó
# aplicar-usuario.sh la primera vez que se corrió. No toca login, GRUB ni arranque:
# para eso está restaurar-sistema.sh.
#   bash kali/extras/tema-eva/restaurar-usuario.sh
set -u
R="$HOME/.local/share/eva-comando/respaldo-original"
[[ -s $R/dconf-completo.ini ]] || { echo "No encuentro el respaldo en $R"; exit 1; }

# ---------- Ajustes de GNOME ----------
# Primero se borran las claves que el tema fija, por si antes no tenían valor propio;
# después se carga el respaldo completo.
CLAVES=(
  /org/gnome/desktop/background/picture-uri /org/gnome/desktop/background/picture-uri-dark
  /org/gnome/desktop/background/picture-options /org/gnome/desktop/background/primary-color
  /org/gnome/desktop/screensaver/picture-uri /org/gnome/desktop/screensaver/primary-color
  /org/gnome/shell/extensions/user-theme/name
  /org/gnome/desktop/interface/color-scheme /org/gnome/desktop/interface/accent-color
  /org/gnome/desktop/interface/gtk-theme /org/gnome/desktop/interface/icon-theme
  /org/gnome/shell/extensions/blur-my-shell/panel/blur
  /org/gnome/shell/extensions/blur-my-shell/dash-to-dock/blur
  /org/gnome/shell/extensions/blur-my-shell/popup/blur
)
for c in "${CLAVES[@]}"; do dconf reset "$c"; done
dconf reset -f /org/gnome/shell/extensions/dash-to-dock/
dconf reset -f /org/gnome/shell/extensions/arcmenu/
dconf load / < "$R/dconf-completo.ini" && echo "GNOME: tema, fondo, dock, íconos y extensiones restaurados"

# ---------- Extensión de la barra ----------
gnome-extensions disable eva-comando@blue-team.example 2>/dev/null
rm -rf "$HOME/.local/share/gnome-shell/extensions/eva-comando@blue-team.example"

# ---------- Archivos ----------
if [[ -d $R/home ]]; then
  (cd "$R/home" && find . -type f -print0) | while IFS= read -r -d '' f; do
    f="${f#./}"
    mkdir -p "$HOME/$(dirname "$f")" && cp -p "$R/home/$f" "$HOME/$f" && echo "restaurado ~/$f"
  done
fi
if [[ -f $R/no-existian.txt ]]; then
  while IFS= read -r f; do [[ -n $f ]] && rm -f -- "$HOME/$f"; done < "$R/no-existian.txt"
fi
rm -rf "$HOME/.themes/Eva-Comando" "$HOME/.local/share/backgrounds/eva" "$HOME/.config/btop/themes/eva-comando.theme"

pkill -USR1 -x kitty 2>/dev/null; tmux source-file "$HOME/.config/tmux/tmux.conf" 2>/dev/null
echo "Listo. Cerrá sesión y volvé a entrar para que todo quede como antes."
echo "El respaldo sigue en $R; borralo si querés que la próxima instalación guarde uno nuevo."
