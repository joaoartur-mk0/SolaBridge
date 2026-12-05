# AGENTS.md — SolaBridge

ERP web multi-tenant de gestão contábil e financeira para MEIs, profissionais autônomos, pequenas empresas e contadores, centrado em contabilidade por partidas dobradas (plano de contas, lançamentos, Balanço Patrimonial, DRE, Razão e Liquidez Corrente), cadastros comerciais, compras/vendas com movimentação de estoque, conciliação Open Finance (Pluggy) e assistente de NFS-e. A stack principal combina **PHP 8.4 + Laravel 13** (Sanctum, L5-Swagger, PostgreSQL 16) em `backend/` e **React 19 + TypeScript + Vite 8 + Tailwind CSS 4** em `frontend/`. Em desenvolvimento roda via Docker Compose (`docker-compose.yml` na raiz, frontend em `:5173` e API em `:8000`) e em produção em VPS via `docker-compose.prod.yml` na raiz atrás de Traefik em `https://bridge.solasoftware.com.br` (`/` -> SPA, `/api` -> Laravel/PHP-FPM), ambos lendo um único `.env` na raiz.

Documentos de referência (fonte da verdade em caso de divergência):
- `docs/SolaBridge_Software_Engineering_Documentation.md` — visão arquitetural, requisitos do motor contábil, isolamento multi-tenant e fluxo de QA
- `docs/DEPLOY.md` — configuração de ambiente com `.env` único na raiz e deploy local/produção
- `docs/VERSIONING.md` — política SemVer, corte de tags e GitHub Releases rumo à `1.0.0`
- `docs/MODULO_ESTOQUE.md` — especificação, convenções da API e plano do módulo de estoque (backend e frontend)
- `docs/Modelagem.pdf` e `docs/ModeloBancoGuaraniFianças.sql` — modelagem relacional de referência
- `backend/routes/api.php` (e Swagger gerado via `php artisan l5-swagger:generate`) — contratos de API `/api/v1` e autenticação Sanctum
- `VERSION` e `CHANGELOG.md` — versão atual (`0.2.0`) e histórico de mudanças

Se este arquivo e os documentos divergirem, pare e pergunte qual vale.

## 1. Fluxo de trabalho

Siga as etapas na ordem. Tarefas triviais (correções de digitação, ajustes pontuais de texto ou dúvidas) dispensam plano e consulta a MCPs.

### Etapa 0 — Contexto do projeto (sob demanda)

- **mempalace:** consulte apenas ao iniciar uma nova feature, decisão arquitetural ou quando precisar de histórico de decisões passadas.
- **graphify:** consulte apenas para entender impacto transversal, refatorações amplas ou módulos desconhecidos (`graphify-out/GRAPH_REPORT.md` e `graphify query`). Para edições pontuais em arquivos conhecidos, use busca nativa (`grep`/`glob`).
- Se `mempalace` ou `graphify` não estiverem inicializados quando forem necessários, inicialize no diretório do projeto e garanta que seus arquivos fiquem no `.gitignore` (`graphify-out` já está ignorado). Se não estiverem instalados, avise e siga sem instalar nada sem aprovação.

### Etapa 1 — Plano em fases e aprovação

Antes de escrever código, migrations ou mudar contratos, apresente um plano e **aguarde aprovação explícita** (não execute no mesmo turno). O plano deve conter:
- **Objetivo:** resumo em uma frase e referência à tarefa/roadmap, se houver.
- **Contexto relevante:** o que os docs, `mempalace` ou `graphify` apontaram.
- **Fases:** fases pequenas e revisáveis isoladamente, com arquivos/tabelas tocados, o que muda, como será validado e o que fica de fora.
- **Testes:** testes novos ou alterados (incluindo testes de regras críticas).
- **Bibliotecas:** quais APIs novas ou duvidosas serão consultadas no `context7`.
- **Riscos e dúvidas:** pontos ambíguos na especificação.

Se durante a execução o plano precisar mudar de forma relevante, pare e peça nova aprovação.

### Etapa 2 — Documentação das bibliotecas (sob demanda)

- Siga primeiro os padrões já estabelecidos no próprio repositório.
- Consulte o MCP **context7** (na versão declarada em `backend/composer.json` e `frontend/package.json`) apenas quando for usar uma API nova no projeto, recurso específico de versão ou quando houver dúvida real/erro de compilação.
- Se o `context7` estiver indisponível, consulte a documentação local da linguagem/dependência e avise no resumo. Nunca invente uma API.

### Etapa 3 — Implementação

- Implemente uma fase por vez, na ordem aprovada, mantendo o escopo estrito (não refatore o que não foi pedido).
- Ao fim de cada fase, rode a verificação local correspondente (`cd backend && composer test && ./vendor/bin/pint --test` para backend; `cd frontend && npm run lint && npm run build` para frontend). Só avance se passar.
- Para regras contábeis críticas (partidas dobradas, saldo líquido da DRE, equação do Balanço Patrimonial, Liquidez Corrente, custo médio ponderado, estornos e isolamento multi-tenant), adote testes dedicados em `backend/tests/Feature/` usando `RefreshDatabase` e o trait `Tests\Concerns\CriaTenants` (SQLite em memória conforme `backend/phpunit.xml`).

### Etapa 4 — Revisão com `/code-review`

Ao concluir a feature:
- Rode `/code-review` sobre a mudança. Reserve `/code-review high` para mudanças que toquem autenticação Sanctum, autorização (`Gate::define('admin')` e rate limiting), isolamento multi-tenant (`TenantScope` e `ValidaDoTenant`), motor contábil (partidas dobradas, DRE, Balanço, estornos), migrations críticas ou configurações de produção (`docker-compose.prod.yml`, `infra/`).
- Corrija todos os problemas de correção e segurança apontados. Se discordar de algum, explique o motivo e peça decisão.
- Rode a verificação local novamente. Só rode uma segunda revisão se a correção alterar lógica sensível; caso contrário, siga para o commit.
- Sugestões de estilo ou simplificação: aplique as claramente melhores e liste as ignoradas no resumo com o motivo.

### Etapa 5 — Commit

- Um commit por feature (ou por fase coerente do plano), somente após revisão e verificação.
- Formato:
```text
<tipo>(<escopo>): <resumo no imperativo, em português, até 72 caracteres>

<o que foi feito e por quê, no contexto do projeto, em 2 a 5 linhas>
```
- Tipos: `feat`, `fix`, `refactor`, `test`, `docs`, `build`, `chore`.
- **Sem nenhuma referência a IA:** proibido `Co-Authored-By` de ferramentas, `"Generated with ..."`, emojis ou menções a assistentes em commits, PRs, comentários ou docs.
- Autor: `joaoartur-mk0` ou o usuário git já configurado localmente pelo colaborador (não altere a configuração global do git).
- Nunca faça commit direto na `main`, nunca reescreva histórico já enviado e confira com `git diff --staged` que não há segredos, binários ou saídas locais (`graphify-out/`, dados do `mempalace`, `business/`, `inpi/`).

### Etapa 6 — Push e acompanhamento de CI

- Após qualquer `git push`, acompanhe a esteira em uma única chamada bloqueante (`gh run watch --exit-status` ou `gh pr checks --watch`), quando houver workflow configurado. Nunca faça polling em múltiplos turnos.
- Se falhar, leia **apenas** o log do passo que quebrou (`gh run view <run-id> --log-failed | tail -n 150`), sem carregar o log inteiro do workflow.
- Corrija a causa raiz, valide localmente, faça um novo commit (sem `amend`/force-push em histórico enviado), envie novamente e valide a nova execução.
- Limite de até **2 tentativas automáticas** por push. Se continuar falhando (ou for erro de infraestrutura/flaky), pare e reporte o diagnóstico.
- Se o `gh` não estiver disponível ou autenticado (ou se não houver workflow de CI configurado no repositório), avise no resumo e não tente contornar via scraping.

### Etapa 7 — Memória e documentação

- Atualize `docs/` e `CHANGELOG.md` (em `## [Não publicado]`) no mesmo commit quando o comportamento mudar.
- Depois do commit, registre decisões relevantes no `mempalace` e rode `/graphify .` apenas quando a mudança alterar a estrutura de pacotes ou dependências.

## 2. Regras de domínio (inegociáveis)

- **R1 — Isolamento estrito multi-tenant:** todo dado de negócio pertence a um `tenant_id`, obtido exclusivamente de `auth()->user()->tenant_id` (nunca aceito do payload da requisição). Models devem aplicar `App\Models\Scopes\TenantScope` e toda validação de existência em `FormRequest` deve usar `$this->existeNoTenant('tabela')` (`App\Http\Requests\Concerns\ValidaDoTenant`), nunca `exists:tabela,id` puro.
- **R2 — Integridade contábil (Partidas Dobradas e Equação Fundamental):** todo lançamento exige no mínimo 2 partidas (`D` e `C`) em `DB::transaction`, com `Σ Débitos = Σ Créditos` (validado em `StoreLancamentoRequest`), mantendo **Ativo = Passivo + PL** permanentemente. Cancelamentos de compras/vendas geram lançamentos e movimentações de estorno; relatórios (DRE, Balanço, Liquidez) operam sempre sobre saldos líquidos.
- **R3 — Autenticação, autorização e contrato HTTP da API:** rotas privadas ficam sob `/api/v1` com `auth:sanctum` (Bearer token, sem CSRF); operações sensíveis (criar usuários, apagar compras/vendas) exigem `can:admin` (`admin`/`superadmin`); endpoints públicos de login e cadastro de tenant mantêm rate limiting (`throttle:login`, `throttle:cadastro-tenant`). Respostas usam `App\Traits\ApiResponse` (`{ success, message, data/errors }`) e preservam o status HTTP correto (`401`, `403`, `404`, `409`, `422`, `429`), sem converter erros esperados em `500`.
- **R4 — Proteção de segredos e produção:** nunca expor segredos, credenciais de banco, tokens Sanctum/Pluggy ou `.env*` em logs, respostas, banco ou Git. Em produção (`docker-compose.prod.yml`), manter `APP_DEBUG=false`, `TELESCOPE_ENABLED=false` e o banco restrito à rede interna.
- **R5 — Migrations e contratos estáveis:** nunca editar uma migration já aplicada em `backend/database/migrations/`; preservar o contrato `snake_case` da API desembrulhado por `frontend/src/services/apiClient.ts` e mapeado para `camelCase` nos `frontend/src/services/*Service.ts`.

Se uma tarefa parecer exigir quebrar qualquer regra acima, pare e pergunte.

## 3. Ambiente e segurança

- Desenvolvimento nunca acessa ambientes ou credenciais de produção (`bridge.solasoftware.com.br` / VPS).
- Não leia, imprima, copie nem indexe: `.env*` (`.env`, `backend/.env*`, `frontend/.env*`, `infra/.env*`), `secrets*`, chaves privadas, dumps de banco, arquivos de credenciais nem documentos internos em `business/` e `inpi/`.
- Não execute comandos de deploy (`docker-compose.prod.yml`) ou rollback sem pedido explícito.
- Não instale dependências novas (`composer require` / `npm install <pacote>`) sem aprovação prévia no plano.
- Fixtures e dados de teste devem ser sempre anonimizados (usar `Tests\Concerns\CriaTenants` no backend e dados fictícios em `frontend/src/mocks/`).

## 4. Comandos

| Comando | Uso |
| --- | --- |
| `cd backend && composer test && ./vendor/bin/pint --test` | verificação obrigatória do backend: testes PHPUnit e checagem de formatação Pint |
| `cd frontend && npm run lint && npm run build` | verificação obrigatória do frontend: ESLint, checagem TypeScript (`tsc -b`) e build Vite |
| `cd backend && php artisan test` | suíte de testes unitários e de feature (SQLite em memória via `backend/phpunit.xml`) |
| `cd backend && ./vendor/bin/pint` | formatação automática de código PHP (Laravel Pint) |
| `cd backend && php artisan l5-swagger:generate` | regenera a documentação OpenAPI/Swagger a partir dos atributos `#[OA\...]` |
| `cd frontend && npm run dev` | inicia servidor de desenvolvimento Vite (porta `5173`) |
| `docker compose up --build` | sobe ambiente local completo (PostgreSQL 16, backend `:8000`, frontend `:5173`) lendo o `.env` da raiz |

## 5. Onde fica cada coisa

- `backend/routes/` — definição de rotas (`api.php` com prefixo `/v1`, `web.php`, `console.php`)
- `backend/bootstrap/app.php` — configuração de middlewares (`trustProxies`) e renderização padronizada de exceções JSON da API
- `backend/app/Http/Controllers/` e `backend/app/Http/Requests/` — controllers REST (com atributos OpenAPI), FormRequests e trait `ValidaDoTenant`
- `backend/app/Services/` — motor contábil e regras de negócio (`LancamentoService`, `RelatorioService`, `PlanoDeContasService`, `CompraService`, `VendaService`, `TenantService`, etc.)
- `backend/app/Models/` e `backend/app/Models/Scopes/` — entidades Eloquent e `TenantScope` global
- `backend/app/Traits/ApiResponse.php` — envelope padrão JSON (`success`, `message`, `data`/`errors`)
- `backend/database/` — `migrations/`, `seeders/` (`DatabaseSeeder` idempotente para ambiente local) e `factories/`
- `backend/tests/` — testes `Feature/` (isolamento de tenant, autorização, DRE, erros da API), `Unit/` e `Concerns/CriaTenants.php`
- `frontend/src/pages/` — telas da SPA (Dashboard, Auth, Accounts, Ledger, Compras, Vendas, Customers, Services, Invoices, Reports, Settings)
- `frontend/src/services/` — cliente HTTP (`apiClient.ts`) e serviços por módulo (`snake_case` -> `camelCase`)
- `frontend/src/components/`, `frontend/src/contexts/`, `frontend/src/types/`, `frontend/src/utils/` — componentes UI/layout, `AuthContext`, tipagens TypeScript e utilitários (DANFSE, razão)
- `frontend/src/mocks/` — dados simulados para fluxos ainda sem integração completa no backend (ex.: preview/assistente de NFS-e)
- `docker-compose.yml`, `docker-compose.prod.yml` e `.env.example` — orquestração Docker (local e produção) e template único de variáveis na raiz
- `infra/` — Dockerfiles (local/prod) e configs Nginx
- `docs/` — documentação de engenharia (`SolaBridge_Software_Engineering_Documentation.md`), guia de deploy (`DEPLOY.md`), especificação do módulo de estoque (`MODULO_ESTOQUE.md`) e modelagem de banco

## 6. Convenções de código e testes

- **Idioma:** documentação, commits, logs, mensagens da API e interface ao usuário em português; identificadores e comentários de código seguem o padrão do módulo (domínio contábil/fiscal em português no backend como `Lancamento`, `Partida`, `RelatorioService`; camada de UI, tipos e serviços do frontend em inglês ou espelhando o módulo, convertendo `snake_case` do backend para `camelCase` no frontend).
- **Logs e erros:** logs estruturados via `Log::error` em `stderr` (sem dados sensíveis, senhas, tokens ou payloads completos); erros da API sempre com contexto claro e status HTTP apropriado (`ApiResponse` / exceções HTTP).
- **Código gerado:** nunca edite arquivos gerados à mão (`backend/storage/api-docs/*`, `frontend/dist/*`); altere os atributos `#[OA\...]` ou fontes e rode `php artisan l5-swagger:generate` / `npm run build`.
- **Banco:** nunca edite uma migration já aplicada; crie uma nova em `backend/database/migrations/`.
- **Testes:** toda regra crítica deve ter teste dedicado; nunca enfraqueça ou pule um teste para fazê-lo passar. Se algo não puder ser verificado no ambiente, informe explicitamente no resumo.

## 7. Quando parar e perguntar

- A especificação é ambígua ou não cobre o caso.
- Alguma regra de domínio parece impedir a tarefa.
- O plano aprovado precisa mudar de forma relevante.
- `/code-review` aponta algo com que você não concorda.
- A CI falha após 2 tentativas automáticas ou por erro de infraestrutura.

## 8. Definição de pronto

- Plano aprovado e seguido.
- Contexto e bibliotecas consultados quando aplicável (`mempalace`, `graphify`, `context7`).
- Testes novos/ajustados e verificação local (`composer test` + `./vendor/bin/pint --test` no backend; `npm run lint` + `npm run build` no frontend) verdes.
- `/code-review` sem problemas pendentes.
- `docs/` e `CHANGELOG.md` (em `## [Não publicado]`) atualizados, se aplicável.
- Commit no padrão da etapa 5, sem referências a IA.
- CI verde após o push (etapa 6), quando houver workflow configurado.
- `mempalace` e `graphify` atualizados quando houver decisões relevantes ou mudança estrutural.
