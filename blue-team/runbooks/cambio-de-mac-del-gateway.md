# Cambio de dirección física del gateway

**Cuándo usarlo:** `bt-arp-vigia` muestra `ALERTA la MAC de ... cambió`, o `bt-estado` marca en rojo «LA MAC CAMBIÓ».

**Tiempo estimado:** diez minutos para descartar lo inocente.

**Necesitás:** los comandos `bt-*`.

## Antes de empezar

- [ ] Estoy en una red propia o que administro. En una red ajena (un café, un hotel) este runbook se reduce a un paso: **desconectate o usá una VPN**.

## Qué significa

Tu equipo manda todo el tráfico hacia internet a la dirección física del gateway. Si esa dirección cambia, tu tráfico está yendo a otro aparato. Eso es lo que hace un ataque de suplantación ARP (*ARP spoofing*): alguien en la misma red responde «el gateway soy yo» y queda en el medio.

Explicaciones inocentes, de más a menos común:

1. **Te conectaste a otra antena de la misma WiFi y esa antena te dejó en otra red**, con otro gateway. `bt-red` muestra otro rango.
2. Cambiaron el router o le actualizaron el firmware.
3. El gateway es un par de equipos en alta disponibilidad y tomó el control el otro.

## Pasos

### 1. Ver si cambió la red entera o solo la dirección física

```bash
bt-red
```

- **Cambió el rango o la dirección del gateway:** estás en otra red. No es suplantación; es el punto 1 de arriba. Anotalo, porque que una misma WiFi entregue dos redes es un hallazgo en sí mismo.
- **El gateway es el mismo y solo cambió la dirección física:** seguí.

### 2. Mirar la dirección nueva

```bash
bt-arp-vigia
```

Muestra la anterior, la nueva y el fabricante de cada una.

| La nueva es de | Lectura |
|---|---|
| El mismo fabricante que la anterior | Probablemente cambio de equipo o alta disponibilidad |
| Una marca de notebooks, celulares o placas de red USB | **Sospechoso**: un equipo de usuario haciéndose pasar por el gateway |
| «MAC privada/aleatoria» | **Sospechoso** |

`bt-arp-vigia` también avisa si una misma dirección física aparece en varias direcciones IP («MAC duplicada»). Si la del gateway coincide con la de otro equipo de la red, es suplantación casi seguro.

### 3. Mirar el tráfico ARP

```bash
bt-captura 60 arp
tshark -r <archivo> -Y "arp.duplicate-address-detected or arp.opcode == 2"
```

En una suplantación se ven respuestas ARP repetidas, cada pocos segundos, que nadie pidió, anunciando la dirección del gateway con la dirección física nueva.

### 4. Comparar desde otro equipo

Desde otro equipo de la red, mirá qué dirección física tiene para el gateway (`ip neigh` en Linux, `arp -a` en Windows y macOS). Si los dos ven la nueva, puede ser un cambio real. Si solo la ve uno, a ese lo están engañando.

### 5. Confirmar contra el aparato

La dirección física real del gateway está en su etiqueta o en su panel de administración.

## Cómo decidir

| Si encontrás | Entonces |
|---|---|
| Cambió toda la red | No es suplantación. Anotá que la WiFi entrega más de una red y actualizá la línea base |
| Cambio de equipo confirmado | Actualizá la línea base |
| La dirección nueva es de un equipo de usuario, o hay respuestas ARP no pedidas | Suplantación: contené |
| No podés confirmar nada | Tratalo como suplantación hasta demostrar lo contrario |

**Actualizar la línea base** (solo cuando confirmaste que el cambio es legítimo):

```bash
rm "$BT_HOME/redes/<red>/gateway.mac" && bt-arp-vigia
```

## Contener

> A partir de acá se cambian cosas.

1. **Tu equipo primero:** desconectate de esa red, o prendé la VPN. Mientras tanto no ingreses contraseñas.
2. **Ubicá el equipo** dueño de la dirección física nueva: en la lista de clientes del punto de acceso o en la tabla de direcciones del switch.
3. **Sacalo de la red.**
4. Cambiá las contraseñas que hayas usado sin cifrar mientras duró. Lo que viajó por HTTPS con el certificado correcto no quedó expuesto.

## Qué dejar anotado

- Hora en que lo notaste, y las direcciones física anterior y nueva.
- La captura ARP.
- Qué resultó ser.

## Para que no vuelva a pasar

- En switches administrables, activar la inspección dinámica de ARP y el *DHCP snooping*.
- En la WiFi, activar el aislamiento entre clientes donde no haga falta que se vean entre sí.
- Tener `arpwatch` corriendo en un equipo fijo de la red.
- `bt-estado -v` en una ventana lo muestra apenas pasa.
