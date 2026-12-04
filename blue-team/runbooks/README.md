# Runbooks

Un runbook es un procedimiento escrito para no tener que pensar desde cero cuando algo pasa. Cada uno dice cuándo usarlo, qué hacer paso a paso y cómo decidir.

> Todos empiezan por lo mismo: confirmar que tenés autorización sobre la red o el equipo. Ver el [aviso legal](../../AVISO-LEGAL.md).

## Disponibles

| Runbook | Cuándo usarlo |
|---|---|
| [Relevamiento de una red propia](relevamiento-de-red-propia.md) | Querés saber qué hay en tu red y qué expone |
| [Equipo desconocido en la red](equipo-desconocido-en-la-red.md) | `bt-hosts` avisa de un equipo que no está en `conocidos.txt` |
| [Cambio de dirección física del gateway](cambio-de-mac-del-gateway.md) | `bt-arp-vigia` o `bt-estado` marcan que la MAC del gateway cambió |
| [SNMP con la comunidad por defecto](snmp-con-comunidad-por-defecto.md) | Un equipo responde SNMP con `public`, o saltó la regla 1000001 o la 1000002 |
| [Acceso remoto no inventariado](acceso-remoto-no-inventariado.md) | Aparece RDP, VNC, AnyDesk o SSH en un equipo donde no lo esperabas |

## Pendientes

Hay issues abiertos para estos; son buenos para una primera contribución:

- Contraseña de fábrica en un dispositivo de red
- Certificado TLS vencido en un equipo interno
- Antena gemela (*evil twin*) anunciando tu red
- fail2ban bloqueó una dirección: ¿fue un ataque?

## Escribir uno

Copiá [`PLANTILLA.md`](PLANTILLA.md). Un buen runbook:

- se puede seguir cansado y apurado: pasos numerados, comandos completos;
- dice **qué esperar** de cada comando, no solo qué correr;
- separa lo que es **mirar** de lo que es **cambiar algo**, y avisa antes de lo segundo;
- termina con un criterio para decidir y con qué dejar anotado;
- no tiene datos de ninguna red real.
