#!/usr/bin/env bash
# =============================================================================
#  Deshace la parte de sistema del tema Eva-Comando: login, GRUB y arranque
#  vuelven a ser los de Kali.
#     sudo bash kali/extras/tema-eva/restaurar-sistema.sh
#
#  EMERGENCIA (no aparece la pantalla de ingreso):
#     1. Ctrl+Alt+F3  -> consola de texto
#     2. entrar con usuario y contraseña
#     3. sudo bash <carpeta del repositorio>/kali/extras/tema-eva/restaurar-sistema.sh
#     4. sudo systemctl restart gdm
# =============================================================================
set -uo pipefail
[[ $EUID -eq 0 ]] || { echo "Ejecutar con sudo."; exit 1; }
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

# --- Login ---
rm -f /usr/share/gdm/dconf/95-eva-comando && echo "[ok] Login: acento, tipografía y marca quitados"

LB=/usr/share/desktop-base/kali-theme/login/background-blurred
if [[ -n $(dpkg-divert --list "$LB") ]]; then
  rm -f "$LB"; dpkg-divert --local --rename --remove "$LB" >/dev/null && echo "[ok] Login: fondo de Kali restaurado"
fi

# --- GRUB ---
if [[ -f /etc/default/grub.d/zz-eva-comando.cfg ]]; then
  rm -f /etc/default/grub.d/zz-eva-comando.cfg
  update-grub >/dev/null 2>&1 && echo "[ok] GRUB: tema de Kali restaurado"
fi
rm -rf /boot/grub/themes/eva-comando

# --- Arranque ---
if [[ $(plymouth-set-default-theme 2>/dev/null) == eva-comando ]]; then
  echo "[..] Arranque: reconstruyendo la imagen de inicio (alrededor de un minuto)"
  plymouth-set-default-theme -R kali >/dev/null 2>&1 && echo "[ok] Arranque: animación de Kali restaurada"
fi
rm -rf /usr/share/plymouth/themes/eva-comando

# --- Datos (las tipografías se dejan: no molestan y las usa el tema de usuario) ---
rm -rf /usr/share/eva-comando
echo; echo "Listo. Los cambios se ven en el próximo reinicio."
