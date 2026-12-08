DROP VIEW IF EXISTS medicos;
CREATE OR REPLACE VIEW medicos AS 
    SELECT p.cpf, p.nome_completo, p.data_nascimento, fn_calcula_idade(p.data_nascimento) as idade, m.crm, f.matricula FROM medico m
    LEFT JOIN equipe_medica e
    ON e.id = m.equipe_medica_id
    LEFT JOIN funcionario f
    ON f.id = e.funcionario_id
    LEFT JOIN pessoa p 
    ON p.id = f.pessoa_id;

CREATE OR REPLACE VIEW atendimentos AS
    SELECT pessoa.cpf,
           a.id AS atendimento_id,
           a.data,
           a.hora,
           a.paciente_id,
           pessoa.nome_completo AS nome_paciente,
           COALESCE((
               SELECT jsonb_agg(
                   jsonb_build_object('profissional_id', e.id,
                                      'nome', profissional.nome_completo,
                                      'papel', part.papel)
                   ORDER BY e.id
               )
               FROM participa part
               JOIN equipe_medica e ON e.id = part.equipe_medica_id
               JOIN funcionario f ON f.id = e.funcionario_id
               JOIN pessoa profissional ON profissional.id = f.pessoa_id
               WHERE part.atendimento_id = a.id
           ), '[]'::jsonb) AS equipe,
           ARRAY(
               SELECT r.id
               FROM receita r
               WHERE r.atendimento_id = a.id
               ORDER BY r.id
           ) AS receita_ids
    FROM atendimento a
    JOIN paciente pac ON pac.id = a.paciente_id
    JOIN pessoa ON pessoa.id = pac.pessoa_id;
