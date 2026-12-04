# Seguridad

## Qué reportar acá

- **Una falla en el código del repositorio.** Por ejemplo: un script que deja el equipo más expuesto de lo que dice, que rompe el acceso al sistema o que ejecuta algo que no debería.
- **Datos reales publicados por error.** Una dirección, un nombre de equipo, una credencial o cualquier dato de una red o una persona real que haya quedado en un archivo, en el historial de git, en un issue o en un pull request.

## Cómo reportar

**No abras un issue público.** Usá el reporte privado de GitHub:

1. Entrá a la pestaña **Security** del repositorio.
2. Elegí **Report a vulnerability**.
3. Contá qué encontraste, en qué archivo y cómo se reproduce.

Si se trata de datos reales expuestos, **no los copies en el reporte**: indicá el archivo y la línea, o el commit.

## Qué podés esperar

- Una primera respuesta dentro de los siete días.
- Que te cuente qué voy a hacer y en cuánto tiempo.
- El reconocimiento en la corrección, si querés figurar.

Este es un proyecto personal, mantenido por una sola persona en su tiempo libre: hago lo posible por responder rápido, pero no hay garantía de plazos.

## Qué no es un problema de seguridad de este proyecto

- Vulnerabilidades de las herramientas que el proyecto instala o usa (nmap, Suricata, firewalld y demás): reportalas a cada proyecto.
- Vulnerabilidades que encontraste en equipos de terceros usando este toolkit: reportalas a quien corresponda (el fabricante o el CERT de tu país) y solo si las encontraste con autorización.

## Versiones

Se mantiene solo la rama principal. No hay versiones anteriores con soporte.

## Para quienes contribuyen

Antes de cada pull request:

```bash
python3 scripts/revisar-datos-reales.py .
```

Y si tenés `gitleaks` instalado:

```bash
gitleaks dir . --redact
```
