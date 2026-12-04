# Hoja de ruta

Lo que falta, en el orden en que pienso encararlo. No tiene fechas: es un proyecto de tiempo libre.

Si algo de acá te interesa, fijate si tiene un issue abierto y avisá que lo tomás.

## Ahora

- [x] Cargar el contenido de las seis fases en [`fases/`](fases/).
- [ ] Que alguien que recién empieza recorra las fases y cuente dónde se trabó.
- [ ] Probar `kali/provisionar.sh` y `blue-team/hardening/endurecer.sh` en una máquina virtual limpia, y corregir lo que aparezca.
- [x] Ver correr por primera vez la revisión automática de los pull requests (`.github/workflows/revision.yml`).

## Después

- [ ] Más reglas de detección, cada una con su prueba (hay issues para Telnet, contraseñas por HTTP sin cifrar y otras).
- [ ] Los runbooks que quedaron pendientes.
- [ ] Un laboratorio con una red de práctica armada con contenedores.
- [ ] Probar los comandos `bt-*` en Debian y en Ubuntu.
- [ ] Probar el tema de [`kali/extras/`](kali/extras/) en otras versiones de GNOME y sumar capturas del escritorio real.

## Más adelante

- [ ] Traducciones (portugués e inglés).
- [ ] Ejercicios con solución para cada fase.
- [ ] Una versión de los comandos `bt-*` para bash.

## Lo que no va a tener

- Herramientas para atacar sistemas ajenos, evadir detección o mantener acceso.
- Datos, capturas o resultados de redes reales.
- Imágenes de disco ya armadas: todo se instala con scripts que podés leer.
