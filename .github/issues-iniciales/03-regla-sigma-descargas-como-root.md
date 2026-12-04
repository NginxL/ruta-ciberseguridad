título: Regla Sigma: intérpretes y descargas ejecutados como root
etiquetas: good first issue, detecciones
---
## Contexto

La [cacería 04](../blob/main/blue-team/threat-hunting/04-comandos-como-root-que-no-reconozco.md) busca a mano programas como `curl`, `wget`, `nc` o `python` ejecutados como root. Eso se puede automatizar: las reglas de auditd ya registran esos comandos con la clave `root_cmd`.

## Qué hay que hacer

1. Escribir `blue-team/detecciones/sigma/auditd_descarga_o_interprete_como_root.yml`.
2. Tiene que seleccionar los eventos de auditd con la clave `root_cmd` cuyo ejecutable (`exe`) sea uno de una lista corta: `curl`, `wget`, `nc`, `ncat`, `socat` y los intérpretes más comunes.
3. Anotar los falsos positivos (por ejemplo, scripts de instalación).
4. Agregarla a `blue-team/detecciones/README.md`.

Usá como modelo `auditd_carga_modulo_kernel.yml`.

## Cómo saber que está bien

- `sigma check blue-team/detecciones/sigma/` no da errores ni observaciones (en Kali el comando es `sigma-cli`).
- Tiene `id` propio (un UUID nuevo), etiquetas de ATT&CK y nivel.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
