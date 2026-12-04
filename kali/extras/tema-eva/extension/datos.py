#!/usr/bin/env python3
"""Datos para la barra y los widgets del tema Eva-Comando.

La extensión ejecuta este archivo cada 30 segundos y dibuja lo que devuelve (JSON).
Todo el contenido se decide acá: se puede cambiar sin reiniciar la sesión.

  indicadores -> botones de la barra superior, cada uno con su menú
  widgets     -> tarjetas del escritorio, por número de escritorio ("1".."4")

Probar a mano:  python3 datos.py | python3 -m json.tool
"""
import json
import os
import re
import stat
import subprocess
import time
from pathlib import Path

CASA = Path.home()
BT = Path(os.environ.get("BT_HOME") or CASA / "blue-team")
CACHE = CASA / ".cache" / "eva-comando"
PUERTOS_DEV = [(3000, 3999), (4000, 4999), (5000, 5999), (8000, 8999), (9000, 9099)]
NO_SON_DEV = ("anydesk", "gnome-remote-de", "warp-svc", "sshd", "cupsd")


def correr(argv, espera=3):
    """Salida de un comando, o None si falla o tarda demasiado."""
    try:
        r = subprocess.run(argv, capture_output=True, text=True, timeout=espera)
        return r.stdout if r.returncode == 0 else None
    except Exception:
        return None


def linea(izq, der="", estado=""):
    return {"izq": izq, "der": der, "estado": estado}


# ----------------------------------------------------------------- recolección
def red():
    d = {"iface": None, "cidr": None, "gw": None, "nombre": None, "gw_mac": None, "dns": ""}
    ruta = correr(["ip", "-4", "route", "show", "default"]) or ""
    m = re.search(r"default via (\S+) dev (\S+)", ruta)
    if not m:
        return d
    d["gw"], d["iface"] = m.group(1), m.group(2)
    ad = correr(["ip", "-4", "-o", "addr", "show", "dev", d["iface"]]) or ""
    m = re.search(r"inet (\S+)", ad)
    d["cidr"] = m.group(1) if m else None
    act = correr(["nmcli", "-t", "-f", "NAME,DEVICE", "connection", "show", "--active"]) or ""
    for l in act.splitlines():
        if l.endswith(":" + d["iface"]):
            d["nombre"] = l.rsplit(":", 1)[0]
    vec = correr(["ip", "neigh", "show", d["gw"]]) or ""
    m = re.search(r"lladdr (\S+)", vec)
    d["gw_mac"] = m.group(1) if m else None
    d["dns"] = " ".join((correr(["nmcli", "-g", "IP4.DNS", "dev", "show", d["iface"]]) or "").replace("|", " ").split())
    return d


# OJO: las consultas de firewalld sobre QUÉ permite una zona (--list-all, --list-services,
# --list-ports) exigen permiso de administrador y hacen aparecer el cuadro de contraseña.
# Acá solo se usan las que no lo piden: zona por defecto, zonas activas y zona de una interfaz.
def firewall(iface):
    f = {"activo": False, "zona": None}
    if (correr(["systemctl", "is-active", "firewalld"]) or "").strip() != "active":
        return f
    f["activo"] = True
    if iface:
        z = (correr(["firewall-cmd", f"--get-zone-of-interface={iface}"]) or "").strip()
        f["zona"] = z or (correr(["firewall-cmd", "--get-default-zone"]) or "").strip() or None
    return f


def escucha():
    """Puertos TCP en escucha: (puerto, proceso, solo_local)."""
    fuera, dev = [], []
    for l in (correr(["ss", "-tlnpH"]) or "").splitlines():
        c = l.split()
        if len(c) < 4:
            continue
        dire, _, puerto = c[3].rpartition(":")
        if not puerto.isdigit():
            continue
        puerto = int(puerto)
        local = dire.startswith("127.") or dire in ("[::1]",)
        m = re.search(r'users:\(\("([^"]+)"', l)
        proc = m.group(1) if m else ""
        if not local:
            fuera.append(puerto)
        if any(a <= puerto <= b for a, b in PUERTOS_DEV) and puerto != 3389 and proc not in NO_SON_DEV:
            dev.append((puerto, proc))
    return sorted(set(fuera)), sorted(set(dev))


def warp():
    s = correr(["warp-cli", "--accept-tos", "status"])
    if s is None:
        return None
    if "Disconnected" in s:
        return "desconectado"
    return "conectado" if "Connected" in s else "conectando"


def diario(args, patron=None):
    s = correr(["journalctl", "--since", "-24h", "--no-pager", "-q", "-o", "short"] + args, espera=5) or ""
    lineas = s.splitlines()
    if patron:
        lineas = [l for l in lineas if re.search(patron, l, re.I)]
    return lineas


def actualizaciones():
    """Cantidad de paquetes actualizables; consulta real cada 6 horas como mucho."""
    arch = CACHE / "apt.json"
    try:
        d = json.loads(arch.read_text())
        if time.time() - d["t"] < 6 * 3600:
            return d["n"]
    except Exception:
        pass
    s = correr(["apt", "list", "--upgradable"], espera=20)
    if s is None:
        return None
    n = sum(1 for l in s.splitlines() if "upgradable" in l)
    try:
        CACHE.mkdir(parents=True, exist_ok=True)
        arch.write_text(json.dumps({"t": time.time(), "n": n}))
    except Exception:
        pass
    return n


def _leer_corto(ruta, maximo=512):
    """Primeros bytes de un archivo común, como texto; None si no se puede.

    Lo que hay dentro de una carpeta ajena no es de confianza: se rechaza todo lo que
    no sea un archivo común (una tubería dejaría esto esperando para siempre; un enlace
    a un dispositivo, leyendo sin fin) y se lee un tope fijo de bytes.
    """
    try:
        fd = os.open(ruta, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK | os.O_CLOEXEC)
    except OSError:
        return None
    try:
        if not stat.S_ISREG(os.fstat(fd).st_mode):
            return None
        return os.read(fd, maximo).decode("utf-8", errors="replace")
    except OSError:
        return None
    finally:
        os.close(fd)


def rama_de(d):
    """Rama actual de un repositorio, leída de .git/HEAD.

    A propósito NO se ejecuta git: esto corre solo, cada 30 segundos, sobre cualquier
    carpeta que tenga un .git, y un repositorio ajeno puede traer en su configuración
    programas que git ejecuta al consultar el estado (core.fsmonitor, filtros).
    Leer un archivo de texto no ejecuta nada.
    """
    git = d / ".git"
    try:
        modo = os.lstat(git).st_mode
    except OSError:
        return "?"
    if stat.S_ISREG(modo):   # árbol de trabajo o submódulo: «gitdir: <ruta>»
        texto = (_leer_corto(git) or "").strip()
        if not texto.startswith("gitdir:"):
            return "?"
        git = d / texto[len("gitdir:"):].split("\n", 1)[0].strip()
    elif not stat.S_ISDIR(modo):
        return "?"
    cabeza = (_leer_corto(git / "HEAD") or "").strip()
    if cabeza.startswith("ref:"):
        cabeza = cabeza.split("\n", 1)[0].rsplit("/", 1)[-1][:40]
    else:
        cabeza = cabeza[:7]   # HEAD suelto: el inicio del commit
    return "".join(c for c in cabeza if c.isprintable()) or "?"


def proyectos(maximo=5):
    vistos = []
    for raiz in (CASA, CASA / "Projects"):
        if not raiz.is_dir():
            continue
        for d in raiz.iterdir():
            if d.is_dir() and not d.name.startswith(".") and ((d / ".git").exists() or (d / "package.json").exists()):
                vistos.append((d.stat().st_mtime, d))
    salida = []
    for _, d in sorted(vistos, reverse=True)[:maximo]:
        if (d / ".git").exists():
            salida.append(linea(d.name, rama_de(d)))
        else:
            salida.append(linea(d.name, "sin git"))
    return salida


def sesiones():
    s = correr(["tmux", "ls", "-F", "#{session_name}\t#{session_attached}"]) or ""
    return [tuple(l.split("\t")) for l in s.splitlines() if "\t" in l]


# ------------------------------------------------------------------ armado
def armar():
    r = red()
    fw = firewall(r["iface"])
    fuera, dev = escucha()
    w = warp()
    proteccion = {s: (correr(["systemctl", "is-active", s]) or "").strip() == "active" for s in ("firewalld", "fail2ban", "auditd")}
    ssh_mal = len(diario(["_COMM=sshd", "+", "_COMM=sshd-session"], r"failed password|invalid user|authentication failure"))
    ssh_ok = len(diario(["_COMM=sshd", "+", "_COMM=sshd-session"], r"Accepted "))
    sudo_n = len(diario(["_COMM=sudo"], r"COMMAND="))
    baneos = len(diario(["-u", "fail2ban"], r" Ban "))
    pend = actualizaciones()

    # Gateway: ¿la MAC coincide con la línea base guardada por bt-arp-vigia?
    gw_estado = linea("Gateway", r["gw"] or "sin red")
    if r["nombre"] and r["gw_mac"]:
        nombre = re.sub(r"[^A-Za-z0-9_-]", "_", r["nombre"]).lower()
        base = BT / "redes" / nombre / "gateway.mac"
        if base.exists():
            igual = base.read_text().strip() == r["gw_mac"]
            gw_estado = linea("Gateway", "MAC sin cambios" if igual else "LA MAC CAMBIÓ", "bien" if igual else "mal")
        else:
            gw_estado = linea("Gateway", f"{r['gw']} · sin línea base", "aviso")

    zona = (fw["zona"] or "sin zona").upper()
    lineas_proteccion = [linea(s, "activo" if ok else "APAGADO", "bien" if ok else "mal") for s, ok in proteccion.items()]

    # ---------------------------------------------------------- indicadores
    menu_warp = [{"tipo": "titulo", "texto": "CLOUDFLARE WARP"}]
    if w is None:
        menu_warp.append({"tipo": "info", "izq": "Estado", "der": "sin datos", "estado": "aviso"})
    else:
        menu_warp.append({"tipo": "info", "izq": "Estado", "der": w, "estado": "bien" if w == "conectado" else "mal"})
        menu_warp.append({"tipo": "info", "izq": "Red", "der": r["nombre"] or "sin red", "estado": ""})
        menu_warp.append({"tipo": "sep"})
        if w == "conectado":
            menu_warp.append({"tipo": "accion", "texto": "Desconectar WARP", "comando": ["warp-cli", "--accept-tos", "disconnect"]})
        else:
            menu_warp.append({"tipo": "accion", "texto": "Conectar WARP", "comando": ["warp-cli", "--accept-tos", "connect"]})
    ind_warp = {"id": "warp", "texto": "WARP", "estado": "sin-dato" if w is None else ("bien" if w == "conectado" else "mal"), "menu": menu_warp}

    menu_fw = [{"tipo": "titulo", "texto": "FIREWALL Y PROTECCIÓN"}]
    if fw["activo"]:
        menu_fw += [
            {"tipo": "info", "izq": "Red", "der": r["nombre"] or "sin red", "estado": ""},
            {"tipo": "info", "izq": "Zona", "der": zona, "estado": "bien"},
        ]
    else:
        menu_fw.append({"tipo": "info", "izq": "Firewall", "der": "APAGADO", "estado": "mal"})
    menu_fw.append({"tipo": "info", "izq": "En escucha", "der": " ".join(map(str, fuera)) or "ninguno", "estado": ""})
    menu_fw.append({"tipo": "sep"})
    menu_fw += [{"tipo": "info", "izq": l["izq"], "der": l["der"], "estado": l["estado"]} for l in lineas_proteccion]
    menu_fw.append({"tipo": "info", "izq": "SSH fallidos (24 h)", "der": str(ssh_mal), "estado": "aviso" if ssh_mal else "bien"})
    menu_fw.append({"tipo": "sep"})
    menu_fw += [
        {"tipo": "accion", "texto": "Abrir sesión Blue Team", "comando": ["gtk-launch", "blue-team"]},
        {"tipo": "accion", "texto": "Ver reglas del firewall (pide contraseña)", "comando": ["kitty", "--title", "Reglas del firewall", "zsh", "-ic", "bt-firewall; echo; read -k1 '?Enter para cerrar'"]},
        {"tipo": "accion", "texto": "Ver accesos en vivo", "comando": ["kitty", "--title", "Accesos en vivo", "zsh", "-ic", "bt-vivo"]},
        {"tipo": "accion", "texto": "Inventario de esta red", "comando": ["kitty", "--title", "Inventario de red", "zsh", "-ic", "bt-hosts; echo; read -k1 '?Enter para cerrar'"]},
    ]
    todo_bien = fw["activo"] and all(proteccion.values())
    ind_fw = {"id": "fw", "texto": f"FW {zona}" if fw["activo"] else "FW APAGADO", "estado": "bien" if todo_bien else "mal", "menu": menu_fw}

    # -------------------------------------------------------------- widgets
    servidores = [linea(f"localhost:{p}", proc or "", "bien") for p, proc in dev] or [linea("ninguno en marcha", "", "")]
    ses_dev = [linea(n, "abierta" if a != "0" else "en segundo plano", "bien") for n, a in sesiones() if n.startswith("dev-")]

    w_dev = [
        {"titulo": "PROYECTOS RECIENTES", "lineas": proyectos() or [linea("no encontré proyectos")]},
        {"titulo": "SESIONES DE DESARROLLO", "lineas": ses_dev or [linea("ninguna abierta", "dev <proyecto>")]},
        {"titulo": "SERVIDORES LOCALES", "lineas": servidores},
    ]
    w_web = [
        {"titulo": "SERVIDORES LOCALES", "lineas": servidores},
        {"titulo": "CONEXIÓN", "lineas": [
            linea("Red", r["nombre"] or "sin red"),
            linea("IP", r["cidr"] or "—"),
            linea("DNS", r["dns"] or "—"),
            linea("WARP", w or "sin datos", "bien" if w == "conectado" else "aviso"),
        ]},
    ]
    w_blue = [
        {"titulo": "ESTADO DEL EQUIPO", "lineas": [
            linea("Red", f"{r['nombre'] or 'sin red'} · {r['cidr'] or '—'}", "bien" if r["cidr"] else "aviso"),
            gw_estado,
            linea("Firewall", f"zona {zona.lower()}" if fw["activo"] else "APAGADO", "bien" if fw["activo"] else "mal"),
            linea("En escucha", " ".join(map(str, fuera)) or "ninguno"),
        ] + lineas_proteccion},
        {"titulo": "ÚLTIMAS 24 HORAS", "lineas": [
            linea("SSH fallidos", str(ssh_mal), "aviso" if ssh_mal else "bien"),
            linea("SSH ingresos", str(ssh_ok)),
            linea("Bloqueos de fail2ban", str(baneos), "aviso" if baneos else "bien"),
            linea("Comandos como root", str(sudo_n)),
            linea("Actualizaciones", "sin datos" if pend is None else str(pend), "aviso" if (pend or 0) > 5 else "bien"),
        ]},
    ]
    disco = correr(["df", "-h", "--output=pcent,avail", "/"]) or ""
    d = disco.splitlines()[-1].split() if disco else ["—", "—"]
    mem = correr(["free", "-h"]) or ""
    m = mem.splitlines()[1].split() if mem else []
    bat = None
    for b in Path("/sys/class/power_supply").glob("BAT*"):
        try:
            bat = f"{(b / 'capacity').read_text().strip()}% · {(b / 'status').read_text().strip().lower()}"
        except Exception:
            pass
    arranque = (correr(["uptime", "-p"]) or "").replace("up ", "").strip()
    for en, es in (("minutes", "min"), ("minute", "min"), ("hours", "h"), ("hour", "h"), ("days", "días"), ("day", "día"), ("weeks", "semanas"), ("week", "semana")):
        arranque = arranque.replace(en, es)
    if bat:
        for en, es in (("discharging", "en uso"), ("not charging", "enchufada"), ("charging", "cargando"), ("full", "completa")):
            bat = bat.replace(en, es)
    w_varios = [
        {"titulo": "SISTEMA", "lineas": [
            linea("Encendido hace", arranque or "—"),
            linea("Disco /", f"{d[0]} usado · {d[1]} libres", "aviso" if d[0].rstrip('%').isdigit() and int(d[0].rstrip('%')) > 85 else ""),
            linea("Memoria", f"{m[2]} de {m[1]}" if len(m) > 2 else "—"),
            linea("Batería", bat or "—"),
            linea("Núcleo", os.uname().release),
        ]},
    ]

    return {"indicadores": [ind_warp, ind_fw], "widgets": {"1": w_dev, "2": w_web, "3": w_blue, "4": w_varios}}


if __name__ == "__main__":
    try:
        print(json.dumps(armar(), ensure_ascii=False))
    except Exception as e:  # nunca dejar a la extensión sin respuesta
        print(json.dumps({"indicadores": [], "widgets": {}, "error": str(e)}))
