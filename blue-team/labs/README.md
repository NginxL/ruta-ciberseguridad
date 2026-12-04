# Laboratorios

Ejercicios para practicar con el toolkit. Están pensados para que no haga falta tocar ninguna red ajena, ni siquiera por error.

| N.º | Laboratorio | Qué practicás | Necesitás | Toca la red |
|---|---|---|---|---|
| [01](01-snmp-comunidad-por-defecto/) | SNMP con la comunidad por defecto | Leer reglas de Suricata, probarlas contra una captura y escribir una propia | Suricata, python3-scapy | No: la captura se genera en un archivo |
| [02](02-linea-base-de-tu-red/) | La línea base de tu red | Inventario, línea base del gateway y comparación en el tiempo | Los comandos `bt-*` | Sí: **tu propia red** |

## Reglas de los laboratorios

- Los que dicen «No» en la última columna se pueden hacer en cualquier lado, incluso sin conexión.
- Los que dicen «Sí» se hacen **solo en una red tuya**. Ni en la del trabajo sin permiso escrito, ni en la de la facultad, ni en la de un café. Ver el [aviso legal](../../AVISO-LEGAL.md).
- Las capturas de práctica **se generan** con un script. No se suben archivos `.pcap` al repositorio: así no hay forma de que se cuele tráfico real.
- Las direcciones de los ejemplos son de los rangos reservados para documentación.

## Proponer un laboratorio

Un buen laboratorio:

1. tiene un objetivo que se dice en una oración;
2. se puede hacer en menos de una hora;
3. trae la respuesta esperada, para que quien lo hace sepa si le salió;
4. termina con dos o tres preguntas para pensar;
5. no depende de equipos ni de redes que no sean de quien lo hace.

Hay ideas en los issues: una red de práctica con contenedores, un laboratorio de auditd, uno de análisis de registros de SSH.
