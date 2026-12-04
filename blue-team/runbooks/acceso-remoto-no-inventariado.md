# Acceso remoto no inventariado

**Cuándo usarlo:** en un relevamiento aparece RDP (3389), VNC (5900), AnyDesk (7070) o SSH (22) en un equipo donde no lo esperabas; o saltó la regla de Suricata 1000004 (consulta DNS de un cliente AnyDesk).

**Tiempo estimado:** veinte minutos por equipo.

**Necesitás:** los comandos `bt-*` y acceso al equipo en cuestión, o a quien lo usa.

## Antes de empezar

- [ ] La red y los equipos son míos o los administro con autorización.
- [ ] Tengo, o voy a armar, una lista de **qué accesos remotos están permitidos**: en qué equipo, con qué programa y para quién.

## Qué significa

Un programa de acceso remoto es una puerta al equipo. Puede estar ahí porque soporte técnico lo instaló una vez y quedó, porque alguien lo usa para trabajar desde su casa, o porque lo instaló un atacante: los programas de acceso remoto legítimos son una de las formas más comunes de mantener el acceso a un equipo comprometido, justamente porque no los marca ningún antivirus.

El problema no es el programa. Es **no saber que está**.

## Pasos

### 1. Confirmar qué hay

```bash
bt-puertos 192.0.2.44 -p 22,3389,5900-5901,7070
```

| Puerto | Programa | Nota |
|---|---|---|
| 3389/tcp | RDP (escritorio remoto de Windows, GNOME Remote Desktop) | Viene con el sistema; hay que activarlo a propósito |
| 5900/tcp | VNC | Muchas veces sin cifrado y con contraseña corta |
| 7070/tcp | AnyDesk, conexión directa en la red local | Indica que el programa está corriendo |
| 22/tcp | SSH | Esperable en servidores y equipos de red; raro en una computadora de escritorio |

Otros programas (TeamViewer, RustDesk y similares) no abren un puerto fijo: salen hacia sus servidores. Esos se ven en el tráfico (paso 3), no en un escaneo.

### 2. Preguntar a quien usa el equipo

- ¿Sabías que está instalado? ¿Quién lo instaló y cuándo?
- ¿Lo usás? ¿Quién más se conecta?
- ¿Tiene contraseña fija de acceso desatendido, o pide aceptar cada conexión?

### 3. Mirar el tráfico

```bash
bt-captura 300 "host 192.0.2.44 and port 53"
bt-resumen <archivo>
tshark -r <archivo> -Y dns.qry.name -T fields -e dns.qry.name | sort | uniq -c | sort -rn | head -30
```

Los nombres que resuelve el equipo muestran qué programas de acceso remoto están activos, aunque no abran puertos.

### 4. Mirar en el equipo

En Linux:

```bash
bt-escucha                                              # qué expone
systemctl list-units --type=service --state=running | grep -iE 'anydesk|vnc|rdp|teamviewer|rustdesk'
bt-logs 168                                             # accesos de la última semana
```

En Windows: programas instalados, servicios, y el visor de eventos (inicios de sesión de tipo 10 para RDP). En el propio programa, el registro de sesiones dice desde dónde y cuándo se conectaron.

## Cómo decidir

| Si encontrás | Entonces |
|---|---|
| Está en el inventario y bien configurado | Nada. Anotá la fecha de la revisión |
| Se usa, pero nadie lo había anotado | Agregalo al inventario y revisá la configuración (abajo) |
| Nadie lo usa: quedó de un soporte viejo | Desinstalalo |
| Nadie sabe cómo llegó, o hay sesiones que nadie reconoce | Tratalo como un equipo comprometido: desconectalo de la red y no lo apagues hasta decidir cómo investigarlo |

## Corregir

> A partir de acá se cambian cosas.

Para los que se quedan:

- **Autenticación:** contraseña larga y única; segundo factor si el programa lo ofrece. Nada de contraseñas compartidas por todo el equipo.
- **Alcance:** que escuche solo en la red donde hace falta. En Linux, con el firewall por zonas de [`hardening/`](../hardening/), el acceso remoto queda permitido solo en la red de confianza.
- **Sin exposición a internet:** RDP, VNC y SSH no se publican en el router. Si hace falta entrar desde afuera, primero una VPN.
- **Actualizado.**
- **Acceso desatendido** solo donde es imprescindible.

## Qué dejar anotado

El inventario de accesos remotos: equipo, programa, para quién, quién lo aprobó y cuándo se revisó por última vez.

## Para que no vuelva a pasar

- Una regla simple y conocida por todos: el acceso remoto se pide, no se instala por cuenta propia.
- Repetir este control en cada relevamiento.
- La regla 1000004 avisa cuando aparece un cliente AnyDesk nuevo.
