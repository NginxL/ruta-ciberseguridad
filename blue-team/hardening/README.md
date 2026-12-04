# Endurecimiento

Un script, [`endurecer.sh`](endurecer.sh), que deja una estación de trabajo Debian o Kali en un estado conocido y más difícil de atacar. Está pensado para una notebook que se mueve entre redes: la de tu casa o tu oficina, y las de cafés y hoteles.

> Cambia la configuración del sistema. Usalo en un equipo tuyo y leelo antes de correrlo.

## Uso

```bash
# Lo más cerrado: ninguna red acepta conexiones entrantes
sudo bash blue-team/hardening/endurecer.sh

# Aceptar SSH solo en una red de confianza
sudo bash blue-team/hardening/endurecer.sh --red-confiable "<nombre de la conexión>"

# Lo mismo, y además escritorio remoto en esa red
sudo bash blue-team/hardening/endurecer.sh --red-confiable "<nombre de la conexión>" --puertos "3389/tcp"
```

El nombre de la conexión es el que muestra `nmcli connection show`. Todas las opciones: `bash blue-team/hardening/endurecer.sh --help`.

## Qué hace

| Bloque | Qué cambia | Archivo |
|---|---|---|
| Firewall | Zona por defecto `public` sin nada entrante. Zona `confiable` con SSH y los puertos que pidas, atada a una sola conexión de NetworkManager | — (firewalld) |
| SSH | Sin ingreso de root, sin X11, solo tu usuario, tres intentos. Solo clave si ya tenés una en `authorized_keys`; si no, sigue aceptando contraseña y te avisa | [`archivos/sshd-10-blue-team.conf`](archivos/sshd-10-blue-team.conf) |
| fail2ban | Bloquea por una hora la dirección que falla cuatro veces en diez minutos | [`archivos/fail2ban-blue-team.local`](archivos/fail2ban-blue-team.local) |
| Kernel | Filtrado de ruta inversa, sin redirecciones ICMP, menos información para procesos sin privilegios | [`archivos/sysctl-90-blue-team.conf`](archivos/sysctl-90-blue-team.conf) |
| auditd | Registra cambios en cuentas, sudoers, SSH, cron, systemd, módulos del kernel y comandos como root | [`../detecciones/auditd/blue-team.rules`](../detecciones/auditd/blue-team.rules) |
| Privacidad WiFi | Dirección física aleatoria al buscar redes; direcciones IPv6 temporales | [`archivos/nm-90-blue-team-privacidad.conf`](archivos/nm-90-blue-team-privacidad.conf) |

Cada bloque es independiente: si uno no te sirve, comentalo.

## Qué no hace

- **No cifra el disco.** Eso se decide al instalar el sistema.
- **No pasa SSH a solo clave** si todavía no cargaste una: te dejaría afuera.
- **No toca `ip_forward`**, porque Docker lo necesita.
- **No instala un antivirus residente.** ClamAV se usa a demanda con `bt-malware`.

## Deshacer

De cada archivo que reemplaza queda una copia en `/root/blue-team-backup-<fecha>/`, junto con el registro de lo que hizo. Para volver atrás:

```bash
sudo rm /etc/ssh/sshd_config.d/10-blue-team.conf /etc/fail2ban/jail.d/blue-team.local \
        /etc/sysctl.d/90-blue-team.conf /etc/audit/rules.d/blue-team.rules \
        /etc/NetworkManager/conf.d/90-blue-team-privacidad.conf
sudo systemctl reload ssh && sudo systemctl restart fail2ban && sudo sysctl --system && sudo augenrules --load
```

El firewall se revisa con `firewall-cmd --list-all-zones` y se ajusta con `firewall-cmd --permanent`.

## Comprobar que quedó bien

```bash
bt-estado                                              # resumen
firewall-cmd --get-active-zones                        # qué zona tiene cada interfaz
sudo sshd -T | grep -E 'permitroot|passwordauth|x11'   # configuración efectiva de SSH
sudo auditctl -l                                       # reglas de auditd cargadas
sudo lynis audit system                                # auditoría general (o bt-auditar)
```

## Estado

La configuración que aplica este script es la que uso en mi equipo (Kali rolling). El script en sí se reescribió para que no dependa de ese equipo —opciones en vez de valores fijos, archivos separados— y **esa versión todavía no se corrió de punta a punta en una máquina limpia**. Si lo probás, contanos cómo te fue.
