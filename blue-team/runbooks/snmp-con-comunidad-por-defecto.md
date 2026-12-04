# SNMP con la comunidad por defecto

**Cuándo usarlo:** un equipo de tu red responde SNMP con la comunidad `public`; saltó la regla de Suricata 1000001 (consulta SNMP con `public`) o la 1000002 (pedido de `/etc/mnt_info.csv`); o un escáner lo reportó.

**Tiempo estimado:** quince minutos por equipo.

**Necesitás:** `snmpget` y `snmpwalk` (paquete `snmp`), nmap, y la contraseña de administración de los equipos afectados.

## Antes de empezar

- [ ] Los equipos son míos o los administro con autorización.

## Qué significa

SNMP es el protocolo con el que se consulta el estado de impresoras, switches, antenas y routers. En las versiones 1 y 2c la única «contraseña» es un texto llamado comunidad, que viaja sin cifrar, y la de fábrica es casi siempre `public`.

Con eso, cualquiera conectado a la red puede leer sin autenticarse el modelo, la versión de firmware, **el número de serie**, las interfaces y, según el equipo, mucho más.

El número de serie importa más de lo que parece. En muchas impresoras Brother (y en algunos modelos de otras marcas que comparten firmware) **la contraseña de administración de fábrica se calcula a partir del número de serie** (CVE-2024-51978). Quien lee el número de serie y encuentra la contraseña sin cambiar, administra la impresora. Ese mismo dato se puede leer también pidiéndole por web el archivo `/etc/mnt_info.csv` (CVE-2024-51977), que es lo que mira la regla 1000002.

## Pasos

### 1. Confirmar

```bash
snmpget -v2c -c public -t 2 -r 0 192.0.2.10 1.3.6.1.2.1.1.1.0
```

Si devuelve la descripción del equipo, responde con `public`. Si dice `Timeout`, no responde (o usa otra comunidad).

### 2. Ver qué entrega

```bash
snmpwalk -v2c -c public 192.0.2.10 1.3.6.1.2.1.1              # nombre, descripción, contacto, ubicación
snmpget  -v2c -c public 192.0.2.10 1.3.6.1.2.1.43.5.1.1.17.1  # número de serie (impresoras)
```

Guardá la salida en la carpeta del día. **No la compartas**: tiene números de serie.

### 3. Buscar todos los equipos que responden

```bash
nmap -sU -p 161 --open --script snmp-info 192.0.2.0/24
```

### 4. Si llegaste por una alerta, mirar quién consultó

Fijate en la dirección de origen de la alerta. Un servidor de monitoreo o el controlador de las impresoras es normal. Un equipo de usuario, no: seguí con [equipo desconocido en la red](equipo-desconocido-en-la-red.md).

### 5. Corregir

> A partir de acá se cambian cosas.

En el panel de administración de cada equipo, en este orden de preferencia:

1. **Si nadie usa SNMP, apagalo.** En una red chica casi nunca hace falta.
2. Si se usa, pasá a **SNMPv3** con autenticación y cifrado.
3. Si el equipo solo soporta v1/v2c, **cambiá la comunidad** por un texto largo y limitá desde qué dirección se acepta.

Y en las impresoras, además:

4. **Cambiá la contraseña de administración.** Si nunca se cambió, es la de fábrica. En los modelos afectados por CVE-2024-51978 esto **no se arregla actualizando el firmware**: la única corrección es cambiar la contraseña.
5. Actualizá el firmware igual: corrige las otras fallas publicadas junto con esa.

### 6. Comprobar

```bash
snmpget -v2c -c public -t 2 -r 0 192.0.2.10 1.3.6.1.2.1.1.1.0     # tiene que dar Timeout
curl -s -o /dev/null -w '%{http_code}\n' http://192.0.2.10/etc/mnt_info.csv   # no tiene que dar 200
```

## Cómo decidir

| Si encontrás | Severidad |
|---|---|
| Responde `public` y entrega el número de serie de una impresora con la contraseña de fábrica | Alta |
| Responde `public` con permiso de escritura (`private` u otra comunidad de fábrica) | Alta |
| Responde `public`, solo lectura | Media |

## Qué dejar anotado

- Qué equipos respondían y qué entregaban.
- Qué cambiaste en cada uno y cuándo.
- La comprobación posterior.

## Para que no vuelva a pasar

- Al instalar cualquier equipo de red: cambiar la contraseña, apagar lo que no se usa.
- Poner impresoras y dispositivos en una red separada de las computadoras.
- La regla 1000001 avisa si alguien vuelve a consultar con `public`.

## Referencias

- [Rapid7: fallas en dispositivos Brother (CVE-2024-51977 y CVE-2024-51978)](https://www.rapid7.com/blog/post/multiple-brother-devices-multiple-vulnerabilities-fixed/)
- [NVD: CVE-2024-51978](https://nvd.nist.gov/vuln/detail/CVE-2024-51978)
