#!/usr/bin/env bash
# =============================================================================
#  Kali recién instalado -> estación de trabajo defensiva (blue team).
#
#    sudo bash kali/provisionar.sh [opciones]
#
#  Opciones:
#    --sin-upgrade                 no aplica las actualizaciones pendientes
#    --sin-endurecer               no corre blue-team/hardening/endurecer.sh
#    --sin-escritorio              no instala la terminal, el prompt ni la sesión `dev`
#    --red-confiable "<conexión>"  se pasa a endurecer.sh (red donde aceptás accesos remotos)
#    --puertos "<lista>"           se pasa a endurecer.sh (puertos extra en esa red)
#    --usuario <nombre>            cuenta a configurar (por defecto, quien llamó a sudo)
#    -h, --help                    muestra esta ayuda
#
#  Qué hace:
#    1. Actualiza el sistema
#    2. Instala las herramientas defensivas y las de terminal
#    3. Deja los IDS instalados pero apagados (se usan a demanda con los comandos bt-*)
#    4. Endurece el equipo (firewall, SSH, fail2ban, kernel, auditd, privacidad WiFi)
#    5. Instala los comandos bt-*, las sesiones `blue` y `dev` y la configuración de terminal
#
#  Se puede correr más de una vez: lo que ya está hecho no se repite.
#  Es un script, no una imagen: leelo antes de correrlo y comentá lo que no quieras.
# =============================================================================
# shellcheck disable=SC2015  # «A && ok || warn»: ok y warn nunca fallan
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
USUARIO="${SUDO_USER:-}"; UPGRADE=1; ENDURECER=1; ESCRITORIO=1
PARA_ENDURECER=()
ayuda() { sed -n '2,25p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }
while (( $# )); do
  case "$1" in
    --sin-upgrade)    UPGRADE=0; shift ;;
    --sin-endurecer)  ENDURECER=0; shift ;;
    --sin-escritorio) ESCRITORIO=0; shift ;;
    --red-confiable|--puertos|--usuario)
      [[ $# -ge 2 ]] || { echo "Falta el valor de $1"; exit 2; }
      if [[ $1 == --usuario ]]; then USUARIO="$2"; else PARA_ENDURECER+=("$1" "$2"); fi
      shift 2 ;;
    -h|--help) ayuda; exit 0 ;;
    *) echo "Opción desconocida: $1 (probá con --help)"; exit 2 ;;
  esac
done

[[ $EUID -eq 0 ]] || { echo "Ejecutalo con sudo."; exit 1; }
if [[ -z $USUARIO || $USUARIO == root ]] || ! id "$USUARIO" >/dev/null 2>&1; then
  echo "No sé para qué usuario configurar el equipo. Indicalo con --usuario <nombre>."; exit 1
fi

LOG="/var/log/provisionar-blue-team-$(date +%F-%H%M).log"
ok()   { echo -e "\e[32m[ok]\e[0m $*" | tee -a "$LOG"; }
info() { echo -e "\e[36m[..]\e[0m $*" | tee -a "$LOG"; }
warn() { echo -e "\e[33m[!!]\e[0m $*" | tee -a "$LOG"; }
export DEBIAN_FRONTEND=noninteractive

# -----------------------------------------------------------------------------
# 1. Actualización
# -----------------------------------------------------------------------------
info "apt update"
apt-get update -q >>"$LOG" 2>&1 || warn "apt update devolvió errores (ver $LOG)"
if [[ $UPGRADE -eq 1 ]]; then
  info "Aplicando actualizaciones pendientes (full-upgrade)"
  apt-get -y -q -o Dpkg::Options::=--force-confold full-upgrade >>"$LOG" 2>&1 \
    && ok "Sistema actualizado" || warn "full-upgrade con errores (ver $LOG)"
fi

# -----------------------------------------------------------------------------
# 2. Herramientas
#    Se instalan una por una para que un paquete roto no frene al resto.
# -----------------------------------------------------------------------------
PAQUETES=(
  # Auditoría y endurecimiento del propio equipo
  lynis debsums checksec apparmor-utils apparmor-profiles needrestart apt-listchanges
  # Detección de malware, rootkits e integridad
  clamav clamav-freshclam rkhunter chkrootkit unhide yara aide
  # Registro y respuesta
  auditd fail2ban acct
  # Monitoreo y análisis de red
  nmap suricata zeek arpwatch p0f tshark termshark fping arp-scan
  # Auditoría de servicios propios
  testssl.sh ssh-audit trivy enum4linux-ng sigma-cli
  # Comodidad en la terminal (las usan los comandos bt-*)
  fzf bat eza zoxide btop ncdu jq
)
[[ $ESCRITORIO -eq 1 ]] && PAQUETES+=(kitty tmux starship lazygit git-delta fd-find fonts-jetbrains-mono)

FALLARON=()
for p in "${PAQUETES[@]}"; do
  dpkg -s "$p" >/dev/null 2>&1 && continue
  info "Instalando $p"
  apt-get -y -q -o Dpkg::Options::=--force-confold install "$p" >>"$LOG" 2>&1 || FALLARON+=("$p")
done
if [[ ${#FALLARON[@]} -eq 0 ]]; then ok "Paquetes instalados"
else warn "No se pudieron instalar: ${FALLARON[*]} (el resto sigue; detalle en $LOG)"; fi

# -----------------------------------------------------------------------------
# 3. Servicios
# -----------------------------------------------------------------------------
# Los IDS quedan instalados pero apagados: se usan a demanda (ver `bt-ayuda`)
for s in suricata zeek arpwatch clamav-daemon; do
  systemctl disable --now "$s" >/dev/null 2>&1 || true
done
# Firmas de ClamAV al día
systemctl enable --now clamav-freshclam >/dev/null 2>&1 || true
# Capturar tráfico sin root (bt-captura): hace falta estar en el grupo wireshark
if getent group wireshark >/dev/null; then
  usermod -aG wireshark "$USUARIO" && ok "$USUARIO puede capturar tráfico sin root (desde el próximo inicio de sesión)"
fi

# -----------------------------------------------------------------------------
# 4. Endurecimiento
# -----------------------------------------------------------------------------
if [[ $ENDURECER -eq 1 ]]; then
  bash "$REPO/blue-team/hardening/endurecer.sh" --usuario "$USUARIO" "${PARA_ENDURECER[@]}" \
    || warn "endurecer.sh terminó con errores"
fi

# -----------------------------------------------------------------------------
# 5. Lo que vive en la carpeta del usuario (no necesita root)
# -----------------------------------------------------------------------------
OPCIONES_USUARIO=()
[[ $ESCRITORIO -eq 0 ]] && OPCIONES_USUARIO+=(--sin-escritorio)
if runuser -u "$USUARIO" -- bash "$REPO/kali/instalar-usuario.sh" "${OPCIONES_USUARIO[@]}"; then
  ok "Comandos bt-* y sesiones instalados para $USUARIO"
else
  warn "instalar-usuario.sh falló. Probá correrlo a mano, sin sudo: bash kali/instalar-usuario.sh"
fi

echo
ok "Listo. Registro en $LOG"
echo "    Abrí una terminal nueva y probá:  bt-ayuda   ·   blue"
[[ -f /var/run/reboot-required ]] && warn "Hay un reinicio pendiente (kernel o librerías actualizadas)."
exit 0
