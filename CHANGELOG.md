# Changelog

Todas as mudanças notáveis deste projeto são documentadas neste arquivo.

O formato é baseado em [Mantenha um Changelog](https://keepachangelog.com/pt-BR/1.1.0/),
e este projeto adere ao [Versionamento Semântico](https://semver.org/lang/pt-BR/spec/v2.0.0.html).

## [Não publicado]

### Adicionado

- Selo "SolaSoftware · Soli Deo Gloria" no menu lateral e na tela de login.
- Ícone para a tela inicial do celular (apple-touch-icon).

### Modificado

- O ícone da aba do navegador deixou de ser o raio roxo padrão do Vite e passou a ser a ponte em treliça do logo da SolaBridge.
- A aba do navegador agora mostra o título "SolaBridge", em vez de "solabridge".

### Corrigido

- A DRE passou a usar o saldo líquido das contas.
- Erros da API deixaram de virar todos "erro 500": cada um volta com o status certo.
- O ambiente local com Docker Compose voltou a subir.

### Segurança

- Ações sensíveis passaram a exigir papel de administrador, e o login passou a ter limite de tentativas.
- As validações de cadastro só aceitam registros do próprio tenant, sem enxergar dados de outras empresas.
- As imagens Docker de produção foram endurecidas.

## [0.1.0] - 2026-09-17

### Adicionado

- Versão base. Contabilidade por partidas dobradas, com plano de contas, lançamentos, Balanço Patrimonial, DRE, Razão e Liquidez Corrente.
- Cadastro de clientes, fornecedores, produtos e serviços. Compras e vendas lançam direto na contabilidade.
- Conciliação bancária por Open Finance (Pluggy) e dashboard financeiro.
- Assistente de emissão de NFS-e no frontend (a transmissão ainda depende da API nacional) e contas a pagar e a receber no backend.

[Não publicado]: https://github.com/joaoartur-mk0/SolaBridge/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/joaoartur-mk0/SolaBridge/releases/tag/v0.1.0
