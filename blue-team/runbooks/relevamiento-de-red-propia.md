# Relevamiento de una red propia

**Cuándo usarlo:** querés saber qué equipos hay en tu red, qué servicios exponen y qué tan expuestos están. Es el primer paso antes de endurecer nada.

**Tiempo estimado:** una hora para el inventario y los servicios más comunes; una tarde si revisás todos los puertos de una red de cien equipos.

**Necesitás:** los comandos `bt-*` instalados, nmap, y estar conectado a la red.

## Antes de empezar

- [ ] **Tengo autorización por escrito** de quien es dueño o administra la red, con los rangos incluidos. Si la red es tuya, anotalo igual: fecha, rangos y qué vas a hacer.
- [ ] Sé qué queda **afuera**: rangos del proveedor de internet, servicios en la nube de terceros, redes vecinas y equipos personales de otras personas.
- [ ] **Avisé** a quienes usan la red. Un escaneo completo puede notarse, y un IDS lo va a marcar.
- [ ] Elegí un horario de poco uso para la parte pesada.

Este runbook llega hasta mirar: descubrir equipos y servicios. **No incluye probar contraseñas ni aprovechar fallas**; eso necesita un pedido explícito aparte, para cada prueba.

## Pasos

### 1. Ubicarte

```bash
bt-red
```

Anotá tu dirección, el rango, el gateway y el fabricante del gateway. Si el fabricante no es el que esperás, pará y seguí el runbook de [cambio de dirección física del gateway](cambio-de-mac-del-gateway.md).

### 2. Fijar la línea base del gateway

```bash
bt-arp-vigia
```

La primera vez guarda la dirección física del gateway. De ahí en más avisa si cambia.

### 3. Inventario de equipos

```bash
bt-hosts
```

Guarda la lista en la carpeta del día. La primera vez crea `conocidos.txt`: **abrilo y dejá solo los equipos que reconocés**. Lo que quede afuera va a aparecer marcado en cada corrida siguiente.

Para otro rango de la misma red:

```bash
bt-hosts 192.0.2.0/24
```

### 4. Antenas WiFi

```bash
bt-wifi
```

Lista todas las antenas que anuncian tu red, con fabricante y seguridad. Fijate en:

- un fabricante que no compraste (posible antena gemela);
- antenas con seguridad distinta entre sí;
- **si todas te dejan en la misma red.** Conectate a cada una y corré `bt-red`: una misma WiFi puede entregar rangos distintos según la antena, y eso cambia qué equipos ves y desde dónde.

### 5. Servicios más comunes

```bash
bt-puertos 192.0.2.0/24
```

Revisa los mil puertos más usados e identifica qué servicio responde en cada uno. Para una lista de equipos, pasale un archivo con una dirección por línea.

Qué mirar primero:

| Puerto | Servicio | Pregunta |
|---|---|---|
| 22, 23 | SSH, Telnet | ¿Quién administra esto? Telnet no debería existir |
| 80, 443, 8080, 8443 | Paneles web | ¿Es un panel de administración? ¿Tiene la contraseña de fábrica? |
| 161/udp | SNMP | ¿Responde con `public`? Ver [runbook](snmp-con-comunidad-por-defecto.md) |
| 445, 139 | Carpetas compartidas | ¿Qué comparte y con quién? |
| 3389, 5900, 7070 | RDP, VNC, AnyDesk | ¿Está en el inventario de accesos remotos? Ver [runbook](acceso-remoto-no-inventariado.md) |
| 515, 631, 9100 | Impresión | Normal en una impresora; raro en cualquier otro equipo |

### 6. Todos los puertos (opcional)

Los servicios en puertos poco comunes no aparecen en el paso anterior.

```bash
# un archivo con una dirección por línea
bt-puertos-todos equipos.txt tanda1
```

Revisa los 65.535 puertos TCP de a seis equipos y lleva una bitácora (`00-bitacora.txt`) con el horario de cada grupo.

Tres cosas que conviene saber:

- **Tarda.** Calculá un minuto por equipo en una red local sana, y más si hay equipos que filtran.
- **Si tu dirección cambia a mitad de camino** (la notebook saltó a otra antena), el comando repite el grupo. Mirá la bitácora al terminar.
- **Un equipo sin puertos abiertos no figura** en la salida. Que no aparezca no quiere decir que no esté.

### 7. Servicios propios

Para lo que administrás vos:

```bash
bt-tls 192.0.2.10:443     # configuración TLS y vencimiento del certificado
bt-ssh 192.0.2.10         # algoritmos y configuración de SSH
```

### 8. Cerrar

```bash
bt-arp-vigia      # ¿el gateway sigue siendo el mismo?
bt-hosts          # ¿apareció algo durante el relevamiento?
```

## Cómo ordenar lo que encontraste

Para cada hallazgo anotá: **qué** es, **dónde** está, **cómo** lo comprobaste (el archivo de evidencia), **qué puede pasar** y **qué recomendás**. Una escala simple de severidad:

| Severidad | Criterio |
|---|---|
| Crítica | Cualquiera en la red toma control de un equipo o accede a datos, sin credenciales |
| Alta | Lo mismo, pero con un paso más (una contraseña derivable, un servicio sin cifrar) |
| Media | Información expuesta que facilita un ataque |
| Baja | Mala práctica sin impacto directo |

## Qué dejar anotado

- La autorización: quién, cuándo, qué rangos.
- La evidencia, que ya quedó en `$BT_HOME/redes/<red>/<fecha>/`.
- La bitácora del escaneo completo.
- Lo que **no** revisaste y por qué.

**La evidencia y el informe son confidenciales.** Describen cómo entrar a una red: no los subas a ningún repositorio ni los mandes por canales sin cifrar.

## Para que no vuelva a pasar

- Repetí `bt-hosts` y `bt-arp-vigia` seguido; son rápidos.
- Repetí el relevamiento completo cada tres o seis meses, y después de cada cambio grande.
- Seguí con las [cacerías](../threat-hunting/).
