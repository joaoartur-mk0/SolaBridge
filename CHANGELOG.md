# Changelog

Todas as mudanças notáveis deste projeto são documentadas neste arquivo.

O formato é baseado em [Mantenha um Changelog](https://keepachangelog.com/pt-BR/1.1.0/),
e este projeto adere ao [Versionamento Semântico](https://semver.org/lang/pt-BR/spec/v2.0.0.html).

## [Não publicado]

## [0.2.0] - 2026-12-05

### Adicionado

- Selo "SolaSoftware · Soli Deo Gloria" no menu lateral e na tela de login.
- Ícone para a tela inicial do celular (apple-touch-icon).
- Arquivo `.env.example` único na raiz do projeto e guia de ambiente/deploy em `docs/DEPLOY.md`.
- Esteira de CI no GitHub Actions (`.github/workflows/ci.yml`) com testes em PostgreSQL 16, validação de frontend, Laravel Pint, SAST com OpenGrep, auditoria de dependências e build das imagens Docker.
- Governança de versionamento SemVer (`scripts/check-version.sh`, `scripts/bump-version.sh`, `scripts/extract-changelog.sh`, `docs/VERSIONING.md`), verificação de versão na CI e workflow de Draft Release por tag (`.github/workflows/release.yml`).

### Modificado

- O ícone da aba do navegador deixou de ser o raio roxo padrão do Vite e passou a ser a ponte em treliça do logo da SolaBridge.
- A aba do navegador agora mostra o título "SolaBridge", em vez de "solabridge".
- Os arquivos `docker-compose.yml` (local) e `docker-compose.prod.yml` (produção) foram movidos para a raiz do projeto, passando a ler um único `.env` na raiz com validação obrigatória de segredos em produção e parametrização de domínio/Traefik.
- Requisito mínimo do backend atualizado para PHP 8.4 (`backend/composer.json`) com dependências atualizadas para auditoria limpa.

### Corrigido

- A DRE passou a usar o saldo líquido das contas.
- Erros da API deixaram de virar todos "erro 500": cada um volta com o status certo.
- O ambiente local com Docker Compose voltou a subir.
- Origem padrão de CORS atualizada para HTTPS (`https://bridge.solasoftware.com.br`) e credenciais Pluggy migradas para `config/services.php` (compatível com `config:cache`).

### Segurança

- Ações sensíveis passaram a exigir papel de administrador, e o login passou a ter limite de tentativas.
- As validações de cadastro só aceitam registros do próprio tenant, sem enxergar dados de outras empresas.
- As imagens Docker de produção foram endurecidas.
- Removido `frontend/.env` do controle de versão e reforçado o `.gitignore` da raiz para bloquear `.env` e `.env.*`.

## [0.1.0] - 2026-09-17

### Adicionado

- Versão base. Contabilidade por partidas dobradas, com plano de contas, lançamentos, Balanço Patrimonial, DRE, Razão e Liquidez Corrente.
- Cadastro de clientes, fornecedores, produtos e serviços. Compras e vendas lançam direto na contabilidade.
- Conciliação bancária por Open Finance (Pluggy) e dashboard financeiro.
- Assistente de emissão de NFS-e no frontend (a transmissão ainda depende da API nacional) e contas a pagar e a receber no backend.

[Não publicado]: https://github.com/joaoartur-mk0/SolaBridge/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/joaoartur-mk0/SolaBridge/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/joaoartur-mk0/SolaBridge/releases/tag/v0.1.0
