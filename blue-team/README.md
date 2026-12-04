# Toolkit de blue team

Herramientas y procedimientos para defender tu propio equipo y tu propia red. Salieron de trabajo real y están pensados para una persona sola o un equipo chico, sin infraestructura dedicada: nada queda corriendo en segundo plano si no lo pedís.

> Usalo solo en sistemas propios o con autorización escrita. Ver el [aviso legal](../AVISO-LEGAL.md).

## Qué hay en cada carpeta

| Carpeta | Para qué sirve | Empezá por |
|---|---|---|
| [`herramientas/`](herramientas/) | Los comandos `bt-*`: estado del equipo, inventario de red, capturas, auditoría | `bt-ayuda` |
| [`hardening/`](hardening/) | Endurecer una estación de trabajo: firewall, SSH, kernel, auditd | [`endurecer.sh`](hardening/endurecer.sh) |
| [`detecciones/`](detecciones/) | Reglas para Suricata, Sigma y auditd | [`detecciones/README.md`](detecciones/README.md) |
| [`runbooks/`](runbooks/) | Qué hacer, paso a paso, cuando salta una alerta o hay que relevar una red | [Relevamiento de una red propia](runbooks/relevamiento-de-red-propia.md) |
| [`threat-hunting/`](threat-hunting/) | Cacerías: salir a buscar lo que ninguna alerta avisó | [Equipos nuevos en la LAN](threat-hunting/01-equipos-nuevos-en-la-lan.md) |
| [`labs/`](labs/) | Laboratorios para practicar sin tocar una red real | [Laboratorio 01](labs/01-snmp-comunidad-por-defecto/) |

## Cómo se conectan las piezas

```
        hardening/ ──────────► deja el equipo en un estado conocido
            │                         │
            │ instala                 ▼
            ▼                   herramientas/ (bt-*) ──► evidencia en ~/blue-team/redes/<red>/<fecha>/
      detecciones/auditd              │
            │                         │ lo que encontrás
            ▼                         ▼
      detecciones/sigma          runbooks/  ◄──── detecciones/suricata (alertas)
                                      ▲
                                      │ hipótesis nuevas
                                threat-hunting/
```

- El **endurecimiento** instala las reglas de auditd, y las reglas **Sigma** leen lo que esas reglas registran.
- Los **comandos `bt-*`** juntan evidencia, siempre en una carpeta por red y por fecha.
- Cada **detección** apunta a un **runbook** que dice qué hacer.
- Lo que una **cacería** encuentra se convierte en una detección nueva.

## Instalación

Solo los comandos, sin tocar el sistema:

```bash
bash kali/instalar-usuario.sh --sin-escritorio
```

Todo (paquetes, endurecimiento, terminal): ver [`kali/`](../kali/).

## Principios

1. **Autorización primero.** El primer paso de cada runbook es confirmar que tenés permiso, y hasta dónde.
2. **A demanda.** Los IDS quedan instalados pero apagados. Se prenden para analizar una captura y se apagan.
3. **Evidencia ordenada.** Todo resultado se guarda con fecha. Lo que no se guardó, no pasó.
4. **Línea base.** No se puede notar lo raro sin saber qué es lo normal: `conocidos.txt` y `gateway.mac` son eso.
5. **Nada de datos reales en el repositorio.** La evidencia vive en tu equipo, fuera de git.
