#!/usr/bin/env bash
# =============================================================================
#  Eva-Comando — parte de sistema (requiere root): login, GRUB y arranque.
#     sudo bash kali/extras/tema-eva/instalar-sistema.sh
#  Se puede volver a correr (por ejemplo, después de una actualización de
#  gnome-shell, que devuelve el login a su aspecto original).
#  Para deshacer todo:  sudo bash kali/extras/tema-eva/restaurar-sistema.sh
#
#  Solo AGREGA archivos, salvo uno: la imagen de fondo del login de Kali, que se
#  desvía con dpkg-divert (el original queda al lado, con extensión .kali).
# =============================================================================
set -uo pipefail
[[ $EUID -eq 0 ]] || { echo "Ejecutar con sudo."; exit 1; }
T="$(cd "$(dirname "$0")" && pwd)"; S="$T/sistema"
BK=/var/backups/eva-comando; DATOS=/usr/share/eva-comando
ok(){ printf '\e[32m[ok]\e[0m %s\n' "$*"; }; mal(){ printf '\e[31m[!!]\e[0m %s\n' "$*"; }; inf(){ printf '\e[36m[..]\e[0m %s\n' "$*"; }
export DEBIAN_FRONTEND=noninteractive PATH=/usr/sbin:/usr/bin:/sbin:/bin
mkdir -p "$BK" "$DATOS"
RESUMEN=()

# ---------------------------------------------------------------- 1. Datos y fuentes
install -m 644 "$S/gdm/login.png" "$S/gdm/marca-login.png" "$DATOS/"
mkdir -p /usr/local/share/fonts/eva-comando
install -m 644 "$T"/fuentes/*.ttf /usr/local/share/fonts/eva-comando/
fc-cache -f /usr/local/share/fonts >/dev/null 2>&1
ok "Imágenes y tipografías instaladas para todo el sistema"

# ---------------------------------------------------------------- 2. Login (GDM)
install -m 644 "$S/gdm/95-eva-comando" /usr/share/gdm/dconf/95-eva-comando
ok "Login: color de acento, tipografía y marca"

# Fondo del login. El shell de Kali fija por código la imagen de fondo en esta ruta, así que
# la hoja de estilos no sirve: se desvía el archivo original (dpkg-divert, para que las
# actualizaciones de kali-themes no lo pisen) y se pone la imagen propia en su lugar.
LB=/usr/share/desktop-base/kali-theme/login/background-blurred
if [[ -e $LB || -L $LB || -e $LB.kali || -L $LB.kali ]]; then
  [[ -n $(dpkg-divert --list "$LB") ]] || dpkg-divert --local --rename --divert "$LB.kali" --add "$LB" >/dev/null
  if install -m 644 "$S/gdm/login.png" "$LB"; then ok "Login: fondo instalado (original en $LB.kali)"; RESUMEN+=("login: OK")
  else mal "Login: no pude copiar el fondo"; RESUMEN+=("login: solo acento y marca"); fi
else
  mal "Login: no encontré el fondo de Kali en $LB; no lo toco"; RESUMEN+=("login: solo acento y marca")
fi

# ---------------------------------------------------------------- 3. GRUB
inf "GRUB"
mkdir -p /boot/grub/themes/eva-comando
install -m 644 "$S"/grub/* /boot/grub/themes/eva-comando/
install -m 644 "$S/zz-eva-comando.cfg" /etc/default/grub.d/zz-eva-comando.cfg
cp -p /boot/grub/grub.cfg "$BK/grub.cfg.anterior" 2>/dev/null
if update-grub >"$BK/update-grub.log" 2>&1 && grep -q 'eva-comando' /boot/grub/grub.cfg; then
  ok "GRUB: tema instalado"; RESUMEN+=("grub: OK")
else
  mal "GRUB: update-grub falló; vuelvo al tema anterior (ver $BK/update-grub.log)"
  rm -f /etc/default/grub.d/zz-eva-comando.cfg; update-grub >/dev/null 2>&1; RESUMEN+=("grub: sin cambios")
fi

# ---------------------------------------------------------------- 4. Animación de arranque (Plymouth)
inf "Arranque: reconstruyendo la imagen de inicio (tarda alrededor de un minuto)"
YA_ESTABA=no   # si el tema instalado es idéntico y ya es el activo, no hace falta reconstruir la imagen de inicio
[[ $(plymouth-set-default-theme 2>/dev/null) == eva-comando ]] && diff -rq "$S/plymouth" /usr/share/plymouth/themes/eva-comando >/dev/null 2>&1 && YA_ESTABA=si
rm -rf /usr/share/plymouth/themes/eva-comando; mkdir -p /usr/share/plymouth/themes/eva-comando
install -m 644 "$S"/plymouth/* /usr/share/plymouth/themes/eva-comando/
KV=$(uname -r)
[[ -f $BK/initrd.img-$KV.anterior ]] || cp -p "/boot/initrd.img-$KV" "$BK/initrd.img-$KV.anterior" 2>/dev/null
if [[ ${YA_ESTABA:-no} == si ]]; then
  ok "Arranque: la animación ya estaba instalada y sin cambios"; RESUMEN+=("arranque: OK")
elif plymouth-set-default-theme -R eva-comando >"$BK/plymouth.log" 2>&1 && [[ $(plymouth-set-default-theme) == eva-comando ]]; then
  ok "Arranque: animación instalada"; RESUMEN+=("arranque: OK")
else
  mal "Arranque: falló; vuelvo a la animación de Kali (ver $BK/plymouth.log)"
  plymouth-set-default-theme -R kali >/dev/null 2>&1; RESUMEN+=("arranque: sin cambios")
fi

echo; echo "Resumen: ${RESUMEN[*]}"
echo "Los cambios se ven en el próximo reinicio. Respaldo en $BK"
echo "Si la pantalla de ingreso no apareciera: Ctrl+Alt+F3, entrar con usuario y contraseña, y correr"
echo "   sudo bash $T/restaurar-sistema.sh && sudo systemctl restart gdm"
