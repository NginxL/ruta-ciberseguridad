# Fase 00 — Fundamentos de cómputo y redes

> **Antes de empezar:** esta fase todavía no tiene nada de «hacking», y es a propósito. Acá se construye la base sobre la que después se apoya todo. Quien ataca o defiende sin entender cómo funciona una red, un protocolo o la web está manipulando cajas negras. El objetivo es que dejes de ver la red como magia y empieces a verla como un sistema con reglas claras.
>
> **Duración orientativa:** 3 a 5 semanas, con 6 a 8 horas semanales · **Requisito:** ninguno. Solo saber usar una computadora.

## Qué vas a saber hacer al terminar

- Explicar cómo llega un dato de tu computadora a un servidor y vuelve.
- Leer una dirección IP con su máscara y decir a qué red pertenece.
- Decir qué servicio hay detrás de los puertos más comunes.
- Contar, paso a paso, qué pasa cuando escribís una dirección en el navegador.
- Mirar tu propia red y nombrar cada pieza.

---

## 1. Cómo funciona una computadora (repaso rápido)

Antes de las redes, conviene tener claro el modelo mental de una máquina sola.

- **Hardware:** CPU (procesa), RAM (memoria temporal, se borra al apagar), almacenamiento (disco o SSD, persistente), placa de red (NIC, conecta a la red).
- **Sistema operativo:** el software que administra el hardware y corre los programas. Windows, Linux, macOS.
- **Proceso:** un programa en ejecución. El sistema operativo le asigna memoria y tiempo de CPU.
- **Servicio o demonio:** un programa que corre en segundo plano esperando pedidos (por ejemplo, un servidor web). En seguridad, los servicios que escuchan en la red son los puntos de entrada que busca un atacante.

**Concepto clave:** todo en una red es un proceso corriendo en alguna máquina, que escucha o envía datos por un puerto. Esa idea conecta esta sección con todo lo que sigue.

### Bits, bytes y hexadecimal en dos minutos

Vas a ver números escritos de tres formas, y conviene no asustarse:

- **Binario:** ceros y unos. Un **bit** es uno de esos; ocho bits son un **byte**.
- **Decimal:** el de todos los días. Un byte va de 0 a 255, y por eso cada número de una dirección IP va de 0 a 255.
- **Hexadecimal:** dieciséis símbolos (0 a 9 y `a` a `f`). Dos de ellos representan un byte: `ff` es 255. Así se escriben las direcciones MAC y las sumas de control.

---

## 2. Redes: el modelo TCP/IP

Esta es la sección más importante de la fase. Si entendés bien esto, el resto fluye.

### 2.1 ¿Qué es una red?

Un conjunto de dispositivos que se comunican siguiendo reglas comunes (**protocolos**). Internet es, simplemente, la red de redes más grande del mundo.

### 2.2 El modelo en capas

Las redes se organizan en **capas**: cada una tiene una responsabilidad y se apoya en la de abajo. Hay dos modelos:

- **Modelo OSI** (7 capas): más teórico; se usa para estudiar y para diagnosticar.
- **Modelo TCP/IP** (4 capas): el que se usa de verdad en internet.

Para arrancar alcanza con entender TCP/IP y saber a qué capas de OSI equivale:

| Capa TCP/IP | Capas OSI | Qué hace | Ejemplos |
|---|---|---|---|
| **Aplicación** | Aplicación, Presentación, Sesión | Lo que usa la persona | HTTP, HTTPS, DNS, SSH, FTP |
| **Transporte** | Transporte | Entrega datos entre procesos | TCP, UDP |
| **Internet** | Red | Direcciones y ruteo entre redes | IP, ICMP |
| **Acceso a red** | Enlace, Física | Transmisión en la red local | Ethernet, WiFi, MAC |

**Por qué importa en seguridad:** muchos ataques y herramientas operan en una capa específica. Un analizador como Wireshark te muestra todas las capas de un paquete. Un firewall filtra en las capas de Internet y Transporte (direcciones y puertos). Un ataque web vive en la capa de Aplicación. Saber en qué capa estás parado te ordena la cabeza.

### 2.3 Encapsulamiento: el paquete como un sobre dentro de otro

Cuando mandás un dato, cada capa le agrega su propio encabezado, como si metieras una carta en un sobre, ese sobre en otro y ese en otro:

```text
[ Ethernet  [ IP  [ TCP  [ HTTP: "GET /index.html" ] ] ] ]
  MAC         IP    puerto  lo que pediste
```

Del otro lado se abren en orden inverso. Cuando más adelante mires una captura de tráfico, vas a ver exactamente estos sobres.

### 2.4 Direcciones IP

Una **dirección IP** identifica a un dispositivo en una red.

- **IPv4:** cuatro números de 0 a 255, como `192.168.0.10`. Hay unos 4.000 millones, y ya no alcanzan. <!-- revisar-datos: permitir -->
- **IPv6:** como `2001:db8:85a3::8a2e:370:7334`. Muchísimas más direcciones; se va adoptando de a poco.

**Privadas y públicas:**

- **Privadas:** se usan dentro de redes locales y no se llega a ellas directamente desde internet. Los rangos reservados son:
  - `10.0.0.0` a `10.255.255.255` <!-- revisar-datos: permitir -->
  - `172.16.0.0` a `172.31.255.255` <!-- revisar-datos: permitir -->
  - `192.168.0.0` a `192.168.255.255` <!-- revisar-datos: permitir -->
- **Públicas:** únicas en todo internet. Te las asigna tu proveedor.

**Direcciones especiales que conviene conocer:**

- `127.0.0.1` (**localhost**): siempre apunta a tu propia máquina.
- `0.0.0.0`: en un servidor quiere decir «todas las interfaces».

> En los ejemplos de este repositorio vas a ver mucho `192.0.2.x`, `198.51.100.x` y `203.0.113.x`. Son rangos reservados para documentación: no pertenecen a nadie, así que nadie los puede escanear por error.

### 2.5 Subredes (lo mínimo para arrancar)

Una red se divide en **subredes**. La **máscara** dice qué parte de la dirección es «la red» y qué parte es «el equipo».

- Ejemplo: `192.168.0.10/24`. El `/24` (notación CIDR) quiere decir que los primeros 24 bits son la red. <!-- revisar-datos: permitir -->
- `/24` equivale a la máscara `255.255.255.0`: hasta 254 equipos en esa red.
- La red de `192.168.0.10/24` es `192.168.0.0`; el equipo es el `.10`. <!-- revisar-datos: permitir -->

| Notación | Máscara | Equipos posibles |
|---|---|---|
| `/8` | `255.0.0.0` | Más de 16 millones |
| `/16` | `255.255.0.0` | 65.534 |
| `/24` | `255.255.255.0` | 254 |
| `/30` | `255.255.255.252` | 2 |

No hace falta volverse especialista ahora: alcanza con leer la notación, porque la vas a ver todo el tiempo.

### 2.6 Dirección MAC

Cada placa de red tiene una **dirección MAC** (por ejemplo, `02:00:00:3c:4d:5e`). Opera en la red local. La IP puede cambiar; la MAC viene de fábrica, aunque se puede falsear (*MAC spoofing*) y los celulares modernos usan una distinta en cada red, por privacidad.

### 2.7 ARP y DHCP: las dos preguntas de toda red local

- **DHCP** responde «¿qué dirección uso?». Cuando te conectás, tu equipo pide una y el router le presta una IP, le dice cuál es la máscara, cuál el gateway y qué servidor DNS usar.
- **ARP** responde «¿quién tiene esta IP?». Para mandarle algo a otro equipo de la misma red, el tuyo necesita su MAC: la pregunta a todos, y el dueño de esa IP contesta.

**Por qué importa en seguridad:** ARP le cree al primero que contesta. Si alguien responde «el gateway soy yo», el tráfico pasa por su equipo. Eso es la **suplantación ARP**, y es lo que vigila el comando [`bt-arp-vigia`](../../blue-team/herramientas/) del toolkit.

---

## 3. Puertos y protocolos de transporte

### 3.1 Puertos

Si la IP identifica a la **máquina**, el **puerto** identifica al **servicio** dentro de esa máquina.

- Van del **0 al 65535**.
- **0 a 1023:** bien conocidos (*well-known*), reservados para servicios estándar.
- **1024 a 49151:** registrados.
- **49152 a 65535:** dinámicos o efímeros (los usa tu máquina como origen temporal).

**Puertos para saber de memoria** (son pan de cada día):

| Puerto | Protocolo | Servicio |
|---|---|---|
| 20 y 21 | TCP | FTP (transferencia de archivos, sin cifrar) |
| 22 | TCP | SSH (acceso remoto seguro) |
| 23 | TCP | Telnet (acceso remoto sin cifrar, obsoleto) |
| 25 | TCP | SMTP (envío de correo) |
| 53 | TCP y UDP | DNS |
| 67 y 68 | UDP | DHCP |
| 80 | TCP | HTTP (web) |
| 110 y 143 | TCP | POP3 e IMAP (recepción de correo) |
| 161 | UDP | SNMP (administración de equipos de red) |
| 443 | TCP | HTTPS (web cifrada) |
| 445 | TCP | SMB (carpetas compartidas de Windows) |
| 3306 | TCP | MySQL |
| 3389 | TCP | RDP (escritorio remoto de Windows) |
| 5432 | TCP | PostgreSQL |

### 3.2 TCP y UDP

**TCP (Transmission Control Protocol):**

- Orientado a conexión: antes de mandar datos establece la conexión con el **saludo de tres pasos** (*three-way handshake*): `SYN` → `SYN-ACK` → `ACK`.
- Confiable: confirma la recepción, reordena y retransmite lo perdido.
- Más lento, pero garantiza que los datos llegan completos y en orden.
- Se usa para web, correo, SSH, transferencias.

**UDP (User Datagram Protocol):**

- Sin conexión: manda los datos sin confirmar.
- No confiable: si un paquete se pierde, se perdió.
- Rápido y liviano.
- Se usa para streaming, juegos en línea, DNS, llamadas.

```text
   Tu equipo                     Servidor
       │ ───────── SYN ────────────▶ │   «¿hablamos?»
       │ ◀─────── SYN-ACK ────────── │   «dale»
       │ ───────── ACK ────────────▶ │   «listo»
       │ ═══════ datos ════════════ │
```

**Por qué importa:** muchas técnicas de escaneo juegan con ese saludo para saber si un puerto está abierto sin completar la conexión. Entenderlo ahora hace que después el escaneo no sea magia.

### 3.3 ICMP: los mensajes de la red sobre sí misma

`ping` no usa TCP ni UDP: usa **ICMP**, el protocolo con el que los equipos se avisan cosas («estoy», «por acá no se llega»). `traceroute` también se apoya en él para mostrarte por dónde pasa un paquete.

---

## 4. DNS: la guía telefónica de internet

Nadie recuerda un número como `203.0.113.14`; recordamos nombres. El **DNS** (*Domain Name System*) traduce nombres de dominio a direcciones IP.

**Cómo funciona una consulta (simplificado):**

1. Escribís `example.com` en el navegador.
2. Tu máquina le pregunta a un **servidor DNS** (*resolver*), normalmente el de tu proveedor o uno público como `8.8.8.8`. <!-- revisar-datos: permitir -->
3. Ese servidor recorre la jerarquía: servidores raíz → servidores del dominio de nivel superior (`.com`) → servidor autoritativo del dominio.
4. Devuelve la IP, y tu navegador ya se puede conectar.

**Tipos de registro que conviene conocer:**

| Registro | Qué guarda |
|---|---|
| **A** | Nombre → IPv4 |
| **AAAA** | Nombre → IPv6 |
| **CNAME** | Un alias de un nombre a otro |
| **MX** | Los servidores de correo del dominio |
| **TXT** | Texto libre (verificaciones, SPF y similares) |
| **NS** | Los servidores de nombres autoritativos |

**Por qué importa:** el DNS es una fuente enorme de información sobre una organización y también un camino de ataque (respuestas falsas, envenenamiento de caché, túneles). Del lado defensivo, mirar qué nombres consulta un equipo dice mucho de lo que está haciendo.

---

## 5. Cómo funciona la web

Buena parte de la seguridad moderna es seguridad web.

### 5.1 El modelo cliente-servidor

- **Cliente:** tu navegador.
- **Servidor:** la máquina que aloja el sitio.
- El cliente hace un **pedido** (*request*) y el servidor devuelve una **respuesta** (*response*).

### 5.2 ¿Qué pasa cuando escribís una dirección?

Vale la pena aprenderse esta secuencia, porque integra todo lo anterior:

1. **DNS:** el navegador traduce `example.com` a una IP.
2. **TCP:** se establece la conexión con el servidor en el puerto 80 (HTTP) o 443 (HTTPS), con el saludo de tres pasos.
3. **TLS** (si es HTTPS): se negocia el cifrado.
4. **Pedido HTTP:** el navegador pide el recurso (por ejemplo, `GET /index.html`).
5. **Respuesta HTTP:** el servidor contesta con el HTML y un código de estado.
6. El navegador **dibuja** la página y pide lo que falta (estilos, scripts, imágenes), repitiendo el ciclo.

### 5.3 Anatomía de HTTP

Así se ve un pedido y su respuesta, sin el navegador en el medio:

```http
GET /index.html HTTP/1.1
Host: example.com
User-Agent: Mozilla/5.0

HTTP/1.1 200 OK
Content-Type: text/html
Set-Cookie: sesion=abc123

<html>...</html>
```

**Métodos principales:**

- `GET`: pedir un recurso.
- `POST`: enviar datos (un formulario, por ejemplo).
- `PUT` y `PATCH`: actualizar.
- `DELETE`: borrar.

**Códigos de estado:**

- **2xx** salió bien (`200 OK`).
- **3xx** redirección (`301`, `302`).
- **4xx** error de quien pide (`401 Unauthorized`, `403 Forbidden`, `404 Not Found`).
- **5xx** error del servidor (`500 Internal Server Error`).

**Encabezados** (*headers*): los metadatos que viajan en cada pedido y respuesta (`User-Agent`, `Content-Type`, `Authorization`, `Cookie`). En seguridad web son un campo de batalla entero.

### 5.4 Cookies y sesiones

HTTP **no tiene memoria** (*stateless*): cada pedido es independiente. Entonces, ¿cómo sabe un sitio que ya iniciaste sesión?

- **Cookie:** un dato chico que el servidor le manda al navegador, y que este reenvía en cada pedido.
- **Sesión:** el servidor guarda tu estado («usuario con sesión iniciada») y lo asocia a un identificador que viaja en la cookie.

Entender esto es la base para comprender después ataques como el robo de sesión.

### 5.5 HTTP y HTTPS

- **HTTP:** texto plano. Cualquiera en el camino puede leer el tráfico.
- **HTTPS:** HTTP sobre **TLS**. El tráfico va cifrado. Es el candado del navegador.

El candado dice que la conexión está cifrada y que el certificado corresponde a ese nombre. **No dice que el sitio sea de fiar.**

---

## 6. Componentes de una red real

- **Router:** conecta redes distintas y decide por dónde mandar los paquetes. El de tu casa conecta tu red local con internet.
- **Switch:** conecta dispositivos dentro de la misma red local.
- **Punto de acceso:** lo que emite la WiFi. En una casa suele venir dentro del router.
- **NAT** (*Network Address Translation*): el router traduce las direcciones privadas de tu casa a una sola dirección pública. Por eso todos tus dispositivos salen a internet con la misma IP.
- **Firewall:** filtra el tráfico según reglas (permitir o bloquear por dirección, puerto, protocolo).
- **Proxy:** un intermediario entre cliente y servidor. Sirve para filtrar, guardar copias o inspeccionar tráfico.
- **VPN:** un túnel cifrado entre tu máquina y una red remota.

```text
 celular ─┐
 notebook ┼─ WiFi ─ [ router + NAT + firewall ] ─── proveedor ─── internet
 tele ────┘          gateway de tu red local
```

---

## 7. Errores comunes al empezar

- **Saltear esta fase** porque «es teoría». Todo lo que viene después se traba acá.
- **Confundir IP privada con pública.** La que ves en tu equipo casi siempre es la privada.
- **Creer que HTTPS es sinónimo de sitio seguro.** Solo dice que nadie lee el tráfico en el camino.
- **Memorizar sin probar.** Cada concepto de esta fase se puede ver con un comando: hacelo.

---

## 8. Recursos recomendados

**Cursos guiados (lo mejor para arrancar):**

- **TryHackMe, ruta «Pre Security»:** redes, web y Linux básico, de forma práctica y guiada. Sirve como columna vertebral de esta fase.
- **Hack The Box Academy:** tiene módulos guiados para principiantes.

**Redes en profundidad (gratis):**

- **Professor Messer, CompTIA Network+ (YouTube):** serie completa, en inglés, muy buena.
- **PowerCert Animated Videos (YouTube):** explicaciones visuales cortas de conceptos de red.

**Cómo funciona la web:**

- **MDN Web Docs** (Mozilla): la referencia de HTTP, sus métodos, encabezados y códigos de estado. Tiene versión en español.

**En español:**

- **s4vitar (YouTube):** de lo mejor en español. Explicaciones didácticas y resoluciones de máquinas. Su academia Hack4u tiene rutas desde cero.

> **Sobre las máquinas de Hack The Box:** las máquinas (y los videos que las resuelven) son geniales, pero dan por sabida una base técnica. En esta fase sirven para **mirar y motivarse**, no para resolverlas. Para **hacer** ahora: HTB Academy o TryHackMe. Las máquinas sin guía son el salto natural más adelante, en la fase 05.

Más enlaces, con para qué sirve cada uno: [RECURSOS.md](../../RECURSOS.md).

---

## 9. Ejercicios prácticos

No avances solo leyendo. Todos se hacen en tu equipo y en tu red:

1. **Mapeá tu propia red:** averiguá tu IP privada (`ipconfig` en Windows, `ip a` en Linux), tu IP pública (buscá «cuál es mi IP»), tu gateway y tu máscara. Dibujá cómo llegás a internet.
2. **Resolvé nombres a mano:** usá `nslookup example.com` (o `dig`) y anotá la IP que devuelve. Probá con varios sitios y con distintos tipos de registro (`dig MX example.com`).
3. **Seguí el camino de un paquete:** corré `tracert` (Windows) o `traceroute` (Linux) hacia un sitio conocido y mirá los saltos.
4. **Mirá HTTP en vivo:** abrí las herramientas de desarrollo del navegador (F12), pestaña «Red», cargá un sitio y mirá los pedidos, sus métodos, códigos de estado y encabezados.
5. **Mirá tu tabla ARP:** corré `ip neigh` (Linux) o `arp -a` (Windows). ¿Reconocés cada equipo? ¿Cuál es tu gateway?
6. **Identificá puertos:** explicá de memoria qué servicio hay en los puertos 22, 53, 80 y 443, y si usa TCP o UDP.
7. **Dibujá el saludo de tres pasos:** SYN, SYN-ACK y ACK, con sus flechas.
8. **Calculá una subred:** para `192.0.2.130/25`, ¿cuál es la dirección de red y cuántos equipos entran?

## 10. Cómo saber que terminaste

Estás para la fase 01 cuando podés, sin mirar:

- [ ] Explicar la diferencia entre IP privada y pública, con un ejemplo de cada una.
- [ ] Decir qué es un puerto y nombrar al menos seis con su servicio.
- [ ] Explicar la diferencia entre TCP y UDP y cuándo se usa cada uno.
- [ ] Describir qué hace el DNS y qué es un registro A.
- [ ] Contar paso a paso qué pasa cuando escribís una dirección y apretás Enter.
- [ ] Explicar qué es una cookie y por qué existe.
- [ ] Diferenciar router, switch, firewall y NAT.
- [ ] Leer la notación `/24` a grandes rasgos.
- [ ] Explicar para qué sirven ARP y DHCP.

## 11. Glosario de la fase

- **Protocolo:** conjunto de reglas que define cómo se comunican los dispositivos.
- **Paquete:** unidad de datos que viaja por la red.
- **IP:** dirección que identifica a un dispositivo en una red.
- **Puerto:** número que identifica a un servicio dentro de un dispositivo.
- **TCP:** protocolo de transporte confiable y orientado a conexión.
- **UDP:** protocolo de transporte rápido y sin conexión.
- **ICMP:** protocolo de mensajes de control; lo usa `ping`.
- **DNS:** sistema que traduce nombres de dominio a direcciones IP.
- **DHCP:** el servicio que le presta una dirección a cada equipo que se conecta.
- **ARP:** el mecanismo que averigua qué MAC tiene una IP de la red local.
- **HTTP y HTTPS:** el protocolo de la web (la S es cifrado con TLS).
- **Cookie:** dato que el servidor guarda en el navegador para mantener el estado.
- **NAT:** traducción de direcciones privadas a una pública.
- **Firewall:** sistema que filtra tráfico según reglas.
- **Gateway:** la salida de una red local hacia otra; normalmente, el router.
- **CIDR:** notación para indicar el tamaño de una red (`/24`).
- **MAC:** dirección física de una placa de red.
- **Localhost o `127.0.0.1`:** la propia máquina.

El [glosario general](../../GLOSARIO.md) tiene los términos de todo el repositorio.

---

[Índice de la ruta](../) · [Fase 01 — Linux y línea de comandos →](../01-linux/)
