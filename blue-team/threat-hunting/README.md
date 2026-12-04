# Threat hunting (cacerías)

Una detección espera a que algo dispare. Una cacería sale a buscar: parte de una **hipótesis** («si alguien hubiera conectado un equipo a mi red, ¿cómo lo vería?»), junta los datos y la confirma o la descarta.

Las dos respuestas sirven. Si encontrás algo, hay un incidente. Si no, ahora sabés que eso estaba bien, y cuánto te costó averiguarlo.

> Solo en redes y equipos propios o con autorización escrita. Ver el [aviso legal](../../AVISO-LEGAL.md).

## Cacerías

| N.º | Hipótesis | Datos | Tiempo |
|---|---|---|---|
| [01](01-equipos-nuevos-en-la-lan.md) | Hay equipos en mi red que no conozco | `bt-hosts`, `conocidos.txt` | 15 min |
| [02](02-antenas-gemelas-y-redes-mezcladas.md) | Mi WiFi la anuncia una antena que no es mía, o me deja en una red que no esperaba | `bt-wifi`, `bt-red` | 20 min |
| [03](03-paneles-de-administracion-expuestos.md) | Hay paneles de administración alcanzables desde donde no deberían | `bt-puertos` | 30 min |
| [04](04-comandos-como-root-que-no-reconozco.md) | Alguien ejecutó comandos como root en mi equipo sin que yo lo sepa | auditd, `bt-logs` | 20 min |

## El ciclo

1. **Hipótesis.** Algo concreto que se pueda refutar. «Estoy comprometido» no sirve; «hay una tarea programada que yo no creé» sí.
2. **Datos.** Qué necesitás mirar y si lo tenés. Muchas cacerías terminan acá, descubriendo que el dato no se estaba guardando; también es un resultado.
3. **Búsqueda.** Los comandos, y qué es normal y qué no.
4. **Conclusión.** Confirmada, descartada o no concluyente.
5. **Mejora.** Si lo que buscaste se puede automatizar, convertilo en una [detección](../detecciones/). Si encontraste algo, seguí el [runbook](../runbooks/) que corresponda.

## Cada cuánto

Las cuatro juntas llevan menos de una hora y media. Una vez por mes alcanza para una red chica; la 01 conviene hacerla todas las semanas.

## Escribir una

Copiá [`PLANTILLA.md`](PLANTILLA.md). Las mejores hipótesis salen de preguntarse cómo se vería en tu red una técnica concreta de [MITRE ATT&CK](https://attack.mitre.org).
