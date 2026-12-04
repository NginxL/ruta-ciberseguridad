# Fase 03 — Conceptos de seguridad

> **Cómo encararla:** es la fase más teórica, pero cada concepto te va a aparecer mil veces. Llevala **en paralelo** con la práctica: cuando lo veas «en vivo» en un ejercicio, hace clic.
>
> **Duración orientativa:** 2 a 3 semanas, en paralelo con la práctica · **Requisito:** fases [00](../00-fundamentos/) a [02](../02-scripting/).

## Qué vas a saber hacer al terminar

- Clasificar cualquier ataque según qué rompe.
- Usar bien las palabras que todo el mundo da por sabidas.
- Explicar la diferencia entre *hash* y cifrado, y para qué sirve cada uno.
- Describir cómo avanza un ataque típico y dónde se lo puede frenar.
- Decir, sin dudar, dónde está la línea legal.

---

## 1. La tríada CIA

Toda la seguridad gira alrededor de proteger tres propiedades (CIA por sus iniciales en inglés):

| Propiedad | Qué significa | Cómo se rompe |
|---|---|---|
| **Confidencialidad** | Solo accede quien debe | Una filtración de datos |
| **Integridad** | La información no se altera sin autorización | Alguien modifica un registro o un archivo |
| **Disponibilidad** | El servicio está cuando se lo necesita | Una denegación de servicio, un disco roto |

> **Para qué sirve:** todo ataque se puede clasificar acá. Un *ransomware* ataca la disponibilidad (cifra tus archivos) y muchas veces también la confidencialidad (los copia antes).

## 2. El vocabulario que todos dan por sabido

- **Amenaza:** el peligro posible (una persona, un programa, un accidente).
- **Vulnerabilidad:** la debilidad que se puede aprovechar.
- **Exploit:** el método o el código que aprovecha la vulnerabilidad.
- **Riesgo:** qué tan probable es que pase, por cuánto daño haría.

*La amenaza usa un exploit contra una vulnerabilidad, y eso genera un riesgo.*

Otros que vas a escuchar:

- **Superficie de ataque:** todo lo que queda expuesto y por donde se podría entrar.
- **Vector:** el camino concreto que se usó.
- **Carga** (*payload*): lo que se ejecuta una vez que el ataque funcionó.
- **Día cero** (*0-day*): una vulnerabilidad que todavía no tiene corrección.
- **CVE:** el identificador público de una vulnerabilidad conocida.
- **CVSS:** un puntaje de 0 a 10 que estima su gravedad. Orienta, pero no reemplaza pensar si esa falla te afecta a vos.

## 3. Los ataques más comunes, en una línea cada uno

| Ataque | Qué es |
|---|---|
| **Phishing** | Un mensaje que se hace pasar por alguien de confianza para que entregues una clave o abras algo |
| **Ingeniería social** | Manipular a una persona, no a una máquina |
| **Malware** | Software hecho para dañar: virus, troyanos, *ransomware*, programas espía |
| **Fuerza bruta** | Probar contraseñas hasta acertar |
| **Relleno de credenciales** | Probar en un sitio las claves filtradas de otro |
| **Intermediario** (*man-in-the-middle*) | Meterse entre dos partes para leer o cambiar lo que se dicen |
| **Denegación de servicio** (DoS, DDoS) | Saturar un servicio para que deje de responder |
| **Inyección** | Lograr que un sistema ejecute como orden lo que debía tratar como dato |

La mayoría de las intrusiones reales no empiezan con una técnica sofisticada: empiezan con una contraseña débil, un sistema sin actualizar o alguien que hizo clic.

## 4. Criptografía básica

| Concepto | Qué hace | ¿Se puede revertir? |
|---|---|---|
| **Hash** (SHA-256) | Calcula una huella de tamaño fijo | No |
| **Cifrado simétrico** (AES) | Cifra y descifra con la misma clave | Sí, con la clave |
| **Cifrado asimétrico** (RSA, curvas elípticas) | Lo que cifra la clave pública lo descifra la privada | Sí, con la privada |

- **Hash:** sirve para verificar que algo no cambió y para guardar contraseñas.
- **Simétrico:** rápido. Su problema es cómo compartir la clave.
- **Asimétrico:** resuelve ese problema. Es la base de HTTPS y de las claves de SSH.
- **Firma digital:** lo inverso del cifrado asimétrico. Se firma con la privada y cualquiera verifica con la pública. Prueba quién lo hizo y que no cambió.

> **Un hash no es cifrado:** no se revierte. Las contraseñas se guardan como hash, con *sal* (un valor al azar distinto para cada una) y con algoritmos lentos a propósito, como bcrypt o Argon2. Si un sitio te «recuerda» tu contraseña mandándotela en texto, la está guardando mal.

### Cómo funciona HTTPS, en cuatro pasos

1. El servidor presenta un **certificado**: su clave pública, firmada por una **autoridad certificante**.
2. Tu navegador verifica esa firma contra las autoridades en las que confía.
3. Con criptografía asimétrica, las dos partes acuerdan una clave simétrica.
4. El resto de la conversación va cifrada con esa clave, que es más rápida.

## 5. Autenticación y autorización

- **Autenticación:** comprobar quién sos.
- **Autorización:** decidir qué podés hacer una vez adentro.

Los factores de autenticación son tres: algo que **sabés** (una contraseña), algo que **tenés** (el celular, una llave física) y algo que **sos** (la huella). Combinarlos es **autenticación de varios factores** (MFA), una de las defensas más efectivas que existen.

**Mínimo privilegio:** cada persona y cada programa, con los permisos justos para su tarea y ni uno más. Es la razón por la que no se trabaja como root.

## 6. Cómo avanza un ataque

Un ataque no es un solo acto: es una cadena, y cada eslabón es una oportunidad para cortarlo.

```text
Reconocimiento → Acceso inicial → Ejecución → Persistencia → Escalada de privilegios
      → Movimiento lateral → Robo o daño de datos
```

El catálogo [**MITRE ATT&CK**](https://attack.mitre.org/) ordena las técnicas reales que se usan en cada etapa, con un código para cada una. Las reglas de detección de este repositorio llevan esos códigos: así se sabe qué parte de la cadena cubre cada una.

**Para quien defiende:** no hace falta frenar todo en la puerta. Alcanza con detectar un eslabón antes de que la cadena termine.

## 7. OWASP Top 10

[OWASP Top Ten](https://owasp.org/www-project-top-ten/) es la lista de los riesgos más graves en aplicaciones web. Conocé al menos estos:

- **Control de acceso roto:** poder ver o hacer lo que no te corresponde (el primero de la lista).
- **Fallas criptográficas:** datos sensibles sin cifrar o mal cifrados.
- **Inyección:** por ejemplo, inyección de SQL.
- **Diseño inseguro:** el problema está en cómo se pensó, no en cómo se programó.
- **Configuración insegura:** valores de fábrica, paneles expuestos, mensajes de error con demasiado detalle.
- **Componentes vulnerables o desactualizados.**

> **No lo memorices, entendelo:** practicá cada falla en **PortSwigger Web Security Academy** (gratuita), el mejor lugar para bajar esta teoría a tierra.

## 8. Defensa en profundidad

Varias defensas en serie: si una falla, otra frena al atacante. Un firewall no alcanza; tampoco un antivirus solo.

| Equipo | Qué hace |
|---|---|
| **Red team** | Ofensivo: simula a un atacante, con autorización |
| **Blue team** | Defensivo: previene, monitorea y responde |
| **Purple team** | El puente: los dos lados trabajando juntos para mejorar la detección |

## 9. Cuando algo pasa: respuesta a incidentes

Lo peor que se puede hacer ante un incidente es improvisar. El esquema más usado tiene cuatro etapas:

1. **Preparación:** tener inventario, registros, respaldos y procedimientos *antes* de que pase algo.
2. **Detección y análisis:** darse cuenta y entender qué pasó y hasta dónde llegó.
3. **Contención, erradicación y recuperación:** frenar el daño, sacar la causa y volver a funcionar.
4. **Después del incidente:** qué aprendimos y qué cambiamos para que no se repita.

Los [runbooks](../../blue-team/runbooks/) de este repositorio son procedimientos para situaciones concretas, escritos con esa lógica.

## 10. Ética y marco legal

La diferencia entre una persona profesional y una que delinque es la **autorización**. La técnica es la misma.

> **Regla de oro:** solo probás sobre lo **propio** o con **permiso explícito y por escrito** (un contrato, el alcance de una prueba, las reglas de un programa de recompensas).

**En Argentina**, los delitos informáticos están en la **Ley 26.388**, que modificó el Código Penal: acceso ilegítimo a un sistema, interrupción de comunicaciones, daño informático, entre otros. «Solo estaba probando» no es una defensa. El [aviso legal](../../AVISO-LEGAL.md) del repositorio lo explica con más detalle.

**Divulgación responsable:** si encontrás una falla en algo ajeno sin haberla buscado, se le avisa a quien corresponde, en privado y sin aprovecharla.

Dónde practicar con libertad: tus máquinas virtuales, TryHackMe, Hack The Box, PortSwigger Academy, VulnHub y los programas de recompensas (*bug bounty*), respetando su alcance.

## 11. Errores comunes

- **Pensar que seguridad es solo «hackear».** La mayor parte del trabajo es ordenar, actualizar, registrar y revisar.
- **Confundir cumplir con estar seguro.** Tener el antivirus instalado no es lo mismo que estar protegido.
- **Subestimar a las personas.** El eslabón más usado para entrar no es técnico.
- **Creer que por ser chico nadie te va a atacar.** Casi todos los ataques son automáticos y no eligen.

## 12. Recursos recomendados

- **TryHackMe:** las salas de introducción a la seguridad de la ruta «Pre Security».
- **Professor Messer, CompTIA Security+ (YouTube, gratuito):** toda la teoría, ordenada.
- **OWASP Top Ten** y **PortSwigger Web Security Academy.**
- **Computerphile (YouTube):** criptografía y TLS explicados con mucha claridad.
- **MITRE ATT&CK:** para explorar técnicas reales.
- **INCIBE:** guías y material en español.
- **s4vitar y Hack4u (en español).**

## 13. Ejercicios prácticos

1. Elegí cinco ciberataques conocidos y clasificá cada uno en la tríada CIA.
2. Calculá un SHA-256 (`echo -n hola | sha256sum`) y comprobá que siempre da igual. Cambiá una letra y mirá cuánto cambia el resultado.
3. Escribí la diferencia entre vulnerabilidad, exploit y riesgo, con un ejemplo tuyo.
4. Buscá un CVE reciente y contá en tres líneas qué describe, a quién afecta y cómo se corrige.
5. Mirá el certificado de un sitio desde el candado del navegador: quién lo emitió y hasta cuándo vale.
6. Elegí una técnica de MITRE ATT&CK, leela y pensá cómo te darías cuenta si alguien la usara en tu equipo.
7. Completá un laboratorio de PortSwigger Academy.
8. Leé la Ley 26.388 (es corta) y anotá qué conductas penaliza.
9. Activá un segundo factor en una cuenta tuya que todavía no lo tenga.

## 14. Cómo saber que terminaste

Estás para la fase 04 cuando podés explicar:

- [ ] La tríada CIA, y clasificar un ataque según qué rompe.
- [ ] Amenaza, vulnerabilidad, exploit y riesgo.
- [ ] Hash y cifrado, y cifrado simétrico y asimétrico.
- [ ] Cómo sabe tu navegador que un sitio HTTPS es quien dice ser.
- [ ] Qué es MFA y por qué es efectivo.
- [ ] Al menos cuatro riesgos del OWASP Top 10.
- [ ] Las etapas de un ataque y para qué sirve MITRE ATT&CK.
- [ ] Defensa en profundidad y los roles red, blue y purple.
- [ ] Las cuatro etapas de la respuesta a un incidente.
- [ ] Por qué la autorización es la línea legal, y qué penaliza la Ley 26.388.

## 15. Glosario de la fase

- **CIA:** confidencialidad, integridad y disponibilidad.
- **Amenaza, vulnerabilidad, exploit y riesgo:** los cuatro básicos.
- **Superficie de ataque:** todo lo que queda expuesto.
- **Vector:** el camino que usó un ataque.
- **Carga** (*payload*): lo que se ejecuta tras un ataque exitoso.
- **Día cero:** vulnerabilidad sin corrección disponible.
- **CVE y CVSS:** identificador y puntaje de gravedad de una vulnerabilidad.
- **Hash:** huella que no se puede revertir.
- **Sal:** valor al azar que se agrega a cada contraseña antes de calcular su hash.
- **Cifrado:** protección que se revierte con una clave.
- **Certificado:** documento digital que une un nombre con una clave pública.
- **Autenticación y autorización:** quién sos y qué podés hacer.
- **MFA:** autenticación con más de un factor.
- **Mínimo privilegio:** dar solo los permisos necesarios.
- **OWASP:** proyecto de referencia en seguridad de aplicaciones web.
- **MITRE ATT&CK:** catálogo de técnicas de ataque.
- **Red team y blue team:** el lado ofensivo y el defensivo.
- **Bug bounty:** programa que paga por reportar vulnerabilidades.
- **Divulgación responsable:** avisar de una falla en privado y darle tiempo a quien debe corregirla.

---

[← Fase 02 — Scripting](../02-scripting/) · [Índice de la ruta](../) · [Fase 04a — Seguridad ofensiva →](../04a-ofensiva/)
