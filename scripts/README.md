# Scripts del repositorio

Utilidades para mantener el proyecto. No forman parte del toolkit.

## `revisar-datos-reales.py`

Busca datos de redes reales antes de que lleguen al repositorio: direcciones IP fuera de los rangos de documentación, direcciones físicas, correos, carpetas personales y nombres de equipo.

```bash
python3 scripts/revisar-datos-reales.py .
```

Termina con código 1 si encuentra algo, así que sirve como control antes de un commit y en la integración continua.

**Tu lista privada.** El script no puede saber cómo se llama tu red o tu empresa. Armá un archivo con esos nombres, uno por línea, **guardalo fuera del repositorio** y pasalo así:

```bash
python3 scripts/revisar-datos-reales.py . --privados ~/mis-datos-privados.txt
```

**Imágenes y otros binarios.** No se pueden leer como texto, así que el script los rechaza salvo que estén anotados en [`binarios-revisados.txt`](binarios-revisados.txt) con su suma SHA-256. Anotar uno quiere decir «lo abrí, lo miré y no muestra nada real»:

```bash
sha256sum ruta/al/archivo >> scripts/binarios-revisados.txt
```

Si el archivo cambia, la suma deja de coincidir y hay que volver a mirarlo.

Para permitir una línea puntual (por ejemplo, una dirección pública de un servicio conocido), agregale al final el comentario `revisar-datos: permitir`.

No reemplaza a un escáner de secretos. Usá los dos:

```bash
gitleaks dir . --redact
```

## `crear-issues.sh`

Crea en GitHub las etiquetas y los issues iniciales a partir de los borradores de [`.github/issues-iniciales/`](../.github/issues-iniciales/).

```bash
bash scripts/crear-issues.sh            # muestra lo que haría
bash scripts/crear-issues.sh --crear    # los crea
```

Se corre una sola vez, después de publicar el repositorio. Una vez creados los issues, la carpeta de borradores se puede borrar.
