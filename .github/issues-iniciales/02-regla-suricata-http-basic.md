título: Regla de Suricata: contraseña enviada por HTTP sin cifrar a un equipo interno
etiquetas: good first issue, detecciones
---
## Contexto

Muchos paneles de administración de equipos de red atienden por HTTP y usan autenticación básica: la contraseña viaja codificada en Base64, que no es cifrado. Cualquiera que capture ese tráfico la lee.

## Qué hay que hacer

1. Escribir una regla que alerte cuando un pedido HTTP hacia `$HOME_NET` lleva la cabecera `Authorization: Basic`. SID 1000006.
2. Sumar al generador del laboratorio 01 un pedido con esa cabecera (con un usuario y una contraseña inventados) y otro sin ella.
3. Agregarla a la tabla de `blue-team/detecciones/README.md`.

Pista: mirá cómo la regla 1000002 usa `http.uri` y buscá en la documentación de Suricata el equivalente para las cabeceras.

## Cómo saber que está bien

- Dispara con el pedido que lleva la cabecera y no con el otro.
- La regla **no** registra la contraseña en la alerta.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
