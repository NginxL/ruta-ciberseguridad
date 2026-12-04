# Fase 02 — Scripting con Bash y Python

> **Dos lenguajes, dos roles:** **Bash** para pegar comandos del sistema y automatizar en la terminal; **Python** para lógica más compleja (procesar datos, hablar por red, armar herramientas). No hace falta que seas una persona desarrolladora, sí que puedas pensar como una cuando haga falta.
>
> **Duración orientativa:** 4 a 5 semanas, con 6 a 8 horas semanales · **Requisito:** fases [00](../00-fundamentos/) y [01](../01-linux/).

## Qué vas a saber hacer al terminar

- Automatizar con un script de Bash algo que hacías a mano.
- Escribir en Python un programa que lea un archivo, haga un pedido por red y guarde un resultado.
- Leer un script ajeno y decir qué hace antes de correrlo.
- Versionar tu trabajo con git.

---

## 1. Bash

Un script de Bash es un archivo con comandos que se ejecutan en orden. Empieza con el ***shebang***, la línea que dice con qué se interpreta.

```bash
#!/usr/bin/env bash
set -euo pipefail          # cortar ante un error, una variable vacía o una tubería que falla

objetivo="${1:-127.0.0.1}" # primer argumento; si no hay, tu propia máquina

if ping -c1 -W2 "$objetivo" >/dev/null; then
  echo "$objetivo responde"
else
  echo "$objetivo no responde"
fi

for puerto in 22 80 443; do
  echo "Revisaría el puerto $puerto"
done
```

- **Variables:** `x=5` para asignar (sin espacios alrededor del `=`), `$x` para usar.
- **Comillas:** escribí siempre `"$variable"`. Sin comillas, un espacio en el valor te rompe el script.
- **Argumentos:** `$1`, `$2`…; `$#` es cuántos hay; `"$@"` son todos.
- **Condicionales:** `if … then … elif … else … fi`.
- **Bucles:** `for … do … done` y `while … do … done`.
- **Funciones:** `saludar() { echo "Hola, $1"; }`.
- **Código de salida:** todo comando termina con un número; `0` es que salió bien. `$?` guarda el último.
- **Ejecutar:** `chmod +x script.sh` y después `./script.sh`.

### Leer un archivo línea por línea

```bash
while IFS= read -r linea; do
  echo "Leí: $linea"
done < equipos.txt
```

### ShellCheck

[ShellCheck](https://www.shellcheck.net/) revisa tu script y te marca errores típicos antes de que te muerdan. Todos los scripts de este repositorio pasan por él.

## 2. Python: el idioma común

Legible, con bibliotecas para todo y presente en casi toda herramienta de seguridad. Si vas a aprender un solo lenguaje a fondo, que sea este.

```python
nombre = "Sol"                 # texto (str)
puertos = [22, 80, 443]        # lista
servicio = {22: "ssh"}         # diccionario
print(f"Hola, {nombre}")
```

| Estructura | Cómo se escribe | Para qué |
|---|---|---|
| Lista | `[1, 2, 3]` | Colección ordenada |
| Diccionario | `{"clave": "valor"}` | Buscar por clave |
| Conjunto | `{1, 2, 3}` | Sin repetidos |
| Tupla | `(1, 2)` | Como una lista, pero no se modifica |

> **La sangría importa:** en Python los bloques se definen con sangría (cuatro espacios), no con llaves. No mezcles espacios y tabulaciones.

## 3. Control de flujo y funciones

```python
import ipaddress

puertos = [22, 80, 443]

for puerto in puertos:
    if puerto == 443:
        print("HTTPS")


def es_privada(ip):
    """Dice si una dirección es de un rango privado."""
    return ipaddress.ip_address(ip).is_private
```

- **Funciones:** empaquetan lógica que se repite. Ponele a cada una un nombre que diga qué hace.
- **Comprensiones:** `[p for p in puertos if p > 80]` arma una lista nueva filtrando otra.
- **No reinventes:** antes de escribir algo, fijate si la biblioteca estándar ya lo trae, como `ipaddress` acá arriba.

## 4. Archivos y manejo de errores

```python
with open("equipos.txt", encoding="utf-8") as archivo:
    for linea in archivo:
        print(linea.strip())

try:
    numero = int("no soy un número")
except ValueError:
    print("Eso no era un número")
```

El `try/except` es clave: tus scripts van a encontrarse con equipos que no responden y con datos raros. Atrapá el error que esperás, no todos.

## 5. Las bibliotecas que vas a usar

| Biblioteca | Para qué |
|---|---|
| `sys`, `os`, `pathlib` | Argumentos, sistema y rutas |
| `argparse` | Opciones de línea de comandos bien hechas |
| `subprocess` | Ejecutar otros programas |
| `socket` | Red de bajo nivel |
| `ipaddress` | Trabajar con direcciones y redes |
| `re` | Expresiones regulares |
| `json`, `csv` | Leer y escribir datos |
| `requests` | Pedidos HTTP (se instala aparte) |

```python
import requests

respuesta = requests.get("https://example.com", timeout=5)
print(respuesta.status_code, len(respuesta.text))
```

### Expresiones regulares en un ejemplo

```python
import re

linea = "Failed password for invalid user admin from 203.0.113.7 port 51122"
encontrado = re.search(r"from (\d+\.\d+\.\d+\.\d+)", linea)
if encontrado:
    print(encontrado.group(1))   # 203.0.113.7
```

## 6. Tu primer proyecto: un escáner de puertos

```python
import socket

objetivo = "127.0.0.1"   # tu propia máquina

for puerto in range(20, 1025):
    conexion = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    conexion.settimeout(0.5)
    if conexion.connect_ex((objetivo, puerto)) == 0:
        print(f"[+] Puerto {puerto} abierto")
    conexion.close()
```

> **Por qué vale oro:** cuando entendés que un escaneo es intentar conectarse a cada puerto y ver cuál responde, las herramientas dejan de ser magia.

> **Solo contra `127.0.0.1` o contra máquinas tuyas.** Un escáner apuntado a un equipo ajeno sin permiso es exactamente lo que el [aviso legal](../../AVISO-LEGAL.md) dice que no hagas, aunque lo hayas escrito vos y tenga diez líneas.

Para mejorarlo después: opciones con `argparse`, varios puertos a la vez con `concurrent.futures`, salida en JSON.

## 7. Tu segundo proyecto: un lector de registros

Del lado defensivo, lo que más vas a escribir son programas que leen registros y cuentan cosas.

```python
import re
import sys
from collections import Counter

patron = re.compile(r"Failed password .* from (\S+)")
intentos = Counter()

with open(sys.argv[1], encoding="utf-8", errors="replace") as registro:
    for linea in registro:
        encontrado = patron.search(linea)
        if encontrado:
            intentos[encontrado.group(1)] += 1

for direccion, cantidad in intentos.most_common(10):
    print(f"{cantidad:5}  {direccion}")
```

Es lo mismo que hacías con `grep | sort | uniq -c` en la fase 01, pero ahora podés agregarle lógica: avisar solo si pasa de cierto número, comparar con ayer, guardar el resultado.

## 8. Git: lo mínimo para no perder trabajo

```bash
git init                      # empezar un repositorio
git status                    # qué cambió
git add script.py             # elegir qué guardar
git commit -m "Agrega lector de registros"
git log --oneline             # la historia
git diff                      # qué cambié desde el último commit
```

**Antes de subir algo a GitHub**, revisá que no lleve contraseñas, claves, tokens ni datos de una red real. Lo que se sube queda en la historia aunque después lo borres. Un archivo `.gitignore` evita subir lo que no corresponde.

## 9. Buenas prácticas desde el primer día

- **Entornos virtuales** (`python3 -m venv .venv`): cada proyecto con sus dependencias.
- **Git desde ya:** versioná todo; tu GitHub va a ser tu carta de presentación.
- **Código legible:** nombres claros y funciones cortas. Dentro de un mes, quien lo lea vas a ser vos.
- **Nada de datos fijos en el código:** direcciones, nombres y rutas van como argumento o variable.
- **Leé código ajeno:** mirá cómo están hechas herramientas reales. Los scripts de [`blue-team/`](../../blue-team/) y de [`scripts/`](../../scripts/) están comentados en español para eso.

## 10. Errores comunes

- **Mirar tutoriales sin escribir.** Programar se aprende programando.
- **Empezar por un proyecto enorme.** Diez scripts de veinte líneas enseñan más que uno de doscientas que no termina.
- **Copiar y pegar sin entender.** Si no podés explicar una línea, no la uses todavía.
- **Atrapar todos los errores con un `except:` pelado.** Esconde justo los problemas que necesitás ver.

## 11. Recursos recomendados

- **«Automate the Boring Stuff with Python»:** gratuito en línea, práctico, ideal para empezar.
- **freeCodeCamp, curso de Python (YouTube):** completo.
- **TryHackMe, «Python Basics» y «Bash Scripting».**
- **Exercism** y **HackerRank:** para practicar lógica con ejercicios cortos.
- **s4vitar (en español):** scripting en vivo.
- **«Black Hat Python»** (libro): para más adelante.

## 12. Ejercicios prácticos

1. **Bash:** un script que reciba una dirección y diga si responde al `ping`.
2. **Bash:** un script que reciba un archivo con una dirección por línea y le haga `ping` a cada una. Usalo con direcciones de tu red.
3. **Escáner de puertos:** escribí el de la sección 6 contra tu máquina y compará con lo que dice `ss -tuln`.
4. **Mejoralo:** que lea los puertos de un archivo y guarde los abiertos en JSON.
5. **Lector de registros:** adaptá el de la sección 7 para que cuente cuántas veces aparece cada código de estado en un registro de un servidor web.
6. **Cliente HTTP:** con `requests`, pedí cinco sitios y mostrá el código de estado y el tamaño de cada respuesta.
7. **Leé código:** abrí [`generar-pcap.py`](../../blue-team/labs/01-snmp-comunidad-por-defecto/generar-pcap.py) y explicá con tus palabras qué hace cada bloque.
8. **GitHub:** creá un repositorio con tus scripts. Es el inicio de tu portfolio.

## 13. Cómo saber que terminaste

Estás para la fase 03 cuando podés:

- [ ] Escribir un script de Bash con variables, condicionales y bucles.
- [ ] Manejar listas, diccionarios y bucles en Python.
- [ ] Escribir y usar tus propias funciones.
- [ ] Leer y escribir archivos, y manejar errores con `try/except`.
- [ ] Hacer un pedido HTTP con `requests`.
- [ ] Explicar cómo funciona un escáner de puertos, habiendo escrito uno.
- [ ] Sacar un dato de una línea de texto con una expresión regular.
- [ ] Usar `git` para versionar.
- [ ] Leer un script ajeno y entender qué hace.

## 14. Glosario de la fase

- **Shebang:** la primera línea de un script; dice con qué se interpreta.
- **Variable:** un nombre que guarda un valor.
- **Argumento:** un dato que se le pasa a un programa o a una función.
- **Función:** un bloque de código con nombre, para reusar.
- **Bucle** (*loop*): repetir algo para cada elemento o mientras se cumpla una condición.
- **Lista y diccionario:** colección ordenada y colección de clave y valor.
- **Sangría** (*indentación*): los espacios al principio de la línea que definen los bloques en Python.
- **Módulo o biblioteca:** código hecho por otra persona que importás.
- **Socket:** una conexión de red de bajo nivel.
- **Expresión regular** (*regex*): un patrón para buscar texto.
- **Código de salida:** el número con el que termina un programa; 0 es éxito.
- **Entorno virtual** (*venv*): una instalación de Python aislada para un proyecto.
- **pip:** el instalador de paquetes de Python.
- **Git:** sistema de control de versiones.
- **JSON:** formato de texto para intercambiar datos.

---

[← Fase 01 — Linux](../01-linux/) · [Índice de la ruta](../) · [Fase 03 — Conceptos de seguridad →](../03-conceptos-de-seguridad/)
