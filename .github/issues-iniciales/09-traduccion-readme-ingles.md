título: Traducir el README principal y el aviso legal al inglés
etiquetas: good first issue, traducción
---
## Contexto

El idioma del proyecto es el español, pero un README en inglés ayuda a que más gente lo encuentre y entienda de qué se trata.

## Qué hay que hacer

1. Crear `README.en.md` y `AVISO-LEGAL.en.md` al lado de los originales.
2. Agregar al principio de cada versión un enlace a la otra.
3. Mantener la estructura y los enlaces. Los nombres de carpetas y de comandos no se traducen.

En el aviso legal, la referencia a la Ley 26.388 se mantiene: es la ley argentina. Se puede agregar una oración que recuerde que cada país tiene la suya.

## Cómo saber que está bien

- Todos los enlaces funcionan.
- No se tradujo con una herramienta automática sin revisar.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
