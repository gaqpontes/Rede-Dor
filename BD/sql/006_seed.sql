-- seed gerado com ajuda de IA: nomes ficticios e CPFs matematicamente validos (passam no trigger)
INSERT INTO pessoa (cpf, nome_completo, data_nascimento)
VALUES
('23195941082', 'Marcelo De Oliveira', '2000-02-01'),
('68657930307', 'Maria Fernanda Souza Lima', '1985-03-12'),
('11954083157', 'João Pedro Santos Oliveira', '1992-07-30'),
('02685509216', 'Ana Beatriz Costa Ribeiro', '1978-11-05'),
('79623379072', 'Carlos Eduardo Martins Silva', '1969-01-22'),
('29531048525', 'Juliana Pereira Almeida', '1995-09-14'),
('26295062822', 'Ricardo Henrique Gomes Ferreira', '1988-04-08'),
('23967071162', 'Fernanda Lima Cardoso', '2001-12-19'),
('14982770638', 'Paulo Roberto Rocha Nunes', '1955-06-27'),
('79077994653', 'Luciana Mendes Barbosa', '1990-02-11'),
('11005335320', 'Thiago Moreira Azevedo', '1997-08-03'),
('72660053960', 'Patricia Gonçalves Duarte', '1983-10-25'),
('79528593232', 'Marcelo Vieira Ramos', '1975-05-16'),
('95797051605', 'Camila Rodrigues Freitas', '1999-07-07'),
('58558286116', 'Bruno Teixeira Machado', '1986-03-29'),
('09334985607', 'Aline Barbosa Correia', '1993-11-21'),
('63403650600', 'Felipe Carvalho Monteiro', '1981-09-02'),
('45303511065', 'Renata Dias Cavalcanti', '1970-04-13'),
('03412639664', 'Gustavo Filho Pinto', '2003-01-09'),
('03199452353', 'Vanessa Santana Rocha', '1989-06-18');

INSERT INTO endereco (logradouro, numero, bairro, cep, pessoa_id)
VALUES
('Rua das Flores', '123', 'Centro', '01001000', 1),
('Avenida Paulista', '1000', 'Bela Vista', '01310100', 2),
('Rua Augusta', '250', 'Consolação', '01304901', 3),
('Rua Oscar Freire', '45', 'Jardins', '01426000', 4),
('Avenida Brigadeiro Faria Lima', '3300', 'Itaim Bibi', '04538133', 5),
('Rua Vergueiro', '1421', 'Liberdade', '01504001', 6),
('Avenida Ipiranga', '200', 'República', '01046010', 7),
('Rua 25 de Março', '780', 'Centro', '01223000', 8),
('Avenida Interlagos', '500', 'Interlagos', '04660000', 9),
('Rua João Cachoeira', '899', 'Vila Olímpia', '04535005', 10),
('Avenida Morumbi', '5500', 'Morumbi', '05690200', 11),
('Rua Frei Caneca', '1320', 'Consolação', '01307002', 12),
('Avenida Rebouças', '2250', 'Pinheiros', '05401200', 13),
('Rua Teodoro Sampaio', '744', 'Pinheiros', '05406000', 14),
('Avenida Francisco Matarazzo', '1700', 'Água Branca', '05001000', 15),
('Rua Clélia', '450', 'Lapa', '05042000', 16),
('Avenida Jaguaré', '1200', 'Jaguaré', '05346000', 17),
('Rua Pio XI', '1500', 'Alto de Pinheiros', '05468040', 18),
('Avenida São João', '900', 'Centro', '01035000', 19),
('Rua Direita', '88', 'Centro', '01002000', 20);

-- telefones (algumas pessoas com mais de um - atributo multivalorado)
INSERT INTO telefone (numero, pessoa_id) VALUES
('11987654321', 1), ('1134567890', 1),
('11976543210', 2),
('11965432109', 3), ('11911112222', 3),
('11954321098', 5),
('11943210987', 7),
('11932109876', 9), ('1133334444', 9),
('11921098765', 10);

-- pacientes (pessoas 2,3,4,6,8,10,12)
INSERT INTO paciente (pessoa_id) VALUES (2), (3), (4), (6), (8), (10), (12);

-- funcionarios (pessoas 1,5,7,9,11,14)
INSERT INTO funcionario (pessoa_id, matricula) VALUES
(1, 'F0001'), (5, 'F0002'), (7, 'F0003'), (9, 'F0004'), (11, 'F0005'), (14, 'F0006');

-- equipe medica: funcionarios 1 e 5 (medicos), 7 (enfermeiro), 9 (tecnico)
INSERT INTO equipe_medica (funcionario_id) VALUES (1), (2), (3), (4);

INSERT INTO medico (equipe_medica_id, crm) VALUES
(1, 'CRM-SP 123456'),
(2, 'CRM-SP 654321');

INSERT INTO enfermeiro (equipe_medica_id, coren) VALUES
(3, 'COREN-SP 45678');

INSERT INTO tecnico_enfermagem (equipe_medica_id, identificacao_funcao) VALUES
(4, 'Técnico em enfermagem - centro cirúrgico');

-- administrativos: funcionarios 11 e 14; funcionario 1 e medico E administrativo (overlap!)
INSERT INTO funcionario_administrativo (funcionario_id, funcao) VALUES
(1, 'gestao'),
(5, 'administracao'),
(6, 'seguranca');

-- atendimentos: cada um de um unico paciente (regra 4)
INSERT INTO atendimento (data, hora, paciente_id) VALUES
('2026-10-05', '09:30', 1),
('2026-10-05', '14:00', 2),
('2026-10-12', '10:15', 3),
('2026-10-19', '08:45', 4);

-- participacoes (regra 5: todo atendimento tem ao menos um da equipe)
INSERT INTO participa (atendimento_id, equipe_medica_id, papel) VALUES
(1, 1, 'avaliacao'),
(1, 3, 'triagem'),
(2, 2, 'avaliacao'),
(2, 4, 'auxilio'),
(3, 1, 'avaliacao'),
(4, 3, 'triagem');

-- fichas de anamnese (1:1 com atendimento, entidade fraca)
INSERT INTO ficha_anamnese (atendimento_id, queixa_principal, historico_medico, observacoes) VALUES
(1, 'Dor de cabeça há 3 dias', 'Hipertenso, em acompanhamento', 'Paciente relatou melhora com repouso'),
(2, 'Febre e tosse', 'Sem histórico relevante', 'Suspeita de virose comum');

-- receitas (regra 8: emitidas por medico que participa do mesmo atendimento)
INSERT INTO receita (data_emissao, conteudo, atendimento_id, medico_id) VALUES
('2026-10-05', 'Dipirona 500mg - 1 cp de 8/8h por 3 dias, se dor', 1, 1),
('2026-10-12', 'Paracetamol 750mg - 1 cp de 6/6h por 5 dias', 3, 1),
('2026-10-05', 'Amoxicilina 500mg - 1 cp de 12/12h por 7 dias', 2, 2);

-- Massa adicional de demonstração: nove lotes de 20 pessoas.
-- Nomes e contatos sintéticos. Os CPFs têm dígitos verificadores calculados para testar o trigger.
DO $seed$
DECLARE
    lote integer;
    posicao integer;
    numero_pessoa integer;
    base_cpf text;
    primeiro_digito integer;
    segundo_digito integer;
    pessoas bigint[];
    pacientes bigint[];
    funcionarios bigint[];
    equipe bigint[];
    atendimentos bigint[];
    novo_id bigint;
    data_atendimento date;
BEGIN
    FOR lote IN 1..9 LOOP
        pessoas := ARRAY[]::bigint[];
        pacientes := ARRAY[]::bigint[];
        funcionarios := ARRAY[]::bigint[];
        equipe := ARRAY[]::bigint[];
        atendimentos := ARRAY[]::bigint[];

        FOR posicao IN 1..20 LOOP
            numero_pessoa := (lote - 1) * 20 + posicao;
            base_cpf := '900000' || lpad(numero_pessoa::text, 3, '0');

            SELECT (sum(substr(base_cpf, i, 1)::integer * (11 - i)) * 10 % 11) % 10
            INTO primeiro_digito
            FROM generate_series(1, 9) AS digito(i);

            base_cpf := base_cpf || primeiro_digito;
            SELECT (sum(substr(base_cpf, i, 1)::integer * (12 - i)) * 10 % 11) % 10
            INTO segundo_digito
            FROM generate_series(1, 10) AS digito(i);

            INSERT INTO pessoa (cpf, nome_completo, data_nascimento)
            VALUES (
                base_cpf || segundo_digito,
                format('Pessoa de teste %s', lpad(numero_pessoa::text, 3, '0')),
                date '1955-01-01' + (numero_pessoa * 983) % 21900
            )
            RETURNING id INTO novo_id;
            pessoas := array_append(pessoas, novo_id);

            INSERT INTO endereco (logradouro, numero, bairro, cep, pessoa_id)
            VALUES (
                format('Rua de teste %s', (lote - 1) * 4 + (posicao - 1) / 5 + 1),
                (10 * posicao)::text,
                format('Bairro de teste %s', lote),
                (99000000 + numero_pessoa)::text,
                novo_id
            );
        END LOOP;

        -- Inclui pessoas com um ou dois telefones e pessoas sem telefone.
        INSERT INTO telefone (numero, pessoa_id)
        SELECT lpad(((lote - 1) * 10 + i)::text, 11, '0'), pessoas[contatos.posicao]
        FROM unnest(ARRAY[1, 1, 2, 3, 3, 5, 7, 9, 9, 10]) WITH ORDINALITY
            AS contatos(posicao, i);

        -- A primeira pessoa do lote aparece como paciente e funcionário.
        FOREACH posicao IN ARRAY ARRAY[1, 2, 3, 6, 8, 10, 12] LOOP
            INSERT INTO paciente (pessoa_id) VALUES (pessoas[posicao])
            RETURNING id INTO novo_id;
            pacientes := array_append(pacientes, novo_id);
        END LOOP;

        FOREACH posicao IN ARRAY ARRAY[1, 5, 7, 9, 11, 14] LOOP
            INSERT INTO funcionario (pessoa_id, matricula)
            VALUES (pessoas[posicao], format('DEMO-%s-%s', lote, posicao))
            RETURNING id INTO novo_id;
            funcionarios := array_append(funcionarios, novo_id);
        END LOOP;

        FOR posicao IN 1..4 LOOP
            INSERT INTO equipe_medica (funcionario_id) VALUES (funcionarios[posicao])
            RETURNING id INTO novo_id;
            equipe := array_append(equipe, novo_id);
        END LOOP;

        INSERT INTO medico (equipe_medica_id, crm) VALUES
            (equipe[1], format('CRM-DEMO-%s-1', lote)),
            (equipe[2], format('CRM-DEMO-%s-2', lote));

        INSERT INTO enfermeiro (equipe_medica_id, coren)
        VALUES (equipe[3], format('COREN-DEMO-%s', lote));

        INSERT INTO tecnico_enfermagem (equipe_medica_id, identificacao_funcao)
        VALUES (equipe[4], 'Técnico de enfermagem - demonstração');

        INSERT INTO funcionario_administrativo (funcionario_id, funcao) VALUES
            (funcionarios[1], 'gestao'),
            (funcionarios[5], 'administracao'),
            (funcionarios[6], 'seguranca');

        data_atendimento := date '2026-08-03' + (lote - 1) * 7;

        -- O terceiro atendimento é um retorno do primeiro paciente.
        FOR posicao IN 1..4 LOOP
            INSERT INTO atendimento (data, hora, paciente_id)
            VALUES (
                data_atendimento + posicao - 1,
                time '08:00' + (posicao - 1) * interval '90 minutes',
                pacientes[(ARRAY[1, 2, 1, 3])[posicao]]
            )
            RETURNING id INTO novo_id;
            atendimentos := array_append(atendimentos, novo_id);
        END LOOP;

        INSERT INTO participa (atendimento_id, equipe_medica_id, papel) VALUES
            (atendimentos[1], equipe[1], 'avaliacao'),
            (atendimentos[1], equipe[3], 'triagem'),
            (atendimentos[2], equipe[2], 'avaliacao'),
            (atendimentos[2], equipe[4], 'auxilio'),
            (atendimentos[3], equipe[1], 'avaliacao'),
            (atendimentos[4], equipe[3], 'triagem');

        INSERT INTO ficha_anamnese (atendimento_id, queixa_principal, historico_medico, observacoes) VALUES
            (atendimentos[1], 'Cansaço relatado', 'Histórico fictício', 'Registro de demonstração'),
            (atendimentos[2], 'Desconforto abdominal relatado', 'Histórico fictício', 'Registro de demonstração');

        INSERT INTO receita (data_emissao, conteudo, atendimento_id, medico_id) VALUES
            (data_atendimento, 'Prescrição fictícia A para demonstração do sistema', atendimentos[1], equipe[1]),
            (data_atendimento + 1, 'Prescrição fictícia B para demonstração do sistema', atendimentos[2], equipe[2]),
            (data_atendimento + 2, 'Prescrição fictícia de retorno', atendimentos[3], equipe[1]);
    END LOOP;
END;
$seed$;
