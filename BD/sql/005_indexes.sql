CREATE INDEX receita_atendimento_idx ON receita(atendimento_id);
CREATE INDEX receita_medico_idx ON receita(medico_id);
CREATE INDEX participa_atendimento_idx ON participa(atendimento_id);
CREATE INDEX participa_equipe_medica_idx ON participa(equipe_medica_id);
CREATE INDEX telefone_pessoa_idx ON telefone(pessoa_id);
CREATE INDEX atendimento_pessoa_idx ON atendimento(paciente_id);