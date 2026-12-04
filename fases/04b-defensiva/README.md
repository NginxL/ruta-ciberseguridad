# Fase 04b — Seguridad defensiva: ver, endurecer, detectar, responder

> **La otra mitad de la fase 04.** En la [04a](../04a-ofensiva/) aprendés cómo se ataca; acá, cómo se ve ese ataque desde el lado que defiende y qué se hace al respecto. Es la fase que se apoya en el [toolkit de blue team](../../blue-team/) de este repositorio.
>
> **Duración orientativa:** 3 a 4 semanas · **Requisito:** fases [00](../00-fundamentos/) a [03](../03-conceptos-de-seguridad/). La 04a ayuda, pero no es obligatoria.

> **Dónde se practica:** en tu equipo, en tu red de casa y en tu laboratorio. Mirar qué equipos hay en una red también es escanear: en una red que no es tuya necesitás permiso escrito, igual que para atacarla. Ver el [aviso legal](../../AVISO-LEGAL.md).

## Qué vas a saber hacer al terminar

- Decir qué hay en tu red y en tu equipo, y notar cuando algo cambia.
- Endurecer un Linux entendiendo cada cambio.
- Leer registros y encontrar en ellos un hecho concreto.
- Escribir una regla de detección y probarla.
- Seguir un procedimiento cuando algo no cierra, y dejar evidencia ordenada.

---

## 1. La idea: no se defiende lo que no se conoce

Defender no arranca instalando herramientas: arranca sabiendo **qué tenés** y **qué es lo normal**. Todo lo demás se apoya en eso.

```text
   Conocer ──▶ Endurecer ──▶ Registrar ──▶ Detectar ──▶ Responder
      ▲                                                     │
      └──────────────── aprender y ajustar ◀────────────────┘
```

Quien ataca necesita acertar una vez; quien defiende, darse cuenta a tiempo. Por eso el trabajo defensivo es sobre todo orden y constancia.

## 2. Armá tu puesto

- **Lo mínimo:** un Linux (una máquina virtual sirve) con los comandos `bt-*` del toolkit:

  ```bash
  bash kali/instalar-usuario.sh --sin-escritorio
  ```

- **Lo completo:** una máquina virtual con Kali y el [provisioning](../../kali/) del repositorio, que instala las herramientas y endurece el equipo. Leé primero qué hace.
- **Para los ejercicios finales:** el laboratorio de la [04a](../04a-ofensiva/) (una máquina atacante y una víctima en una red aislada).

Lo primero, antes de mirar ninguna red: completá tu **ficha de alcance** (`~/blue-team/ALCANCE.md`). Qué red, de quién es, qué vas a hacer. Si es la de tu casa, escribilo igual: es el hábito.

## 3. Conocer: inventario y línea base

| Pregunta | Con qué se responde |
|---|---|
| ¿Dónde estoy conectado? | `bt-red` |
| ¿Cómo está mi equipo? | `bt-estado` |
| ¿Qué equipos hay en mi red? | `bt-hosts` |
| ¿Qué servicios expone cada uno? | `bt-puertos <dirección>` |
| ¿Qué antenas anuncian mi WiFi? | `bt-wifi` |
| ¿Mi gateway sigue siendo el de siempre? | `bt-arp-vigia` |

El inventario no es una lista que se hace una vez: es una foto que se compara con la anterior. `bt-hosts` guarda cada relevamiento y te avisa qué equipo es nuevo.

**Práctica:** el [laboratorio 02](../../blue-team/labs/02-linea-base-de-tu-red/) te lleva, en tres días, a tener la línea base de la red de tu casa.

> Lo que juntes describe tu red entera. Se guarda en tu equipo y **no se sube a ningún lado**.

## 4. Endurecer: dejar menos por dónde entrar

Endurecer es cerrar lo que no se usa y ajustar lo que sí. Los principios:

- **Lo que no se usa, se apaga.** Un servicio apagado no tiene vulnerabilidades.
- **Actualizado.** La mayoría de los ataques usa fallas que ya tenían corrección.
- **Mínimo privilegio.** Nadie trabaja como root; cada servicio, con su usuario.
- **Claves en vez de contraseñas** para SSH, y nada de entrar como root.
- **Firewall que niega por defecto** y permite solo lo necesario.

**Medir antes y después.** [Lynis](https://cisofy.com/lynis/) audita el equipo y propone mejoras:

```bash
sudo lynis audit system
```

No apliques todo lo que sugiere sin entenderlo: leé cada recomendación y decidí. Las guías de [CIS](https://www.cisecurity.org/cis-benchmarks) son la referencia más usada para saber qué ajustar en cada sistema.

**En el repositorio:** [`blue-team/hardening/`](../../blue-team/hardening/) trae un script que aplica una configuración concreta (firewall por zonas, SSH, fail2ban, parámetros del kernel) guardando respaldo. Leelo como material de estudio: cada bloque está comentado. Y probalo primero en una máquina virtual.

## 5. Registrar: sin registros no hay nada que investigar

Si algo pasa y no quedó escrito, no pasó: no vas a poder reconstruirlo.

| Fuente | Qué te cuenta |
|---|---|
| `journalctl` | Lo que dicen el sistema y cada servicio |
| El registro de autenticación | Ingresos, intentos fallidos y uso de `sudo` |
| `auditd` | Quién tocó qué archivo y qué comando ejecutó, según las reglas que le cargues |
| El firewall | Qué se bloqueó |
| Capturas de tráfico | Lo que pasó por la red, paquete por paquete |

`auditd` no registra nada interesante hasta que le decís qué mirar. Una regla es una línea:

```text
-w /etc/passwd -p wa -k identidad
```

«Vigilá `/etc/passwd`; avisame si alguien lo escribe o le cambia los atributos; etiquetalo `identidad`». Después se busca por esa etiqueta:

```bash
sudo ausearch -k identidad --start today
```

Las reglas del repositorio están en [`blue-team/detecciones/auditd/`](../../blue-team/detecciones/auditd/), y los comandos `bt-vivo` y `bt-logs` muestran lo más útil de los registros sin tener que acordarse de cada opción.

## 6. Detectar: de un dato a una alerta

Una **detección** es una pregunta que se hace sola, todo el tiempo: «¿está pasando esto?».

### 6.1 En la red: Suricata

Suricata mira tráfico y lo compara con reglas. Esta es una regla de ejemplo, de las más simples:

```text
alert tcp any any -> $HOME_NET 23 (msg:"Conexión Telnet hacia la red interna"; flags:S; sid:1000101; rev:1;)
```

| Parte | Qué dice |
|---|---|
| `alert tcp` | Avisar; protocolo TCP |
| `any any -> $HOME_NET 23` | Desde cualquier lado, hacia mi red, al puerto 23 |
| `msg` | El texto de la alerta |
| `flags:S` | Solo el primer paquete de la conexión (el SYN) |
| `sid` y `rev` | El número de la regla y su versión |

No hace falta dejar Suricata corriendo para aprender: se le puede pasar una captura ya guardada. Es lo que hacen `bt-captura` (captura un rato) y `bt-ids` (la analiza).

**Práctica:** el [laboratorio 01](../../blue-team/labs/01-snmp-comunidad-por-defecto/) genera una captura de mentira, la pasa por las reglas del repositorio y te hace escribir una regla propia. No toca ninguna red.

### 6.2 En los registros: Sigma

Sigma es un formato para escribir detecciones sobre registros sin atarse a una herramienta. Una regla dice dónde mirar, qué buscar y qué tan grave es:

```yaml
title: Ingreso por SSH con contraseña
logsource:
    product: linux
    service: sshd
detection:
    keywords:
        - 'Accepted password for'
    condition: keywords
falsepositives:
    - Equipos donde el ingreso con contraseña sigue permitido a propósito
level: low
```

Las reglas completas (con identificador, referencias y técnica de MITRE ATT&CK) están en [`blue-team/detecciones/sigma/`](../../blue-team/detecciones/sigma/).

### 6.3 Qué hace buena a una detección

- **Dice qué detecta y por qué importa.** Una alerta que nadie entiende se ignora.
- **Se puede probar.** Si no podés hacerla saltar a propósito, no sabés si funciona.
- **Tiene pocos falsos positivos**, y los que tiene están anotados.
- **Lleva a una acción.** Si cuando salta no hay nada que hacer, sobra.

Diez detecciones que entendés valen más que diez mil que bajaste de internet.

## 7. Responder: cuando algo no cierra

Las cuatro etapas de la [fase 03](../03-conceptos-de-seguridad/) (prepararse, detectar y analizar, contener y recuperar, aprender), en la práctica:

1. **No apagues ni borres nada todavía.** Lo primero es entender.
2. **Anotá la hora y lo que viste.** Tu memoria no es evidencia.
3. **Seguí un procedimiento.** Para eso están los [runbooks](../../blue-team/runbooks/): pasos numerados para una situación concreta.
4. **Guardá la evidencia** fechada y sin modificar.
5. **Contené:** aislar el equipo, cambiar la clave, bloquear la dirección.
6. **Escribí qué pasó** y qué cambiarías.

Runbooks para empezar a leer:

- [Apareció un equipo desconocido en la red](../../blue-team/runbooks/equipo-desconocido-en-la-red.md)
- [Cambió la MAC del gateway](../../blue-team/runbooks/cambio-de-mac-del-gateway.md)
- [Un equipo responde a SNMP con la comunidad por defecto](../../blue-team/runbooks/snmp-con-comunidad-por-defecto.md)

## 8. Cazar: buscar sin esperar la alerta

La **cacería de amenazas** parte de una hipótesis («si alguien hubiera dejado una tarea programada para volver a entrar, ¿dónde lo vería?») y va a buscar. Muchas veces no se encuentra nada malo, y también sirve: aprendés qué es lo normal y salen ideas para detecciones nuevas.

Las [cacerías del repositorio](../../blue-team/threat-hunting/) tienen todas la misma forma: hipótesis, dónde mirar, qué sería raro y qué hacer si aparece.

## 9. Cerrar el círculo: atacá y detectate

Este es el ejercicio que une las dos mitades de la fase, y se hace **entero dentro del laboratorio aislado** de la 04a.

1. En la máquina atacante, empezá a capturar en la interfaz del laboratorio:

   ```bash
   sudo tcpdump -i <interfaz-del-lab> -w escaneo.pcap
   ```

2. En otra terminal, escaneá la víctima como en la 04a (`nmap -sV <víctima>`).
3. Cortá la captura con `Ctrl+C` y pasala por las reglas del repositorio, diciéndole a Suricata cuál es la red de tu laboratorio:

   ```bash
   suricata -r escaneo.pcap -S blue-team/detecciones/suricata/blue-team.rules -l salida -k none \
     --set 'vars.address-groups.HOME_NET=[<red-del-lab>]'
   cat salida/fast.log
   ```

4. ¿Saltó la regla del barrido de puertos? Probá con un escaneo más lento (`nmap -T2`) y mirá si sigue saltando. Ahí vas a entender por qué toda detección tiene un umbral, y qué se pierde y qué se gana al moverlo.
5. Mirá los registros de la víctima: ¿quedó algo del escaneo? ¿Y de un intento de ingreso fallido?

Esto es, en chiquito, lo que hace un **purple team**.

## 10. Errores comunes

- **Instalar herramientas antes de saber qué se quiere ver.**
- **Prender todas las reglas.** Mil alertas por día son lo mismo que ninguna.
- **Endurecer sin respaldo ni forma de volver atrás**, y quedarse afuera del propio equipo.
- **Borrar o reinstalar ante la primera sospecha**, perdiendo lo que permitía entender qué pasó.
- **Confiar en que «si no hay alertas, no pasa nada».** Puede ser que no estés mirando.
- **Guardar evidencia en lugares públicos**, o mezclada con otras cosas.

## 11. Recursos recomendados

- **TryHackMe, ruta «SOC Level 1»:** el trabajo de análisis, guiado.
- **LetsDefend**, **Blue Team Labs Online** y **CyberDefenders:** práctica defensiva con casos, capturas y registros.
- **La documentación de Suricata** y el **repositorio de reglas de Sigma:** para leer reglas bien hechas.
- **MITRE ATT&CK** y **MITRE D3FEND:** técnicas de ataque y sus contramedidas.
- **NIST SP 800-61:** la guía de referencia sobre respuesta a incidentes (en inglés, gratuita).
- **Lynis** y los **CIS Benchmarks:** para endurecer con criterio.

Los enlaces de casi todos están en [RECURSOS.md](../../RECURSOS.md).

## 12. Ejercicios prácticos

1. **Tu ficha de alcance:** completá `ALCANCE.md` para la red de tu casa.
2. **Tu línea base:** hacé el [laboratorio 02](../../blue-team/labs/02-linea-base-de-tu-red/) completo.
3. **Auditá tu equipo:** corré Lynis, elegí cinco recomendaciones, entendelas y aplicá las que tengan sentido. Volvé a medir.
4. **Tu propio ingreso fallido:** errá a propósito la contraseña de SSH contra tu máquina virtual y encontrá el intento en los registros.
5. **Una regla de auditd:** agregá una que vigile un archivo tuyo, modificalo y encontrá el evento con `ausearch`.
6. **Tu primera detección:** hacé el [laboratorio 01](../../blue-team/labs/01-snmp-comunidad-por-defecto/), incluida la regla propia del final.
7. **Seguí un runbook:** simulá en tu laboratorio la situación de alguno y seguilo paso a paso. Anotá qué paso no se entendió y proponé la mejora.
8. **Una cacería:** elegí una de las [cacerías](../../blue-team/threat-hunting/) y hacela en tu equipo.
9. **Atacá y detectate:** el ejercicio de la sección 9.
10. **Escribí un informe de una página** de alguno de los ejercicios: qué viste, cuándo, qué hiciste y qué cambiarías.

## 13. Cómo saber que terminaste

Estás para la fase 05 cuando podés:

- [ ] Decir cuántos equipos hay en tu red y reconocer cada uno.
- [ ] Notar un equipo nuevo o un cambio en el gateway, y saber qué hacer.
- [ ] Explicar cinco medidas de endurecimiento y qué ataque frena cada una.
- [ ] Encontrar en los registros un ingreso, un intento fallido y un comando ejecutado como root.
- [ ] Leer una regla de Suricata y una de Sigma, y decir qué detectan.
- [ ] Escribir una regla simple y hacerla saltar a propósito.
- [ ] Seguir un runbook y dejar la evidencia ordenada.
- [ ] Plantear una hipótesis de cacería y decir dónde buscarías.
- [ ] Explicar qué rastro deja un escaneo de puertos y por qué una detección tiene umbral.

## 14. Glosario de la fase

- **Línea base:** lo que es normal en tu red o en tu equipo.
- **Inventario:** la lista de lo que tenés: equipos, servicios, cuentas.
- **Endurecimiento** (*hardening*): reducir por dónde se puede entrar.
- **IDS:** sistema de detección de intrusos.
- **Regla o firma:** la descripción de lo que una detección busca.
- **Falso positivo:** una alerta que salta por algo normal.
- **Falso negativo:** algo malo que pasó y no hizo saltar ninguna alerta.
- **Umbral:** a partir de cuánto algo se considera raro.
- **auditd:** el servicio de auditoría de Linux.
- **Sigma:** formato para escribir detecciones sobre registros.
- **SOC:** centro de operaciones de seguridad; el equipo que monitorea y responde.
- **SIEM:** el sistema que junta registros de muchos lugares para buscarlos y correlacionarlos.
- **Runbook:** procedimiento paso a paso para una situación concreta.
- **Contención:** frenar el avance de un incidente.
- **Evidencia:** lo que se guarda de un incidente, fechado y sin modificar.
- **Cacería de amenazas** (*threat hunting*): buscar a partir de una hipótesis.
- **Purple team:** ataque y defensa trabajando juntos.

---

[← Fase 04a — Seguridad ofensiva](../04a-ofensiva/) · [Índice de la ruta](../) · [Fase 05 — Práctica y especialización →](../05-especializacion/)
