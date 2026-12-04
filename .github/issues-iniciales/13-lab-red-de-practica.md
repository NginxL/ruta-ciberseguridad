título: Laboratorio: una red de práctica con contenedores
etiquetas: labs, help wanted
---
## Contexto

Los comandos `bt-hosts` y `bt-puertos` hoy solo se pueden practicar en una red propia. Estaría bueno tener una red de mentira, con tres o cuatro contenedores, para relevar sin tocar nada real.

## Qué hay que hacer

Proponer `blue-team/labs/03-red-de-practica/` con:

- un archivo de Docker Compose (o Podman) que levante una red aislada con algunos servicios: un servidor web, uno SSH, y uno SNMP con la comunidad de fábrica;
- un README con el objetivo, los pasos, el resultado esperado y las preguntas para pensar, como los otros laboratorios;
- instrucciones para apagar y borrar todo.

Antes de escribir código, contá en este issue cómo lo armarías.

## Cómo saber que está bien

- La red no tiene salida a internet ni publica puertos en el equipo.
- Las imágenes son oficiales o se construyen desde un archivo del repositorio.
- Funciona sin root donde sea posible.

No es un `good first issue`: necesita conocer Docker.

## Antes de mandar el pull request

- Leé [CONTRIBUTING.md](../blob/main/CONTRIBUTING.md).
- Nada de datos de redes reales: corré `python3 scripts/revisar-datos-reales.py .`
- Contá en el pull request qué probaste y en qué sistema.

¿Es tu primera contribución? Comentá acá que lo tomás y preguntá lo que haga falta.
