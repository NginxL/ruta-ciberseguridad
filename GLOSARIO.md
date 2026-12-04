# Glosario

Las palabras que aparecen en el repositorio, explicadas corto. No son definiciones de manual: son para que puedas seguir leyendo.

¿Falta alguna o hay una mal explicada? Abrí un issue o mandá un pull request: es una de las formas más fáciles de sumarse.

## Roles y enfoques

| Término | Qué quiere decir |
|---|---|
| **Blue team** | El lado que defiende: previene, detecta y responde. |
| **Red team** | El lado que ataca con permiso, para probar qué tan bien se defiende una organización. |
| **Pentest** (prueba de penetración) | Buscar y demostrar fallas en un sistema con autorización escrita y un alcance acordado. |
| **Alcance** | Lo que te autorizaron a tocar: qué redes, qué equipos, qué pruebas y en qué horario. Lo que no está escrito, no está permitido. |
| **Defensa en profundidad** | No depender de una sola barrera: varias capas, para que si una falla quede otra. |

## Redes

| Término | Qué quiere decir |
|---|---|
| **Dirección IP** | El número que identifica a un equipo dentro de una red, como `192.0.2.10`. |
| **Dirección MAC** (dirección física) | El identificador de la placa de red. Sus primeros tres pares suelen indicar el fabricante. |
| **MAC privada o aleatoria** | Una MAC inventada que usan los celulares y las computadoras modernas para que no se los pueda seguir de red en red. |
| **Gateway** (puerta de enlace) | El equipo por el que sale tu red a internet. En una casa, el router. |
| **CIDR** | La forma corta de escribir un rango de direcciones: `192.0.2.0/24` son las 256 direcciones que empiezan con `192.0.2.` |
| **Puerto** | El número que distingue cada servicio dentro de un mismo equipo: 22 para SSH, 443 para HTTPS. |
| **Puerto abierto** | Un puerto donde hay un programa esperando conexiones. |
| **ARP** | El mecanismo con el que los equipos de una red averiguan qué MAC tiene cada IP. |
| **Suplantación ARP** (*ARP spoofing*) | Engañar a ese mecanismo para que el tráfico pase por el equipo del atacante. |
| **SNMP** | Protocolo para consultar y administrar equipos de red, impresoras y similares. |
| **Comunidad SNMP** | La «contraseña» de las versiones viejas de SNMP. La de fábrica suele ser `public`, y viaja sin cifrar. |
| **SSID** | El nombre de una red WiFi. |
| **Antena gemela** (*evil twin*) | Un punto de acceso falso con el mismo nombre que una red legítima. |
| **Captura de tráfico** (pcap) | Un archivo con los paquetes que pasaron por una interfaz de red. Contiene datos reales: no se comparte. |

## Detección

| Término | Qué quiere decir |
|---|---|
| **IDS** | Sistema de detección de intrusos: mira el tráfico o los registros y avisa cuando algo coincide con una regla. |
| **Suricata** | Un IDS de red, libre. Sus reglas describen cómo se ve un tráfico sospechoso. |
| **Sigma** | Un formato para escribir reglas de detección sobre registros, que después se traduce a la herramienta que uses. |
| **auditd** | El servicio de auditoría de Linux: registra quién tocó qué archivo o ejecutó qué comando, según las reglas que le cargues. |
| **Registro** (*log*) | El archivo o servicio donde un programa anota lo que hace. |
| **Falso positivo** | Una alerta que salta por algo que en realidad es normal. |
| **Línea base** | Lo que es normal en tu red o tu equipo. Sin saber qué es normal no se puede notar lo raro. |
| **MITRE ATT&CK** | Un catálogo público de las técnicas que usan los atacantes, con un código para cada una. |
| **Cacería de amenazas** (*threat hunting*) | Buscar por tu cuenta, con una hipótesis, en vez de esperar a que salte una alerta. |
| **Indicador de compromiso** (IOC) | Un dato que sugiere que hubo una intrusión: una dirección, un nombre de archivo, una suma de control. |

## Protección y respuesta

| Término | Qué quiere decir |
|---|---|
| **Endurecimiento** (*hardening*) | Cerrar lo que no se usa y ajustar lo que sí, para dejar menos por dónde entrar. |
| **Firewall** (cortafuegos) | Lo que decide qué conexiones entran y salen de un equipo o de una red. |
| **SSH** | La forma habitual de entrar a un equipo Linux a distancia, por terminal. |
| **fail2ban** | Un servicio que bloquea por un rato a las direcciones que fallan muchas veces la contraseña. |
| **Persistencia** | Lo que hace un atacante para seguir teniendo acceso después de un reinicio: una tarea programada, un servicio, una cuenta. |
| **Runbook** | Un procedimiento escrito, paso a paso, para una situación concreta. |
| **Incidente** | Un hecho que compromete, o puede comprometer, la seguridad de un sistema. |
| **Evidencia** | Lo que guardás de un relevamiento o de un incidente. Va fechada, y nunca a un repositorio público. |
| **CVE** | El identificador público de una vulnerabilidad conocida, como `CVE-2024-51977`. |
| **Suma de control** (*hash*) | Una huella que se calcula a partir de un archivo: si el archivo cambia, la huella cambia. |

## De este repositorio

| Término | Qué quiere decir |
|---|---|
| **`bt-*`** | Los comandos del toolkit. `bt-ayuda` los lista. |
| **Direcciones de documentación** | `192.0.2.0/24`, `198.51.100.0/24` y `203.0.113.0/24`: rangos reservados para ejemplos (RFC 5737), que no pertenecen a nadie. |
| **Provisioning** | Dejar un equipo configurado con un script, en vez de a mano, para poder repetirlo. |
| **Dotfiles** | Los archivos de configuración personales de la terminal y sus programas. |
