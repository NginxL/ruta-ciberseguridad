# Fase 04a — Seguridad ofensiva: el laboratorio y las herramientas

> **Kali y Parrot:** son distribuciones de Linux con cientos de herramientas de seguridad ya instaladas. Kali es la más popular; Parrot suele ser más liviana. Para arrancar son casi intercambiables. **Para esta fase se usan en una máquina virtual, no como sistema principal.**
>
> **Duración orientativa:** 3 a 4 semanas, todo en laboratorio · **Requisito:** fases [00](../00-fundamentos/) a [03](../03-conceptos-de-seguridad/).

La fase 04 tiene dos mitades. Esta es la ofensiva: aprender cómo se ataca, en un laboratorio propio. La [04b](../04b-defensiva/) es la defensiva: cómo se ve ese mismo ataque desde el otro lado. Se pueden hacer en cualquier orden, pero se entienden mejor juntas.

> **Todo lo de esta fase se practica dentro de tu laboratorio o en plataformas hechas para eso.** Apuntar estas herramientas a un sistema ajeno sin permiso escrito es delito. No es una formalidad: leé el [aviso legal](../../AVISO-LEGAL.md).

## Qué vas a saber hacer al terminar

- Armar un laboratorio aislado con una máquina atacante y una víctima.
- Seguir un método ordenado en vez de probar cosas al azar.
- Usar las herramientas básicas entendiendo qué hacen por debajo.
- Documentar lo que encontraste de forma que otra persona lo pueda repetir.

---

## 1. Armá tu laboratorio

Antes de tocar una herramienta, armá un entorno aislado:

- **Hipervisor:** VirtualBox (gratuito) o VMware.
- **Atacante:** una máquina virtual con Kali o Parrot.
- **Víctima:** máquinas vulnerables a propósito (Metasploitable 2, las de VulnHub).
- **Red aislada:** en modo «solo anfitrión» (*host-only*) o «red interna», sin salida a internet ni a tu red real.
- **Instantáneas** (*snapshots*): una foto antes de romper, para volver atrás.

```text
        ┌──────────────── tu computadora ────────────────┐
        │                                                │
        │   [ Kali ] ───── red solo anfitrión ───── [ víctima ]
        │                  (no sale de acá)              │
        └────────────────────────────────────────────────┘
```

**Comprobá el aislamiento antes de empezar:** desde la máquina víctima no tenés que poder llegar a internet ni a los equipos de tu casa. Una máquina vulnerable a propósito conectada a tu red real es un problema que te fabricaste vos.

## 2. El método: el orden importa

1. **Reconocimiento:** juntar información del objetivo.
2. **Escaneo:** descubrir equipos, puertos y servicios.
3. **Enumeración:** sacarle todo el detalle a cada servicio.
4. **Explotación:** aprovechar una vulnerabilidad para entrar.
5. **Posexplotación:** ver hasta dónde se llega desde ahí (escalar privilegios, moverse a otros equipos).
6. **Informe:** contar qué encontraste, qué tan grave es y cómo se arregla.

La explotación es consecuencia de una buena enumeración, no de la suerte. Y sin el informe, lo demás no le sirve a nadie.

### Anotá todo

Llevá un archivo de notas por cada máquina: qué comando corriste, qué devolvió y qué pensaste. Es lo que te permite retomar al día siguiente y lo que después se convierte en tu informe.

## 3. nmap: el reconocimiento

En los ejemplos, `<red-del-lab>` y `<víctima>` son la red y la dirección **de tu laboratorio**. Están escritos así a propósito, para que no se pueda copiar y pegar contra la red en la que estés conectado.

```bash
nmap -sn <red-del-lab>            # qué equipos responden
nmap -sV <víctima>                # puertos abiertos y versión de cada servicio
nmap -sC -sV -p- <víctima>        # todos los puertos, con los scripts por defecto
nmap -sC -sV -oA notas/victima <víctima>   # lo mismo, guardando el resultado
```

| Opción | Qué hace |
|---|---|
| `-sn` | Solo descubre equipos; no escanea puertos |
| `-sV` | Averigua la versión de cada servicio |
| `-sC` | Corre los scripts por defecto (NSE) |
| `-p-` | Los 65.535 puertos, no solo los mil más comunes |
| `-O` | Intenta adivinar el sistema operativo |
| `-oA` | Guarda el resultado en tres formatos |

nmap es el saludo de tres pasos de la [fase 00](../00-fundamentos/) y el escáner que escribiste en la [fase 02](../02-scripting/), a escala industrial.

**Cómo leer el resultado:** `open` es que hay un servicio escuchando; `closed`, que el equipo responde pero no hay nada en ese puerto; `filtered`, que algo (un firewall) no deja saber.

## 4. Wireshark y tcpdump: ver el tráfico

Capturan los paquetes y los muestran capa por capa. Acá ves en vivo el saludo de TCP, un pedido HTTP, una consulta DNS.

- **Wireshark:** con ventanas y filtros (`http`, `dns`, `tcp.port == 443`, `ip.addr == <víctima>`).
- **tcpdump:** lo mismo, en la consola.

> **El momento «ajá»:** capturá el tráfico de tu laboratorio mientras entrás a una página por HTTP. Vas a ver el saludo de tres pasos y, después, el pedido completo en texto plano.

## 5. Burp Suite: el banco de trabajo web

Funciona como **proxy** entre tu navegador y el servidor.

- **Proxy:** interceptar y ver el tráfico.
- **Repeater:** modificar un pedido y volver a mandarlo.
- **Intruder:** automatizar variantes de un pedido.

La versión Community alcanza. Se combina con PortSwigger Web Security Academy, que viste en la [fase 03](../03-conceptos-de-seguridad/).

## 6. Enumeración web

- **gobuster** y **ffuf:** descubren carpetas y archivos que no están enlazados.
- **nikto:** busca problemas conocidos en un servidor web.
- **whatweb:** identifica qué tecnologías usa un sitio.

## 7. Explotación: Metasploit

Metasploit es un marco que reúne exploits ya escritos. El ejemplo clásico es contra Metasploitable 2, que trae a propósito un servicio FTP con una puerta trasera:

```text
msfconsole
search vsftpd
use exploit/unix/ftp/vsftpd_234_backdoor
set RHOSTS <víctima>
exploit
```

> **No te conviertas en alguien que aprieta botones:** el objetivo es entender qué hace cada módulo y por qué funciona, no escribir `exploit` a ciegas. Antes de correr uno, leé su descripción (`info`) y buscá el CVE que aprovecha.

## 8. Ataques a contraseñas (lo conceptual)

Siempre contra hashes tuyos o de tu laboratorio:

- **hydra:** prueba contraseñas contra un inicio de sesión (SSH, FTP, web).
- **john** y **hashcat:** intentan recuperar la contraseña a partir de un hash, sin conexión.
- **Listas de palabras:** `rockyou.txt` y similares.

Conecta con la [fase 03](../03-conceptos-de-seguridad/): acá ves por qué la sal y las contraseñas largas importan.

## 9. Después de entrar

Entrar con un usuario sin privilegios es la mitad del camino. La otra mitad es **escalar privilegios**: llegar a root. Lo que se busca es lo que aprendiste a mirar en la [fase 01](../01-linux/): programas con SUID, reglas de `sudo` demasiado amplias, tareas programadas que cualquiera puede modificar, contraseñas guardadas en archivos.

Por eso esas cosas se corrigen al endurecer un equipo.

## 10. El informe: lo que queda

De una prueba de seguridad, lo único que recibe quien la pidió es el informe. Para cada hallazgo:

| Parte | Qué va |
|---|---|
| **Título** | Qué es, en una línea |
| **Gravedad** | Crítica, alta, media o baja, y por qué |
| **Dónde** | Equipo, servicio y puerto |
| **Evidencia** | El comando y su salida, para que se pueda repetir |
| **Impacto** | Qué podría hacer alguien con esto |
| **Cómo se corrige** | Concreto y posible de hacer |

Practicá escribiéndolo para cada máquina que resuelvas. Es además la mejor pieza para un portfolio.

## 11. Cada herramienta, vista desde la defensa

| Lo que hacés acá | Cómo se ve del otro lado |
|---|---|
| Un escaneo con nmap | Muchos intentos de conexión desde un mismo origen en pocos segundos |
| Fuerza bruta con hydra | Una ráfaga de ingresos fallidos en los registros; `fail2ban` bloqueando |
| Enumeración con gobuster | Cientos de respuestas 404 seguidas en el registro del servidor web |
| Un exploit con Metasploit | Un proceso que no debería existir, una conexión saliente rara |

Cada vez que uses una herramienta, preguntate qué rastro deja. De eso se trata la [fase 04b](../04b-defensiva/).

## 12. Errores comunes

- **Saltearse la enumeración** para ir directo al exploit.
- **No anotar.** A los dos días no te vas a acordar de qué probaste.
- **Dejar el laboratorio conectado a tu red real.**
- **Usar herramientas automáticas sin leer qué hacen.**
- **Practicar «un ratito» contra un sitio real.** No hay ratito: es delito desde el primer paquete.

## 13. Recursos recomendados

- **TryHackMe:** rutas guiadas, con las máquinas ya listas.
- **Hack The Box y HTB Academy:** el escalón siguiente.
- **La documentación de nmap** y la **guía de Burp Suite** de PortSwigger.
- **s4vitar (en español):** resuelve máquinas mostrando este método completo.
- **Metasploitable 2** y **VulnHub:** para tus máquinas víctima.

## 14. Ejercicios prácticos (todo en tu laboratorio)

1. **Armá el laboratorio:** VirtualBox, Kali o Parrot y Metasploitable 2, en red solo anfitrión. Sacá una instantánea.
2. **Comprobá el aislamiento:** desde Metasploitable, intentá llegar a internet. No tiene que poder.
3. **Escaneo completo:** `nmap -sC -sV -p-` contra Metasploitable. Documentá cada servicio que encuentres.
4. **Capturá tu tráfico:** encontrá el saludo de tres pasos en Wireshark.
5. **Interceptá con Burp:** modificá un pedido antes de que llegue al servidor.
6. **Enumerá un sitio web:** gobuster contra Metasploitable; encontrá carpetas que no estaban enlazadas.
7. **Tu primer exploit, entendido:** corré el ejemplo de la sección 7 y después buscá qué era esa puerta trasera y cómo llegó ahí.
8. **Tu primera máquina:** una sala para principiantes de TryHackMe, de punta a punta.
9. **Tu primer informe:** escribí los hallazgos de Metasploitable con el formato de la sección 10.

## 15. Cómo saber que terminaste

Estás para seguir cuando podés:

- [ ] Armar un laboratorio aislado con atacante y víctima, y comprobar que está aislado.
- [ ] Aplicar el método: reconocimiento, escaneo, enumeración, explotación, informe.
- [ ] Escanear con `nmap` e interpretar el resultado.
- [ ] Reconocer un saludo de tres pasos en Wireshark.
- [ ] Interceptar y modificar un pedido con Burp.
- [ ] Enumerar carpetas con gobuster o ffuf.
- [ ] Usar un módulo de Metasploit pudiendo explicar qué hace.
- [ ] Completar una máquina guiada de punta a punta.
- [ ] Escribir un hallazgo con evidencia y con una corrección concreta.
- [ ] Decir qué rastro deja cada herramienta que usaste.

## 16. Glosario de la fase

- **Hipervisor:** el programa que corre máquinas virtuales.
- **Máquina virtual:** una computadora simulada dentro de la tuya.
- **Instantánea** (*snapshot*): una foto del estado de una máquina virtual, para volver atrás.
- **Red solo anfitrión** (*host-only*): una red virtual que no sale de tu computadora.
- **Reconocimiento, enumeración y explotación:** las etapas del método.
- **nmap y NSE:** el escáner de redes y sus scripts.
- **Wireshark:** analizador de tráfico.
- **Burp Suite:** proxy y banco de trabajo para pruebas web.
- **Metasploit:** marco de explotación.
- **Carga** (*payload*): el código que se ejecuta después de explotar una falla.
- **Lista de palabras** (*wordlist*): archivo con contraseñas o nombres para probar.
- **Escalada de privilegios:** pasar de un usuario común a root.
- **Script kiddie:** quien usa herramientas sin entenderlas.

---

[← Fase 03 — Conceptos de seguridad](../03-conceptos-de-seguridad/) · [Índice de la ruta](../) · [Fase 04b — Seguridad defensiva →](../04b-defensiva/)
