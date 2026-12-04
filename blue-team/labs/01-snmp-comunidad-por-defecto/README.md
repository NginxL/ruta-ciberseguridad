# Laboratorio 01 — SNMP con la comunidad por defecto

**Objetivo:** entender las cuatro reglas de Suricata del toolkit, verlas disparar contra tráfico conocido y escribir una quinta.

**Tiempo:** 45 minutos.

**Necesitás:** Suricata y scapy. En Kali o Debian:

```bash
sudo apt install suricata python3-scapy
```

**No toca la red.** El tráfico se arma en memoria y se escribe en un archivo. Lo podés hacer sin conexión.

## El escenario

Una red chica, `192.0.2.0/24`, con tres equipos:

| Equipo | Dirección | Papel |
|---|---|---|
| El curioso | `192.0.2.50` | Una notebook que anda mirando qué hay |
| La impresora | `192.0.2.10` | Recién sacada de la caja: todo de fábrica |
| Una PC | `192.0.2.20` | Tiene un programa de acceso remoto instalado |

El curioso hace cuatro cosas, y de cada una hay una versión inocente al lado:

1. Consulta por SNMP a la impresora: una vez con una comunidad cualquiera y otra con `public`.
2. Le pide dos páginas por web: la de estado y el archivo `/etc/mnt_info.csv`.
3. Prueba 400 puertos de la PC en menos de un segundo.

Y la PC, por su cuenta:

4. Resuelve dos nombres: `example.org` y el de los servidores de AnyDesk.

## Paso 1: generar la captura

```bash
cd blue-team/labs/01-snmp-comunidad-por-defecto
python3 generar-pcap.py practica.pcap
```

Tiene que decir `422 paquetes escritos en practica.pcap`.

Abrí [`generar-pcap.py`](generar-pcap.py) y leelo: cada bloque arma uno de los cuatro casos.

## Paso 2: mirarla

```bash
tshark -r practica.pcap -q -z io,phs
tshark -r practica.pcap -Y snmp
tshark -r practica.pcap -Y http.request
```

Antes de seguir: en la salida de `-Y snmp`, ¿dónde se ve la comunidad? ¿Viaja cifrada?

## Paso 3: pasarla por Suricata

```bash
mkdir -p salida
suricata -r practica.pcap -S ../../detecciones/suricata/blue-team.rules -l salida -k none \
  --set 'vars.address-groups.HOME_NET=[192.0.2.0/24]'
cut -d' ' -f3- salida/fast.log | sort | uniq -c
```

- `-r` lee una captura en vez de escuchar la red.
- `-S` carga solo ese archivo de reglas.
- `--set ...HOME_NET` le dice a Suricata cuál es «tu» red en este ejercicio.

Sin root vas a ver dos o tres avisos sobre una carpeta de caché y un *socket*: no afectan el resultado.

## Resultado esperado

Cuatro alertas, una de cada regla:

```
1 [**] [1:1000001:1] BT SNMP consulta con la comunidad por defecto public [**] ... {UDP} 192.0.2.50:40001 -> 192.0.2.10:161
1 [**] [1:1000002:1] BT Impresora pedido de /etc/mnt_info.csv que expone el numero de serie [**] ... {TCP} 192.0.2.50:40011 -> 192.0.2.10:80
1 [**] [1:1000003:1] BT Red interna barrido de puertos desde un equipo de la LAN [**] ... {TCP} 192.0.2.50:50000 -> 192.0.2.20:<puerto>
1 [**] [1:1000004:1] BT Acceso remoto consulta DNS de un cliente AnyDesk [**] ... {UDP} 192.0.2.20:41001 -> 198.51.100.53:53
```

Y ninguna por la consulta SNMP con otra comunidad, por la página de estado ni por `example.org`.

## Paso 4: leer las reglas

Abrí [`blue-team.rules`](../../detecciones/suricata/blue-team.rules) y, para cada regla, contestá:

1. ¿Qué protocolo mira y en qué dirección?
2. ¿Qué texto busca, y en qué parte del paquete?
3. ¿Qué hace la opción `threshold`? ¿Qué pasaría sin ella en la regla 1000003?

## Paso 5: romperlas

Cambiá el generador y volvé a correr los pasos 1 y 3:

1. Bajá el barrido de 400 a 200 puertos. ¿Sigue alertando? ¿Por qué?
2. Cambiá `public` por `PUBLIC`. ¿Alerta? Buscá en la regla qué opción lo decide.
3. Pedí `/ETC/MNT_INFO.CSV`. ¿Y ahora?

## Paso 6: escribir una regla

La impresora también atiende Telnet, que manda todo sin cifrar, incluida la contraseña.

1. Agregá al generador un intento de conexión del curioso al puerto 23 de la impresora.
2. Escribí en un archivo aparte, `mia.rules`, una regla con el SID 1000100 que alerte ante cualquier conexión Telnet hacia `$HOME_NET`.
3. Probala: `suricata -r practica.pcap -S mia.rules -l salida -k none --set 'vars.address-groups.HOME_NET=[192.0.2.0/24]'`

Si te queda bien, hay un issue abierto esperándola: mandá el pull request.

## Para pensar

- La regla 1000001 avisa cuando alguien **consulta** con `public`. ¿Avisa si el equipo **responde**? ¿Cuál de las dos cosas te importa más?
- Tu propio relevamiento con `bt-puertos` dispara la regla 1000003. ¿Eso es un falso positivo?
- ¿Qué de todo esto verías si el curioso estuviera en otra red y el tráfico no pasara por donde estás capturando?

## Limpiar

```bash
rm -rf practica.pcap salida mia.rules
```

Siguiente: el [runbook de SNMP](../../runbooks/snmp-con-comunidad-por-defecto.md), que dice qué hacer cuando esto pasa en una red de verdad.
