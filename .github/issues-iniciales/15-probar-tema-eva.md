título: Probar el tema Eva-Comando en otra versión de GNOME y contar qué pasó
etiquetas: good first issue, kali, help wanted
---
## Contexto

El tema de [`kali/extras/tema-eva/`](../tree/main/kali/extras/tema-eva) está hecho y probado en un solo equipo: Kali rolling con GNOME Shell 50.5. No se sabe cómo se ve en otras versiones. Además, la versión publicada de `instalar-sistema.sh` (login, GRUB y animación de arranque) todavía no se corrió.

## Qué hay que hacer

1. Usá una máquina virtual con Kali y escritorio GNOME. **No lo pruebes en tu equipo de todos los días**: la parte de sistema toca GRUB.
2. Corré `bash kali/extras/tema-eva/aplicar-usuario.sh`, cerrá sesión y volvé a entrar.
3. Si te animás, corré también `sudo bash kali/extras/tema-eva/instalar-sistema.sh` y reiniciá.
4. Probá deshacer con `restaurar-usuario.sh` y `restaurar-sistema.sh`.
5. Contá acá qué versión de GNOME tenés (`gnome-shell --version`), qué se vio bien, qué se vio mal y si la restauración dejó todo como antes.

Si sumás capturas de pantalla, fijate que no se vea el nombre de tu equipo, tu usuario ni tu red.

## Cómo saber que está bien

No hace falta código: un comentario con el resultado ya es la contribución.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
