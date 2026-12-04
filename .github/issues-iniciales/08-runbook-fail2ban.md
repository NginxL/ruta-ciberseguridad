título: Runbook: fail2ban bloqueó una dirección, ¿fue un ataque?
etiquetas: good first issue, runbooks
---
## Contexto

`bt-estado` muestra cuántas direcciones bloqueó fail2ban en las últimas 24 horas. Falta el procedimiento para decidir si un bloqueo fue ruido de fondo, alguien que se olvidó la contraseña o un intento en serio.

## Qué hay que hacer

Escribir `blue-team/runbooks/bloqueo-de-fail2ban.md` a partir de `PLANTILLA.md`:

- cómo ver qué dirección se bloqueó, cuándo y con qué usuarios probó (`fail2ban-client`, `journalctl`, `bt-logs`);
- cómo distinguir los tres casos;
- cómo desbloquear a alguien legítimo;
- qué mirar si alguno de los intentos **sí** entró.

## Cómo saber que está bien

- Los comandos están completos y dicen qué salida esperar.
- Los ejemplos usan direcciones de `203.0.113.0/24`.
- Está agregado a la tabla de `blue-team/runbooks/README.md`.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
