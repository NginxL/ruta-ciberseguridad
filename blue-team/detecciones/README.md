# Detecciones

Reglas para darte cuenta de que algo pasó. Son pocas a propósito: cada una salió de un hallazgo concreto y tiene un procedimiento asociado.

| Carpeta | Motor | Mira | Reglas |
|---|---|---|---|
| [`suricata/`](suricata/) | [Suricata](https://suricata.io) | Tráfico de red | 4 |
| [`auditd/`](auditd/) | auditd (kernel de Linux) | Lo que pasa en tu equipo | 13 |
| [`sigma/`](sigma/) | [Sigma](https://sigmahq.io) (formato portable) | Registros de auditd y de SSH | 5 |

## Suricata

Archivo: [`suricata/blue-team.rules`](suricata/blue-team.rules)

| SID | Detecta | Por qué importa | Qué hacer |
|---|---|---|---|
| 1000001 | Consulta SNMP con la comunidad `public` | Cualquiera en la red puede leer modelo, número de serie e interfaces de impresoras, switches y antenas | [Runbook](../runbooks/snmp-con-comunidad-por-defecto.md) |
| 1000002 | Pedido de `/etc/mnt_info.csv` a una impresora | En impresoras Brother y de otras marcas devuelve el número de serie sin autenticación (CVE-2024-51977); de ahí se deriva la contraseña de fábrica (CVE-2024-51978) | [Runbook](../runbooks/snmp-con-comunidad-por-defecto.md) |
| 1000003 | Un equipo interno prueba cientos de puertos en segundos | Alguien está relevando tu red desde adentro. Si sos vos, es lo esperado | [Runbook](../runbooks/equipo-desconocido-en-la-red.md) |
| 1000004 | Consulta DNS de un cliente AnyDesk | Hay un programa de acceso remoto activo; ¿está en tu inventario? | [Runbook](../runbooks/acceso-remoto-no-inventariado.md) |

Usarlas sobre una captura, sin dejar Suricata corriendo:

```bash
suricata -r captura.pcapng -S blue-team/detecciones/suricata/blue-team.rules -l salida/ -k none
cat salida/fast.log
```

`-S` carga **solo** estas reglas. Para sumarlas a las públicas, copiá el archivo a `/etc/suricata/rules/` y agregalo en `rule-files` de `suricata.yaml`.

Están probadas con Suricata 8 contra la captura sintética del [laboratorio 01](../labs/01-snmp-comunidad-por-defecto/): cada una dispara una vez y ninguna dispara con el tráfico de control.

## auditd

Archivo: [`auditd/blue-team.rules`](auditd/blue-team.rules). Lo instala [`hardening/endurecer.sh`](../hardening/endurecer.sh).

| Clave | Registra |
|---|---|
| `identidad` | Cambios en `/etc/passwd`, `/etc/shadow`, `/etc/group` |
| `sudoers` | Cambios en `/etc/sudoers` y `/etc/sudoers.d/` |
| `sshd` | Cambios en la configuración del servidor SSH |
| `cron` | Cambios en las tareas programadas |
| `persistencia` | Cambios en `/etc/systemd/system/` |
| `modulos` | Carga y descarga de módulos del kernel |
| `root_cmd` | Todo comando ejecutado como root por una persona que inició sesión |

Buscar por clave:

```bash
sudo ausearch -k identidad -i --start today
sudo aureport -x --summary      # qué programas se ejecutaron y cuántas veces
```

## Sigma

Sigma es un formato común: la misma regla se convierte a la consulta de cada producto (Elastic, Splunk, Loki, grep). Las cuatro reglas `auditd_*` dependen de las claves de la tabla anterior; `sshd_ingreso_con_contrasena.yml` lee el registro de SSH.

```bash
sigma check blue-team/detecciones/sigma/          # validar
sigma convert -t <destino> blue-team/detecciones/sigma/   # convertir (requiere el complemento del destino)
```

En Kali el comando del paquete se llama `sigma-cli` en vez de `sigma`.

Las cinco pasan `sigma check` sin observaciones (sigma-cli 4.0 y 4.1). Todavía **no** se probaron convertidas contra un SIEM real.

## Lo que no se detecta con reglas

El cambio de dirección física del gateway (ARP spoofing) y los equipos nuevos en la red no se ven bien con Suricata. Para eso están `bt-arp-vigia` y `bt-hosts`, y las [cacerías](../threat-hunting/).

## Agregar una regla

1. Explicá en un comentario qué detecta y por qué importa.
2. Anotá los falsos positivos que conocés.
3. Dejá una forma de probarla sin una red real: sumá el tráfico al generador del laboratorio 01, con un caso que dispare y uno que no.
4. Si la alerta pide una acción, enlazá o escribí el runbook.
5. Agregala a la tabla de este archivo.

Más detalles en [CONTRIBUTING.md](../../CONTRIBUTING.md).
