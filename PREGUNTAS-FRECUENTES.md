# Preguntas frecuentes

Las que me hice yo cuando arranqué, y las que me hicieron después.

## Sobre el proyecto

### ¿Quién hace esto?

Una sola persona, en su tiempo libre. No hay empresa ni equipo. Por eso las respuestas a issues y pull requests pueden tardar unos días.

### ¿Es material profesional?

No. Es lo que fui armando y aprendiendo, ordenado para que le sirva a alguien más. Sirve para entender y practicar; no para certificar que algo está seguro. Si encontrás un error, es muy probable que tengas razón: [avisame](CONTRIBUTING.md).

### ¿Por qué en español rioplatense?

Porque es como hablo y porque casi todo el material bueno está en inglés. Se entiende en cualquier país hispanohablante; si querés adaptarlo a otra variante o traducirlo, hay issues para eso.

## Para empezar

### ¿Necesito saber programar?

No para arrancar. La fase 00 parte de cero. Más adelante te va a servir leer scripts de shell y algo de Python, y eso también se aprende en el camino.

### ¿Necesito Kali?

Para la ruta, no: alcanza con cualquier Linux, y una máquina virtual sirve. Para el toolkit completo, sí: los scripts de `kali/` están hechos para Kali. Los comandos `bt-*` solos deberían andar en otro Debian con zsh, pero no lo probé.

### ¿Tengo que instalar Kali en mi computadora?

No hace falta, y para empezar no lo recomiendo. Usá una máquina virtual: si rompés algo, la borrás y listo.

### No entiendo la mitad de las palabras

Normal. Está el [glosario](GLOSARIO.md). Si falta una, abrí un issue: seguro que no sos la única persona que no la conoce.

## Sobre lo legal

### ¿Puedo escanear la red de mi casa?

Si la red es tuya, sí. Si la compartís (un alquiler con WiFi del edificio, una pensión, la casa de otra persona), no es tuya: pedí permiso a quien la administra.

### ¿Y la del trabajo, la facultad o un café?

No, salvo que tengas **autorización escrita** de quien la administra. «Trabajo ahí» o «estoy conectado» no es autorización. Leé el [aviso legal](AVISO-LEGAL.md): en Argentina es delito (Ley 26.388), y en casi todos los países hay una ley parecida.

### Encontré algo raro en una red que no es mía. ¿Qué hago?

No sigas investigando. Avisale a quien la administra, contando qué viste y sin tocar nada más.

### ¿Esto es asesoramiento legal?

No. Es un resumen hecho por alguien que no es abogado. Si tenés dudas sobre un caso concreto, consultá a una persona que lo sea.

## Sobre el toolkit

### ¿Puedo romper mi equipo?

Con los comandos `bt-*`, es difícil: casi todos solo miran. Con `kali/provisionar.sh` y `blue-team/hardening/endurecer.sh`, sí podrías: cambian el firewall y la configuración de SSH. Guardan respaldo y explican cómo deshacer, pero **todavía no los probé en una máquina limpia**. Probalos primero en una máquina virtual.

### ¿Por qué blue team y no hacking ofensivo?

Porque es lo que hago y porque hay menos material para empezar. La ruta tiene las dos caras (fases 04a y 04b): para defender bien hay que entender cómo se ataca.

### ¿Las reglas de detección sirven para una empresa?

Son ejemplos para aprender cómo se escribe y se prueba una regla. Antes de usarlas en un entorno real, alguien que conozca ese entorno tiene que revisarlas y ajustarlas.

### ¿Para qué es la carpeta `kali/extras/`?

Es mi tema visual. No tiene nada que ver con la seguridad; está porque me gusta cómo quedó.

## Para sumarse

### Recién empiezo. ¿Puedo aportar algo?

Sí, y de las cosas más útiles: probá un laboratorio o un comando y contá dónde te trabaste. Si a vos no se te entendió, a la próxima persona tampoco. También sirven las correcciones de tipeo y los términos para el glosario.

### ¿Cómo hago mi primer pull request?

Está explicado paso a paso en [CONTRIBUTING.md](CONTRIBUTING.md#tu-primer-pull-request-paso-a-paso). Buscá un issue con la etiqueta `good first issue`.

### ¿Puedo subir capturas o resultados de mi red para mostrar un problema?

No. Nunca subas datos de una red real, ni siquiera la tuya. Contá el problema con valores de ejemplo (`192.0.2.10`, `example.org`).
