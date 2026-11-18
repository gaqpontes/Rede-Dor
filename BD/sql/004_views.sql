DROP VIEW IF EXISTS medicos;
CREATE OR REPLACE VIEW medicos AS 
    SELECT p.cpf, p.nome_completo, p.data_nascimento, fn_calcula_idade(p.data_nascimento) as idade, m.crm, f.matricula FROM medico m
    LEFT JOIN equipe_medica e
    ON e.id = m.equipe_medica_id
    LEFT JOIN funcionario f
    ON f.id = e.funcionario_id
    LEFT JOIN pessoa p 
    ON p.id = f.pessoa_id;
