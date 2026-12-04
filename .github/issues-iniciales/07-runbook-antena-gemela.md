título: Runbook: una antena que no es tuya anuncia tu red WiFi
etiquetas: good first issue, runbooks
---
## Contexto

La [cacería 02](../blob/main/blue-team/threat-hunting/02-antenas-gemelas-y-redes-mezcladas.md) puede terminar en «hay una antena que no es mía anunciando mi red». Falta el procedimiento para ese caso.

## Qué hay que hacer

Escribir `blue-team/runbooks/antena-gemela.md` a partir de `PLANTILLA.md`:

- cómo distinguir una antena gemela de un repetidor que alguien enchufó o de la red de un vecino con el mismo nombre;
- cómo ubicarla físicamente siguiendo la señal;
- qué hacer con los equipos que se hayan conectado a ella;
- cuándo cambiar la clave de la WiFi;
- qué configuración lo dificulta (WPA3, protección de tramas de gestión).

## Cómo saber que está bien

- Separa con claridad lo que es mirar de lo que es cambiar algo.
- No propone interferir ni desconectar equipos ajenos.
- Está agregado a la tabla de `blue-team/runbooks/README.md` y enlazado desde la cacería 02.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
