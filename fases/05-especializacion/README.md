# Fase 05 — Práctica, camino y especialización

> **Cambió la regla del juego:** de acá en adelante se aprende **haciendo**: resolver máquinas, analizar casos, leer cómo lo resolvió otra persona, fallar y volver a intentar. Esta fase no se «completa»: es la forma en que vas a estudiar de ahora en más.
>
> **Duración:** continua · **Requisito:** fases [00](../00-fundamentos/) a 04 ([a](../04a-ofensiva/) y [b](../04b-defensiva/)).

## Qué vas a tener al terminar la primera vuelta

- Un lugar donde practicás con regularidad.
- Una rama elegida, aunque sea tentativa.
- Trabajo tuyo publicado que otra persona puede ver.
- Un plan para los próximos tres meses.

---

## 1. Dónde practicar sin parar

| Plataforma | Para qué |
|---|---|
| **TryHackMe** | Rutas estructuradas y guiadas, de los dos lados |
| **PortSwigger Web Security Academy** | La mejor referencia de seguridad web; gratuita |
| **Hack The Box** | Máquinas sin guía: el salto natural del lado ofensivo |
| **VulnHub** | Máquinas para descargar y usar en tu laboratorio |
| **LetsDefend**, **Blue Team Labs Online**, **CyberDefenders** | Casos, alertas, capturas y registros para el lado defensivo |
| **CTF** | Competencias de «capturar la bandera»: practicar con reloj y en equipo |

> **El hábito que te hace crecer:** después de cada máquina o cada caso, leé cómo lo resolvió otra persona. Y escribí tu propia resolución: explicar lo que hiciste es la mejor forma de fijarlo.

## 2. Elegí tu camino: las cuatro ramas

No hace falta elegir para siempre. Hace falta elegir por dónde profundizar los próximos meses.

### 🔴 Red team y pruebas de penetración

El lado ofensivo: buscar fallas en sistemas, con autorización, para que se corrijan.

- **Te gusta si** disfrutás del desafío de «entrar» y de resolver acertijos.
- **El día a día:** enumerar, probar, documentar. Mucho más informe del que se imagina.
- **Tu primer mes:** PortSwigger Academy para web y máquinas fáciles de Hack The Box, con una resolución escrita por cada una.

### 🔵 Blue team y SOC

El lado defensivo: monitorear, detectar y responder.

- **Te gusta si** sos una persona metódica y te atrae investigar.
- **El día a día:** revisar alertas, descartar falsos positivos, reconstruir qué pasó, mejorar detecciones. Es donde suele haber más puestos para empezar.
- **Tu primer mes:** la ruta «SOC Level 1» de TryHackMe, casos de LetsDefend o CyberDefenders y, acá mismo, el [toolkit](../../blue-team/): escribir una regla o un runbook es práctica real.

### 🟢 AppSec y DevSecOps

La seguridad dentro del desarrollo de software.

- **Te gusta si** venís de programar.
- **El día a día:** revisar código, modelar amenazas, automatizar controles en la integración continua, acompañar a los equipos de desarrollo.
- **Tu primer mes:** OWASP Top Ten a fondo en PortSwigger Academy y sumar análisis automático a un proyecto tuyo.

### 🟡 GRC: gobierno, riesgo y cumplimiento

El lado estratégico: políticas, análisis de riesgo, auditorías, normas.

- **Te gusta si** preferís ordenar y comunicar antes que estar en la consola.
- **El día a día:** evaluar riesgos, escribir políticas, preparar auditorías, traducir entre el área técnica y la dirección.
- **Tu primer mes:** leer el índice de ISO/IEC 27001 y los controles de CIS, y hacer el análisis de riesgo de algo chico (tu casa, un emprendimiento).

Hay más ramas (forense digital, análisis de malware, seguridad en la nube, inteligencia de amenazas). Casi todas se alcanzan desde alguna de estas cuatro.

## 3. Certificaciones, por rama

| Certificación | Nivel | Para qué |
|---|---|---|
| CompTIA Security+ | Inicial | Base general; muy pedida como primer paso |
| CompTIA Network+ | Inicial | Redes, si la fase 00 te quedó floja |
| eJPT | Inicial | Pruebas de penetración, práctica; primer paso ofensivo |
| BTL1 | Inicial | Blue team: defensa, SOC y respuesta, práctica |
| CompTIA CySA+ | Intermedio | Análisis defensivo |
| PNPT | Intermedio | Una prueba de penetración realista, de punta a punta, con informe |
| OSCP | Avanzado | La referencia del lado ofensivo; exigente |

> **No caigas en la trampa de las certificaciones:** sin práctica real no valen. Acompañan lo que aprendés; no lo reemplazan. Antes de pagar una, fijate si es la que piden en los avisos de trabajo que te interesan: los precios y los contenidos cambian, así que revisalos en el sitio oficial de cada una.

## 4. Construí tu prueba: portfolio y CV

Cuando no tenés experiencia laboral, lo que mostrás es trabajo.

- **GitHub activo:** tus scripts y herramientas, con un README que explique qué hacen.
- **Resoluciones escritas** (*write-ups*): documentá las máquinas y los casos que resolvés, en un blog o en un repositorio.
- **Perfil en las plataformas:** tu progreso a la vista.
- **Notas ordenadas:** un «segundo cerebro» en Obsidian, CherryTree o simples archivos de texto.
- **Contribuciones a proyectos abiertos:** una regla de detección, una corrección, una traducción. [Este mismo repositorio](../../CONTRIBUTING.md) acepta todas esas cosas.

### Cómo escribir una resolución que sirva

1. **Qué era:** la máquina o el caso, en dos líneas.
2. **Qué hiciste, en orden,** con los comandos y lo que devolvieron.
3. **Dónde te trabaste** y cómo saliste. Es la parte más útil para quien lee.
4. **Qué aprendiste.**
5. **Del lado defensivo:** cómo se habría detectado o evitado.

**Antes de publicar,** fijate las reglas de la plataforma (muchas no permiten publicar soluciones de máquinas activas) y que no se vea ningún dato tuyo: direcciones, nombres de equipo, usuarios.

## 5. No estudies en una cueva: comunidad

- **Los foros y servidores de Discord** de las plataformas y de las comunidades en español.
- **Eventos locales:** en Argentina, la **Ekoparty** y los encuentros de cada ciudad. Fijate qué hay cerca de donde vivís.
- **Seguí a referentes:** el campo cambia rápido.
- **Compartí:** enseñar es la forma más rápida de consolidar.

Preguntar bien también se aprende: contá qué querías lograr, qué probaste, qué esperabas y qué pasó. Así te contestan.

## 6. Hábitos para sostener el camino

1. **Constancia antes que intensidad:** una hora por día le gana a diez un domingo.
2. **Practicá en inglés:** casi todo el material bueno está en inglés. No hace falta hablarlo: hace falta leerlo.
3. **Documentá todo.**
4. **Abrazá la frustración:** estar trabado es el estado normal. Si no te trabás, no estás aprendiendo nada nuevo.
5. **Descansá:** el agotamiento en esta profesión es real. No hace falta saberlo todo, y nadie lo sabe.
6. **Ética siempre:** tu reputación es lo más valioso que tenés.

## 7. Un plan para los primeros tres meses

| Mes | Foco |
|---|---|
| **1** | Elegí una rama y una plataforma. Una hora por día. Cuatro resoluciones escritas |
| **2** | Un proyecto propio chico (una herramienta, un laboratorio, una regla) publicado en GitHub. Sumate a una comunidad |
| **3** | Una contribución a un proyecto abierto. Decidí si vas por una certificación y cuál |

Al final del tercer mes, miralo y ajustá: ¿la rama te gustó?, ¿qué te costó más?, ¿qué sigue?

## 8. Recursos para no parar nunca

- **TryHackMe, Hack The Box y PortSwigger Academy,** según tu rama.
- **CTFtime:** el calendario de competencias.
- **The Hacker News** y los boletines de seguridad: para estar al día.
- **s4vitar y Hack4u (en español):** rutas completas y comunidad.
- **roadmap.sh/cyber-security:** un mapa visual del campo.

## 9. Lista final del plan

Es el comienzo de tu autonomía. Apuntá a tener:

- [ ] Un perfil activo en al menos una plataforma de práctica.
- [ ] Una rama elegida, aunque sea tentativa.
- [ ] Un GitHub con tus scripts y herramientas.
- [ ] Al menos una resolución propia escrita.
- [ ] Claro qué certificación apunta a tu rama.
- [ ] Un lugar en al menos una comunidad de seguridad.
- [ ] Un sistema de notas al día.
- [ ] La ética incorporada: no se negocia, nunca.

## 10. Cierre

Si llegaste hasta acá, ya no sos alguien «que quiere meterse en ciberseguridad»: entendés las redes, vivís en Linux, programás tus herramientas, manejás los conceptos y conociste los dos lados. Esa es la base sólida que la mayoría se saltea.

*Fin del plan. Pero en seguridad el «fin» no existe: el campo cambia todas las semanas. Lo importante ya está hecho: los cimientos. El resto es seguir, con curiosidad y con ética. A romper (lo propio).* 🛡️

---

[← Fase 04b — Seguridad defensiva](../04b-defensiva/) · [Índice de la ruta](../)
