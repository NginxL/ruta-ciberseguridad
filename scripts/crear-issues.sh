#!/usr/bin/env bash
# =============================================================================
#  Crea en GitHub las etiquetas y los issues iniciales del proyecto.
#
#    bash scripts/crear-issues.sh              muestra lo que haría, sin crear nada
#    bash scripts/crear-issues.sh --crear      los crea en el repositorio actual
#
#  Lee los borradores de .github/issues-iniciales/*.md. Cada uno empieza con:
#      título: <título del issue>
#      etiquetas: <etiqueta>, <etiqueta>
#      ---
#      <cuerpo en Markdown>
#
#  Necesita la CLI de GitHub (gh) con sesión iniciada, y correrse dentro del
#  repositorio ya publicado. Corrélo una sola vez: no detecta duplicados.
# =============================================================================
set -euo pipefail

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BORRADORES="$RAIZ/.github/issues-iniciales"
CREAR=0
case "${1:-}" in
  --crear) CREAR=1 ;;
  -h|--help) sed -n '2,16p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
  "") ;;
  *) echo "Opción desconocida: $1 (probá con --help)"; exit 2 ;;
esac

# etiqueta|color|descripción
ETIQUETAS=(
  "good first issue|7057ff|Buena para una primera contribución"
  "help wanted|008672|Se busca ayuda"
  "detecciones|d93f0b|Reglas de Suricata, Sigma o auditd"
  "runbooks|0e8a16|Procedimientos paso a paso"
  "threat-hunting|5319e7|Cacerías"
  "labs|fbca04|Laboratorios de práctica"
  "herramientas|1d76db|Comandos bt-*"
  "kali|000000|Provisioning y endurecimiento"
  "fases|c5def5|Contenido de la ruta de aprendizaje"
  "traducción|bfdadc|Traducciones a otros idiomas"
  "documentación|0075ca|Mejoras a la documentación"
)

campo() {  # campo <nombre> <archivo>: valor de una línea del encabezado
  sed -n "1,/^---\$/{s/^$1:[[:space:]]*//p}" "$2" | head -1
}

if [[ $CREAR -eq 1 ]]; then
  command -v gh >/dev/null || { echo "Falta la CLI de GitHub (gh)."; exit 1; }
  gh repo view --json nameWithOwner -q .nameWithOwner >/dev/null \
    || { echo "No estoy dentro de un repositorio publicado en GitHub."; exit 1; }
  echo "Repositorio: $(gh repo view --json nameWithOwner -q .nameWithOwner)"
  for e in "${ETIQUETAS[@]}"; do
    IFS='|' read -r nombre color descripcion <<< "$e"
    gh label create "$nombre" --color "$color" --description "$descripcion" --force
  done
fi

n=0
for f in "$BORRADORES"/*.md; do
  titulo="$(campo 'título' "$f")"
  etiquetas="$(campo 'etiquetas' "$f")"
  [[ -n $titulo && -n $etiquetas ]] || { echo "Encabezado incompleto en $f"; exit 1; }
  n=$((n + 1))
  if [[ $CREAR -eq 1 ]]; then
    args=()
    IFS=',' read -ra lista <<< "$etiquetas"
    for l in "${lista[@]}"; do
      l="${l#"${l%%[![:space:]]*}"}"; l="${l%"${l##*[![:space:]]}"}"
      args+=(--label "$l")
    done
    sed '1,/^---$/d' "$f" | gh issue create --title "$titulo" --body-file - "${args[@]}"
  else
    printf '%2d. %s\n      [%s]\n' "$n" "$titulo" "$etiquetas"
  fi
done

if [[ $CREAR -eq 1 ]]; then echo "$n issues creados."
else echo; echo "$n issues listos. Para crearlos: bash scripts/crear-issues.sh --crear"; fi
