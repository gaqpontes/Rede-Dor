-- fn_valida_cpf feita com ajuda de IA, o restante foi feito por mim
CREATE OR REPLACE FUNCTION fn_valida_cpf()
RETURNS TRIGGER
AS $$
DECLARE
    v_cpf TEXT;
    v_soma INT;
    v_dig1 INT;
    v_dig2 INT;
BEGIN
    v_cpf := REGEXP_REPLACE(NEW.cpf, '[^0-9]', '', 'g');

    IF LENGTH(v_cpf) <> 11 OR v_cpf ~ '^(\d)\1{10}$' THEN
        RAISE EXCEPTION 'CPF inválido: %', NEW.cpf;
    END IF;

    v_soma := 0;
    FOR i IN 1..9 LOOP
        v_soma := v_soma + SUBSTRING(v_cpf, i, 1)::INT * (11 - i);
    END LOOP;
    v_dig1 := (v_soma * 10) % 11;
    IF v_dig1 = 10 THEN v_dig1 := 0; END IF;

    v_soma := 0;
    FOR i IN 1..10 LOOP
        v_soma := v_soma + SUBSTRING(v_cpf, i, 1)::INT * (12 - i);
    END LOOP;
    v_dig2 := (v_soma * 10) % 11;
    IF v_dig2 = 10 THEN v_dig2 := 0; END IF;

    IF v_dig1 <> SUBSTRING(v_cpf, 10, 1)::INT OR v_dig2 <> SUBSTRING(v_cpf, 11, 1)::INT THEN
        RAISE EXCEPTION 
        'CPF inválido: %', NEW.cpf;
    END IF;

    NEW.cpf := v_cpf;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION fn_valida_nascimento()
RETURNS TRIGGER
AS $$
DECLARE
    v_data DATE;
    v_hoje DATE;
BEGIN
    v_hoje := CURRENT_DATE;
    v_data := NEW.data_nascimento;
    IF v_data > v_hoje THEN
        RAISE EXCEPTION 'Data de nascimento não pode ser maior que data atual: %', v_data;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_calcula_idade(v_data_nascimento DATE)
RETURNS INTERVAL
AS $$
DECLARE
    v_data_hoje DATE;
    v_idade INTERVAL;
BEGIN
    v_data_hoje := CURRENT_DATE;
    v_idade = AGE(v_data_hoje,v_data_nascimento);
    RETURN v_idade;
END;
$$ LANGUAGE plpgsql;
