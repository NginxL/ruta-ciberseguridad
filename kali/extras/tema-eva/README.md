# Tema Eva-Comando (extra personal)

Naranja sobre negro, ángulos rectos y cara de consola de mando. Es el tema que uso en mi Kali: lo dejo acá porque me lo pidieron y porque armarlo me enseñó bastante de cómo está hecho GNOME por dentro.

![Fondo de escritorio, pantalla de ingreso, menú de GRUB y animación de arranque](vista-previa.jpg)

> **Esto es un gusto personal, no una herramienta de seguridad.** No hace falta para usar el toolkit y no te hace más seguro. Si solo viniste por los comandos `bt-*`, salteate esta carpeta.

## Qué cambia

| Parte | Qué hace | Script | Pide root |
|---|---|---|---|
| Escritorio | Fondo, tema del shell, colores de las aplicaciones GTK, íconos, dock, kitty, tmux, prompt, lazygit, btop | `aplicar-usuario.sh` | No |
| Barra superior | Un botón por escritorio, indicadores de firewall y VPN, y tarjetas con datos sobre el fondo | `aplicar-usuario.sh` (instala la extensión de `extension/`) | No |
| Pantalla de ingreso | Fondo, logo y tipografía de GDM | `instalar-sistema.sh` | Sí |
| Menú de arranque | Tema de GRUB | `instalar-sistema.sh` | Sí |
| Animación de arranque | Tema de Plymouth con cinco «fases» | `instalar-sistema.sh` | Sí |

Las cinco fases de la animación son decorativas: avanzan con el progreso general del arranque, no con el estado real de cada servicio.

## Antes de instalar

- Está hecho y probado en **un solo equipo**: Kali rolling con GNOME Shell 50.5. En otra versión de GNOME puede verse mal o no cargar la extensión.
- Necesita lo que Kali ya trae con el escritorio GNOME: el tema `Kali-Dark`, `adw-gtk3` y los íconos `Flat-Remix-Orange-Dark`. Si tenés las extensiones Dash to Dock, Blur my Shell o ArcMenu, también las ajusta; si no, las ignora.
- La parte de sistema toca GRUB y la imagen de arranque (`initramfs`). Guarda respaldo y tiene su script para deshacer, pero **probalo primero en una máquina virtual**.

## Instalar

Desde la carpeta del repositorio:

```bash
bash kali/extras/tema-eva/aplicar-usuario.sh        # escritorio y barra, sin root
sudo bash kali/extras/tema-eva/instalar-sistema.sh  # login, GRUB y arranque
```

Lo del escritorio se ve al toque; la extensión de la barra aparece cuando cerrás sesión y volvés a entrar. Lo de sistema, en el próximo reinicio.

## Deshacer

```bash
bash kali/extras/tema-eva/restaurar-usuario.sh
sudo bash kali/extras/tema-eva/restaurar-sistema.sh
```

- `aplicar-usuario.sh` guarda **la primera vez** cómo estaba todo (ajustes de GNOME y archivos de configuración) en `~/.local/share/eva-comando/respaldo-original/`. De ahí restaura.
- `instalar-sistema.sh` guarda lo suyo en `/var/backups/eva-comando/`.
- Si después de instalar la parte de sistema no llegás al escritorio, el encabezado de `restaurar-sistema.sh` explica cómo correrlo desde una consola de texto.

## Ponerle el nombre de tu equipo

El fondo, la pantalla de ingreso y el menú de GRUB muestran un nombre. Las imágenes del repositorio dicen «KALI». Para que digan el de tu equipo:

```bash
bash kali/extras/tema-eva/generar-imagenes.sh                 # usa el nombre de tu equipo
bash kali/extras/tema-eva/generar-imagenes.sh --equipo NOMBRE # o el que quieras
```

Después volvé a correr los dos scripts de instalación. El generador dibuja las imágenes desde [`fuente-html/`](fuente-html/) con Chromium (sin abrir ventanas) y la primera vez descarga la tipografía de los títulos (15 MB) desde el repositorio de Google Fonts, comprobando su suma de control.

Ojo si después compartís capturas de pantalla: el nombre de tu equipo va a estar en la imagen.

## La barra y las tarjetas

[`extension/`](extension/) es una extensión de GNOME Shell chica, partida en dos:

- `extension.js` solo dibuja;
- `datos.py` decide qué mostrar. Se ejecuta cada 30 segundos y devuelve JSON. Cambiarlo no requiere reiniciar la sesión.

Lo que trae `datos.py` es lo que uso yo: el estado del firewall y de la VPN en la barra, y tarjetas distintas en cada escritorio (proyectos recientes, sesiones `dev` abiertas, estado del equipo, actividad de las últimas 24 horas). Está pensado para que lo edites: es Python común y cada tarjeta es una función.

## Qué hay en la carpeta

| Archivo | Para qué |
|---|---|
| `aplicar-usuario.sh`, `restaurar-usuario.sh` | Instalar y deshacer la parte de usuario |
| `instalar-sistema.sh`, `restaurar-sistema.sh` | Instalar y deshacer login, GRUB y arranque |
| `construir-tema-shell.sh`, `recolorear.py`, `shell-extra.css` | Arman el tema del shell a partir del de Kali, cambiando la paleta |
| `gtk-eva.css`, `btop-eva.theme` | Colores para aplicaciones GTK y para btop |
| `generar-imagenes.sh`, `fuente-html/` | Vuelven a dibujar las imágenes con otro nombre |
| `imagenes/`, `sistema/` | Las imágenes ya dibujadas y los archivos de GDM, GRUB y Plymouth |
| `fuentes/` | Barlow Condensed, con su licencia |

## El texto en japonés

Es parte de la estética y no esconde nada: 防衛作戦 es «operación de defensa», 起動 «arranque», 選択 «selección», 認証 «autenticación» y 防 «defensa».

## Estado

| Parte | Estado |
|---|---|
| `aplicar-usuario.sh` y `restaurar-usuario.sh` | En uso en mi equipo. La versión publicada (con respaldo propio) la probé en una sesión aislada: aplica, no repite el respaldo en la segunda corrida y restaura los valores anteriores |
| `generar-imagenes.sh` | Probado: con el nombre original genera imágenes idénticas, píxel por píxel, a las que uso |
| `instalar-sistema.sh` y `restaurar-sistema.sh` | En uso en mi equipo. Para publicarlos les saqué una limpieza que solo servía en mi instalación, y **esa versión todavía no la corrí** |
| Otras versiones de GNOME u otras distribuciones | Sin probar |

Si lo probás, contame cómo te fue en un issue.

## Licencias

- Scripts, hojas de estilo y extensión: [MIT](../../../LICENSE).
- Imágenes y este documento: [CC BY-SA 4.0](../../../LICENSE-DOCS).
- Tipografías: [Barlow Condensed](fuentes/OFL-BarlowCondensed.txt) y [Shippori Mincho B1](fuentes/OFL-ShipporiMincho.txt), las dos con SIL Open Font License 1.1.
- El tema del shell se arma en tu equipo a partir del tema `Kali-Dark` que ya tenés instalado; acá no se redistribuye nada de Kali.
