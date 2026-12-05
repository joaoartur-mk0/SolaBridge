#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ $# -ne 1 ]]; then
  echo "Uso: $0 <versao>" >&2
  exit 1
fi

VERSION="${1#v}"

if [[ ! -f CHANGELOG.md ]]; then
  echo "Erro: CHANGELOG.md não encontrado." >&2
  exit 1
fi

NOTES="$(awk -v ver="$VERSION" '
  BEGIN { in_section = 0 }
  /^## \[/ {
    if (in_section) {
      exit
    }
    if (index($0, "## [" ver "]") == 1) {
      in_section = 1
      next
    }
  }
  /^\[.*\]: https?:\/\// {
    if (in_section) {
      exit
    }
  }
  in_section { print }
' CHANGELOG.md)"

TRIMMED="$(printf '%s' "$NOTES" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
if [[ -z "$TRIMMED" ]]; then
  echo "Erro: seção '## [${VERSION}]' não encontrada ou vazia em CHANGELOG.md." >&2
  exit 1
fi

printf '%s\n' "$NOTES" | sed -e '/./,$!d' -e ':a' -e '/^\n*$/{$d;N;ba' -e '}'
