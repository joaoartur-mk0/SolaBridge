#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

TAG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --tag)
      if [[ $# -lt 2 ]]; then
        echo "Erro: --tag exige um valor (ex.: --tag v0.2.0)." >&2
        exit 1
      fi
      TAG="$2"
      shift 2
      ;;
    -h|--help)
      echo "Uso: $0 [--tag vX.Y.Z]"
      exit 0
      ;;
    *)
      echo "Argumento desconhecido: $1" >&2
      exit 1
      ;;
  esac
done

if [[ ! -f VERSION ]]; then
  echo "Erro: arquivo VERSION não encontrado na raiz do repositório." >&2
  exit 1
fi

VERSION="$(tr -d '[:space:]' < VERSION)"
SEMVER_REGEX='^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$'

if [[ ! "$VERSION" =~ $SEMVER_REGEX ]]; then
  echo "Erro: VERSION ('$VERSION') não segue SemVer 2.0.0 (ex.: 0.2.0 ou 1.0.0-rc.1)." >&2
  exit 1
fi

if [[ -n "$TAG" ]]; then
  if [[ "$TAG" != v* ]]; then
    echo "Erro: tag ('$TAG') deve começar com o prefixo 'v'." >&2
    exit 1
  fi
  TAG_VERSION="${TAG#v}"
  if [[ "$TAG_VERSION" != "$VERSION" ]]; then
    echo "Erro: tag '$TAG' diverge do arquivo VERSION ('$VERSION')." >&2
    exit 1
  fi
fi

PKG_VERSION="$(node -p "require('./frontend/package.json').version")"
if [[ "$PKG_VERSION" != "$VERSION" ]]; then
  echo "Erro: frontend/package.json ('$PKG_VERSION') diverge de VERSION ('$VERSION')." >&2
  exit 1
fi

if [[ -f frontend/package-lock.json ]]; then
  LOCK_VERSION="$(node -p "require('./frontend/package-lock.json').version")"
  LOCK_ROOT_PKG_VERSION="$(node -p "(require('./frontend/package-lock.json').packages?.['']?.version) || ''")"
  if [[ "$LOCK_VERSION" != "$VERSION" || ( -n "$LOCK_ROOT_PKG_VERSION" && "$LOCK_ROOT_PKG_VERSION" != "$VERSION" ) ]]; then
    echo "Erro: frontend/package-lock.json ('$LOCK_VERSION') diverge de VERSION ('$VERSION')." >&2
    exit 1
  fi
fi

if [[ ! -f CHANGELOG.md ]]; then
  echo "Erro: CHANGELOG.md não encontrado na raiz do repositório." >&2
  exit 1
fi

if ! grep -q '^## \[Não publicado\]$' CHANGELOG.md; then
  echo "Erro: CHANGELOG.md não contém a seção '## [Não publicado]'." >&2
  exit 1
fi

ESCAPED_VERSION="${VERSION//./\\.}"
if ! grep -Eq "^## \[${ESCAPED_VERSION}\] - [0-9]{4}-[0-9]{2}-[0-9]{2}$" CHANGELOG.md; then
  echo "Erro: CHANGELOG.md não contém a seção '## [${VERSION}] - AAAA-MM-DD'." >&2
  exit 1
fi

if ! grep -Eq "^\[Não publicado\]: .*/compare/v${ESCAPED_VERSION}\.\.\.HEAD$" CHANGELOG.md; then
  echo "Erro: link '[Não publicado]' em CHANGELOG.md deve comparar a partir de v${VERSION}...HEAD." >&2
  exit 1
fi

if ! grep -Eq "^\[${ESCAPED_VERSION}\]: https://" CHANGELOG.md; then
  echo "Erro: CHANGELOG.md não contém o link de referência '[${VERSION}]:'." >&2
  exit 1
fi

echo "Versão consistente: v${VERSION} (VERSION, frontend/package.json, package-lock.json e CHANGELOG.md)"
