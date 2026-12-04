#!/usr/bin/env bash
# Reconstruye el tema del shell «Eva-Comando» a partir del tema Kali-Dark instalado.
# Volver a correrlo después de una actualización grande de GNOME o de kali-themes,
# para que el tema siga correspondiendo a la versión del shell.
#   bash kali/extras/tema-eva/construir-tema-shell.sh
set -euo pipefail
ORIGEN=/usr/share/themes/Kali-Dark/gnome-shell
DESTINO="$HOME/.themes/Eva-Comando/gnome-shell"
AQUI="$(cd "$(dirname "$0")" && pwd)"

[[ -f $ORIGEN/gnome-shell.css ]] || { echo "No encuentro $ORIGEN/gnome-shell.css"; exit 1; }
rm -rf "$DESTINO.nuevo"; mkdir -p "$DESTINO.nuevo"
cp -R "$ORIGEN"/. "$DESTINO.nuevo"/

# 1) Todos los neutros de Kali (grises y grises azulados) -> tonos cálidos; todo en ángulo recto
python3 "$AQUI/recolorear.py" "$DESTINO.nuevo/gnome-shell.css"
sed -E -i 's/border-radius: [^;}]*/border-radius: 0/g' "$DESTINO.nuevo/gnome-shell.css"

# 2) Ajustes propios
cat "$AQUI/shell-extra.css" >> "$DESTINO.nuevo/gnome-shell.css"

mkdir -p "$(dirname "$DESTINO")"
rm -rf "$DESTINO.viejo"; [[ -d $DESTINO ]] && mv "$DESTINO" "$DESTINO.viejo"
mv "$DESTINO.nuevo" "$DESTINO"; rm -rf "$DESTINO.viejo"
printf '[Desktop Entry]\nType=X-GNOME-Metatheme\nName=Eva-Comando\nComment=Kali Blue Team, paleta naranja comando\n' > "$HOME/.themes/Eva-Comando/index.theme"
echo "Tema construido en $DESTINO ($(wc -l < "$DESTINO/gnome-shell.css") líneas)"
