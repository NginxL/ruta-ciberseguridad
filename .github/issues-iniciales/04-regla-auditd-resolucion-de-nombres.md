título: Reglas de auditd: cambios en /etc/hosts y en la resolución de nombres
etiquetas: good first issue, detecciones
---
## Contexto

Cambiar `/etc/hosts`, `/etc/resolv.conf` o `/etc/nsswitch.conf` permite desviar el tráfico de un equipo sin tocar nada más. Las reglas actuales no miran esos archivos.

## Qué hay que hacer

1. Agregar a `blue-team/detecciones/auditd/blue-team.rules` reglas de vigilancia (`-w`) para esos archivos, con la clave `resolucion`.
2. Tener en cuenta que en muchos sistemas `/etc/resolv.conf` es un enlace que NetworkManager o systemd-resolved reescriben seguido: contá en el pull request cuánto ruido genera y proponé qué hacer con eso.
3. Agregar la clave a la tabla de `blue-team/detecciones/README.md`.

## Cómo saber que está bien

- `sudo augenrules --load` carga las reglas sin errores.
- `sudo ausearch -k resolucion -i` muestra el evento después de editar `/etc/hosts`.
- El pull request dice en qué distribución lo probaste.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
