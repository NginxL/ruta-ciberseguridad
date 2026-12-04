# =============================================================================
#  Blue team: atajos para trabajo defensivo.   Ayuda:  bt-ayuda
#  Se carga desde ~/.zshrc. Todo lo que genera queda en $BT_HOME (por defecto ~/blue-team)
# =============================================================================
export BT_HOME="${BT_HOME:-$HOME/blue-team}"

# --- Historial más útil para reconstruir qué se hizo y cuándo ----------------
HISTSIZE=50000
SAVEHIST=50000
setopt extended_history inc_append_history hist_ignore_space hist_reduce_blanks

# --- Comodidad (solo si la herramienta está instalada) -----------------------
(( $+commands[batcat] )) && alias bat='batcat'
(( $+commands[eza] ))    && alias ll='eza -l --git --group-directories-first' && alias la='eza -la --group-directories-first'
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
[[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh
[[ -f /usr/share/doc/fzf/examples/completion.zsh ]]   && source /usr/share/doc/fzf/examples/completion.zsh

# --- Utilidades internas -----------------------------------------------------
_bt_gw()    { ip -4 route show default | awk '{print $3; exit}' }
_bt_if()    { ip -4 route show default | awk '{print $5; exit}' }
_bt_cidr()  { ip -4 -o addr show dev "$(_bt_if)" | awk '{print $4; exit}' }
_bt_red()   { # nombre corto de la red actual, para ordenar resultados
  local n; n=$(nmcli -t -f NAME,DEVICE connection show --active 2>/dev/null | awk -F: -v i="$(_bt_if)" '$2==i{print $1}')
  print -r -- "${${n:-red}//[^A-Za-z0-9_-]/_}" | tr 'A-Z' 'a-z'
}
_bt_dir()   { local d="$BT_HOME/redes/$(_bt_red)/$(date +%F)"; mkdir -p "$d"; print -r -- "$d" }
_bt_falta() { (( $+commands[$1] )) && return 1; print -P "%F{yellow}Falta '$1'.%f Lo instala kali/provisionar.sh, del repositorio."; return 0 }
_bt_vendor() { # MAC -> fabricante (o aviso de MAC privada/aleatoria)
  local mac=${1:l} pre v
  pre=${${mac//:/}[1,6]:u}
  v=$(grep -m1 -i "^$pre " /usr/share/nmap/nmap-mac-prefixes 2>/dev/null | cut -d' ' -f2-)
  if [[ -z $v ]] && (( 0x${mac[1,2]} & 2 )); then v="(MAC privada/aleatoria)"; fi
  print -r -- "${v:-desconocido}"
}

# --- Mi equipo ---------------------------------------------------------------
bt-escucha()   { ss -tulnp 2>/dev/null | awk 'NR==1 || $5 !~ /^(127\.|\[::1\])/' }                 # qué expongo a la red
# bt-firewall muestra las reglas de cada zona: esa consulta pide la contraseña (es normal).
bt-firewall()  { _bt_falta firewall-cmd && return; firewall-cmd --get-active-zones; echo; firewall-cmd --list-all-zones | awk '/\(active\)/,/^$/' }
bt-actualizar(){ sudo apt update && sudo apt full-upgrade && sudo apt autoremove }
bt-auditar()   { _bt_falta lynis && return; local f="$BT_HOME/host/lynis-$(date +%F).log"; mkdir -p "${f:h}"; sudo lynis audit system --no-colors | tee "$f"; print "\nGuardado en $f" }
bt-rootkits()  { _bt_falta rkhunter && return; sudo rkhunter --update -q; sudo rkhunter --check --sk --rwo; (( $+commands[chkrootkit] )) && sudo chkrootkit -q }
bt-malware()   { _bt_falta clamscan && return; clamscan -r -i --bell "${1:-$HOME/Downloads}" }      # bt-malware [carpeta]
bt-integridad(){ _bt_falta debsums && return; sudo debsums -c 2>/dev/null }                         # binarios de paquetes modificados
bt-logs()      { # qué pasó en las últimas N horas (default 24)
  local h=${1:-24}
  print -P "%F{cyan}== SSH: intentos fallidos ==%f";  journalctl -u ssh --since "-${h}h" --no-pager 2>/dev/null | grep -iE 'failed|invalid' | tail -15
  print -P "%F{cyan}== SSH/RDP: accesos aceptados ==%f"; journalctl --since "-${h}h" --no-pager 2>/dev/null | grep -iE 'Accepted (password|publickey)|gnome-remote-desktop.*(connect|session)' | tail -15
  print -P "%F{cyan}== sudo ==%f";                    journalctl _COMM=sudo --since "-${h}h" --no-pager 2>/dev/null | grep -i 'COMMAND=' | tail -15
  (( $+commands[fail2ban-client] )) && { print -P "%F{cyan}== fail2ban ==%f"; sudo fail2ban-client status sshd 2>/dev/null | tail -5 }
}

# --- La red donde estoy ------------------------------------------------------
bt-red() {  # contexto: IP, gateway, DNS, WiFi, VPN
  local gw=$(_bt_gw) mac
  mac=$(ip neigh show "$gw" 2>/dev/null | awk '{print $5; exit}')
  print "Red:      $(_bt_red)   ($(_bt_cidr) en $(_bt_if))"
  print "Gateway:  $gw  $mac  $(_bt_vendor ${mac:-00:00:00:00:00:00})"
  print "DNS DHCP: $(nmcli -g IP4.DNS dev show "$(_bt_if)" 2>/dev/null | tr '\n' ' ')"
  print "WiFi:     $(iw dev "$(_bt_if)" link 2>/dev/null | awk '/Connected to/{b=$3} /SSID/{s=$2} /signal/{g=$2" dBm"} END{print s, b, g}')"
  (( $+commands[warp-cli] )) && print "WARP:     $(warp-cli --accept-tos status 2>/dev/null | head -1)"
}

bt-hosts() {  # inventario de equipos en la LAN. Guarda y compara con el anterior.
  local d=$(_bt_dir) cidr=${1:-$(_bt_cidr)} out
  out="$d/hosts-$(date +%H%M).txt"
  if sudo -n true 2>/dev/null || [[ -t 0 ]] && (( $+commands[arp-scan] )) && sudo arp-scan -q -x -I "$(_bt_if)" "$cidr" 2>/dev/null | sort -t. -k4 -n -u > "$out.raw" && [[ -s "$out.raw" ]]; then :
  else  # sin root: ping a todos y leer la tabla ARP
    local base=${cidr%.*}
    for i in {1..254}; do (ping -c1 -W1 -q $base.$i &>/dev/null &) ; done; sleep 3
    ip neigh show dev "$(_bt_if)" | awk '$NF!="FAILED" && $NF!="INCOMPLETE"{print $1"\t"$3}' | sort -t. -k4 -n > "$out.raw"
  fi
  while read -r ip mac; do printf '%-15s %-18s %s\n' $ip $mac "$(_bt_vendor $mac)"; done < "$out.raw" | tee "$out"
  rm -f "$out.raw"
  print "\n$(wc -l < "$out") equipos. Guardado en $out"
  # Equipos nuevos respecto del inventario conocido de esta red
  local conocidos="$BT_HOME/redes/$(_bt_red)/conocidos.txt"
  if [[ -f $conocidos ]]; then
    local nuevos; nuevos=$(awk 'NR==FNR{k[$2]=1; next} !($2 in k)' "$conocidos" "$out")
    [[ -n $nuevos ]] && { print -P "%F{yellow}Equipos que NO están en conocidos.txt:%f"; print -r -- "$nuevos" }
  else
    cp "$out" "$conocidos"; print "Línea base creada: $conocidos (editala para dejar solo lo que reconocés)"
  fi
}

bt-puertos() {  # bt-puertos <ip|cidr|archivo> [opciones nmap]   servicios abiertos
  [[ -z $1 ]] && { print "uso: bt-puertos <ip|cidr|archivo-con-ips> [opciones nmap]"; return 1 }
  local d=$(_bt_dir) t=$1; shift
  local base="$d/nmap-${t//[^A-Za-z0-9.]/_}-$(date +%H%M)"
  if [[ -f $t ]]; then nmap -sV --version-light --open -T4 -iL "$t" -oA "$base" "$@"
  else                 nmap -sV --version-light --open -T4 "$t" -oA "$base" "$@"; fi
  print "\nGuardado en $base.{nmap,gnmap,xml}"
}
bt-puertos-todos() {  # bt-puertos-todos <archivo-con-ips> [nombre]   los 65.535 puertos TCP, de a 6 equipos
  # Fija un ritmo mínimo (sin él nmap se frena solo ante equipos que no responden) y, como la
  # notebook puede cambiar de antena y de red a mitad de camino, repite el grupo si mi IP cambió.
  [[ -f $1 ]] || { print "uso: bt-puertos-todos <archivo-con-ips> [nombre]"; return 1 }
  local d=$(_bt_dir) nombre=${2:-${1:t:r}} ips=(${(f)"$(<$1)"}) i=1 g=0 antes despues intento base
  local bit="$d/00-bitacora.txt"
  print "Inicio $nombre: $(date '+%F %T') · ${#ips} equipos · desde $(_bt_cidr)" >> $bit
  while (( i <= ${#ips} )); do
    (( g++ )); base="$d/puertos-todos-$nombre-g${(l:2::0:)g}"
    for intento in 1 2 3; do
      antes=$(_bt_cidr)
      nmap -sS -Pn -n -p- -T4 --min-rate 1500 --max-rate 2000 --max-retries 1 --open -oA "$base" ${ips[i,i+5]} >/dev/null 2>&1
      despues=$(_bt_cidr)
      [[ -n $antes && $antes == $despues ]] && break
      print "  grupo $g: mi dirección cambió ($antes -> $despues); repito" >> $bit
    done
    print "  grupo $g (${ips[i,i+5]}) desde $despues: $(date '+%T')" >> $bit
    (( i += 6 ))
  done
  print "Fin $nombre: $(date '+%F %T')" >> $bit
  print "Guardado en $d/puertos-todos-$nombre-g*.{nmap,gnmap,xml}"
}

bt-wifi() {  # todos los AP que anuncian mi SSID (o el que pases), con fabricante: detecta "gemelos"
  local ssid=${1:-$(iw dev "$(_bt_if)" link 2>/dev/null | awk '/SSID/{print $2}')}
  print "AP anunciando '$ssid':"
  local b ch sig sec uso
  nmcli -t -f SSID,BSSID,CHAN,SIGNAL,SECURITY,IN-USE dev wifi list --rescan yes 2>/dev/null | sed 's/\\:/-/g' \
    | awk -F: -v s="$ssid" -v OFS='|' '$1==s{print $2, $3, $4, $5, ($6=="*" ? "si" : "no")}' \
    | while IFS='|' read -r b ch sig sec uso; do
        b=${b//-/:}
        printf '%-18s canal=%-4s señal=%-3s %-10s %-27s %s\n' $b $ch $sig "$sec" "$(_bt_vendor $b)" "${${uso:#no}:+<- conectado}"
      done
}

bt-arp-vigia() {  # ¿cambió la MAC del gateway? (indicio de ARP spoofing)
  local gw=$(_bt_gw) f="$BT_HOME/redes/$(_bt_red)/gateway.mac" mac
  ping -c1 -W1 -q $gw &>/dev/null
  mac=$(ip neigh show "$gw" | awk '{print $5; exit}')
  [[ -z $mac ]] && { print "No pude resolver la MAC de $gw"; return 1 }
  mkdir -p "${f:h}"
  if [[ ! -f $f ]]; then print -r -- "$mac" > "$f"; print "Línea base guardada: $gw = $mac ($(_bt_vendor $mac))"
  elif [[ $(<$f) == $mac ]]; then print -P "%F{green}OK%f  $gw sigue en $mac ($(_bt_vendor $mac))"
  else print -P "%F{red}ALERTA%f  la MAC de $gw cambió: antes $(<$f), ahora $mac ($(_bt_vendor $mac))"; return 2; fi
  # MAC repetida en varias IP = otro indicio
  ip neigh show dev "$(_bt_if)" | awk '$5!=""{c[$5]++; ips[$5]=ips[$5]" "$1} END{for(m in c) if(c[m]>1) print "MAC duplicada "m":"ips[m]}'
}

# --- Panel (lo usa el comando `blue`) ----------------------------------------
bt-estado() {  # resumen del equipo en una pantalla.  -v: se actualiza cada 30 s
  if [[ $1 == -v ]]; then while true; do clear; bt-estado; sleep 30; done; return; fi
  local ok="%F{green}●%f" mal="%F{red}●%f" av="%F{yellow}●%f" t="%F{blue}" f="%f"
  local ifc=$(_bt_if) gw=$(_bt_gw) zona warp s linea n base mac
  print -P "${t}%BEQUIPO%b${f}  $(hostname) · $(date '+%d/%m %H:%M:%S')"
  print
  # Red
  if [[ -n $ifc ]]; then
    zona=$(firewall-cmd --get-zone-of-interface=$ifc 2>/dev/null)
    print -P "$ok Red        $(_bt_red)  $(_bt_cidr)  vía $gw"
    base="$BT_HOME/redes/$(_bt_red)/gateway.mac"; mac=$(ip neigh show "$gw" 2>/dev/null | awk '{print $5; exit}')
    if [[ -f $base && -n $mac ]]; then
      [[ $(<$base) == $mac ]] && print -P "$ok Gateway    MAC sin cambios ($mac)" || print -P "$mal Gateway    LA MAC CAMBIÓ: antes $(<$base), ahora $mac"
    fi
  else
    print -P "$av Red        sin conexión"
  fi
  if (( $+commands[warp-cli] )); then
    warp=$(warp-cli --accept-tos status 2>/dev/null | head -1 | sed 's/Status update: //')
    [[ $warp == Connected ]] && print -P "$ok WARP       conectado" || print -P "$av WARP       ${warp:-sin datos}"
  fi
  # Firewall
  if [[ $(systemctl is-active firewalld) == active ]]; then
    print -P "$ok Firewall   zona %B${zona:-por defecto}%b   (reglas: bt-firewall)"
  else
    print -P "$mal Firewall   APAGADO"
  fi
  # Puertos expuestos
  n=$(ss -tlnH 2>/dev/null | awk '$4 !~ /^(127\.|\[::1\])/{sub(/.*:/,"",$4); print $4}' | sort -un | paste -sd' ')
  print -P "$av Escucha    TCP: ${n:-ninguno}"
  # Servicios de protección
  linea=""
  for s in firewalld fail2ban auditd clamav-freshclam ssh; do
    [[ $(systemctl is-active $s 2>/dev/null) == active ]] && linea+="%F{green}$s%f " || linea+="%F{red}$s(apagado)%f "
  done
  print -P "  Servicios  $linea"
  print
  # Actividad de las últimas 24 h
  print -P "${t}%BÚLTIMAS 24 H%b${f}"
  n=$(journalctl --since -24h --no-pager -q _COMM=sshd + _COMM=sshd-session 2>/dev/null | grep -ciE 'failed password|invalid user|authentication failure')
  print -P "$( (( n > 0 )) && print -n $av || print -n $ok) SSH        $n intentos fallidos · $(journalctl --since -24h --no-pager -q _COMM=sshd + _COMM=sshd-session 2>/dev/null | grep -c 'Accepted ') ingresos"
  n=$(journalctl --since -24h --no-pager -q -u fail2ban 2>/dev/null | grep -c ' Ban ')
  print -P "$( (( n > 0 )) && print -n $av || print -n $ok) fail2ban   $n direcciones bloqueadas"
  print -P "  sudo       $(journalctl --since -24h --no-pager -q _COMM=sudo 2>/dev/null | grep -c 'COMMAND=') comandos como root"
  n=$(apt list --upgradable 2>/dev/null | grep -c upgradable)
  print -P "$( (( n > 5 )) && print -n $av || print -n $ok) Sistema    $n actualizaciones pendientes$([[ -f /var/run/reboot-required ]] && print -n ' · %F{yellow}reinicio pendiente%f')"
}

bt-vivo() {  # registro en vivo de accesos: SSH, sudo, fail2ban, escritorio remoto
  journalctl -f -n 30 -o short --no-hostname \
      _COMM=sshd + _COMM=sshd-session + _COMM=sudo + _COMM=su + _COMM=pkexec \
    + _SYSTEMD_UNIT=fail2ban.service + _COMM=gnome-remote-de 2>/dev/null \
  | awk '{ c="";
           if (/[Ff]ailed|[Ii]nvalid user|authentication failure| Ban |FAILED|incorrect password/) c="\033[31m";
           else if (/Accepted |session opened/) c="\033[32m";
           else if (/COMMAND=/) c="\033[33m";
           else if (/Unban|session closed|Disconnected/) c="\033[90m";
           print c $0 "\033[0m"; fflush() }'
}

# --- Captura y análisis de tráfico ------------------------------------------
bt-captura() {  # bt-captura [segundos=60] [filtro bpf]   (no necesita sudo: grupo wireshark)
  local d=$(_bt_dir) s=${1:-60} f="$d/captura-$(date +%H%M%S).pcapng"
  dumpcap -i "$(_bt_if)" -a duration:$s ${2:+-f "$2"} -w "$f" -q && print "Guardado en $f  ->  bt-resumen $f"
}
bt-resumen() {  # bt-resumen <pcap>   quién habla con quién y por qué protocolo
  [[ -r $1 ]] || { print "uso: bt-resumen <archivo.pcap>"; return 1 }
  tshark -r "$1" -q -z io,phs -z conv,ip 2>/dev/null | head -80
}
bt-ids() {  # bt-ids <pcap>   pasa una captura por Suricata (offline) y muestra alertas
  _bt_falta suricata && return; [[ -r $1 ]] || { print "uso: bt-ids <archivo.pcap>"; return 1 }
  local o="${1:r}-suricata"; mkdir -p "$o"
  [[ -f /var/lib/suricata/rules/suricata.rules ]] || { print "Bajando reglas (una sola vez)..."; sudo suricata-update -q }
  suricata -r "$1" -l "$o" -k none >/dev/null 2>&1
  if [[ -s $o/fast.log ]]; then cut -d' ' -f3- "$o/fast.log" | sort | uniq -c | sort -rn | head -30; else print "Sin alertas."; fi
  print "\nDetalle en $o/"
}
bt-zeek() {  # bt-zeek <pcap>   genera logs de Zeek (conn, dns, http, ssl...) junto a la captura
  _bt_falta zeek && return; [[ -r $1 ]] || { print "uso: bt-zeek <archivo.pcap>"; return 1 }
  local o="${1:r}-zeek" p=${1:A}; mkdir -p "$o" && (cd "$o" && zeek -C -r "$p") && ls "$o"
}

# --- Auditar servicios propios ----------------------------------------------
bt-tls() { _bt_falta testssl && return; testssl --quiet --color 2 "$@" }      # bt-tls host:443
bt-ssh() { _bt_falta ssh-audit && return; ssh-audit "$@" }                    # bt-ssh host
bt-imagen() { _bt_falta trivy && return; trivy image --severity HIGH,CRITICAL "$@" }  # bt-imagen nginx:latest

# --- Ayuda -------------------------------------------------------------------
bt-ayuda() {
  cat <<'EOF'
 SESIONES DE TRABAJO
   blue                  sesión defensiva (estado, registro en vivo, shell)
   dev [proyecto]        sesión de desarrollo (dev server, git)

 MI EQUIPO
   bt-estado [-v]        resumen del equipo en una pantalla (-v: en vivo)
   bt-vivo               accesos en vivo: SSH, sudo, fail2ban
   bt-escucha            puertos que expongo a la red
   bt-firewall           zonas activas y qué permite cada una
   bt-logs [horas]       SSH fallidos/aceptados, sudo, fail2ban
   bt-auditar            auditoría completa con Lynis (guarda informe)
   bt-rootkits           rkhunter + chkrootkit
   bt-malware [carpeta]  ClamAV (por defecto ~/Downloads)
   bt-integridad         binarios de paquetes alterados (debsums)
   bt-actualizar         apt update + full-upgrade

 LA RED DONDE ESTOY
   bt-red                IP, gateway, DNS, WiFi, VPN
   bt-hosts [cidr]       inventario de equipos; avisa los que no conocés
   bt-puertos <destino>  servicios abiertos (nmap), guarda resultados
   bt-puertos-todos <archivo> [nombre]   todos los puertos TCP, por grupos
   bt-wifi [ssid]        AP que anuncian mi SSID, con fabricante (gemelos)
   bt-arp-vigia          ¿cambió la MAC del gateway? (ARP spoofing)

 TRÁFICO
   bt-captura [seg] [filtro]   captura a pcap (sin sudo)
   bt-resumen <pcap>           protocolos y conversaciones
   bt-ids <pcap>               alertas de Suricata sobre la captura
   bt-zeek <pcap>              logs de Zeek sobre la captura

 SERVICIOS PROPIOS
   bt-tls host:puerto    configuración TLS (testssl)
   bt-ssh host           configuración SSH (ssh-audit)
   bt-imagen <imagen>    vulnerabilidades en imagen Docker (trivy)

 Resultados en $BT_HOME/redes/<red>/<fecha>/  y  $BT_HOME/host/
EOF
}
