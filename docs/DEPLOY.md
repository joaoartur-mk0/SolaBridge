# Guia de Ambiente e Deploy — SolaBridge

Todo o projeto utiliza um **único arquivo `.env` na raiz do repositório**, criado a partir do template `.env.example`, e dois arquivos Docker Compose na raiz:

- `docker-compose.yml` — desenvolvimento local (hot-reload do Vite e PHP-FPM montando `backend/`).
- `docker-compose.prod.yml` — produção em VPS atrás do proxy reverso Traefik.

Os Dockerfiles e as configurações do Nginx ficam em `infra/`.

---

## 1. Desenvolvimento local

```bash
cp .env.example .env
docker compose up --build
```

- Frontend (Vite): `http://localhost:5173` (ajustável via `FRONTEND_PORT`)
- API (Laravel): `http://localhost:8000/api/v1` (ajustável via `BACKEND_PORT`)

No ambiente local, o `docker-compose.yml` fornece fallbacks seguros de desenvolvimento caso `APP_KEY` ou `DB_PASSWORD` fiquem vazios no `.env`, além de configurar automaticamente `APP_URL`, `CORS_ALLOWED_ORIGINS` e `VITE_API_BASE_URL` para `localhost`.

Ao rodar comandos fora do Docker (`php artisan ...` em `backend/` ou `npm run dev` em `frontend/`), tanto o Laravel quanto o Vite leem automaticamente o `.env` único da raiz.

---

## 2. Deploy em produção (VPS com Traefik)

### Pré-requisitos
- Docker e Docker Compose v2+ instalados na VPS.
- Traefik em execução conectado à rede externa configurada em `TRAEFIK_PUBLIC_NETWORK` (padrão: `public`, criada via `docker network create public`).

### Passos

1. Crie o arquivo `.env` na raiz a partir do template:

```bash
cp .env.example .env
```

2. Gere uma `APP_KEY` criptograficamente forte (32 bytes em base64):

```bash
echo "base64:$(openssl rand -base64 32)"
```

3. Edite o `.env` na raiz preenchendo **obrigatoriamente**:
   - `APP_KEY` — chave gerada no passo anterior.
   - `DB_DATABASE` — nome do banco PostgreSQL.
   - `DB_USERNAME` — usuário do banco PostgreSQL.
   - `DB_PASSWORD` — senha forte do banco PostgreSQL.

   Variáveis opcionais para ajustar o ambiente sem editar o compose:
   - `APP_DOMAIN` (padrão: `bridge.solasoftware.com.br`)
   - `TRAEFIK_PUBLIC_NETWORK` (padrão: `public`)
   - `TRAEFIK_CERT_RESOLVER` (padrão: `meuresolver`)
   - `CORS_ALLOWED_ORIGINS` (padrão: `https://${APP_DOMAIN}`)
   - `VITE_API_BASE_URL` (padrão: `https://${APP_DOMAIN}/api/v1`)
   - `PLUGGY_CLIENT_ID` e `PLUGGY_CLIENT_SECRET` (se usar Open Finance Pluggy)

4. Suba a stack de produção:

```bash
docker compose -f docker-compose.prod.yml up -d --build
```

### Garantias de segurança em produção

- O `docker-compose.prod.yml` **aborta imediatamente** se `APP_KEY`, `DB_DATABASE`, `DB_USERNAME` ou `DB_PASSWORD` estiverem ausentes ou vazias no `.env`.
- `APP_ENV=production`, `APP_DEBUG=false` e `TELESCOPE_ENABLED=false` são forçados diretamente no compose e não podem ser sobrescritos acidentalmente pelo `.env`.
- O container `db` (PostgreSQL) permanece isolado na rede `internal`, sem portas expostas no host e sem acesso pelo Traefik.
- Nunca versione o arquivo `.env` (ignorado pelo `.gitignore` na raiz).
