#!/usr/bin/env python3
"""Pasa a tonos cálidos todos los grises y grises azulados de una hoja de estilos.

Uso: recolorear.py archivo.css   (lo modifica en el lugar)

Regla: todo color poco saturado (un neutro) conserva su papel pero cambia de tinte:
los oscuros se vuelven negro cálido, los medios gris tostado y los claros marfil.
Blanco y negro puros, y los colores con saturación (rojos de error, acentos), no se tocan.
"""
import colorsys
import re
import sys

TINTE = 30 / 360          # naranja


def calido(r, g, b):
    h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
    if s >= 0.28 or l > 0.97 or l < 0.03:
        return None
    if l <= 0.30:                      # fondos: bastante más oscuros que en Kali
        l2, s2 = l * 0.42, 0.22
    elif l <= 0.60:                    # transición suave hasta los medios
        l2, s2 = 0.126 + (l - 0.30) * (0.60 - 0.126) / 0.30, 0.16
    elif l <= 0.80:
        l2, s2 = l, 0.18
    else:                              # textos: marfil
        l2, s2 = l, 0.45
    r2, g2, b2 = colorsys.hls_to_rgb(TINTE, l2, s2)
    return round(r2 * 255), round(g2 * 255), round(b2 * 255)


def hexa(m):
    v = m.group(1)
    nuevo = calido(int(v[0:2], 16), int(v[2:4], 16), int(v[4:6], 16))
    return m.group(0) if nuevo is None else "#%02x%02x%02x" % nuevo


def rgba(m):
    nuevo = calido(int(m.group(2)), int(m.group(3)), int(m.group(4)))
    if nuevo is None:
        return m.group(0)
    return "%s(%d, %d, %d%s)" % (m.group(1), *nuevo, m.group(5))


def main():
    ruta = sys.argv[1]
    css = open(ruta, encoding="utf-8").read()
    css, n1 = re.subn(r"#([0-9a-fA-F]{6})\b", hexa, css)
    css, n2 = re.subn(r"\b(rgba?)\((\d+), ?(\d+), ?(\d+)((?:, ?[0-9.]+)?)\)", rgba, css)
    open(ruta, "w", encoding="utf-8").write(css)
    print(f"colores revisados: {n1 + n2}")


if __name__ == "__main__":
    main()
