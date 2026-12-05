#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ $# -ne 1 || "$1" == "-h" || "$1" == "--help" ]]; then
  echo "Uso: $0 <nova-versao>  (ex.: $0 0.2.0 ou $0 1.0.0-rc.1)" >&2
  exit 1
fi

NEW_VERSION="${1#v}"
SEMVER_REGEX='^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$'

if [[ ! "$NEW_VERSION" =~ $SEMVER_REGEX ]]; then
  echo "Erro: versão inválida '$NEW_VERSION'. Use SemVer 2.0.0 (ex.: 0.2.0 ou 1.0.0-rc.1)." >&2
  exit 1
fi

if [[ ! -f VERSION ]]; then
  echo "Erro: arquivo VERSION não encontrado na raiz." >&2
  exit 1
fi

OLD_VERSION="$(tr -d '[:space:]' < VERSION)"

if [[ "$NEW_VERSION" == "$OLD_VERSION" ]]; then
  echo "Erro: a nova versão ($NEW_VERSION) é igual à versão atual." >&2
  exit 1
fi

if git rev-parse "refs/tags/v${NEW_VERSION}" >/dev/null 2>&1; then
  echo "Erro: a tag v${NEW_VERSION} já existe no repositório." >&2
  exit 1
fi

ESCAPED_NEW="${NEW_VERSION//./\\.}"
if grep -Eq "^## \[${ESCAPED_NEW}\]" CHANGELOG.md; then
  echo "Erro: a seção '## [${NEW_VERSION}]' já existe em CHANGELOG.md." >&2
  exit 1
fi

OLD_MAJOR="${OLD_VERSION%%.*}"
NEW_MAJOR="${NEW_VERSION%%.*}"
if (( OLD_MAJOR >= 1 && NEW_MAJOR < 1 )); then
  echo "Erro: não é permitido retroceder de v${OLD_VERSION} para uma versão pré-1.0 (v${NEW_VERSION})." >&2
  exit 1
fi

UNRELEASED_BODY="$(awk '
  BEGIN { in_section = 0 }
  /^## \[Não publicado\]$/ { in_section = 1; next }
  /^## \[/ { if (in_section) exit }
  /^\[.*\]: https?:\/\// { if (in_section) exit }
  in_section { print }
' CHANGELOG.md)"

if [[ -z "$(printf '%s' "$UNRELEASED_BODY" | tr -d '[:space:]')" ]]; then
  echo "Erro: a seção '## [Não publicado]' em CHANGELOG.md está vazia. Documente as mudanças antes de cortar a versão." >&2
  exit 1
fi

RELEASE_DATE="$(date -u +%Y-%m-%d)"

printf '%s\n' "$NEW_VERSION" > VERSION

node -e '
const fs = require("fs");
const newVersion = process.argv[1];

for (const file of ["frontend/package.json", "frontend/package-lock.json"]) {
  if (!fs.existsSync(file)) continue;
  const data = JSON.parse(fs.readFileSync(file, "utf8"));
  data.version = newVersion;
  if (data.packages && data.packages[""]) {
    data.packages[""].version = newVersion;
  }
  fs.writeFileSync(file, JSON.stringify(data, null, 2) + "\n");
}
' "$NEW_VERSION"

node -e '
const fs = require("fs");
const oldVersion = process.argv[1];
const newVersion = process.argv[2];
const releaseDate = process.argv[3];

let content = fs.readFileSync("CHANGELOG.md", "utf8");
const unreleasedHeader = "## [Não publicado]";
const idx = content.indexOf(unreleasedHeader);
if (idx === -1) {
  console.error("Erro: cabeçalho ## [Não publicado] não encontrado em CHANGELOG.md.");
  process.exit(1);
}

content =
  content.slice(0, idx + unreleasedHeader.length) +
  `\n\n## [${newVersion}] - ${releaseDate}` +
  content.slice(idx + unreleasedHeader.length);

const repoCompareRegex = /^(\[Não publicado\]:\s+https:\/\/github\.com\/[^/]+\/[^/]+\/compare\/)v[0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.-]+)?\.\.\.HEAD$/m;
const match = content.match(repoCompareRegex);
if (!match) {
  console.error("Erro: link [Não publicado] não encontrado no rodapé de CHANGELOG.md.");
  process.exit(1);
}

const baseCompareUrl = match[1].replace(/^\[Não publicado\]:\s+/, "");
const replacement =
  `[Não publicado]: ${baseCompareUrl}v${newVersion}...HEAD\n` +
  `[${newVersion}]: ${baseCompareUrl}v${oldVersion}...v${newVersion}`;

content = content.replace(repoCompareRegex, replacement);
fs.writeFileSync("CHANGELOG.md", content);
' "$OLD_VERSION" "$NEW_VERSION" "$RELEASE_DATE"

for doc in AGENTS.md CLAUDE.md GEMINI.md; do
  if [[ -f "$doc" ]]; then
    node -e '
      const fs = require("fs");
      const [file, oldVer, newVer] = process.argv.slice(1);
      const raw = fs.readFileSync(file, "utf8");
      const updated = raw.replace(`versão atual (\`${oldVer}\`)`, `versão atual (\`${newVer}\`)`);
      fs.writeFileSync(file, updated);
    ' "$doc" "$OLD_VERSION" "$NEW_VERSION"
  fi
done

./scripts/check-version.sh

cat <<EOF

Versão atualizada de ${OLD_VERSION} para ${NEW_VERSION} (${RELEASE_DATE}).

Próximos passos:
  1. Revise o diff: git diff VERSION CHANGELOG.md frontend/package.json frontend/package-lock.json
  2. Faça commit na branch de release e abra PR para main.
  3. Após o merge na main, crie e publique a tag anotada:
       git checkout main && git pull --ff-only
       git tag -a v${NEW_VERSION} -m "Release v${NEW_VERSION}"
       git push origin v${NEW_VERSION}
  4. Revise e publique a Draft Release gerada no GitHub.
EOF
