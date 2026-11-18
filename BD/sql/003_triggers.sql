CREATE TRIGGER trg_pessoa_valida_cpf
BEFORE INSERT OR UPDATE OF cpf ON pessoa
FOR EACH ROW
EXECUTE FUNCTION fn_valida_cpf();

CREATE TRIGGER trg_pessoa_valida_data_nascimento
BEFORE INSERT OR UPDATE OF data_nascimento ON pessoa
FOR EACH ROW
EXECUTE FUNCTION fn_valida_nascimento();
