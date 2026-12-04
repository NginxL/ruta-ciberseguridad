título: Regla de Suricata: conexiones Telnet hacia la red interna
etiquetas: good first issue, detecciones
---
## Contexto

Telnet manda todo sin cifrar, incluida la contraseña. Todavía viene activado de fábrica en impresoras, switches y cámaras. El toolkit no tiene una regla que avise cuando alguien lo usa.

## Qué hay que hacer

1. Agregar a `blue-team/detecciones/suricata/blue-team.rules` una regla que alerte ante una conexión Telnet (puerto 23) hacia `$HOME_NET`. Usá el SID 1000005.
2. Sumar al generador `blue-team/labs/01-snmp-comunidad-por-defecto/generar-pcap.py` un caso que la dispare.
3. Agregar la regla a la tabla de `blue-team/detecciones/README.md` y actualizar el resultado esperado del laboratorio 01.

El paso 6 del laboratorio 01 te guía para escribirla.

## Cómo saber que está bien

- La regla dispara una sola vez con la captura del laboratorio.
- Las otras cuatro reglas siguen disparando igual que antes.
- El comentario de la regla explica qué detecta y por qué importa.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
