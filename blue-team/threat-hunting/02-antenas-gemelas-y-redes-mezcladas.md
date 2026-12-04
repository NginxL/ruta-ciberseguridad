# 02 — Antenas gemelas y redes mezcladas

**Hipótesis:** mi red WiFi la anuncia una antena que no es mía; o alguna de mis propias antenas me deja en una red distinta de la que creo.

**Por qué buscarla:**

- Una **antena gemela** (*evil twin*) anuncia el mismo nombre de red. Si tu equipo se conecta a ella, todo tu tráfico pasa por quien la puso.
- Una **antena mal configurada** puede entregar, con el mismo nombre y la misma clave, una red interna que debería estar separada. Nadie lo nota porque internet funciona igual; pero la separación entre redes que creías tener no existe.

**Técnica de ATT&CK:** T1557 (*Adversary-in-the-Middle*).

**Tiempo estimado:** 20 minutos, caminando con la notebook.

**Dónde aplica:** red propia.

## Datos que necesitás

| Dato | De dónde sale | ¿Lo tenés? |
|---|---|---|
| Lista de tus antenas: marca, modelo y dirección física | Etiqueta de cada equipo o su controlador | Si no la tenés, armala ahora |
| Antenas que anuncian tu red | `bt-wifi` | Sí |
| Qué red entrega cada antena | `bt-red` conectado a cada una | Sí |

## Búsqueda

### 1. Quién anuncia tu red

```bash
bt-wifi
```

Para cada antena muestra dirección física (BSSID), canal, señal, seguridad y fabricante.

**Normal:** todas las direcciones son de tu lista, del fabricante que compraste y con la misma seguridad.

**Para mirar de cerca:**

- un fabricante que no es el de tus antenas, sobre todo marcas de celulares, placas de desarrollo o adaptadores USB;
- una antena con seguridad más débil que el resto, o abierta;
- una dirección física que no está en tu lista.

Una antena transmite en varias bandas y cada banda tiene su propia dirección, parecida a las otras. Es normal ver más direcciones que aparatos.

### 2. Repetir en distintos lugares

Una antena gemela de poca potencia solo se ve cerca. Repetí `bt-wifi` en cada ambiente.

### 3. Qué red entrega cada antena

Conectate a cada antena de a una (en NetworkManager se puede fijar el BSSID en la configuración de la conexión) y corré:

```bash
bt-red
```

**Normal:** el mismo rango y el mismo gateway en todas.

**Para mirar de cerca:** un rango o un gateway distinto según la antena. Eso quiere decir que la misma WiFi es la puerta a dos redes.

### 4. Si hay dos redes, ver si se alcanzan entre sí

Desde cada una, probá llegar a un equipo de la otra:

```bash
ping -c 2 192.0.2.10
bt-puertos 192.0.2.10 -p 80,443
```

Si responde en los dos sentidos, no hay separación entre esas redes.

### 5. Protección de las tramas de gestión

```bash
iw dev <interfaz> scan dump | grep -E '^BSS|SSID:|MFP'
```

Sin root muestra la antena a la que estás conectado; con `sudo iw dev <interfaz> scan`, todas. La interfaz es la que muestra `bt-red`.

- `MFP-required`: la protección es obligatoria.
- `MFP-capable`: es opcional; un equipo viejo se conecta sin ella.
- Ninguna de las dos: no hay protección.

Sin protección de tramas de gestión (PMF, 802.11w), cualquiera puede desconectar a tus equipos para empujarlos hacia una antena gemela. WPA3 la exige; en WPA2 es opcional y muchas veces viene apagada.

## Conclusión

| Resultado | Qué hacer |
|---|---|
| Antena que no es tuya anunciando tu red | No te conectes. Ubicala por la señal. Cambiá la clave de la WiFi si creés que alguien se conectó a ella |
| Antena propia que entrega otra red | Hallazgo de configuración: revisá a qué red (VLAN) está asociada esa antena |
| Dos redes que se alcanzan entre sí | Hallazgo: revisá las reglas del firewall entre esas redes |
| Todo en orden | Anotá la fecha y guardá la salida de `bt-wifi` como línea base |

## Qué se puede automatizar

- Guardar la salida de `bt-wifi` y comparar con la anterior: una dirección física nueva anunciando tu red es una alerta.
- `bt-arp-vigia` ya avisa si el gateway cambia; cuando el cambio viene con otro rango, es este caso.
