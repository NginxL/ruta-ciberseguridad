título: Runbook: certificado TLS vencido en un equipo interno
etiquetas: good first issue, runbooks
---
## Contexto

Los paneles de administración suelen tener certificados autofirmados o vencidos. El resultado es que todo el mundo se acostumbra a aceptar la advertencia del navegador, y así nadie nota una suplantación.

## Qué hay que hacer

Escribir `blue-team/runbooks/certificado-tls-vencido.md` a partir de `PLANTILLA.md`:

- cómo ver el vencimiento y quién lo emitió (`bt-tls`, `openssl s_client`);
- las opciones para corregirlo, de la más simple a la más completa: renovar el autofirmado, una autoridad certificante propia, un certificado público;
- cómo enterarse antes de que venza la próxima vez.

## Cómo saber que está bien

- Los comandos están completos y dicen qué salida esperar.
- Los ejemplos usan `192.0.2.0/24` y `example.org`.
- Está agregado a la tabla de `blue-team/runbooks/README.md`.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
