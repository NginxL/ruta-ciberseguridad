# Kali como estación de trabajo defensiva

Kali viene preparado para atacar. Estos scripts lo dejan preparado para defender: herramientas de auditoría y detección, el equipo endurecido, los comandos `bt-*` y una terminal cómoda para trabajar.

Es **provisioning por script, no una imagen**: partís de un Kali instalado por vos, leés qué hace cada paso y corrés lo que querés. Así sabés qué tiene tu equipo, y se puede repetir.

> Cambia la configuración del sistema. Usalo en un equipo tuyo. Ver el [aviso legal](../AVISO-LEGAL.md).

## Uso

```bash
git clone https://github.com/Ramitalab/ruta-ciberseguridad.git
cd ruta-ciberseguridad

# Todo
sudo bash kali/provisionar.sh --red-confiable "<nombre de tu conexión>"

# Sin tocar el firewall ni SSH
sudo bash kali/provisionar.sh --sin-endurecer

# Solo lo que vive en tu carpeta personal (no pide root)
bash kali/instalar-usuario.sh
```

`<nombre de tu conexión>` es la red donde querés poder entrar a este equipo por SSH; es el nombre que muestra `nmcli connection show`. Sin esa opción, ninguna red acepta conexiones entrantes.

Todas las opciones: `bash kali/provisionar.sh --help`.

## Qué hace `provisionar.sh`

| Paso | Qué | Detalle |
|---|---|---|
| 1 | Actualiza el sistema | `apt full-upgrade`; se saltea con `--sin-upgrade` |
| 2 | Instala herramientas | Lista abajo. Una por una: si un paquete falla, sigue con el resto y te avisa al final |
| 3 | Ajusta servicios | Suricata, Zeek, arpwatch y el demonio de ClamAV quedan **apagados** (se usan a demanda). Las firmas de ClamAV se actualizan solas. Tu usuario entra al grupo `wireshark` para capturar sin root |
| 4 | Endurece | Corre [`blue-team/hardening/endurecer.sh`](../blue-team/hardening/); se saltea con `--sin-endurecer` |
| 5 | Instala lo del usuario | Corre `instalar-usuario.sh` con tu usuario |

### Paquetes

| Para | Paquetes |
|---|---|
| Auditar y endurecer el equipo | lynis, debsums, checksec, apparmor-utils, apparmor-profiles, needrestart, apt-listchanges |
| Malware, rootkits e integridad | clamav, clamav-freshclam, rkhunter, chkrootkit, unhide, yara, aide |
| Registro y respuesta | auditd, fail2ban, acct |
| Red | nmap, suricata, zeek, arpwatch, p0f, tshark, termshark, fping, arp-scan |
| Auditar servicios propios | testssl.sh, ssh-audit, trivy, enum4linux-ng, sigma-cli |
| Terminal | fzf, bat, eza, zoxide, btop, ncdu, jq |
| Escritorio (opcional) | kitty, tmux, starship, lazygit, git-delta, fd-find, fonts-jetbrains-mono |

Algunos paquetes pueden no estar o estar rotos en tu versión de Kali (me pasó con `zeek`). El script sigue y los lista al final.

## Qué hace `instalar-usuario.sh`

No necesita root y se puede correr solo.

| Qué | Dónde queda |
|---|---|
| Comandos `bt-*` | `~/blue-team/shell/blue-team.zsh` |
| Sesión `blue` | `~/.local/bin/blue` |
| Sesión `dev` | `~/.local/bin/dev` |
| Terminal kitty | `~/.config/kitty/kitty.conf` |
| tmux | `~/.config/tmux/tmux.conf` |
| Prompt starship | `~/.config/starship.toml` |
| lazygit | `~/.config/lazygit/config.yml` |
| Atajos y colores de zsh | `~/.config/zsh/escritorio.zsh` |
| Ficha de alcance | `~/blue-team/ALCANCE.md` (solo si no hay una) |
| Dos líneas de carga | Al final de `~/.zshrc` |

Con `--sin-escritorio` instala solo los comandos `bt-*`, la sesión `blue` y la ficha de alcance.

**Antes de pisar un archivo guarda el anterior** en `~/blue-team/setup/respaldo-<fecha>/`, y al terminar te dice cómo deshacer:

```bash
bash kali/instalar-usuario.sh --restaurar ~/blue-team/setup/respaldo-<fecha>
```

Para usar otra carpeta en vez de `~/blue-team`, definí `BT_HOME` (y exportala en tu `~/.zshrc`).

## Las sesiones

Dos comandos que arman un espacio de trabajo en tmux. Cerrar la ventana no corta la sesión; el mismo comando la retoma.

### `blue`: sesión defensiva

```
┌──────────────────────┬─────────────────────┐
│                      │ bt-estado -v        │
│  trabajo             ├─────────────────────┤
│                      │ bt-vivo             │
│                      ├─────────────────────┤
│                      │ shell               │
└──────────────────────┴─────────────────────┘      ventana 2 (Alt+2): btop
```

A la izquierda, una terminal en `~/blue-team` con la ayuda de los comandos a la vista. A la derecha, el estado del equipo, los accesos en vivo y una terminal libre.

`blue -c` cierra la sesión. Si querés que el panel de trabajo arranque con otra cosa (tu editor, un gestor de archivos), definí `BLUE_PROGRAMA` en tu `~/.zshrc`:

```bash
export BLUE_PROGRAMA="nvim ALCANCE.md"
```

### `dev`: sesión de desarrollo

`dev [proyecto]` abre el proyecto con una terminal, el servidor de desarrollo (lo detecta de `package.json`) y lazygit. No es de seguridad; está porque forma parte del mismo escritorio. `DEV_PROGRAMA` hace lo mismo que `BLUE_PROGRAMA`.

## La ficha de alcance

[`plantillas/ALCANCE.md`](plantillas/ALCANCE.md) se copia a `~/blue-team/ALCANCE.md` y es lo primero que tenés que completar: **quién te autorizó, qué red, qué pruebas y qué queda afuera**. Es un archivo de texto, no tiene magia, pero te obliga a escribirlo antes de escanear. Si no podés completarlo, todavía no tenés permiso.

Queda en tu equipo. No lo subas a ningún lado: describe una red real.

## Colores

La configuración de kitty, tmux, starship, lazygit y fzf usa una misma paleta, naranja sobre negro. Si preferís otra, los colores están agrupados dentro de cada archivo de [`dotfiles/`](dotfiles/).

El resto del tema (fondo, barra, pantalla de ingreso, GRUB, animación de arranque) es un extra personal que se instala aparte: [`extras/tema-eva/`](extras/tema-eva/).

## Qué no hace

- **No instala Kali ni particiona el disco.**
- **No cifra el disco:** se decide al instalar.
- **No toca la configuración de GNOME** (extensiones, atajos, dock, fondo): depende demasiado de cada equipo. Si querés el tema visual, está en [`extras/`](extras/) y se instala a mano.
- **No desinstala** las herramientas ofensivas de Kali.

## Estado

| Parte | Estado |
|---|---|
| `instalar-usuario.sh` | Probado: instalación, segunda corrida sin cambios, `--sin-escritorio` y `--restaurar` |
| `provisionar.sh` y `endurecer.sh` | Revisados con `shellcheck`. Aplican la configuración que uso en mi equipo, pero **esta versión todavía no se corrió en una máquina limpia** |
| Sesiones `blue` y `dev` | Probadas en un tmux aparte: arman los paneles, respetan `BLUE_PROGRAMA` y `DEV_PROGRAMA`, y cierran bien |

Si lo probás en una máquina virtual, contame cómo te fue: hay un issue para eso.
