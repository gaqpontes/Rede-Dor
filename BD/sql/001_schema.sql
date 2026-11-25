DROP TABLE IF EXISTS receita CASCADE;
DROP TABLE IF EXISTS ficha_anamnese CASCADE;
DROP TABLE IF EXISTS participa CASCADE;
DROP TABLE IF EXISTS atendimento CASCADE;
DROP TABLE IF EXISTS tecnico_enfermagem CASCADE;
DROP TABLE IF EXISTS enfermeiro CASCADE;
DROP TABLE IF EXISTS medico CASCADE;
DROP TABLE IF EXISTS equipe_medica CASCADE;
DROP TABLE IF EXISTS funcionario_administrativo CASCADE;
DROP TABLE IF EXISTS funcionario CASCADE;
DROP TABLE IF EXISTS paciente CASCADE;
DROP TABLE IF EXISTS telefone CASCADE;
DROP TABLE IF EXISTS endereco CASCADE;
DROP TABLE IF EXISTS pessoa CASCADE;

CREATE TABLE pessoa (
    id                  BIGSERIAL PRIMARY KEY,
    cpf                 CHAR(11) UNIQUE NOT NULL,
    nome_completo       VARCHAR(150) NOT NULL,
    data_nascimento     DATE         NOT NULL
);

CREATE TABLE endereco (
    id                  BIGSERIAL PRIMARY KEY,
    logradouro          VARCHAR(255) NOT NULL,
    numero              VARCHAR(20)  NOT NULL,
    bairro              VARCHAR(100) NOT NULL,
    cep                 CHAR(8)      NOT NULL,
    pessoa_id           BIGINT UNIQUE NOT NULL,
    CONSTRAINT fk_endereco_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES pessoa(id)
);

CREATE TABLE telefone (
    id                  BIGSERIAL PRIMARY KEY,
    numero              VARCHAR(20) NOT NULL,
    pessoa_id           BIGINT NOT NULL,
    CONSTRAINT fk_telefone_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES pessoa(id)
);

CREATE TABLE paciente (
    id                  BIGSERIAL PRIMARY KEY,
    pessoa_id           BIGINT UNIQUE NOT NULL,
    CONSTRAINT fk_paciente_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES pessoa(id)
);

CREATE TABLE funcionario (
    id                  BIGSERIAL PRIMARY KEY,
    pessoa_id           BIGINT UNIQUE NOT NULL,
    matricula           VARCHAR(20) UNIQUE NOT NULL,
    CONSTRAINT fk_funcionario_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES pessoa(id)
);

CREATE TABLE funcionario_administrativo (
    id                  BIGSERIAL PRIMARY KEY,
    funcionario_id      BIGINT UNIQUE NOT NULL,
    funcao              VARCHAR(50) NOT NULL
    CHECK (funcao IN ('administracao', 'seguranca', 'almoxarifado', 'gestao')),
    CONSTRAINT fk_administrativo_funcionario
        FOREIGN KEY (funcionario_id)
        REFERENCES funcionario(id)
);

CREATE TABLE equipe_medica (
    id                  BIGSERIAL PRIMARY KEY,
    funcionario_id      BIGINT UNIQUE NOT NULL,
    CONSTRAINT fk_equipe_funcionario
        FOREIGN KEY (funcionario_id)
        REFERENCES funcionario(id)
);

CREATE TABLE medico (
    equipe_medica_id    BIGINT PRIMARY KEY,
    crm                 VARCHAR(20) UNIQUE NOT NULL,
    CONSTRAINT fk_medico_equipe
        FOREIGN KEY (equipe_medica_id)
        REFERENCES equipe_medica(id)
);

CREATE TABLE enfermeiro (
    equipe_medica_id    BIGINT PRIMARY KEY,
    coren               VARCHAR(20) UNIQUE NOT NULL,
    CONSTRAINT fk_enfermeiro_equipe
        FOREIGN KEY (equipe_medica_id)
        REFERENCES equipe_medica(id)
);

CREATE TABLE tecnico_enfermagem (
    equipe_medica_id    BIGINT PRIMARY KEY,
    identificacao_funcao VARCHAR(50) NOT NULL,
    CONSTRAINT fk_tecnico_equipe
        FOREIGN KEY (equipe_medica_id)
        REFERENCES equipe_medica(id)
);

CREATE TABLE atendimento (
    id                  BIGSERIAL PRIMARY KEY,
    data                DATE NOT NULL,
    hora                TIME NOT NULL,
    paciente_id         BIGINT NOT NULL,
    CONSTRAINT fk_atendimento_paciente
        FOREIGN KEY (paciente_id)
        REFERENCES paciente(id)
);

CREATE TABLE participa (
    atendimento_id      BIGINT NOT NULL,
    equipe_medica_id    BIGINT NOT NULL,
    papel               VARCHAR(20) NOT NULL
    CHECK (papel IN ('avaliacao', 'triagem', 'auxilio')),
    CONSTRAINT pk_participa PRIMARY KEY (atendimento_id, equipe_medica_id),
    CONSTRAINT fk_participa_atendimento
        FOREIGN KEY (atendimento_id)
        REFERENCES atendimento(id),
    CONSTRAINT fk_participa_equipe
        FOREIGN KEY (equipe_medica_id)
        REFERENCES equipe_medica(id)
);

CREATE TABLE ficha_anamnese (
    atendimento_id      BIGINT PRIMARY KEY,
    queixa_principal    TEXT NOT NULL,
    historico_medico    TEXT,
    observacoes         TEXT,
    CONSTRAINT fk_ficha_atendimento
        FOREIGN KEY (atendimento_id)
        REFERENCES atendimento(id)
);

CREATE TABLE receita (
    id                  BIGSERIAL PRIMARY KEY,
    data_emissao        DATE NOT NULL,
    conteudo            TEXT NOT NULL,
    atendimento_id      BIGINT NOT NULL,
    medico_id           BIGINT NOT NULL,
    CONSTRAINT fk_receita_atendimento
        FOREIGN KEY (atendimento_id)
        REFERENCES atendimento(id),
    CONSTRAINT fk_receita_medico
        FOREIGN KEY (medico_id)
        REFERENCES medico(equipe_medica_id)
);
