<p align="center">
  <img src="docs/img/banner.svg" alt="Ruta de Ciberseguridad: de cero a blue team, en español" width="100%">
</p>

<p align="center">
  <a href="LICENSE"><img alt="Código: MIT" src="https://img.shields.io/badge/c%C3%B3digo-MIT-ff7a1a?style=flat-square&labelColor=15110c"></a>
  <a href="LICENSE-DOCS"><img alt="Documentación: CC BY-SA 4.0" src="https://img.shields.io/badge/docs-CC%20BY--SA%204.0-ff7a1a?style=flat-square&labelColor=15110c"></a>
  <img alt="Idioma: español" src="https://img.shields.io/badge/idioma-espa%C3%B1ol-ff7a1a?style=flat-square&labelColor=15110c">
  <img alt="Estado: en construcción" src="https://img.shields.io/badge/estado-en%20construcci%C3%B3n-ffb000?style=flat-square&labelColor=15110c">
  <a href="CONTRIBUTING.md"><img alt="Se aceptan pull requests" src="https://img.shields.io/badge/PRs-bienvenidos-8dfc7b?style=flat-square&labelColor=15110c"></a>
  <a href="https://github.com/Ramitalab/ruta-ciberseguridad/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22"><img alt="Issues para empezar" src="https://img.shields.io/github/issues/Ramitalab/ruta-ciberseguridad/good%20first%20issue?style=flat-square&labelColor=15110c&color=8dfc7b&label=para%20empezar"></a>
</p>

# Ruta de Ciberseguridad

Una ruta para aprender ciberseguridad en español, desde cero, y las herramientas de blue team que me fui armando en el camino.

> **Uso solo en sistemas propios o con autorización escrita.** Entrar sin permiso a un sistema ajeno es delito en Argentina (Ley 26.388) y en casi todo el mundo. Leé el [aviso legal](AVISO-LEGAL.md) antes de correr cualquier cosa.

## Antes que nada: qué es esto y qué no

Es un **proyecto personal**. Lo mantengo en mi tiempo libre mientras sigo aprendiendo, y lo publico porque cuando arranqué me costó encontrar material en español que fuera de la teoría a la práctica sin dar por sabidas mil cosas.

- **No es un producto profesional.** No hay empresa, equipo ni soporte detrás.
- **No reemplaza una auditoría ni a una persona que sepa.** Si tenés que proteger algo importante, esto te ayuda a entender, no a firmar que está seguro.
- **Va a tener errores.** Algunos scripts todavía no los probé fuera de mi equipo, y lo digo en cada lugar donde pasa. Si encontrás uno, [avisame](CONTRIBUTING.md): así aprendemos los dos.
- **Está pensado para quien arranca.** Si ya trabajás de esto, lo más probable es que te quede corto. Tu corrección vale oro igual.

## Qué hay acá

| Carpeta | Qué tiene | Estado |
|---|---|---|
| [`fases/`](fases/) | La ruta de aprendizaje: seis fases, de fundamentos a especialización, con ejercicios y una lista para saber cuándo pasar a la siguiente | Primera versión completa; se va a ir corrigiendo |
| [`blue-team/`](blue-team/) | Toolkit defensivo: comandos `bt-*`, detecciones, runbooks, endurecimiento, cacerías y laboratorios | Usable |
| [`kali/`](kali/) | Scripts que convierten un Kali recién instalado en una estación de trabajo defensiva | Usable; falta probarlo en una máquina limpia |
| [`kali/extras/`](kali/extras/) | Mi tema visual, naranja sobre negro. Puro gusto personal | Usable en GNOME 50; opcional |
| [`scripts/`](scripts/) | Utilidades del repositorio (control de datos reales, carga de issues) | Usable |

Y para leer: [preguntas frecuentes](PREGUNTAS-FRECUENTES.md) · [glosario](GLOSARIO.md) · [recursos gratuitos](RECURSOS.md) · [hoja de ruta](HOJA-DE-RUTA.md)

## Por dónde empezar

**Si querés aprender**, andá a [`fases/`](fases/) y arrancá por la fase 00. No hace falta saber nada de antes. En [recursos](RECURSOS.md) están los sitios para practicar, y el [glosario](GLOSARIO.md) explica las palabras raras.

**Si querés practicar sin romper nada**, el [laboratorio 01](blue-team/labs/01-snmp-comunidad-por-defecto/) genera una captura de tráfico de mentira y te hace encontrar lo raro con un IDS. No toca ninguna red.

**Si querés el toolkit**, en un Kali (en otro Debian con zsh debería andar, pero no lo probé):

```bash
git clone https://github.com/Ramitalab/ruta-ciberseguridad.git
cd ruta-ciberseguridad
bash kali/instalar-usuario.sh --sin-escritorio   # solo los comandos bt-*; no pide root
```

Abrí una terminal nueva y escribí `bt-ayuda`.

**Si querés el equipo completo** (herramientas, firewall, SSH endurecido, auditd, terminal configurada), leé primero [`kali/README.md`](kali/README.md) y después:

```bash
sudo bash kali/provisionar.sh --red-confiable "<nombre de tu conexión>"
```

Cambia la configuración del sistema: usalo en un equipo tuyo (mejor todavía, primero en una máquina virtual) y leé el script antes.

## Cómo se ve

`bt-estado` resume tu equipo en una pantalla. Los datos de este ejemplo son inventados:

```text
EQUIPO  mi-kali · 04/12 21:30:12

● Red        MiCasa  192.0.2.0/24  vía 192.0.2.1
● Gateway    MAC sin cambios (02:00:00:00:00:01)
● Firewall   zona confiable   (reglas: bt-firewall)
● Escucha    TCP: 22
  Servicios  firewalld fail2ban auditd clamav-freshclam ssh

ÚLTIMAS 24 H
● SSH        0 intentos fallidos · 1 ingresos
● fail2ban   0 direcciones bloqueadas
  sudo       7 comandos como root
● Sistema    3 actualizaciones pendientes
```

## Qué podés hacer con el toolkit

- Saber en una pantalla cómo está tu equipo: `bt-estado`
- Inventariar tu red y enterarte cuando aparece un equipo nuevo: `bt-hosts`
- Darte cuenta si alguien se hace pasar por tu gateway: `bt-arp-vigia`
- Capturar tráfico y pasarlo por un IDS sin dejar nada corriendo: `bt-captura`, `bt-ids`
- Seguir un procedimiento cuando algo no cierra: [`blue-team/runbooks/`](blue-team/runbooks/)
- Practicar sin tocar ninguna red real: [`blue-team/labs/`](blue-team/labs/)

## De dónde salió

Del trabajo de relevar y endurecer redes y equipos que administro. Todo lo que los identificaba (direcciones, nombres, evidencia, informes) quedó afuera: lo que ves acá son las herramientas y los procedimientos, generalizados.

Los ejemplos usan direcciones reservadas para documentación (`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`), que no pertenecen a nadie.

## Sumate

No hace falta ser especialista: hacen falta reglas de detección, runbooks, traducciones, correcciones de tipeo y, sobre todo, gente que pruebe las cosas en su equipo y cuente qué pasó. Empezá por [CONTRIBUTING.md](CONTRIBUTING.md) y por los issues marcados como `good first issue`.

Regla de oro: **nunca subas datos de una red real**. Antes de cada pull request corré `python3 scripts/revisar-datos-reales.py .`

- [Código de conducta](CODE_OF_CONDUCT.md)
- [Cómo reportar un problema de seguridad](SECURITY.md)

## Licencias

- **Código** (scripts, reglas, archivos de configuración): [MIT](LICENSE).
- **Documentación** (todos los `.md`, incluidas las fases, los runbooks y los laboratorios) e imágenes: [CC BY-SA 4.0](LICENSE-DOCS).

Podés usar, copiar y modificar todo. Si redistribuís la documentación, nombrá el proyecto y compartila con la misma licencia.
