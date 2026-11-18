# Rede Dor

Sistema para organizar os cadastros de pacientes e funcionários, os atendimentos, as fichas de anamnese e as receitas de uma rede hospitalar. Documentação do domínio em [docs/minimundo.md](docs/minimundo.md).

## Como rodar

Pré-requisitos: Podman (ou Docker) com plugin compose e psql (opcional, para acesso via terminal).

```bash
cp .env.example .env          # ajuste os valores se necessário
podman compose up -d          # sobe o PostgreSQL 17 e aplica migrations + seed
podman compose logs -f        # acompanha a inicialização (Ctrl+C sai)
```

A primeira inicialização executa os scripts de `BD/sql/` em ordem alfabética (só roda com o volume de dados vazio — para reaplicar, `podman compose down -v`).

Acesso ao banco: host `localhost`, porta `5432`, database/usuário/senha conforme o `.env` (DBeaver, extensão do VS Code ou `psql -h localhost -U admin -d rede_dor`).

## Estrutura

```
├── docker-compose.yml      # serviço db (Postgres 17 + volume + init scripts)
├── .env.example            # modelo de variáveis (o .env real fica fora do git)
├── BD/sql/                 # migrations versionadas, executadas em ordem
│   ├── 001_schema.sql      #   tabelas, PKs, FKs, CHECKs
│   ├── 002_functions.sql   #   fn_valida_cpf, fn_valida_nascimento, fn_calcula_idade
│   ├── 003_triggers.sql    #   trg_pessoa_valida_cpf, trg_pessoa_valida_data_nascimento
│   ├── 004_views.sql       #   view medicos
│   └── 005_seed.sql        #   dados de exemplo (20 pessoas, equipe médica, atendimentos)
├── docs/
│   ├── minimundo.md        # descrição do domínio e regras de negócio
│   └── 002_status.md       # status do projeto e uso de views/índices/triggers/functions
└── BE/ FE/                 # backend (Java) e frontend (React) — em desenvolvimento
```
