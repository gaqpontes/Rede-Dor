# Backup e restauração

O Rede-Dor usa `pg_dump` para gerar um backup em formato SQL editável e `psql` para restaurá-lo.

## Backup

Execute na raiz do projeto, com o contêiner em execução e o banco carregado com dados de teste sanitizados.

```bash
podman exec rede-dor-db sh -c \
  'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" --format=plain --no-owner' \
  > rede_dor_backup.sql
```

## Restauração em banco vazio

Escolha um nome de banco ainda disponível. Execute na raiz do projeto para testar o dump de entrega.

```bash
podman exec rede-dor-db sh -c \
  'createdb -U "$POSTGRES_USER" -T template0 rede_dor_validacao' &&
podman exec -i rede-dor-db sh -c \
  'psql -X -v ON_ERROR_STOP=1 --single-transaction -U "$POSTGRES_USER" -d rede_dor_validacao' \
  < entrega/rede_dor_restauracao.sql
```

[Documentação do pg_dump no PostgreSQL 17](https://www.postgresql.org/docs/17/app-pgdump.html)
