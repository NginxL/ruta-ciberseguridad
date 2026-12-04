# Aviso legal

**Todo el contenido de este repositorio es para usar únicamente en sistemas propios o en sistemas para los que tengas autorización escrita de quien tiene derecho a darla.**

Este texto no es asesoramiento legal. Si tenés dudas sobre un caso concreto, consultá a una abogada o un abogado.

## Qué dice la ley argentina

La [Ley 26.388](https://www.argentina.gob.ar/normativa/nacional/ley-26388-141790) (2008) incorporó los delitos informáticos al Código Penal. Entre otras cosas, castiga:

- **El acceso sin autorización** a un sistema o dato informático de acceso restringido, o excediendo la autorización que se tiene (art. 153 bis).
- **La apertura, el acceso o la interceptación** indebida de comunicaciones electrónicas (art. 153).
- **El acceso ilegítimo a bancos de datos personales** y la revelación de su contenido (art. 157 bis).
- **El daño informático**: alterar, destruir o inutilizar datos, documentos, programas o sistemas, y distribuir programas destinados a causar daños (arts. 183 y 184).
- **La interrupción o el entorpecimiento de comunicaciones** (art. 197).
- **El fraude informático** (art. 173, inc. 16).

Fijate en el art. 153 bis: alcanza con **entrar** sin permiso, o con ir más allá del permiso que te dieron. No hace falta romper nada ni llevarse nada.

Otros países tienen normas equivalentes. Si no estás en Argentina, averiguá cuál rige donde vivís y donde está el sistema.

## Qué cuenta como autorización

- Es **por escrito** (un correo alcanza) y viene de quien puede darla: la persona dueña del sistema o quien lo administra con esa facultad.
- Dice **qué** se puede probar (rangos, equipos, tipo de prueba), **cuándo** y **qué queda afuera**.
- **No se extiende sola.** El permiso para escanear puertos no es permiso para probar contraseñas. El permiso sobre una red no cubre la del vecino, la del proveedor de internet ni los servicios en la nube de un tercero, aunque se llegue a ellos desde adentro.

Estar conectado a una red no es autorización. Que la WiFi sea abierta, tampoco. Que «no pase nada», tampoco.

## Qué hacer y qué no con este repositorio

**Sí:**

- Auditar y endurecer tu propio equipo.
- Relevar tu propia red, o la de tu trabajo si te lo pidieron por escrito.
- Practicar en los laboratorios de [`blue-team/labs/`](blue-team/labs/), que no tocan ninguna red.

**No:**

- Escanear redes de cafés, hoteles, universidades, vecinos o empresas sin permiso.
- Probar credenciales o aprovechar fallas en equipos que no son tuyos.
- Capturar tráfico de otras personas.

## Sin garantías

El contenido se ofrece tal cual, sin garantía de ningún tipo, según las licencias [MIT](LICENSE) y [CC BY-SA 4.0](LICENSE-DOCS). Quienes escribieron y mantienen este proyecto no se hacen responsables del uso que se le dé. Los scripts de [`kali/`](kali/) y [`blue-team/hardening/`](blue-team/hardening/) cambian la configuración del sistema: leelos antes de correrlos.

La responsabilidad por lo que hagas con estas herramientas es tuya.
