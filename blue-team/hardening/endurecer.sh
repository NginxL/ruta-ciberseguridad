#!/usr/bin/env bash
# =============================================================================
#  Endurecimiento de una estación de trabajo Debian o Kali.
#
#    sudo bash blue-team/hardening/endurecer.sh [opciones]
#
#  Opciones:
#    --red-confiable "<conexión>"  nombre de la conexión de NetworkManager en la que
#                                  querés aceptar accesos remotos (tu casa, tu oficina).
#                                  Sin esta opción, ninguna red acepta conexiones entrantes.
#    --puertos "<lista>"           puertos extra para esa red, además de SSH.
#                                  Ejemplo: --puertos "3389/tcp 5900/tcp"
#    --usuario <nombre>            cuenta que puede entrar por SSH (por defecto, quien llamó a sudo)
#    --sin-firewall                no instala ni configura firewalld
#    -h, --help                    muestra esta ayuda
#
#  Qué hace (cada bloque es independiente):
#    1. Firewall por zonas: nada entrante salvo en la red que declares confiable
#    2. SSH: sin root, sin X11, solo tu usuario; solo clave si ya cargaste una
#    3. fail2ban para SSH
#    4. Parámetros del kernel (sysctl)
#    5. auditd con las reglas de blue-team/detecciones/auditd/
#    6. Privacidad WiFi (MAC aleatoria al buscar redes, direcciones IPv6 temporales)
#
#  De cada archivo que reemplaza deja copia en /root/blue-team-backup-<fecha>/
#  Usalo solo en equipos tuyos: cambia la configuración del sistema.
# =============================================================================
# shellcheck disable=SC2015  # «A && ok || warn»: ok y warn nunca fallan
set -uo pipefail

AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARCHIVOS="$AQUI/archivos"
REGLAS_AUDITD="$AQUI/../detecciones/auditd/blue-team.rules"
ZONA="confiable"

USUARIO="${SUDO_USER:-}"; RED=""; PUERTOS=""; FIREWALL=1
ayuda() { sed -n '2,27p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }
while (( $# )); do
  case "$1" in
    --usuario|--red-confiable|--puertos)
      [[ $# -ge 2 ]] || { echo "Falta el valor de $1"; exit 2; }
      case "$1" in
        --usuario)       USUARIO="$2" ;;
        --red-confiable) RED="$2" ;;
        --puertos)       PUERTOS="$2" ;;
      esac
      shift 2 ;;
    --sin-firewall) FIREWALL=0; shift ;;
    -h|--help)      ayuda; exit 0 ;;
    *)              echo "Opción desconocida: $1 (probá con --help)"; exit 2 ;;
  esac
done

[[ $EUID -eq 0 ]] || { echo "Ejecutalo con sudo."; exit 1; }
if [[ -z $USUARIO || $USUARIO == root ]] || ! id "$USUARIO" >/dev/null 2>&1; then
  echo "No sé qué usuario va a entrar por SSH. Indicalo con --usuario <nombre>."; exit 1
fi
for p in $PUERTOS; do
  [[ $p =~ ^[0-9]+(-[0-9]+)?/(tcp|udp)$ ]] || { echo "Puerto mal escrito: '$p' (ejemplo: 3389/tcp)"; exit 2; }
done
CASA="$(getent passwd "$USUARIO" | cut -d: -f6)"

RESPALDO="/root/blue-team-backup-$(date +%F-%H%M)"
mkdir -p "$RESPALDO"
LOG="$RESPALDO/endurecer.log"
ok()   { echo -e "\e[32m[ok]\e[0m $*" | tee -a "$LOG"; }
info() { echo -e "\e[36m[..]\e[0m $*" | tee -a "$LOG"; }
warn() { echo -e "\e[33m[!!]\e[0m $*" | tee -a "$LOG"; }
export DEBIAN_FRONTEND=noninteractive

# Copia el archivo a su destino, guardando antes lo que hubiera.
instalar() {  # instalar <origen> <destino>
  [[ -e $2 ]] && cp -a "$2" "$RESPALDO/$(basename "$2")"
  install -D -m 644 "$1" "$2"
}

# Paquetes que este script necesita y pueden no estar
NECESARIOS=(fail2ban auditd)
[[ $FIREWALL -eq 1 ]] && NECESARIOS+=(firewalld)
for p in "${NECESARIOS[@]}"; do
  dpkg -s "$p" >/dev/null 2>&1 && continue
  info "Instalando $p"
  apt-get -y -q install "$p" >>"$LOG" 2>&1 || warn "No se pudo instalar $p (ver $LOG)"
done

# -----------------------------------------------------------------------------
# 1. Firewall por zonas (firewalld)
#    - Zona por defecto «public»: no acepta nada entrante (cafés, hoteles, etc.)
#    - Zona «confiable»: SSH y los puertos que pidas, solo en la red que declares
# -----------------------------------------------------------------------------
if [[ $FIREWALL -eq 1 ]] && command -v firewall-cmd >/dev/null 2>&1; then
  info "Configurando firewalld"
  systemctl enable --now firewalld >>"$LOG" 2>&1
  if firewall-cmd --state >/dev/null 2>&1; then
    firewall-cmd -q --set-default-zone=public
    for svc in $(firewall-cmd --permanent --zone=public --list-services); do
      [[ $svc == dhcpv6-client ]] || firewall-cmd -q --permanent --zone=public --remove-service="$svc"
    done

    if [[ -n $RED ]]; then
      ZONAS=" $(firewall-cmd --permanent --get-zones) "
      [[ $ZONAS == *" $ZONA "* ]] || firewall-cmd -q --permanent --new-zone="$ZONA"
      firewall-cmd -q --permanent --zone="$ZONA" --add-service=ssh
      firewall-cmd -q --permanent --zone="$ZONA" --add-service=dhcpv6-client
      for p in $PUERTOS; do firewall-cmd -q --permanent --zone="$ZONA" --add-port="$p"; done
    fi
    firewall-cmd -q --reload

    if [[ -z $RED ]]; then
      ok "Firewall activo: ninguna red acepta conexiones entrantes"
      warn "Tampoco SSH. Si necesitás entrar a este equipo, volvé a correr el script con --red-confiable."
    elif grep -qxF -- "$RED" <<< "$(nmcli -t -f NAME connection show)"; then
      nmcli connection modify "$RED" connection.zone "$ZONA"
      # Aplicarlo ya, sin reconectar
      IFACE=$(nmcli -t -f DEVICE,NAME connection show --active | awk -F: -v n="$RED" '$2==n{print $1}')
      [[ -n $IFACE ]] && firewall-cmd -q --zone="$ZONA" --change-interface="$IFACE"
      ok "Firewall activo: accesos remotos solo en '$RED'; el resto de las redes, sin entrantes"
    else
      warn "No existe la conexión '$RED' en NetworkManager (mirá: nmcli connection show). Quedó todo sin entrantes."
    fi
  else
    warn "firewalld no arrancó (ver: journalctl -u firewalld)"
  fi
fi

# -----------------------------------------------------------------------------
# 2. SSH
# -----------------------------------------------------------------------------
if [[ -d /etc/ssh/sshd_config.d ]] && command -v sshd >/dev/null 2>&1; then
  info "Endureciendo SSH"
  cp -a /etc/ssh/sshd_config "$RESPALDO/" 2>/dev/null
  CLAVES="$CASA/.ssh/authorized_keys"
  if [[ -s $CLAVES ]]; then CONTRASENA="no"; else CONTRASENA="yes"; fi
  DESTINO=/etc/ssh/sshd_config.d/10-blue-team.conf
  [[ -e $DESTINO ]] && cp -a "$DESTINO" "$RESPALDO/"
  sed -e "s/@USUARIO@/$USUARIO/" -e "s/@CONTRASENA@/$CONTRASENA/" "$ARCHIVOS/sshd-10-blue-team.conf" > "$DESTINO"
  chmod 644 "$DESTINO"
  if sshd -t 2>>"$LOG"; then
    systemctl reload ssh 2>>"$LOG" || systemctl restart ssh 2>>"$LOG"
    ok "SSH endurecido (PasswordAuthentication=$CONTRASENA)"
    [[ $CONTRASENA == yes ]] && warn "No hay claves en $CLAVES: SSH sigue aceptando contraseña. Cargá una clave (ssh-copy-id) y volvé a correr este script para pasar a solo clave."
  else
    rm -f "$DESTINO"
    [[ -e $RESPALDO/10-blue-team.conf ]] && cp -a "$RESPALDO/10-blue-team.conf" "$DESTINO"
    warn "La configuración de SSH no validó; se dejó como estaba"
  fi
else
  warn "No encontré el servidor SSH: salteo ese bloque"
fi

# -----------------------------------------------------------------------------
# 3. fail2ban (SSH)
# -----------------------------------------------------------------------------
if command -v fail2ban-client >/dev/null 2>&1; then
  instalar "$ARCHIVOS/fail2ban-blue-team.local" /etc/fail2ban/jail.d/blue-team.local
  systemctl enable --now fail2ban >>"$LOG" 2>&1 && systemctl restart fail2ban >>"$LOG" 2>&1 \
    && ok "fail2ban protegiendo SSH" || warn "fail2ban no arrancó"
fi

# -----------------------------------------------------------------------------
# 4. Kernel (sysctl)
# -----------------------------------------------------------------------------
instalar "$ARCHIVOS/sysctl-90-blue-team.conf" /etc/sysctl.d/90-blue-team.conf
sysctl --system >>"$LOG" 2>&1 && ok "Parámetros del kernel aplicados" || warn "sysctl devolvió errores (ver $LOG)"

# -----------------------------------------------------------------------------
# 5. auditd
# -----------------------------------------------------------------------------
if command -v auditctl >/dev/null 2>&1 && [[ -f $REGLAS_AUDITD ]]; then
  instalar "$REGLAS_AUDITD" /etc/audit/rules.d/blue-team.rules
  chmod 640 /etc/audit/rules.d/blue-team.rules
  systemctl enable --now auditd >>"$LOG" 2>&1
  augenrules --load >>"$LOG" 2>&1 && ok "auditd activo con las reglas de detecciones/auditd" || warn "auditd: no se cargaron las reglas"
fi

# -----------------------------------------------------------------------------
# 6. Privacidad WiFi
# -----------------------------------------------------------------------------
if command -v nmcli >/dev/null 2>&1; then
  instalar "$ARCHIVOS/nm-90-blue-team-privacidad.conf" /etc/NetworkManager/conf.d/90-blue-team-privacidad.conf
  nmcli general reload conf >>"$LOG" 2>&1 && ok "Privacidad WiFi aplicada (rige desde la próxima conexión)"
fi

echo
ok "Listo. Copias de seguridad y registro en: $RESPALDO"
echo "    Firewall:  firewall-cmd --get-active-zones"
echo "    SSH:       sudo sshd -T | grep -E 'permitroot|passwordauth|x11'"
echo "    Auditoría: sudo lynis audit system"
exit 0
