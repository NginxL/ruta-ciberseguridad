# Fase 01 — Linux y línea de comandos

> **Antes de arrancar:** instalá Linux como **sistema de uso diario** (Ubuntu o Linux Mint). **No instales Kali todavía:** es una caja de herramientas, no un sistema para vivir. La idea es que te acostumbres a *habitar* Linux. Si no querés tocar tu equipo, usá una máquina virtual (VirtualBox) o WSL2 en Windows.
>
> **Duración orientativa:** 3 a 4 semanas, con 6 a 8 horas semanales · **Requisito:** [fase 00](../00-fundamentos/).

## Qué vas a saber hacer al terminar

- Moverte por el sistema y manipular archivos sin el mouse.
- Leer y cambiar permisos, y entender por qué importan.
- Encontrar qué procesos y servicios corren, y qué puertos escuchan.
- Leer los registros del sistema y sacarles una respuesta con tres comandos encadenados.
- Entrar a otro equipo por SSH con clave en vez de contraseña.

---

## 1. Por qué Linux manda en seguridad

La mayoría de los servidores del mundo corren Linux, y las herramientas de seguridad nacen ahí. El sistema te da control total: nada está escondido detrás de ventanitas.

- **Código abierto:** podés ver y modificar cómo funciona todo.
- **Todo es un archivo:** dispositivos, procesos y configuración se manejan como archivos.
- **La terminal es el centro:** rápida, automatizable y repetible.

> **Mentalidad:** no memorices comandos sueltos. Entendé qué querés hacer y aprendé a **combinar** herramientas chicas. El poder de Linux está en encadenarlas.

## 2. La terminal y el shell

La **terminal** es la ventana; el **shell** (normalmente **Bash**; en Kali, zsh) interpreta lo que escribís. El prompt `usuario@maquina:~$` espera órdenes.

Anatomía de un comando:

```text
ls   -l -a   /home/usuario
│    │       └─ argumento: sobre qué actúa
│    └─ opciones: cómo lo hace
└─ comando: qué hace
```

Tres cosas que ahorran horas:

- Casi todo comando tiene `--help` y una página de manual (`man ls`). Antes de buscar en internet, probá ahí.
- **Tab** completa nombres de comandos y de archivos. Usalo todo el tiempo.
- **Flecha arriba** y `Ctrl+R` recuperan comandos anteriores.

## 3. El sistema de archivos

Todo cuelga de la raíz `/` (no hay «C:» ni «D:»).

| Carpeta | Qué hay |
|---|---|
| `/home` | Las carpetas personales |
| `/etc` | La configuración del sistema (oro en seguridad) |
| `/var` | Datos que cambian; los registros están en `/var/log` |
| `/bin`, `/usr/bin` | Los programas |
| `/tmp` | Temporales: cualquiera puede escribir ahí |
| `/root` | La carpeta del superusuario |
| `/proc` | Una vista de los procesos y del kernel, como si fueran archivos |

Para moverte: `pwd` (dónde estás), `ls -la` (listar, con ocultos), `cd /ruta` (`cd ..` sube, `cd -` vuelve), `tree`.

Para buscar:

```bash
find /etc -name "*.conf"            # por nombre
find /home -type f -mtime -1        # archivos modificados en el último día
grep -r "PermitRootLogin" /etc/ssh  # por contenido
```

## 4. Manipular archivos

| Para | Comandos |
|---|---|
| Crear | `touch archivo`, `mkdir carpeta` |
| Copiar y mover | `cp origen destino`, `mv origen destino` |
| Borrar | `rm archivo`, `rm -r carpeta` (**no hay papelera**) |
| Ver | `cat`, `less` (se sale con `q`) |
| Ver el principio o el final | `head`, `tail` (`tail -f` sigue en vivo) |
| Editar | `nano` (fácil), `vim` (potente) |

> **Cuidado con `rm`:** `rm -rf` borra sin preguntar y sin vuelta atrás. Pensá dos veces antes de combinarlo con `sudo` y con rutas absolutas.

Aprendé ahora a salir de `vim`: `Esc`, después `:q!` y Enter (sale sin guardar).

## 5. Usuarios, permisos y sudo

La mitad de la seguridad en Linux son permisos mal puestos.

### 5.1 Quién es quién

- Cada persona y cada servicio tiene un **usuario**, y cada usuario pertenece a uno o más **grupos**.
- `root` es el superusuario: puede todo.
- `whoami` dice quién sos; `id` muestra tus grupos.
- `/etc/passwd` lista los usuarios; `/etc/shadow` guarda las contraseñas en forma de *hash* y solo lo lee root.

### 5.2 Leer un permiso

```text
-rwxr-xr--  1  ana  ventas  1200  script.sh
│└┬┘└┬┘└┬┘     │    └─ grupo
│ │  │  └─ otros: solo leer
│ │  └─ grupo: leer y ejecutar
│ └─ dueña: leer, escribir y ejecutar
└─ tipo: - archivo, d carpeta, l enlace
```

**r** es leer, **w** escribir y **x** ejecutar (en una carpeta, **x** es poder entrar).

### 5.3 Cambiarlos

```bash
chmod +x script.sh          # hacerlo ejecutable
chmod 640 notas.txt         # en octal
chown ana:ventas notas.txt  # cambiar dueña y grupo
```

> **Octal en diez segundos:** r=4, w=2, x=1. Sumás por bloque: 7=rwx, 6=rw-, 5=r-x, 4=r--. Entonces `chmod 644` es `rw- r-- r--`.

### 5.4 sudo

`sudo <comando>` ejecuta ese comando como root. Quién puede usarlo y para qué se define en `/etc/sudoers` (se edita solo con `visudo`). Cada uso queda registrado.

### 5.5 Lo que mira quien audita un sistema

- **Archivos que cualquiera puede modificar** en lugares sensibles.
- **El bit SUID:** un programa con SUID corre con los permisos de su dueño, no con los tuyos. Si el dueño es root y el programa tiene una falla, es una escalera directa. Se listan con `find / -perm -4000 -type f 2>/dev/null`.
- **Reglas de `sudoers` demasiado amplias.**

No hace falta que sepas explotarlos: alcanza con entender por qué un permiso de más es un problema.

## 6. Procesos y servicios

Un **proceso** es un programa corriendo; un **servicio** o demonio corre en segundo plano.

```bash
ps aux                    # todos los procesos
top                       # en vivo (o htop, o btop)
kill 1234                 # pedirle al proceso 1234 que termine
kill -9 1234              # obligarlo
systemctl status ssh      # estado de un servicio
systemctl list-units --type=service --state=running
```

**Tareas programadas:** `crontab -l` muestra las tuyas; las del sistema están en `/etc/cron*`. Es uno de los primeros lugares donde se busca cuando algo «vuelve solo».

## 7. Instalar software

En Debian, Ubuntu y Kali el gestor de paquetes es `apt`:

```bash
sudo apt update && sudo apt upgrade   # actualizar todo
sudo apt install nmap                 # instalar
sudo apt remove nmap                  # quitar
apt search wireshark                  # buscar
```

Mantener el sistema actualizado es la medida de seguridad más aburrida y de las más efectivas.

También vas a usar `pip` (Python) y `git clone` (repositorios). Antes de correr un script que bajaste de internet, **leelo**.

## 8. Redes desde la terminal

Acá enganchás la fase 00 con comandos reales:

| Comando | Para qué |
|---|---|
| `ip a` | Tus interfaces y direcciones |
| `ip route` | Tu gateway |
| `ip neigh` | La tabla ARP |
| `ping host` | Ver si responde |
| `ss -tuln` | Qué puertos escucha tu equipo |
| `dig nombre`, `nslookup nombre` | Consultar el DNS |
| `curl -I https://example.com` | Ver los encabezados de una respuesta HTTP |
| `wget url` | Descargar |
| `ssh usuario@host` | Entrar a otro equipo |
| `nc` (netcat) | La navaja suiza de las conexiones |

### SSH con clave, no con contraseña

Una contraseña se puede adivinar probando; una clave, en la práctica, no.

```bash
ssh-keygen -t ed25519              # crea tu par de claves
ssh-copy-id usuario@servidor       # copia la pública al servidor
ssh usuario@servidor               # ya no pide la contraseña del usuario
```

La clave **privada** (`~/.ssh/id_ed25519`) no sale nunca de tu equipo y no se sube a ningún repositorio.

## 9. Los registros: la memoria del sistema

Cuando algo pasa, queda escrito. Saber leerlo es la mitad del trabajo defensivo.

```bash
journalctl -u ssh --since "1 hour ago"   # lo que dijo un servicio
journalctl -p err -b                     # errores desde el último arranque
journalctl -f                            # en vivo
sudo tail -f /var/log/auth.log           # ingresos y sudo (en Debian y Ubuntu, si existe)
last                                     # últimos ingresos
```

## 10. El superpoder: tuberías y filtros

La **tubería** (*pipe*) `|` pasa la salida de un comando a otro. Encadenando herramientas chicas resolvés cosas enormes.

```bash
ps aux | grep firefox
awk '{print $1}' access.log | sort | uniq -c | sort -rn | head
ss -tuln > puertos.txt
```

| Herramienta | Para qué |
|---|---|
| `grep` | Quedarse con las líneas que coinciden (`-i` sin distinguir mayúsculas, `-v` las que no, `-r` en carpetas) |
| `sort`, `uniq -c` | Ordenar y contar repetidos |
| `cut`, `awk` | Quedarse con una columna |
| `sed` | Reemplazar texto |
| `wc -l` | Contar líneas |
| `>` y `>>` | Mandar la salida a un archivo (pisando o agregando) |
| `2>/dev/null` | Descartar los mensajes de error |

> **Esto te abre la cabeza:** contar qué direcciones aparecen más veces en un registro es análisis de seguridad real, hecho con seis comandos básicos.

## 11. Errores comunes

- **Usar `sudo` para todo.** Si algo pide permisos, primero preguntate por qué.
- **Copiar comandos sin leerlos.** Pegalos en [explainshell](https://explainshell.com/) y mirá qué hace cada parte.
- **`chmod 777` para «que ande».** Anda, sí: para vos y para cualquiera.
- **Pelearse con el editor.** Empezá con `nano`; `vim` puede esperar.

## 12. Recursos recomendados

- **OverTheWire, Bandit:** un juego por SSH que enseña Linux resolviendo niveles. Casi obligatorio.
- **TryHackMe, «Linux Fundamentals» 1, 2 y 3:** práctico y progresivo.
- **Linux Journey:** teoría clara y gratuita.
- **s4vitar (en español):** videos y directos sobre Linux.
- Una **hoja de comandos** al lado del teclado las primeras semanas.

## 13. Ejercicios prácticos

1. **Sobreviví una semana sin el mouse:** hacé todo lo que puedas desde la terminal.
2. **Bandit:** completá los niveles 0 a 15 y anotá qué aprendiste en cada uno.
3. **Permisos:** creá un script, hacelo ejecutable, cambiale el dueño y leé los permisos a ojo.
4. **Caza de procesos:** encontrá un proceso con `ps aux | grep` y terminalo.
5. **Detective de registros:** con `journalctl` y tuberías, sacá los cinco mensajes de error más repetidos de tu sistema.
6. **Mapeá tus puertos:** con `ss -tuln`, mirá qué escucha en tu máquina. ¿Sabés qué es cada cosa?
7. **Buscá los SUID:** listalos con el `find` de la sección 5.5 y elegí tres para averiguar qué hacen.
8. **SSH con clave:** creá un par de claves y usalo para entrar a una máquina virtual tuya.
9. **Mirá tus propios ingresos:** entrá por SSH a tu máquina virtual, errá la contraseña a propósito y encontrá el intento en los registros.

## 14. Cómo saber que terminaste

Estás para la fase 02 cuando podés, **sin buscar**:

- [ ] Moverte por el sistema de archivos y manipular archivos con soltura.
- [ ] Leer un permiso `rwx` y cambiarlo con `chmod`, también en octal.
- [ ] Explicar qué hace `sudo` y por qué hay que tener cuidado.
- [ ] Explicar qué es el bit SUID y por qué importa.
- [ ] Encontrar y terminar un proceso por nombre o por número.
- [ ] Instalar un programa con `apt`.
- [ ] Ver tus direcciones, tus puertos abiertos y consultar el DNS desde la consola.
- [ ] Encontrar en los registros un ingreso fallido.
- [ ] Encadenar al menos tres comandos para responder una pregunta.
- [ ] Salir de `vim` sin entrar en pánico.

## 15. Glosario de la fase

- **Shell:** el programa que interpreta tus comandos.
- **Prompt:** la línea que espera un comando.
- **Ruta** (*path*): la ubicación de un archivo o una carpeta.
- **Root:** el superusuario; tiene todos los permisos.
- **sudo:** ejecutar un comando como root.
- **chmod y chown:** cambiar permisos y cambiar dueño.
- **SUID:** permiso especial que hace correr un programa como su dueño.
- **Proceso:** programa en ejecución.
- **Demonio:** proceso que corre en segundo plano.
- **PID:** el número que identifica a un proceso.
- **cron:** el servicio de tareas programadas.
- **apt:** el gestor de paquetes de Debian, Ubuntu y Kali.
- **Tubería** (`|`): pasa la salida de un comando a otro.
- **Redirección** (`>`): manda la salida a un archivo.
- **grep:** filtra texto por patrón.
- **Registro** (*log*): donde un programa anota lo que hace.
- **Página de manual:** la documentación de un comando (`man`).

---

[← Fase 00 — Fundamentos](../00-fundamentos/) · [Índice de la ruta](../) · [Fase 02 — Scripting →](../02-scripting/)
