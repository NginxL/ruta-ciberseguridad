# Comandos `bt-*`

Un solo archivo, [`blue-team.zsh`](blue-team.zsh), con funciones de zsh para el trabajo defensivo de todos los días. Se carga desde `~/.zshrc`.

## Instalación

```bash
bash kali/instalar-usuario.sh --sin-escritorio
```

O a mano: copiá `blue-team.zsh` donde quieras y agregá a tu `~/.zshrc`:

```zsh
. /ruta/a/blue-team.zsh
```

Los resultados se guardan en `$BT_HOME` (por defecto `~/blue-team`). Para cambiarlo, definí `BT_HOME` antes de cargar el archivo.

## Comandos

### Mi equipo

| Comando | Qué hace | Necesita |
|---|---|---|
| `bt-estado [-v]` | Resumen en una pantalla: red, gateway, firewall, puertos expuestos, servicios de protección y actividad de las últimas 24 h. Con `-v` se actualiza cada 30 s | — |
| `bt-vivo` | Registro en vivo de accesos: SSH, sudo, fail2ban, escritorio remoto | — |
| `bt-escucha` | Puertos que tu equipo expone a la red | — |
| `bt-firewall` | Zonas activas de firewalld y qué permite cada una | firewalld |
| `bt-logs [horas]` | SSH fallidos y aceptados, sudo y fail2ban de las últimas horas (24 por defecto) | — |
| `bt-auditar` | Auditoría completa con Lynis; guarda el informe en `$BT_HOME/host/` | lynis, sudo |
| `bt-rootkits` | rkhunter y chkrootkit | rkhunter, sudo |
| `bt-malware [carpeta]` | ClamAV sobre una carpeta (por defecto `~/Downloads`) | clamav |
| `bt-integridad` | Archivos de paquetes que no coinciden con el original | debsums, sudo |
| `bt-actualizar` | `apt update`, `full-upgrade` y `autoremove` | sudo |

### La red donde estoy

| Comando | Qué hace | Necesita |
|---|---|---|
| `bt-red` | Dirección, gateway (con fabricante), DNS, WiFi y VPN | — |
| `bt-hosts [cidr]` | Inventario de equipos de la LAN. Lo guarda y avisa cuáles no están en `conocidos.txt` | arp-scan (opcional) |
| `bt-puertos <ip\|cidr\|archivo>` | Servicios abiertos con nmap | nmap |
| `bt-puertos-todos <archivo> [nombre]` | Los 65.535 puertos TCP, de a seis equipos, con bitácora | nmap |
| `bt-wifi [ssid]` | Todas las antenas que anuncian tu red, con fabricante: sirve para detectar gemelos | NetworkManager |
| `bt-arp-vigia` | Avisa si cambió la dirección física del gateway (indicio de ARP spoofing) | — |

### Tráfico

| Comando | Qué hace | Necesita |
|---|---|---|
| `bt-captura [seg] [filtro]` | Captura a un archivo `.pcapng`, sin sudo | dumpcap, grupo `wireshark` |
| `bt-resumen <pcap>` | Protocolos y conversaciones de una captura | tshark |
| `bt-ids <pcap>` | Pasa la captura por Suricata sin conexión y resume las alertas | suricata |
| `bt-zeek <pcap>` | Genera los registros de Zeek al lado de la captura | zeek |

### Servicios propios

| Comando | Qué hace | Necesita |
|---|---|---|
| `bt-tls host:puerto` | Revisa la configuración TLS | testssl.sh |
| `bt-ssh host` | Revisa la configuración SSH | ssh-audit |
| `bt-imagen <imagen>` | Vulnerabilidades altas y críticas de una imagen de Docker | trivy |

Si falta una herramienta, el comando te lo dice en vez de fallar.

## Dónde queda cada cosa

```
$BT_HOME/
├── redes/<red>/conocidos.txt      inventario de equipos que reconocés (lo editás vos)
├── redes/<red>/gateway.mac        línea base del gateway
├── redes/<red>/<fecha>/           evidencia de ese día: inventarios, nmap, capturas, bitácora
└── host/                          auditorías del propio equipo
```

`<red>` es el nombre de la conexión activa en NetworkManager, en minúsculas.

## Cosas que aprendimos usándolos

- **Escaneo de todos los puertos:** si a nmap le ponés solo un tope de velocidad (`--max-rate`), ante equipos que no responden se frena solo y puede tardar horas. `bt-puertos-todos` fija también un piso (`--min-rate`).
- **La notebook puede cambiar de red sin avisar.** Una misma WiFi puede entregar redes distintas según la antena a la que te conectes. Si eso pasa a mitad de un escaneo, los resultados no sirven. Por eso `bt-puertos-todos` compara tu dirección antes y después de cada grupo, y lo repite si cambió.
- **`--open` esconde equipos:** nmap no lista los equipos sin puertos abiertos. Que un equipo no figure no quiere decir que no esté.
- **Direcciones físicas privadas:** los celulares usan una dirección aleatoria por red. `bt-hosts` las marca como «MAC privada/aleatoria» en vez de inventar un fabricante.

## Agregar un comando

1. Escribí la función en `blue-team.zsh`, en la sección que corresponda, con un comentario de una línea que diga cómo se usa.
2. Sumala a `bt-ayuda`.
3. Si guarda resultados, usá `_bt_dir` para que queden en la carpeta del día.
4. No uses `path` como nombre de variable: en zsh pisa `PATH`.
5. Probá que el archivo sigue cargando: `zsh -n blue-team.zsh`.
