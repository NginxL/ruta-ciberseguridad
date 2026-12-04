# Alcance autorizado y estado del equipo

<!-- Plantilla: completá lo que está entre <ángulos> y borrá lo que no aplique.
     Este archivo es tuyo y queda en tu equipo: NO lo subas a ningún repositorio. -->

Antes de escanear nada, dejá por escrito qué podés tocar y quién te lo permitió. Si algún día alguien pregunta, esto es lo que mostrás. Y si no podés completarlo, todavía no tenés permiso.

## Alcance autorizado

| | |
|---|---|
| Red | «<nombre de la red>» · <rango, por ejemplo 192.0.2.0/24> |
| Quién autoriza | <nombre y rol: dueña, administrador...> |
| Fecha y medio | <fecha> · <correo, mensaje, documento firmado> |
| Qué se puede hacer | <descubrimiento de equipos, escaneo de puertos...> |
| Cuándo | <días y horarios> |

**Queda afuera:**

- Otras redes (cafés, redes de terceros, rangos del proveedor de internet, servicios en la nube): ahí, solo análisis pasivo y del propio equipo.
- Probar credenciales o aprovechar fallas: necesita un pedido explícito, por escrito y para cada prueba.
- Siempre: denegación de servicio, pruebas destructivas, persistencia, copia de datos reales y phishing.
- <equipos puntuales que no se tocan>

## Dónde está cada cosa

- `shell/blue-team.zsh`: los comandos `bt-*`. `bt-ayuda` lista todos.
- `redes/<red>/<fecha>/`: la evidencia de cada relevamiento. `redes/<red>/conocidos.txt` es el inventario de equipos reconocidos y `gateway.mac` la línea base del gateway.
- `host/`: auditorías del propio equipo.
- `informes/`: informes para presentar.
- `setup/`: respaldos de configuración.

## Estado del equipo

<!-- Mantenelo al día: te ahorra suponer cosas que ya no son ciertas. -->

- Firewall: <zonas y qué permite cada una>
- SSH: <con clave / con contraseña>
- Servicios de protección activos: <fail2ban, auditd, ClamAV...>
- Disco: <cifrado / sin cifrar>

## Bitácora

| Fecha | Qué hice | Dónde quedó la evidencia |
|---|---|---|
| | | |
