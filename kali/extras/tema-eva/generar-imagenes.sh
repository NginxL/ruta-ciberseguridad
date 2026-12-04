#!/usr/bin/env bash
# =============================================================================
#  Vuelve a dibujar las tres imágenes del tema que llevan el nombre del equipo:
#  el fondo de escritorio, la pantalla de ingreso y el menú de GRUB.
#
#     bash kali/extras/tema-eva/generar-imagenes.sh                  usa el nombre de tu equipo
#     bash kali/extras/tema-eva/generar-imagenes.sh --equipo NOMBRE  usa otro nombre
#
#  Las imágenes se dibujan desde fuente-html/ con Chromium, sin abrir ninguna ventana.
#  La primera vez descarga la tipografía Shippori Mincho B1 (15 MB, licencia OFL)
#  desde el repositorio de Google Fonts y comprueba su suma de control.
#
#  Después de generarlas, volvé a correr aplicar-usuario.sh e instalar-sistema.sh.
#  Las imágenes que vienen en el repositorio dicen «KALI».
# =============================================================================
set -euo pipefail

T="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EQUIPO="$(hostname)"
case "${1:-}" in
  --equipo) EQUIPO="${2:-}" ;;
  -h|--help) sed -n '2,15p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
  "") ;;
  *) echo "Opción desconocida: $1 (probá con --help)"; exit 2 ;;
esac
[[ $EQUIPO =~ ^[A-Za-z0-9-]{1,16}$ ]] || { echo "El nombre tiene que tener de 1 a 16 letras, números o guiones: '$EQUIPO'"; exit 2; }
(( ${#EQUIPO} > 8 )) && echo "Aviso: con más de 8 letras el nombre puede no entrar en la pantalla de ingreso. Mirá el resultado."

NAVEGADOR=""
for n in chromium chromium-browser google-chrome; do command -v "$n" >/dev/null && { NAVEGADOR="$n"; break; }; done
[[ -n $NAVEGADOR ]] || { echo "Hace falta Chromium:  sudo apt install chromium"; exit 1; }

# Tipografía de los títulos: no viene en el repositorio por su tamaño.
FUENTE="$T/fuentes/ShipporiMinchoB1-ExtraBold.ttf"
SUMA="bee99a242f32128e8d6a4acff2b3f1742cd42ea90748758e6e10456871887e76"
if [[ ! -f $FUENTE ]]; then
  echo "Descargando la tipografía Shippori Mincho B1..."
  curl -fsSL -o "$FUENTE.parcial" "https://raw.githubusercontent.com/google/fonts/main/ofl/shipporiminchob1/ShipporiMinchoB1-ExtraBold.ttf"
  mv "$FUENTE.parcial" "$FUENTE"
fi
if ! echo "$SUMA  $FUENTE" | sha256sum -c --status; then
  echo "La tipografía descargada no es la esperada (cambió en el origen o se descargó mal)."
  echo "Borrá $FUENTE y probá de nuevo; si sigue igual, avisá con un issue."
  exit 1
fi

PERFIL="$(mktemp -d)"
trap 'rm -rf "$PERFIL"' EXIT

dibujar() {  # dibujar <archivo.html> <lienzo> <salida.png>
  "$NAVEGADOR" --headless=new --disable-gpu --hide-scrollbars --user-data-dir="$PERFIL" \
    --force-device-scale-factor=1 --default-background-color=00000000 --window-size=1920,1200 \
    --screenshot="$3" "file://$T/fuente-html/$1?equipo=$EQUIPO#$2" >/dev/null 2>&1
  [[ -s $3 ]] || { echo "No pude generar $3"; exit 1; }
  echo "  $3"
}

echo "Dibujando con el nombre «${EQUIPO^^}»:"
dibujar lienzo.html   fondo "$T/imagenes/fondo.png"
dibujar lienzo.html   login "$T/sistema/gdm/login.png"
dibujar arranque.html grub2 "$T/sistema/grub/fondo.png"
echo "Listo. Para aplicarlas:  bash $T/aplicar-usuario.sh   y   sudo bash $T/instalar-sistema.sh"
