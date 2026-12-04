# Cómo contribuir

Gracias por querer sumar. Este es un proyecto personal, mantenido por una sola persona en su tiempo libre, y está pensado para que la primera contribución sea fácil: no hace falta ser especialista. Si nunca mandaste un pull request, este es un buen lugar para el primero.

Puedo tardar unos días en responder. No es desinterés: es que hay una sola persona del otro lado.

## Antes de empezar

1. Leé el [aviso legal](AVISO-LEGAL.md) y el [código de conducta](CODE_OF_CONDUCT.md).
2. Buscá un issue marcado como `good first issue`, o abrí uno contando qué querés hacer. Así no trabajan dos personas en lo mismo.
3. Hacé un fork, creá una rama con un nombre que diga qué cambia (`regla-telnet`, `runbook-certificado-vencido`) y mandá un pull request.

### Tu primer pull request, paso a paso

Para un cambio chico en un texto (un error de tipeo, un término del glosario, un recurso) no necesitás instalar nada:

1. Abrí el archivo en GitHub y tocá el lápiz («Edit this file»). GitHub te crea el fork solo.
2. Hacé el cambio.
3. Abajo, escribí en una línea qué cambiaste y elegí «Propose changes».
4. En la pantalla siguiente, «Create pull request». Listo.

Para un cambio en scripts o reglas:

```bash
# 1. Hacé un fork desde la página del repositorio y clonalo
git clone https://github.com/<tu-usuario>/ruta-ciberseguridad.git
cd ruta-ciberseguridad

# 2. Creá una rama
git switch -c regla-telnet

# 3. Hacé el cambio, probalo y pasá el control de datos
python3 scripts/revisar-datos-reales.py .

# 4. Guardá y subí
git add <archivos que cambiaste>
git commit -m "Agrega regla de Suricata para Telnet"
git push -u origin regla-telnet
```

Después entrá a tu fork en GitHub: te va a ofrecer abrir el pull request. Si te trabás en cualquier paso, preguntá en el issue: nadie nació sabiendo git.

## La regla que no se negocia: nada de datos reales

Este repositorio no contiene datos de ninguna red real, y tiene que seguir así.

- **Nunca** subas direcciones IP, nombres de equipos, nombres de redes WiFi, direcciones físicas (MAC), usuarios, correos, números de serie, capturas de tráfico ni salidas de herramientas tomadas de una red real, aunque sea la tuya.
- Para los ejemplos usá los rangos reservados para documentación: `192.0.2.0/24`, `198.51.100.0/24` y `203.0.113.0/24`. Para dominios, `example.org`. Para direcciones físicas, las que empiezan con `02:00:00`.
- Las capturas de los laboratorios se **generan** con un script; no se suben archivos `.pcap`.

Antes de cada pull request corré:

```bash
python3 scripts/revisar-datos-reales.py .
```

Si tenés una lista propia de nombres que no deben aparecer (tu equipo, tu red, tu empresa), guardala **fuera** del repositorio, una por línea, y pasala con `--privados`:

```bash
python3 scripts/revisar-datos-reales.py . --privados ~/mis-datos-privados.txt
```

Las imágenes y otros archivos binarios no se pueden revisar como texto. Si sumás uno, abrilo, fijate que no muestre nada real (el nombre de tu equipo en una captura de pantalla, por ejemplo) y anotalo:

```bash
sha256sum ruta/al/archivo >> scripts/binarios-revisados.txt
```

Si igual se te escapó algo y ya lo subiste, avisá enseguida como indica [SECURITY.md](SECURITY.md).

## Qué podés aportar

### Una regla de detección

Van en [`blue-team/detecciones/`](blue-team/detecciones/). Cada regla nueva tiene que traer:

- un comentario que explique qué detecta y **por qué importa**;
- los falsos positivos que conocés;
- una forma de probarla sin tocar una red real (por ejemplo, agregando tráfico al generador del [laboratorio 01](blue-team/labs/01-snmp-comunidad-por-defecto/)).

Para Suricata usá un SID libre entre 1000000 y 1999999. Para Sigma, validá con `sigma check` (en Kali, `sigma-cli check`).

### Un runbook

Van en [`blue-team/runbooks/`](blue-team/runbooks/). Copiá [`PLANTILLA.md`](blue-team/runbooks/PLANTILLA.md). Un buen runbook se puede seguir a las tres de la mañana: pasos numerados, comandos completos y un criterio claro para decidir.

### Una cacería

Van en [`blue-team/threat-hunting/`](blue-team/threat-hunting/). Copiá [`PLANTILLA.md`](blue-team/threat-hunting/PLANTILLA.md). Toda cacería parte de una hipótesis que se puede refutar.

### Contenido de la ruta

Las fases están en [`fases/`](fases/). Correcciones, recursos mejores, ejercicios: todo suma. Priorizá recursos gratuitos y, si existen, en español.

### Traducciones

El idioma principal es el español. Las traducciones van en un archivo al lado del original con el código del idioma: `README.en.md`, `README.pt.md`.

### Pruebas

Correr el provisioning en una máquina virtual limpia y contar qué pasó es una contribución muy valiosa.

## Estilo

- **Idioma:** español rioplatense, con voseo («corré», «fijate», «tenés»). Claro antes que formal.
- **Ortografía completa:** tildes, eñes y signos de apertura.
- **Términos técnicos:** en inglés cuando es como se los busca (*hardening*, *threat hunting*), con la explicación en español la primera vez.
- **Scripts:** bash con `set -u`, comentarios en español, sin avisos de `shellcheck`. Los comandos `bt-*` son funciones de zsh; si agregás uno, sumalo también a `bt-ayuda`. En zsh no uses `path` como nombre de variable: pisa `PATH`.
- **Nada de valores propios en el código:** nombres de red, usuarios y rutas van como opción o variable.
- **Probá lo que mandás** y contá en el pull request qué probaste y en qué sistema. Si algo no lo pudiste probar, decilo.

## Licencias de lo que aportás

Al mandar un pull request aceptás que tu aporte se publique con las licencias del proyecto: [MIT](LICENSE) para el código y [CC BY-SA 4.0](LICENSE-DOCS) para la documentación.

Si traés algo de otro proyecto, fijate que su licencia lo permita y nombrá la fuente.
