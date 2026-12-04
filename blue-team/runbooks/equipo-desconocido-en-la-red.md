# Equipo desconocido en la red

**Cuándo usarlo:** `bt-hosts` muestra «Equipos que NO están en conocidos.txt», o saltó la regla de Suricata 1000003 (barrido de puertos desde un equipo interno).

**Tiempo estimado:** de diez minutos a una hora.

**Necesitás:** los comandos `bt-*`, y acceso al panel del router o del punto de acceso.

## Antes de empezar

- [ ] La red es mía o la administro con autorización.
- [ ] Tengo un `conocidos.txt` al día. Si es la primera vez que corrés `bt-hosts`, todo es «desconocido»: primero armá la línea base.

## Qué significa

Hay un equipo con dirección en tu red que no reconocés. Casi siempre es inocente: un celular nuevo, una visita, un televisor, o un equipo conocido que cambió de dirección física. Pero es exactamente lo mismo que verías si alguien se conectó sin permiso.

## Pasos

### 1. Mirar qué dice el propio aviso

`bt-hosts` muestra dirección IP, dirección física y fabricante.

| Fabricante | Probablemente sea |
|---|---|
| Una marca de celulares o notebooks | Un dispositivo personal |
| «MAC privada/aleatoria» | Un celular o una notebook moderna: usan una dirección distinta en cada red |
| Una marca de impresoras, cámaras o enchufes | Un dispositivo que alguien instaló |
| Una marca de placas de desarrollo o adaptadores USB | Mirá con más atención |
| «desconocido» | Mirá con más atención |

### 2. Ver si sigue ahí

```bash
ping -c 3 192.0.2.77
ip neigh show 192.0.2.77
```

### 3. Ver qué expone

```bash
bt-puertos 192.0.2.77
```

Los puertos abiertos suelen delatar qué es: 62078 es un iPhone, 9100 una impresora, 554 una cámara, 22 con una versión de servidor embebido es un dispositivo de red.

### 4. Buscarlo del lado de la red

En el panel del router o del punto de acceso:

- la lista de concesiones de DHCP, que trae el **nombre** que el equipo declaró;
- la lista de clientes WiFi, con **a qué antena** está conectado y con qué señal: eso lo ubica físicamente;
- en un switch administrable, **en qué boca** está esa dirección física.

### 5. Preguntar

Lo más rápido: «¿alguien conectó algo nuevo?».

### 6. Si hizo un barrido de puertos

Si llegaste acá por la regla 1000003, además:

- ¿Fuiste vos, u otra persona autorizada, haciendo un relevamiento?
- ¿Es un equipo conocido con un programa que busca dispositivos (impresoras, televisores)? Esos barridos son cortos y a pocos puertos.
- Si no hay explicación, tratalo como un equipo comprometido: aislalo antes de seguir investigando.

## Cómo decidir

| Si encontrás | Entonces |
|---|---|
| Es de alguien de la casa o del equipo | Agregalo a `conocidos.txt` con un comentario |
| Es una visita | No lo agregues. Pensá en una red de invitados separada |
| Es un dispositivo que alguien instaló sin avisar | Agregalo, revisá su configuración y cambiale la contraseña de fábrica |
| Nadie lo reconoce | Contené (paso siguiente) |

## Contener

> A partir de acá se cambian cosas.

1. **Bloquealo** en el router o el punto de acceso. El filtro por dirección física frena un descuido, no a alguien decidido: es fácil de cambiar.
2. **Cambiá la clave de la WiFi** si no sabés cómo entró. Es la única medida que de verdad lo deja afuera.
3. Si estaba por cable, **buscá el equipo físicamente** siguiendo la boca del switch.
4. Guardá la evidencia: la salida de `bt-hosts`, la de `bt-puertos`, y una captura si llegaste a tiempo (`bt-captura 120 "host 192.0.2.77"`).

## Qué dejar anotado

- Cuándo apareció, con qué dirección física y qué fabricante.
- Qué exponía.
- Qué resultó ser y qué hiciste.

## Para que no vuelva a pasar

- Red de invitados separada, sin acceso a la red interna.
- Clave de la WiFi larga, y cambiarla cuando se va alguien que la conocía.
- Correr `bt-hosts` seguido: cuanto más al día está `conocidos.txt`, menos ruido.
- Ver la cacería de [equipos nuevos en la LAN](../threat-hunting/01-equipos-nuevos-en-la-lan.md).
