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
