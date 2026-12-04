#!/usr/bin/env python3
"""Busca datos de redes reales antes de que lleguen al repositorio.

    python3 scripts/revisar-datos-reales.py [carpeta] [--privados ARCHIVO]

Revisa los archivos de texto y avisa si encuentra:
  - direcciones IP que no sean de los rangos de documentación (RFC 5737) ni de uso especial
  - direcciones físicas (MAC) que no sean de prueba
  - correos electrónicos fuera de los dominios de ejemplo
  - carpetas personales (/home/<alguien>)
  - nombres de equipo con forma de fábrica (los que empiezan con DESKTOP-, LAPTOP- o WIN-)
  - cualquier texto de tu lista privada (--privados): una línea por nombre de equipo,
    de red, de empresa o de usuario que no deba aparecer. Guardá esa lista FUERA del repositorio.

Los archivos binarios (imágenes, tipografías) no se pueden leer como texto: cada uno tiene
que estar anotado, con su suma SHA-256, en scripts/binarios-revisados.txt. Anotarlo quiere
decir «lo abrí, lo miré y no muestra datos reales». Para anotar uno:

    sha256sum ruta/al/archivo >> scripts/binarios-revisados.txt

Termina con código 1 si encontró algo o si hay un binario sin anotar. No reemplaza a un escáner de secretos como gitleaks:
este busca datos de infraestructura; aquel, credenciales.

Para permitir una línea puntual, agregale al final el comentario:  revisar-datos: permitir
"""
import argparse
import hashlib
import ipaddress
import os
import re
import sys

OMITIR_CARPETAS = {".git", "__pycache__", ".venv", "node_modules"}
OMITIR_ARCHIVOS = {"LICENSE", "LICENSE-DOCS"}
PERMITIR = "revisar-datos: permitir"

# Rangos que se pueden usar en ejemplos: documentación (RFC 5737), el propio equipo y uso especial.
REDES_PERMITIDAS = [ipaddress.ip_network(r) for r in (
    "192.0.2.0/24", "198.51.100.0/24", "203.0.113.0/24",   # documentación
    "127.0.0.0/8", "0.0.0.0/8", "255.0.0.0/8",             # el propio equipo, sin especificar, máscaras
    "224.0.0.0/4",                                         # multidifusión
)]
# .example es un dominio reservado para ejemplos (RFC 2606): no puede existir.
DOMINIOS_PERMITIDOS = ("example.org", "example.com", "example.net", ".example", "users.noreply.github.com")

# Un grupo de cuatro números separados por puntos que no sea parte de una secuencia más larga
# (así no se confunden versiones ni identificadores SNMP como 1.3.6.1.2.1 con direcciones).
RE_IP = re.compile(r"(?<![\w.])(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})(?![\w]|\.\d)")
RE_MAC = re.compile(r"(?<![0-9A-Fa-f:-])(?:[0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}(?![0-9A-Fa-f:-])")
RE_CORREO = re.compile(r"[A-Za-z0-9._%+-]+@([A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+)")
RE_CASA = re.compile(r"/home/([a-z_][a-z0-9_-]*)")
RE_EQUIPO = re.compile(r"\b(?:DESKTOP|LAPTOP|WIN)-[A-Z0-9]{6,}\b")
CASAS_PERMITIDAS = {"usuario", "user", "tu-usuario", "alguien"}


def ip_permitida(texto):
    try:
        ip = ipaddress.ip_address(texto)
    except ValueError:
        return True   # 999.1.1.1 no es una dirección: será otra cosa
    return any(ip in red for red in REDES_PERMITIDAS)


def mac_permitida(mac):
    m = mac.lower().replace("-", ":")
    return m in ("00:00:00:00:00:00", "ff:ff:ff:ff:ff:ff") or m.startswith("02:00:00:")


def revisar_linea(linea, privados):
    for m in RE_IP.finditer(linea):
        if not ip_permitida(m.group(0)):
            yield "dirección IP", m.group(0)
    for m in RE_MAC.finditer(linea):
        if not mac_permitida(m.group(0)):
            yield "dirección física", m.group(0)
    for m in RE_CORREO.finditer(linea):
        if not m.group(1).lower().endswith(DOMINIOS_PERMITIDOS):
            yield "correo", m.group(0)
    for m in RE_CASA.finditer(linea):
        if m.group(1) not in CASAS_PERMITIDAS:
            yield "carpeta personal", m.group(0)
    for m in RE_EQUIPO.finditer(linea):
        yield "nombre de equipo", m.group(0)
    baja = linea.lower()
    for p in privados:
        if p in baja:
            yield "lista privada", p


def archivos(raiz):
    if os.path.isfile(raiz):
        yield raiz
        return
    for carpeta, subcarpetas, nombres in os.walk(raiz):
        subcarpetas[:] = [s for s in subcarpetas if s not in OMITIR_CARPETAS]
        for n in sorted(nombres):
            if n not in OMITIR_ARCHIVOS:
                yield os.path.join(carpeta, n)


def main():
    ap = argparse.ArgumentParser(description="Busca datos de redes reales en el repositorio.")
    ap.add_argument("carpeta", nargs="?", default=".")
    ap.add_argument("--privados", metavar="ARCHIVO", help="lista propia de textos que no deben aparecer, uno por línea")
    ap.add_argument("--binarios", metavar="ARCHIVO",
                    default=os.path.join(os.path.dirname(os.path.abspath(__file__)), "binarios-revisados.txt"),
                    help="lista de binarios ya mirados a mano (salida de sha256sum)")
    args = ap.parse_args()

    conocidos = set()
    if os.path.exists(args.binarios):
        with open(args.binarios, encoding="utf-8") as f:
            conocidos = {l.split()[0].lower() for l in f if l.strip() and not l.startswith("#")}

    privados = []
    if args.privados:
        with open(args.privados, encoding="utf-8") as f:
            privados = [l.strip().lower() for l in f if l.strip() and not l.startswith("#")]

    hallazgos = binarios = anotados = revisados = 0
    for ruta in archivos(args.carpeta):
        try:
            with open(ruta, "rb") as f:
                datos = f.read()
        except OSError:
            continue
        if b"\x00" in datos[:4096]:
            if hashlib.sha256(datos).hexdigest() in conocidos:
                anotados += 1
            else:
                binarios += 1
                print(f"{ruta}: binario sin anotar: miralo a mano y sumalo a scripts/binarios-revisados.txt")
            continue
        revisados += 1
        for n, linea in enumerate(datos.decode("utf-8", "replace").splitlines(), 1):
            if PERMITIR in linea:
                continue
            for tipo, valor in revisar_linea(linea, privados):
                hallazgos += 1
                print(f"{ruta}:{n}: {tipo}: {valor}")

    print(f"\n{revisados} archivos de texto revisados, {anotados} binarios ya anotados, "
          f"{binarios} binarios sin anotar, {hallazgos} hallazgos.")
    if hallazgos:
        print("Reemplazá esos datos por valores de ejemplo (192.0.2.0/24, example.org, 02:00:00:...).")
    return 1 if hallazgos or binarios else 0


if __name__ == "__main__":
    sys.exit(main())
