#!/usr/bin/env bash
# Aplica el tema Eva-Comando a nivel de usuario (sin root). Se puede volver a correr.
#   bash kali/extras/tema-eva/aplicar-usuario.sh
# La primera vez guarda el estado anterior; se deshace con restaurar-usuario.sh
set -uo pipefail
T="$(cd "$(dirname "$0")" && pwd)"
ok(){ printf '\e[32m[ok]\e[0m %s\n' "$*"; }

# ---------- Respaldo: solo la primera vez, porque es el estado anterior al tema ----------
R="$HOME/.local/share/eva-comando/respaldo-original"
ARCHIVOS=(
  .config/gtk-4.0/gtk.css .config/gtk-3.0/gtk.css .config/kitty/kitty.conf .config/tmux/tmux.conf
  .config/starship.toml .config/lazygit/config.yml .config/zsh/escritorio.zsh .config/btop/btop.conf
  .local/share/applications/blue-team.desktop
)
if [[ ! -d $R ]]; then
  mkdir -p "$R/home"
  dconf dump / > "$R/dconf-completo.ini"
  for f in "${ARCHIVOS[@]}"; do
    if [[ -e $HOME/$f ]]; then mkdir -p "$R/home/$(dirname "$f")"; cp -p "$HOME/$f" "$R/home/$f"
    else printf '%s\n' "$f" >> "$R/no-existian.txt"; fi
  done
  ok "Estado anterior guardado en $R"
fi

# ---------- El tema del shell se arma a partir del de Kali ----------
bash "$T/construir-tema-shell.sh"

# ---------- Fondo de escritorio y de bloqueo ----------
F="$HOME/.local/share/backgrounds/eva"; mkdir -p "$F"; cp -p "$T/imagenes/fondo.png" "$F/"
gsettings set org.gnome.desktop.background picture-uri-dark  ''   # fuerza la recarga si la imagen cambió
gsettings set org.gnome.desktop.background picture-uri       "file://$F/fondo.png"
gsettings set org.gnome.desktop.background picture-uri-dark  "file://$F/fondo.png"
gsettings set org.gnome.desktop.background picture-options   'zoom'
gsettings set org.gnome.desktop.background primary-color     '#0a0907'
gsettings set org.gnome.desktop.screensaver picture-uri      "file://$F/fondo.png"
gsettings set org.gnome.desktop.screensaver primary-color    '#0a0907'
# El fondo animado tapa el fondo fijo: se desactiva (no se desinstala)
gnome-extensions disable gnome-wallpaper-engine@gjs.com 2>/dev/null   # identificador de extensión, no un correo (revisar-datos: permitir)
ok "Fondo de escritorio y de bloqueo"

# ---------- Shell, GTK, íconos, acento ----------
gsettings set org.gnome.shell.extensions.user-theme name 'Eva-Comando'
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface accent-color 'orange'
gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-orange-dark'
gsettings set org.gnome.desktop.interface icon-theme 'Flat-Remix-Orange-Dark'
mkdir -p "$HOME/.config/gtk-4.0" "$HOME/.config/gtk-3.0"
cp "$T/gtk-eva.css" "$HOME/.config/gtk-4.0/gtk.css"; cp "$T/gtk-eva.css" "$HOME/.config/gtk-3.0/gtk.css"
ok "Tema del shell, aplicaciones GTK, íconos y color de acento"

# ---------- Dock ----------
D=org.gnome.shell.extensions.dash-to-dock
gsettings set $D apply-custom-theme false
gsettings set $D custom-theme-shrink true
gsettings set $D force-straight-corner true      # esquinas rectas: opción propia del dock
gsettings set $D transparency-mode 'FIXED'
gsettings set $D background-opacity 0.96
gsettings set $D custom-background-color true
gsettings set $D background-color '#15110c'
gsettings set $D running-indicator-style 'DASHES'
gsettings set $D custom-theme-customize-running-dots true
gsettings set $D custom-theme-running-dots-color '#ff7a1a'
gsettings set $D custom-theme-running-dots-border-color '#ff7a1a'
gsettings set $D custom-theme-running-dots-border-width 0
ok "Dock"

# ---------- Desenfoque: fuera en barra y dock, para que se vea el color plano ----------
dconf write /org/gnome/shell/extensions/blur-my-shell/panel/blur false
dconf write /org/gnome/shell/extensions/blur-my-shell/dash-to-dock/blur false
dconf write /org/gnome/shell/extensions/blur-my-shell/popup/blur false      # pisaba el estilo de menús y avisos
ok "Desenfoque de barra y dock desactivado"

# ---------- Barra superior: extensión propia y menos ruido ----------
EXT="$HOME/.local/share/gnome-shell/extensions/eva-comando@blue-team.example"
mkdir -p "$EXT"; cp -R "$T/extension/." "$EXT/"
gnome-extensions enable eva-comando@blue-team.example 2>/dev/null   # si es la primera vez, aparece al iniciar sesión
if command -v warp-cli >/dev/null; then   # solo si usás Cloudflare WARP
  gnome-extensions disable top-panel-vpnip@kali.org 2>/dev/null   # la IP de la VPN: lo cubre el indicador de WARP  · identificador de extensión, no un correo (revisar-datos: permitir)
  systemctl --user disable --now warp-taskbar.service 2>/dev/null   # ícono de bandeja de WARP: lo reemplaza el indicador propio
fi
ok "Barra superior"

# ---------- Lanzador de la sesión blue (lo usa el menú del indicador de firewall) ----------
if [[ -x $HOME/.local/bin/blue ]] && command -v kitty >/dev/null; then
  mkdir -p "$HOME/.local/share/applications"
  cat > "$HOME/.local/share/applications/blue-team.desktop" <<LANZADOR
[Desktop Entry]
Type=Application
Name=Blue Team
GenericName=Panel defensivo
Comment=Estado del equipo, registro en vivo y herramientas defensivas
Exec=kitty --class blue-team --title "Blue Team" --start-as=maximized $HOME/.local/bin/blue
Icon=firewall
Terminal=false
Categories=System;Security;
StartupWMClass=blue-team
Keywords=blue;seguridad;firewall;defensa;
LANZADOR
  ok "Lanzador «Blue Team» en el menú de aplicaciones"
fi

# ---------- ArcMenu ----------
A="$HOME/.local/share/gnome-shell/extensions/arcmenu@arcmenu.com/schemas"   # identificador de extensión, no un correo (revisar-datos: permitir)
if [[ -d $A ]]; then
  am(){ gsettings --schemadir "$A" set org.gnome.shell.extensions.arcmenu "$@" 2>/dev/null || echo "   (arcmenu: no se pudo fijar $1)"; }
  am override-menu-theme true
  am menu-background-color 'rgb(21,17,12)'
  am menu-foreground-color 'rgb(243,233,220)'
  am menu-border-color 'rgb(255,122,26)'
  am menu-border-width 1
  am menu-border-radius 0
  am menu-separator-color 'rgba(255,122,26,0.3)'
  am menu-item-hover-bg-color 'rgba(255,122,26,0.22)'
  am menu-item-hover-fg-color 'rgb(243,233,220)'
  am menu-item-active-bg-color 'rgb(255,122,26)'
  am menu-item-active-fg-color 'rgb(10,9,7)'
  am search-entry-border-radius "(true, 0)"
  ok "ArcMenu"
fi

# ---------- Terminal: kitty ----------
K="$HOME/.config/kitty/kitty.conf"
if [[ -f $K ]]; then
  fijar(){ sed -E -i "s|^($1[[:space:]]+)#[0-9a-fA-F]{6}|\1$2|" "$K"; }
  fijar foreground '#f3e9dc'; fijar background '#0a0907'
  fijar selection_foreground '#0a0907'; fijar selection_background '#ff7a1a'
  fijar cursor '#ff7a1a'; fijar cursor_text_color '#0a0907'; fijar url_color '#ffb000'
  fijar active_border_color '#ff7a1a'; fijar inactive_border_color '#2e251b'; fijar bell_border_color '#ff4a3d'
  fijar active_tab_foreground '#0a0907'; fijar active_tab_background '#ff7a1a'
  fijar inactive_tab_foreground '#a39480'; fijar inactive_tab_background '#1e1812'; fijar tab_bar_background '#050403'
  fijar color0 '#15110c'; fijar color8  '#6b5d4c'    # negro
  fijar color1 '#ff4a3d'; fijar color9  '#ff6e63'    # rojo
  fijar color2 '#8dfc7b'; fijar color10 '#b0ffa3'    # verde
  fijar color3 '#ffb000'; fijar color11 '#ffd34d'    # ámbar
  fijar color4 '#ff7a1a'; fijar color12 '#ff9d5c'    # naranja (ocupa el lugar del azul)
  fijar color5 '#c586ff'; fijar color13 '#d9adff'    # violeta
  fijar color6 '#7fe0d0'; fijar color14 '#a8f0e4'    # verde agua
  fijar color7 '#d9cbb8'; fijar color15 '#f3e9dc'    # blanco
  sed -i 's|^# kitty — paleta Tokyo Night|# kitty — paleta Eva-Comando|; s|^# --- Tokyo Night ---.*|# --- Eva-Comando ---------------------------------------------------------------|' "$K"
  pkill -USR1 -x kitty 2>/dev/null   # recarga la configuración en las ventanas abiertas
  ok "kitty"
fi

# ---------- tmux, prompt, lazygit, fzf: reemplazo de la paleta anterior ----------
mapa=(
  -e 's/#1a1b26/#0a0907/Ig' -e 's/#16161e/#15110c/Ig' -e 's/#15161e/#050403/Ig'
  -e 's/#c0caf5/#f3e9dc/Ig' -e 's/#a9b1d6/#d9cbb8/Ig'
  -e 's/#565f89/#a39480/Ig' -e 's/#545c7e/#8a7c69/Ig' -e 's/#414868/#6b5d4c/Ig'
  -e 's/#283457/#4a2a10/Ig' -e 's/#292e42/#2e251b/Ig' -e 's/#3b4261/#4a3a28/Ig'
  -e 's/#7aa2f7/#ff7a1a/Ig' -e 's/#7dcfff/#ffb000/Ig' -e 's/#73daca/#ffb000/Ig'
  -e 's/#9ece6a/#8dfc7b/Ig' -e 's/#e0af68/#ffd34d/Ig' -e 's/#f7768e/#ff4a3d/Ig' -e 's/#bb9af7/#c586ff/Ig'
  -e 's/Tokyo Night/Eva-Comando/g' -e 's/palettes\.tokyonight/palettes.eva/' -e 's/palette = "tokyonight"/palette = "eva"/'
)
for f in "$HOME/.config/tmux/tmux.conf" "$HOME/.config/starship.toml" "$HOME/.config/lazygit/config.yml" "$HOME/.config/zsh/escritorio.zsh"; do
  [[ -f $f ]] && sed -i "${mapa[@]}" "$f"
done
tmux source-file "$HOME/.config/tmux/tmux.conf" 2>/dev/null
ok "tmux, prompt, lazygit y buscador"

# ---------- btop ----------
mkdir -p "$HOME/.config/btop/themes"; cp "$T/btop-eva.theme" "$HOME/.config/btop/themes/eva-comando.theme"
sed -i 's|^color_theme = .*|color_theme = "eva-comando"|' "$HOME/.config/btop/btop.conf" 2>/dev/null
ok "btop"

echo; echo "Tema de usuario aplicado. Para deshacerlo: bash $T/restaurar-usuario.sh"
