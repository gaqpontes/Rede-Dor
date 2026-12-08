# Status do Projeto

## Visão geral

Banco de dados PostgreSQL 17 containerizado (Podman/Docker Compose) com migrations versionadas em `BD/sql/` e seed de exemplo. Modelo relacional completo do minimundo: cadastros de pessoas, pacientes, funcionários (equipe médica e administrativo), atendimentos, participações, fichas de anamnese e receitas. Backend (Java) e frontend (React) em desenvolvimento.

## Views

- **Em uso:** view `medicos` — consolida médico, equipe médica, funcionário e pessoa em uma consulta única, com idade calculada pela function `fn_calcula_idade`.
- **Implementada:** a view `atendimentos` retorna uma linha por atendimento com o paciente, data, hora, profissionais participantes e seus papéis, e os IDs das receitas.

## Índices

- **Em uso:** índices das chaves primárias e das constraints `UNIQUE` (`pessoa.cpf`, `funcionario.matricula`, `medico.crm`, `enfermeiro.coren`, `endereco.pessoa_id` e demais FKs 1:1, onde o UNIQUE cria o índice automaticamente).
- **Planejado:** índices declarados nas FKs 1:N (`telefone.pessoa_id`, `atendimento.paciente_id`, `participa.equipe_medica_id`, `receita.atendimento_id`), justificados pelos JOINs das consultas e views.

## Triggers

- **Em uso:**
  - `trg_pessoa_valida_cpf` — valida os dígitos verificadores do CPF (módulo 11) e normaliza a máscara antes de inserir/atualizar;
  - `trg_pessoa_valida_data_nascimento` — rejeita data de nascimento futura.
- **Planejado:** trigger para garantir que receitas só sejam emitidas por médico participante do mesmo atendimento (assertion de negócio do minimundo).

## Functions

- **Em uso:**
  - `fn_valida_cpf` — função de trigger com a validação matemática do CPF;
  - `fn_valida_nascimento` — função de trigger da validação de data;
  - `fn_calcula_idade` — calcula a idade a partir da data de nascimento (atributo derivado do DER), usada como coluna da view `medicos`.
- **Planejada:** function auxiliar para relatórios administrativos (consolidação de atendimentos por período).
