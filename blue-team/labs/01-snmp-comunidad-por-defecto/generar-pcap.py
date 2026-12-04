#!/usr/bin/env python3
"""Genera una captura sintética para probar las reglas de blue-team/detecciones/suricata/.

No toca la red: arma los paquetes en memoria y los escribe en un archivo.
Las direcciones son de los rangos reservados para documentación (RFC 5737): no son de nadie.

    python3 generar-pcap.py [salida.pcap]

Necesita scapy (en Kali: sudo apt install python3-scapy).
"""
import sys

from scapy.all import DNS, DNSQR, IP, SNMP, TCP, UDP, Ether, Raw, SNMPget, SNMPvarbind, wrpcap
from scapy.asn1.asn1 import ASN1_OID

CURIOSO = "192.0.2.50"      # el equipo que anda mirando
IMPRESORA = "192.0.2.10"
PC = "192.0.2.20"
DNS_EXTERNO = "198.51.100.53"
paquetes = []
reloj = [1_700_000_000.0]


def agregar(pkt, pausa=0.01):
    reloj[0] += pausa
    pkt = Ether(src="02:00:00:00:00:01", dst="02:00:00:00:00:02") / pkt
    pkt.time = reloj[0]
    paquetes.append(pkt)


def snmp(comunidad):
    return (IP(src=CURIOSO, dst=IMPRESORA) / UDP(sport=40001, dport=161)
            / SNMP(community=comunidad, PDU=SNMPget(varbindlist=[SNMPvarbind(oid=ASN1_OID("1.3.6.1.2.1.1.1.0"))])))


def http_get(origen, destino, puerto_origen, ruta):
    """Conexión TCP completa con un GET y su respuesta."""
    c = dict(src=origen, dst=destino)
    s = dict(src=destino, dst=origen)
    pedido = f"GET {ruta} HTTP/1.1\r\nHost: {destino}\r\nUser-Agent: curl/8.0\r\nAccept: */*\r\n\r\n".encode()
    cuerpo = b"Node Name,Model Name,Serial No.\r\nIMPRESORA-DE-PRUEBA,Modelo de prueba,X00000X0X000000\r\n"
    respuesta = b"HTTP/1.1 200 OK\r\nContent-Type: text/csv\r\nContent-Length: %d\r\n\r\n" % len(cuerpo) + cuerpo
    agregar(IP(**c) / TCP(sport=puerto_origen, dport=80, flags="S", seq=1000))
    agregar(IP(**s) / TCP(sport=80, dport=puerto_origen, flags="SA", seq=5000, ack=1001))
    agregar(IP(**c) / TCP(sport=puerto_origen, dport=80, flags="A", seq=1001, ack=5001))
    agregar(IP(**c) / TCP(sport=puerto_origen, dport=80, flags="PA", seq=1001, ack=5001) / Raw(pedido))
    agregar(IP(**s) / TCP(sport=80, dport=puerto_origen, flags="A", seq=5001, ack=1001 + len(pedido)))
    agregar(IP(**s) / TCP(sport=80, dport=puerto_origen, flags="PA", seq=5001, ack=1001 + len(pedido)) / Raw(respuesta))
    agregar(IP(**c) / TCP(sport=puerto_origen, dport=80, flags="FA", seq=1001 + len(pedido), ack=5001 + len(respuesta)))
    agregar(IP(**s) / TCP(sport=80, dport=puerto_origen, flags="FA", seq=5001 + len(respuesta), ack=1002 + len(pedido)))
    agregar(IP(**c) / TCP(sport=puerto_origen, dport=80, flags="A", seq=1002 + len(pedido), ack=5002 + len(respuesta)))


# 1. SNMP: una consulta con otra comunidad (no debe alertar) y una con «public» (sí)
agregar(snmp("comunidad-propia-larga"))
agregar(snmp("public"))

# 2. HTTP: una página cualquiera (no debe alertar) y el archivo de mantenimiento (sí)
http_get(CURIOSO, IMPRESORA, 40010, "/general/status.html")
http_get(CURIOSO, IMPRESORA, 40011, "/etc/mnt_info.csv")

# 3. Barrido: 400 intentos de conexión a puertos distintos de un mismo equipo en menos de un segundo
for puerto in range(1, 401):
    agregar(IP(src=CURIOSO, dst=PC) / TCP(sport=50000, dport=puerto, flags="S", seq=puerto), pausa=0.002)

# 4. DNS: una consulta cualquiera (no debe alertar) y la de un cliente AnyDesk (sí)
for i, nombre in enumerate(["example.org", "boot.net.anydesk.com"]):
    agregar(IP(src=PC, dst=DNS_EXTERNO) / UDP(sport=41000 + i, dport=53) / DNS(id=100 + i, rd=1, qd=DNSQR(qname=nombre)))

salida = sys.argv[1] if len(sys.argv) > 1 else "practica.pcap"
wrpcap(salida, paquetes)
print(f"{len(paquetes)} paquetes escritos en {salida}")
