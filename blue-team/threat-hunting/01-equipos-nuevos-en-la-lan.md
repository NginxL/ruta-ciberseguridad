# 01 — Equipos nuevos en la LAN

**Hipótesis:** hay equipos conectados a mi red que no reconozco.

**Por qué buscarla:** quien se conecta a tu red ve lo mismo que vos: impresoras, carpetas compartidas, paneles de administración. Un equipo de más puede ser una visita o puede ser alguien mirando.

**Técnica de ATT&CK:** T1200 (*Hardware Additions*); T1018 (*Remote System Discovery*) si además está relevando la red.

**Tiempo estimado:** 15 minutos.

**Dónde aplica:** red propia.

## Datos que necesitás

| Dato | De dónde sale | ¿Lo tenés? |
|---|---|---|
| Inventario de equipos reconocidos | `$BT_HOME/redes/<red>/conocidos.txt` | Se crea la primera vez que corrés `bt-hosts` |
| Equipos conectados ahora | `bt-hosts` | Sí |
| Equipos que estuvieron conectados | Concesiones de DHCP del router | Depende del router |
| Inventarios anteriores | `$BT_HOME/redes/<red>/<fecha>/hosts-*.txt` | Si venís corriendo `bt-hosts` |

## Búsqueda

### 1. Inventario de ahora

```bash
bt-hosts
```

**Normal:** no aparece la sección «Equipos que NO están en conocidos.txt».

**Para mirar de cerca:** cualquier línea en esa sección.

### 2. Repetir en otro momento

Un equipo que se conecta solo de noche o solo en horario de trabajo no aparece en una única corrida. Hacelo en dos o tres momentos distintos del día.

### 3. Comparar con los inventarios anteriores

Direcciones físicas vistas alguna vez y que no están en `conocidos.txt`, con la cantidad de inventarios en que aparecieron:

```bash
cd "$BT_HOME/redes/<red>"
cat */hosts-*.txt | awk '{print $2}' | sort | uniq -c | grep -vFf <(awk '{print $2}' conocidos.txt)
```

**Para mirar de cerca:** una dirección física que aparece muchas veces y nadie agregó al inventario.

### 4. Lo que el router vio y vos no

En el panel del router, la lista de concesiones de DHCP muestra equipos que se conectaron mientras no mirabas, con el nombre que declararon.

### 5. Direcciones físicas privadas

Los celulares y las notebooks modernas usan una dirección aleatoria por red, estable para esa red. `bt-hosts` las marca como «MAC privada/aleatoria». No se pueden identificar por fabricante: hay que identificarlas por descarte, preguntando.

Si en tu red hay muchas, `conocidos.txt` va a tener ruido. La salida de fondo es una red de invitados separada para los dispositivos personales.

## Conclusión

| Resultado | Qué hacer |
|---|---|
| Hay equipos que nadie reconoce | [Runbook: equipo desconocido en la red](../runbooks/equipo-desconocido-en-la-red.md) |
| Todo identificado | Actualizar `conocidos.txt` y anotar la fecha |
| Muchas direcciones privadas sin identificar | No concluyente: separar los dispositivos personales en otra red |

## Qué se puede automatizar

- Correr `bt-hosts` con un temporizador de systemd y avisar cuando la sección de desconocidos no esté vacía.
- `arpwatch` en un equipo fijo de la red registra cada dirección física nueva en el momento en que aparece.
