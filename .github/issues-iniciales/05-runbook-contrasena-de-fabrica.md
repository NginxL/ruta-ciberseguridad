título: Runbook: contraseña de fábrica en un dispositivo de red
etiquetas: good first issue, runbooks
---
## Contexto

Es uno de los hallazgos más comunes en cualquier red: una impresora, una cámara, un switch o una antena con el usuario y la contraseña que traían de fábrica.

## Qué hay que hacer

Escribir `blue-team/runbooks/contrasena-de-fabrica.md` a partir de `PLANTILLA.md`. Tiene que cubrir:

- cómo confirmar que es la de fábrica **en un equipo propio** (el manual del fabricante, la etiqueta);
- qué más revisar una vez adentro (usuarios extra, acceso remoto activado, firmware);
- cómo elegir y guardar la contraseña nueva;
- cómo comprobar que la anterior ya no funciona;
- qué hacer si el equipo no permite cambiarla.

Tené presente el caso de las contraseñas que se derivan del número de serie (ver el runbook de SNMP).

## Cómo saber que está bien

- Se puede seguir sin conocimientos previos.
- Deja claro que **probar contraseñas en equipos ajenos no está permitido**.
- Está agregado a la tabla de `blue-team/runbooks/README.md`.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
