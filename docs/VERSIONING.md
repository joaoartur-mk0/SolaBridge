# Política de Versionamento e Releases — SolaBridge

O SolaBridge adota [Versionamento Semântico 2.0.0](https://semver.org/lang/pt-BR/spec/v2.0.0.html) (`MAJOR.MINOR.PATCH`) e registra todas as mudanças notáveis em [`CHANGELOG.md`](../CHANGELOG.md) seguindo [Mantenha um Changelog](https://keepachangelog.com/pt-BR/1.1.0/).

## Fonte única da verdade

O arquivo `VERSION` na raiz do repositório define a versão oficial do produto e deve estar sempre sincronizado com:

- `frontend/package.json` e `frontend/package-lock.json` (`version`)
- `CHANGELOG.md` (seção `## [X.Y.Z] - AAAA-MM-DD` e links de comparação no rodapé)

A consistência entre esses arquivos é validada automaticamente em todo Pull Request e push para `main`/`dev` pelo script `scripts/check-version.sh` na esteira de CI.

> Nota: a versão `1.0.0` declarada no atributo `#[OA\Info]` em `backend/app/Http/Controllers/Controller.php` identifica a versão do contrato OpenAPI `/api/v1`, independente da versão de release do produto.

## Estratégia de versões rumo à `1.0.0`

- **Histórico preservado:** tags publicadas (como `v0.1.0`) nunca são reescritas nem removidas.
- **Marcos `0.x.y` (pré-1.0):** cada entrega relevante avança o `MINOR` (`0.2.0`, `0.3.0`, ...) e correções pontuais avançam o `PATCH` (`0.2.1`).
- **Candidatas à `1.0.0`:** quando o escopo da `1.0.0` estiver fechado em fase de estabilização, usamos pré-releases SemVer (`1.0.0-rc.1`, `1.0.0-rc.2`).
- **Lançamento `1.0.0`:** marca a primeira versão estável de produção, a partir da qual quebras de contrato exigem incremento de `MAJOR`.

### Critérios de prontidão para `v1.0.0`

- Motor contábil (partidas dobradas, Balanço Patrimonial, DRE, Razão e Liquidez Corrente) coberto por testes automatizados em PostgreSQL 16.
- Isolamento multi-tenant auditado em todos os módulos e endpoints `/api/v1`.
- Fluxos comerciais e de estoque (compras, vendas, cancelamentos com estorno e custo médio ponderado) integrados ponta a ponta no backend e frontend.
- Ambiente de produção validado atrás do Traefik com um único `.env` na raiz (`docs/DEPLOY.md`), backups definidos e `APP_DEBUG=false`.
- Esteira de CI verde (testes, lint, SAST, auditorias de dependências e build das imagens Docker).

## Fluxo de corte de versão e tag

1. Durante o desenvolvimento, registre todas as mudanças em `CHANGELOG.md` na seção `## [Não publicado]`.
2. Quando for cortar uma nova versão (ex.: `0.3.0`), crie uma branch a partir da `main` atualizada e execute:

```bash
./scripts/bump-version.sh 0.3.0
```

3. Revise o `git diff`, faça o commit, abra o Pull Request para `main` e aguarde a CI passar.
4. Após o merge na `main`, crie e publique a tag anotada:

```bash
git checkout main && git pull --ff-only
git tag -a v0.3.0 -m "Release v0.3.0"
git push origin v0.3.0
```

5. O workflow `.github/workflows/release.yml` validará a tag contra `VERSION` e `CHANGELOG.md`, extrairá as notas da versão e criará automaticamente uma **Draft Release** no GitHub (marcada como *Pre-release* para versões `< 1.0.0` ou com sufixo `-alpha`/`-beta`/`-rc`). Revise o rascunho no GitHub e clique em **Publish release** quando desejar publicar.
