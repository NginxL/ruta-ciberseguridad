título: Probar `kali/provisionar.sh` en una máquina virtual limpia y contar qué pasó
etiquetas: good first issue, kali, help wanted
---
## Contexto

La configuración que aplican `kali/provisionar.sh` y `blue-team/hardening/endurecer.sh` está en uso en un equipo, pero la versión publicada —con opciones en vez de valores fijos— todavía no se corrió de punta a punta en una máquina limpia.

## Qué hay que hacer

1. Instalar Kali en una máquina virtual. **No lo pruebes en tu equipo de todos los días.**
2. Clonar el repositorio y correr `sudo bash kali/provisionar.sh --red-confiable "<tu conexión>"`.
3. Comprobar con los comandos de la sección «Comprobar que quedó bien» de `blue-team/hardening/README.md`.
4. Correrlo una segunda vez: no debería romper nada.
5. Contar acá qué versión de Kali usaste, qué paquetes no se instalaron y cualquier error. **Revisá el registro antes de pegarlo**: sacá nombres de equipo, de usuario y de red.

Si encontrás un error y te animás a corregirlo, mandá el pull request.

## Cómo saber que está bien

No hace falta código: un comentario con el resultado ya es la contribución.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
