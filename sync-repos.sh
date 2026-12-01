#!/usr/bin/env bash
# Clona o actualiza todos los repositorios listados en repos.txt.
#
# - Si el directorio no existe, lo clona.
# - Si existe, hace `git pull --ff-only` (nunca crea merges ni pisa cambios locales).
#   Se salta los repositorios con cambios sin commitear.
# - Distingue los repositorios que han traído commits nuevos (con el rango y el número de
#   commits) de los que ya estaban al día; en pantalla solo se listan los que cambian.
# - Añade al .gitignore cualquier repositorio que todavía no esté.
# - Clona con el mismo protocolo (SSH o HTTPS) que el remoto `origin` del workspace, salvo que se
#   indique --ssh o --https. Las URL de repos.txt están en SSH; con HTTPS se convierten.
#   Los repositorios ya clonados se actualizan con su propio remoto, sea cual sea.
#
# Uso: ./sync-repos.sh [--clone-only] [--ssh | --https]

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MASTER="$ROOT/repos.txt"
GITIGNORE="$ROOT/.gitignore"
CLONE_ONLY=0
PROTOCOL=""
for arg in "$@"; do
  case "$arg" in
    --clone-only) CLONE_ONLY=1 ;;
    --ssh)        PROTOCOL=ssh ;;
    --https)      PROTOCOL=https ;;
    *) echo "Uso: $0 [--clone-only] [--ssh | --https]" >&2; exit 2 ;;
  esac
done
if [[ -z "$PROTOCOL" ]]; then
  case "$(git -C "$ROOT" remote get-url origin 2>/dev/null)" in
    https://*) PROTOCOL=https ;;
    *)         PROTOCOL=ssh ;;
  esac
fi

# Convierte git@host:ruta en https://host/ruta si se clona por HTTPS.
clone_url() {
  if [[ "$PROTOCOL" == https && "$1" =~ ^git@([^:]+):(.+)$ ]]; then
    echo "https://${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"
  else
    echo "$1"
  fi
}

cloned=() updated=() uptodate=() skipped=() failed=()

while read -r dir url _ || [[ -n "${dir:-}" ]]; do
  [[ -z "${dir:-}" || "$dir" == \#* ]] && continue
  path="$ROOT/$dir"

  if ! grep -qxF "$dir/" "$GITIGNORE" 2>/dev/null; then
    echo "$dir/" >> "$GITIGNORE"
    echo "[gitignore] añadido $dir/"
  fi

  if [[ ! -d "$path/.git" ]]; then
    if [[ -e "$path" ]]; then
      echo "[error] $dir existe pero no es un repositorio git"
      failed+=("$dir"); continue
    fi
    echo "[clone] $dir ($PROTOCOL)"
    if git clone -q -c core.longpaths=true "$(clone_url "$url")" "$path" </dev/null; then cloned+=("$dir"); else failed+=("$dir"); fi
    continue
  fi

  (( CLONE_ONLY )) && continue

  if [[ -n "$(git -C "$path" status --porcelain)" ]]; then
    echo "[skip] $dir tiene cambios sin commitear"
    skipped+=("$dir"); continue
  fi

  branch="$(git -C "$path" branch --show-current)"
  before="$(git -C "$path" rev-parse --short HEAD)"
  if ! git -C "$path" pull -q --ff-only </dev/null; then
    echo "[error] $dir ($branch): falló git pull"
    failed+=("$dir"); continue
  fi
  after="$(git -C "$path" rev-parse --short HEAD)"

  if [[ "$before" == "$after" ]]; then
    uptodate+=("$dir")
  else
    count="$(git -C "$path" rev-list --count "$before..$after")"
    summary="$dir ($branch): $before..$after, $count commit(s)"
    echo "[update] $summary"
    updated+=("$summary")
  fi
done < "$MASTER"

echo
echo "Clonados: ${#cloned[@]}  Actualizados: ${#updated[@]}  Al día: ${#uptodate[@]}  Saltados: ${#skipped[@]}  Fallidos: ${#failed[@]}"
(( ${#cloned[@]} ))  && printf '  clonado:     %s\n' "${cloned[@]}"
(( ${#updated[@]} )) && printf '  actualizado: %s\n' "${updated[@]}"
(( ${#skipped[@]} )) && printf '  saltado:     %s\n' "${skipped[@]}"
(( ${#failed[@]} ))  && printf '  fallido:     %s\n' "${failed[@]}"
(( ${#failed[@]} == 0 ))
