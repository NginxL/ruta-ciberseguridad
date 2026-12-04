# 04 — Comandos como root que no reconozco

**Hipótesis:** alguien ejecutó comandos como root en mi equipo, o dejó algo para volver a entrar, sin que yo lo sepa.

**Por qué buscarla:** con root se puede todo, incluso borrar los rastros. Los primeros minutos después de obtenerlo suelen ser siempre los mismos: crear una cuenta, tocar sudoers, agregar una clave de SSH, dejar una tarea programada o un servicio.

**Técnica de ATT&CK:** T1548.003 (*Sudo and Sudo Caching*), T1136.001 (*Create Account: Local Account*), T1053.003 (*Cron*), T1543.002 (*Systemd Service*), T1098.004 (*SSH Authorized Keys*).

**Tiempo estimado:** 20 minutos.

**Dónde aplica:** equipo propio, con las reglas de [`detecciones/auditd/`](../detecciones/auditd/) instaladas.

## Datos que necesitás

| Dato | De dónde sale | ¿Lo tenés? |
|---|---|---|
| Comandos ejecutados como root | auditd, clave `root_cmd` | Desde que corriste [`endurecer.sh`](../hardening/endurecer.sh) |
| Cambios en cuentas, sudoers, SSH, cron y systemd | auditd, claves `identidad`, `sudoers`, `sshd`, `cron`, `persistencia` | Ídem |
| Ingresos y uso de sudo | journal | Sí (`bt-logs`) |

auditd solo registra desde que se instalaron las reglas. Lo anterior no está.

## Búsqueda

### 1. Panorama

```bash
bt-logs 168          # última semana: SSH fallidos y aceptados, sudo, fail2ban
```

**Para mirar de cerca:** ingresos por SSH que no hiciste; uso de sudo en horarios en que no estabas.

### 2. Qué programas corrieron como root

```bash
sudo ausearch -k root_cmd --start this-week -i | grep -oP 'exe=\S+' | sort | uniq -c | sort -rn | head -40
```

**Normal:** `apt`, `dpkg`, `systemctl`, tus herramientas de siempre.

**Para mirar de cerca:**

- intérpretes y descargas lanzados como root: `curl`, `wget`, `nc`, `python`, `perl`, `bash -c`;
- ejecutables fuera de las carpetas del sistema: `/tmp`, `/dev/shm`, `/home/...`, `/var/tmp`;
- `useradd`, `usermod`, `passwd`, `visudo`, `chattr` que no corriste vos.

Para ver el detalle de uno:

```bash
sudo ausearch -k root_cmd --start this-week -i -x /usr/bin/curl
```

### 3. Fuera de horario

```bash
sudo ausearch -k root_cmd --start this-week -i | grep -oP '^type=SYSCALL msg=audit\(\K[^.]+' | awk '{print $2}' | cut -d: -f1 | sort | uniq -c
```

Muestra cuántos comandos hubo en cada hora del día. Actividad a las tres de la mañana en una notebook que estaba cerrada merece una explicación.

### 4. Cuentas y privilegios

```bash
for clave in identidad sudoers; do sudo ausearch -k $clave --start this-week -i; done | grep -E 'exe=|name=' | head -40
awk -F: '$3 == 0 {print $1}' /etc/passwd      # cuentas con identificador 0: debería estar solo root
getent group sudo                              # quién puede usar sudo
```

**Para mirar de cerca:** una cuenta que no creaste; alguien de más en el grupo `sudo`; un archivo nuevo en `/etc/sudoers.d/`.

### 5. Formas de volver a entrar

```bash
for clave in cron persistencia sshd; do sudo ausearch -k $clave --start this-week -i; done | grep -E 'exe=|name=' | head -40
systemctl list-unit-files --state=enabled --type=service | head -60
ls -la /etc/cron.d/ /etc/systemd/system/ ~/.ssh/authorized_keys 2>/dev/null
sudo ls -la /root/.ssh/ 2>/dev/null
```

**Para mirar de cerca:** un servicio o una tarea que no reconocés; una clave en `authorized_keys` que no es tuya.

### 6. Integridad de lo instalado

```bash
bt-integridad        # archivos de paquetes que no coinciden con el original
bt-rootkits
```

## Conclusión

| Resultado | Qué hacer |
|---|---|
| Algo que no hiciste vos y no tiene explicación | Tratá el equipo como comprometido: desconectalo de la red, no lo apagues, y cambiá tus contraseñas **desde otro equipo** |
| Todo tiene explicación | Anotá la fecha |
| No había reglas de auditd | No concluyente: instalalas y repetí en una semana |

## Qué se puede automatizar

Las reglas de [`detecciones/sigma/`](../detecciones/sigma/) cubren los pasos 4 y 5. Falta una para el paso 2 (intérpretes y descargas como root): es una buena primera contribución.
