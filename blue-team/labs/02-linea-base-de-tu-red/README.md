# Laboratorio 02 — La línea base de tu red

**Objetivo:** saber qué es lo normal en tu red, para poder notar lo que no lo es.

**Tiempo:** 30 minutos el primer día y 5 minutos cada uno de los dos días siguientes.

**Necesitás:** los comandos `bt-*` instalados (`bash kali/instalar-usuario.sh --sin-escritorio`).

> **Este laboratorio se hace solo en una red tuya**: la de tu casa. No lo hagas en el trabajo sin permiso escrito, ni en la facultad, ni en un café. Mirar qué equipos hay en una red ajena es justo lo que el [aviso legal](../../../AVISO-LEGAL.md) dice que no hagas.

## Día 1

### 1. Dónde estás

```bash
bt-red
```

Anotá en un papel, sin mirar la pantalla del router: ¿cuántos equipos creés que hay conectados en tu casa ahora?

### 2. La línea base del gateway

```bash
bt-arp-vigia
```

La primera vez guarda la dirección física de tu router. ¿El fabricante que muestra es el de tu router?

### 3. El inventario

```bash
bt-hosts
```

Compará la cantidad con la que anotaste. Casi nadie acierta: suelen ser más.

### 4. Reconocer cada equipo

Abrí el archivo que creó, `~/blue-team/redes/<red>/conocidos.txt`. Para cada línea, averiguá qué equipo es. Ayudas:

- el fabricante;
- la lista de equipos conectados en el panel de tu router;
- apagar el WiFi de un dispositivo, volver a correr `bt-hosts` y ver cuál desapareció.

Dejá en `conocidos.txt` solo los que identificaste. Podés agregar un comentario al final de cada línea:

```
192.0.2.23      02:00:00:00:00:23  Fabricante de ejemplo   # televisor del living
```

### 5. Qué expone tu router

```bash
bt-puertos <dirección del gateway>
```

¿Hay algo abierto que no sabías? ¿El panel de administración atiende por HTTP, por HTTPS o por los dos?

### 6. Tus antenas

```bash
bt-wifi
```

¿Cuántas líneas hay? Si tenés un solo router y ves dos o tres, son las bandas (2,4 GHz, 5 GHz) del mismo aparato.

## Días 2 y 3

A otra hora del día:

```bash
bt-arp-vigia
bt-hosts
```

- ¿`bt-arp-vigia` dice `OK`?
- ¿Apareció algún equipo en «Equipos que NO están en conocidos.txt»? Identificalo y decidí si va al inventario.

## Resultado esperado

Al terminar tenés:

- `gateway.mac` con la dirección física de tu router;
- `conocidos.txt` con todos los equipos de tu casa identificados;
- tres inventarios con fecha en `~/blue-team/redes/<red>/`;
- `bt-hosts` corriendo sin avisos cuando no hay nada nuevo.

## Para pensar

- ¿Cuántos equipos tenían una «MAC privada/aleatoria»? ¿Cómo los identificaste?
- ¿Encontraste algún equipo que no sabías que estaba conectado?
- Si mañana `bt-arp-vigia` dijera `ALERTA`, ¿cuál sería la primera cosa que mirarías? Compará tu respuesta con el [runbook](../../runbooks/cambio-de-mac-del-gateway.md).
- La carpeta `~/blue-team/redes/` describe tu red entera. ¿Dónde **no** tendría que terminar nunca?

Siguiente: la [cacería 01](../../threat-hunting/01-equipos-nuevos-en-la-lan.md), que convierte esto en una rutina.
