# 03 — Paneles de administración expuestos

**Hipótesis:** hay paneles de administración (del router, del firewall, de switches, antenas, impresoras, cámaras) que se pueden alcanzar desde redes donde no deberían verse.

**Por qué buscarla:** un panel de administración solo necesita una contraseña débil, de fábrica o filtrada para que quien lo alcance controle el equipo. Lo razonable es que se vea solo desde la red de quienes administran. Lo habitual es que se vea desde todas.

**Técnica de ATT&CK:** T1133 (*External Remote Services*), T1078.001 (*Valid Accounts: Default Accounts*).

**Tiempo estimado:** 30 minutos.

**Dónde aplica:** red propia.

## Datos que necesitás

| Dato | De dónde sale | ¿Lo tenés? |
|---|---|---|
| Lista de equipos de infraestructura | Tu inventario (`conocidos.txt`) | Si hiciste el [relevamiento](../runbooks/relevamiento-de-red-propia.md) |
| Todas las direcciones de cada equipo | Panel del equipo | Un firewall o un router tienen una dirección por cada red que atienden |
| Desde qué redes te podés conectar | Las tuyas: interna, invitados, WiFi, cable | Sí |

## Búsqueda

### 1. Qué paneles hay

Desde la red interna:

```bash
bt-puertos 192.0.2.0/24 -p 22,23,80,443,4443,8080,8443,8291,10443
```

Anotá, de cada equipo de infraestructura, en qué puerto atiende su panel.

**Para mirar de cerca:**

- Telnet (23) abierto en cualquier lado;
- paneles por HTTP sin cifrar: la contraseña viaja a la vista;
- equipos que no sabías que tenían panel.

### 2. Probar cada panel desde cada red

Lo que importa no es si el panel existe, sino **desde dónde se llega**. Conectate a cada red que tengas (invitados, la otra WiFi, el cable) y repetí:

```bash
curl -sk -o /dev/null -m 5 -w '%{http_code}\n' https://192.0.2.1:443/
```

Un código (200, 301, 401, 403) quiere decir que llegaste. `000` quiere decir que no.

**Normal:** se llega solo desde la red de administración.

**Para mirar de cerca:** se llega desde la red de invitados o desde una red de dispositivos.

### 3. Probar las otras direcciones del mismo equipo

Un firewall tiene una dirección en cada red. Es común restringir el panel en una y olvidarse de las demás:

```bash
for ip in 192.0.2.1 198.51.100.1; do
  printf '%s -> ' "$ip"; curl -sk -o /dev/null -m 5 -w '%{http_code}\n' "https://$ip/"
done
```

### 4. Probar desde internet

Averiguá tu dirección pública desde el panel del router. Después, **desde afuera** (por ejemplo, con los datos móviles del celular), probá el mismo puerto contra esa dirección.

Hacelo solo si la dirección pública es tuya, es decir, de tu servicio. Si tu proveedor te pone detrás de una dirección compartida (CGNAT), esa dirección no es tuya: no la escanees.

**Para mirar de cerca:** cualquier panel de administración que responda desde internet.

### 5. Certificados

```bash
bt-tls 192.0.2.1:443
```

Un certificado vencido o autofirmado en un panel acostumbra a todo el mundo a aceptar advertencias, y así nadie nota una suplantación.

## Conclusión

| Resultado | Qué hacer |
|---|---|
| Panel alcanzable desde internet | Urgente: cerralo en el router o el firewall. Si hace falta administrar de afuera, por VPN |
| Panel alcanzable desde invitados o desde la red de dispositivos | Restringí el acceso a la red de administración, en **todas** las direcciones del equipo |
| Telnet o HTTP sin cifrar | Desactivalos y dejá solo SSH y HTTPS |
| Solo se llega desde donde corresponde | Anotá la fecha |

Esta cacería llega hasta ver si el panel responde. **Probar contraseñas es otra cosa** y necesita un pedido explícito aparte.

## Qué se puede automatizar

Un script con la lista de paneles que, corrido desde cada red, compare la respuesta con la esperada.
