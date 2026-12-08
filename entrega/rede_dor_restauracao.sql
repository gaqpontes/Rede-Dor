--
-- PostgreSQL database dump
--

\restrict xupmIloEbpg2OaMBtIaNSnXkAyt0sBoaAKt54hskZlSNlg1PX5Ctoac9La10PS2

-- Dumped from database version 17.12 (Debian 17.12-1.pgdg13+1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: fn_calcula_idade(date); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_calcula_idade(v_data_nascimento date) RETURNS interval
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_data_hoje DATE;
    v_idade INTERVAL;
BEGIN
    v_data_hoje := CURRENT_DATE;
    v_idade = AGE(v_data_hoje,v_data_nascimento);
    RETURN v_idade;
END;
$$;


--
-- Name: fn_valida_cpf(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_valida_cpf() RETURNS trigger
    LANGUAGE plpgsql
    AS $_$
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
$_$;


--
-- Name: fn_valida_nascimento(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_valida_nascimento() RETURNS trigger
    LANGUAGE plpgsql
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
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: atendimento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.atendimento (
    id bigint NOT NULL,
    data date NOT NULL,
    hora time without time zone NOT NULL,
    paciente_id bigint NOT NULL
);


--
-- Name: atendimento_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.atendimento_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: atendimento_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.atendimento_id_seq OWNED BY public.atendimento.id;


--
-- Name: equipe_medica; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.equipe_medica (
    id bigint NOT NULL,
    funcionario_id bigint NOT NULL
);


--
-- Name: funcionario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.funcionario (
    id bigint NOT NULL,
    pessoa_id bigint NOT NULL,
    matricula character varying(20) NOT NULL
);


--
-- Name: paciente; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.paciente (
    id bigint NOT NULL,
    pessoa_id bigint NOT NULL
);


--
-- Name: participa; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.participa (
    atendimento_id bigint NOT NULL,
    equipe_medica_id bigint NOT NULL,
    papel character varying(20) NOT NULL,
    CONSTRAINT participa_papel_check CHECK (((papel)::text = ANY ((ARRAY['avaliacao'::character varying, 'triagem'::character varying, 'auxilio'::character varying])::text[])))
);


--
-- Name: pessoa; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pessoa (
    id bigint NOT NULL,
    cpf character(11) NOT NULL,
    nome_completo character varying(150) NOT NULL,
    data_nascimento date NOT NULL
);


--
-- Name: receita; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.receita (
    id bigint NOT NULL,
    data_emissao date NOT NULL,
    conteudo text NOT NULL,
    atendimento_id bigint NOT NULL,
    medico_id bigint NOT NULL
);


--
-- Name: atendimentos; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.atendimentos AS
 SELECT pessoa.cpf,
    a.id AS atendimento_id,
    a.data,
    a.hora,
    a.paciente_id,
    pessoa.nome_completo AS nome_paciente,
    COALESCE(( SELECT jsonb_agg(jsonb_build_object('profissional_id', e.id, 'nome', profissional.nome_completo, 'papel', part.papel) ORDER BY e.id) AS jsonb_agg
           FROM (((public.participa part
             JOIN public.equipe_medica e ON ((e.id = part.equipe_medica_id)))
             JOIN public.funcionario f ON ((f.id = e.funcionario_id)))
             JOIN public.pessoa profissional ON ((profissional.id = f.pessoa_id)))
          WHERE (part.atendimento_id = a.id)), '[]'::jsonb) AS equipe,
    ARRAY( SELECT r.id
           FROM public.receita r
          WHERE (r.atendimento_id = a.id)
          ORDER BY r.id) AS receita_ids
   FROM ((public.atendimento a
     JOIN public.paciente pac ON ((pac.id = a.paciente_id)))
     JOIN public.pessoa ON ((pessoa.id = pac.pessoa_id)));


--
-- Name: endereco; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.endereco (
    id bigint NOT NULL,
    logradouro character varying(255) NOT NULL,
    numero character varying(20) NOT NULL,
    bairro character varying(100) NOT NULL,
    cep character(8) NOT NULL,
    pessoa_id bigint NOT NULL
);


--
-- Name: endereco_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.endereco_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: endereco_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.endereco_id_seq OWNED BY public.endereco.id;


--
-- Name: enfermeiro; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.enfermeiro (
    equipe_medica_id bigint NOT NULL,
    coren character varying(20) NOT NULL
);


--
-- Name: equipe_medica_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.equipe_medica_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: equipe_medica_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.equipe_medica_id_seq OWNED BY public.equipe_medica.id;


--
-- Name: ficha_anamnese; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ficha_anamnese (
    atendimento_id bigint NOT NULL,
    queixa_principal text NOT NULL,
    historico_medico text,
    observacoes text
);


--
-- Name: funcionario_administrativo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.funcionario_administrativo (
    id bigint NOT NULL,
    funcionario_id bigint NOT NULL,
    funcao character varying(50) NOT NULL,
    CONSTRAINT funcionario_administrativo_funcao_check CHECK (((funcao)::text = ANY ((ARRAY['administracao'::character varying, 'seguranca'::character varying, 'almoxarifado'::character varying, 'gestao'::character varying])::text[])))
);


--
-- Name: funcionario_administrativo_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.funcionario_administrativo_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: funcionario_administrativo_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.funcionario_administrativo_id_seq OWNED BY public.funcionario_administrativo.id;


--
-- Name: funcionario_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.funcionario_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: funcionario_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.funcionario_id_seq OWNED BY public.funcionario.id;


--
-- Name: medico; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.medico (
    equipe_medica_id bigint NOT NULL,
    crm character varying(20) NOT NULL
);


--
-- Name: medicos; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.medicos AS
 SELECT p.cpf,
    p.nome_completo,
    p.data_nascimento,
    public.fn_calcula_idade(p.data_nascimento) AS idade,
    m.crm,
    f.matricula
   FROM (((public.medico m
     LEFT JOIN public.equipe_medica e ON ((e.id = m.equipe_medica_id)))
     LEFT JOIN public.funcionario f ON ((f.id = e.funcionario_id)))
     LEFT JOIN public.pessoa p ON ((p.id = f.pessoa_id)));


--
-- Name: paciente_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.paciente_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: paciente_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.paciente_id_seq OWNED BY public.paciente.id;


--
-- Name: pessoa_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pessoa_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pessoa_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pessoa_id_seq OWNED BY public.pessoa.id;


--
-- Name: receita_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.receita_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: receita_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.receita_id_seq OWNED BY public.receita.id;


--
-- Name: tecnico_enfermagem; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tecnico_enfermagem (
    equipe_medica_id bigint NOT NULL,
    identificacao_funcao character varying(50) NOT NULL
);


--
-- Name: telefone; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.telefone (
    id bigint NOT NULL,
    numero character varying(20) NOT NULL,
    pessoa_id bigint NOT NULL
);


--
-- Name: telefone_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.telefone_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: telefone_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.telefone_id_seq OWNED BY public.telefone.id;


--
-- Name: atendimento id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.atendimento ALTER COLUMN id SET DEFAULT nextval('public.atendimento_id_seq'::regclass);


--
-- Name: endereco id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.endereco ALTER COLUMN id SET DEFAULT nextval('public.endereco_id_seq'::regclass);


--
-- Name: equipe_medica id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.equipe_medica ALTER COLUMN id SET DEFAULT nextval('public.equipe_medica_id_seq'::regclass);


--
-- Name: funcionario id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.funcionario ALTER COLUMN id SET DEFAULT nextval('public.funcionario_id_seq'::regclass);


--
-- Name: funcionario_administrativo id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.funcionario_administrativo ALTER COLUMN id SET DEFAULT nextval('public.funcionario_administrativo_id_seq'::regclass);


--
-- Name: paciente id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paciente ALTER COLUMN id SET DEFAULT nextval('public.paciente_id_seq'::regclass);


--
-- Name: pessoa id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pessoa ALTER COLUMN id SET DEFAULT nextval('public.pessoa_id_seq'::regclass);


--
-- Name: receita id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receita ALTER COLUMN id SET DEFAULT nextval('public.receita_id_seq'::regclass);


--
-- Name: telefone id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.telefone ALTER COLUMN id SET DEFAULT nextval('public.telefone_id_seq'::regclass);


--
-- Data for Name: atendimento; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.atendimento (id, data, hora, paciente_id) FROM stdin;
1	2026-10-05	09:30:00	1
2	2026-10-05	14:00:00	2
3	2026-10-12	10:15:00	3
4	2026-10-19	08:45:00	4
5	2026-08-03	08:00:00	8
6	2026-08-04	09:30:00	9
7	2026-08-05	11:00:00	8
8	2026-08-06	12:30:00	10
9	2026-08-10	08:00:00	15
10	2026-08-11	09:30:00	16
11	2026-08-12	11:00:00	15
12	2026-08-13	12:30:00	17
13	2026-08-17	08:00:00	22
14	2026-08-18	09:30:00	23
15	2026-08-19	11:00:00	22
16	2026-08-20	12:30:00	24
17	2026-08-24	08:00:00	29
18	2026-08-25	09:30:00	30
19	2026-08-26	11:00:00	29
20	2026-08-27	12:30:00	31
21	2026-08-31	08:00:00	36
22	2026-09-01	09:30:00	37
23	2026-09-02	11:00:00	36
24	2026-09-03	12:30:00	38
25	2026-09-07	08:00:00	43
26	2026-09-08	09:30:00	44
27	2026-09-09	11:00:00	43
28	2026-09-10	12:30:00	45
29	2026-09-14	08:00:00	50
30	2026-09-15	09:30:00	51
31	2026-09-16	11:00:00	50
32	2026-09-17	12:30:00	52
33	2026-09-21	08:00:00	57
34	2026-09-22	09:30:00	58
35	2026-09-23	11:00:00	57
36	2026-09-24	12:30:00	59
37	2026-09-28	08:00:00	64
38	2026-09-29	09:30:00	65
39	2026-09-30	11:00:00	64
40	2026-10-01	12:30:00	66
\.


--
-- Data for Name: endereco; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.endereco (id, logradouro, numero, bairro, cep, pessoa_id) FROM stdin;
1	Rua das Flores	123	Centro	01001000	1
2	Avenida Paulista	1000	Bela Vista	01310100	2
3	Rua Augusta	250	Consolação	01304901	3
4	Rua Oscar Freire	45	Jardins	01426000	4
5	Avenida Brigadeiro Faria Lima	3300	Itaim Bibi	04538133	5
6	Rua Vergueiro	1421	Liberdade	01504001	6
7	Avenida Ipiranga	200	República	01046010	7
8	Rua 25 de Março	780	Centro	01223000	8
9	Avenida Interlagos	500	Interlagos	04660000	9
10	Rua João Cachoeira	899	Vila Olímpia	04535005	10
11	Avenida Morumbi	5500	Morumbi	05690200	11
12	Rua Frei Caneca	1320	Consolação	01307002	12
13	Avenida Rebouças	2250	Pinheiros	05401200	13
14	Rua Teodoro Sampaio	744	Pinheiros	05406000	14
15	Avenida Francisco Matarazzo	1700	Água Branca	05001000	15
16	Rua Clélia	450	Lapa	05042000	16
17	Avenida Jaguaré	1200	Jaguaré	05346000	17
18	Rua Pio XI	1500	Alto de Pinheiros	05468040	18
19	Avenida São João	900	Centro	01035000	19
20	Rua Direita	88	Centro	01002000	20
21	Rua de teste 1	10	Bairro de teste 1	99000001	21
22	Rua de teste 1	20	Bairro de teste 1	99000002	22
23	Rua de teste 1	30	Bairro de teste 1	99000003	23
24	Rua de teste 1	40	Bairro de teste 1	99000004	24
25	Rua de teste 1	50	Bairro de teste 1	99000005	25
26	Rua de teste 2	60	Bairro de teste 1	99000006	26
27	Rua de teste 2	70	Bairro de teste 1	99000007	27
28	Rua de teste 2	80	Bairro de teste 1	99000008	28
29	Rua de teste 2	90	Bairro de teste 1	99000009	29
30	Rua de teste 2	100	Bairro de teste 1	99000010	30
31	Rua de teste 3	110	Bairro de teste 1	99000011	31
32	Rua de teste 3	120	Bairro de teste 1	99000012	32
33	Rua de teste 3	130	Bairro de teste 1	99000013	33
34	Rua de teste 3	140	Bairro de teste 1	99000014	34
35	Rua de teste 3	150	Bairro de teste 1	99000015	35
36	Rua de teste 4	160	Bairro de teste 1	99000016	36
37	Rua de teste 4	170	Bairro de teste 1	99000017	37
38	Rua de teste 4	180	Bairro de teste 1	99000018	38
39	Rua de teste 4	190	Bairro de teste 1	99000019	39
40	Rua de teste 4	200	Bairro de teste 1	99000020	40
41	Rua de teste 5	10	Bairro de teste 2	99000021	41
42	Rua de teste 5	20	Bairro de teste 2	99000022	42
43	Rua de teste 5	30	Bairro de teste 2	99000023	43
44	Rua de teste 5	40	Bairro de teste 2	99000024	44
45	Rua de teste 5	50	Bairro de teste 2	99000025	45
46	Rua de teste 6	60	Bairro de teste 2	99000026	46
47	Rua de teste 6	70	Bairro de teste 2	99000027	47
48	Rua de teste 6	80	Bairro de teste 2	99000028	48
49	Rua de teste 6	90	Bairro de teste 2	99000029	49
50	Rua de teste 6	100	Bairro de teste 2	99000030	50
51	Rua de teste 7	110	Bairro de teste 2	99000031	51
52	Rua de teste 7	120	Bairro de teste 2	99000032	52
53	Rua de teste 7	130	Bairro de teste 2	99000033	53
54	Rua de teste 7	140	Bairro de teste 2	99000034	54
55	Rua de teste 7	150	Bairro de teste 2	99000035	55
56	Rua de teste 8	160	Bairro de teste 2	99000036	56
57	Rua de teste 8	170	Bairro de teste 2	99000037	57
58	Rua de teste 8	180	Bairro de teste 2	99000038	58
59	Rua de teste 8	190	Bairro de teste 2	99000039	59
60	Rua de teste 8	200	Bairro de teste 2	99000040	60
61	Rua de teste 9	10	Bairro de teste 3	99000041	61
62	Rua de teste 9	20	Bairro de teste 3	99000042	62
63	Rua de teste 9	30	Bairro de teste 3	99000043	63
64	Rua de teste 9	40	Bairro de teste 3	99000044	64
65	Rua de teste 9	50	Bairro de teste 3	99000045	65
66	Rua de teste 10	60	Bairro de teste 3	99000046	66
67	Rua de teste 10	70	Bairro de teste 3	99000047	67
68	Rua de teste 10	80	Bairro de teste 3	99000048	68
69	Rua de teste 10	90	Bairro de teste 3	99000049	69
70	Rua de teste 10	100	Bairro de teste 3	99000050	70
71	Rua de teste 11	110	Bairro de teste 3	99000051	71
72	Rua de teste 11	120	Bairro de teste 3	99000052	72
73	Rua de teste 11	130	Bairro de teste 3	99000053	73
74	Rua de teste 11	140	Bairro de teste 3	99000054	74
75	Rua de teste 11	150	Bairro de teste 3	99000055	75
76	Rua de teste 12	160	Bairro de teste 3	99000056	76
77	Rua de teste 12	170	Bairro de teste 3	99000057	77
78	Rua de teste 12	180	Bairro de teste 3	99000058	78
79	Rua de teste 12	190	Bairro de teste 3	99000059	79
80	Rua de teste 12	200	Bairro de teste 3	99000060	80
81	Rua de teste 13	10	Bairro de teste 4	99000061	81
82	Rua de teste 13	20	Bairro de teste 4	99000062	82
83	Rua de teste 13	30	Bairro de teste 4	99000063	83
84	Rua de teste 13	40	Bairro de teste 4	99000064	84
85	Rua de teste 13	50	Bairro de teste 4	99000065	85
86	Rua de teste 14	60	Bairro de teste 4	99000066	86
87	Rua de teste 14	70	Bairro de teste 4	99000067	87
88	Rua de teste 14	80	Bairro de teste 4	99000068	88
89	Rua de teste 14	90	Bairro de teste 4	99000069	89
90	Rua de teste 14	100	Bairro de teste 4	99000070	90
91	Rua de teste 15	110	Bairro de teste 4	99000071	91
92	Rua de teste 15	120	Bairro de teste 4	99000072	92
93	Rua de teste 15	130	Bairro de teste 4	99000073	93
94	Rua de teste 15	140	Bairro de teste 4	99000074	94
95	Rua de teste 15	150	Bairro de teste 4	99000075	95
96	Rua de teste 16	160	Bairro de teste 4	99000076	96
97	Rua de teste 16	170	Bairro de teste 4	99000077	97
98	Rua de teste 16	180	Bairro de teste 4	99000078	98
99	Rua de teste 16	190	Bairro de teste 4	99000079	99
100	Rua de teste 16	200	Bairro de teste 4	99000080	100
101	Rua de teste 17	10	Bairro de teste 5	99000081	101
102	Rua de teste 17	20	Bairro de teste 5	99000082	102
103	Rua de teste 17	30	Bairro de teste 5	99000083	103
104	Rua de teste 17	40	Bairro de teste 5	99000084	104
105	Rua de teste 17	50	Bairro de teste 5	99000085	105
106	Rua de teste 18	60	Bairro de teste 5	99000086	106
107	Rua de teste 18	70	Bairro de teste 5	99000087	107
108	Rua de teste 18	80	Bairro de teste 5	99000088	108
109	Rua de teste 18	90	Bairro de teste 5	99000089	109
110	Rua de teste 18	100	Bairro de teste 5	99000090	110
111	Rua de teste 19	110	Bairro de teste 5	99000091	111
112	Rua de teste 19	120	Bairro de teste 5	99000092	112
113	Rua de teste 19	130	Bairro de teste 5	99000093	113
114	Rua de teste 19	140	Bairro de teste 5	99000094	114
115	Rua de teste 19	150	Bairro de teste 5	99000095	115
116	Rua de teste 20	160	Bairro de teste 5	99000096	116
117	Rua de teste 20	170	Bairro de teste 5	99000097	117
118	Rua de teste 20	180	Bairro de teste 5	99000098	118
119	Rua de teste 20	190	Bairro de teste 5	99000099	119
120	Rua de teste 20	200	Bairro de teste 5	99000100	120
121	Rua de teste 21	10	Bairro de teste 6	99000101	121
122	Rua de teste 21	20	Bairro de teste 6	99000102	122
123	Rua de teste 21	30	Bairro de teste 6	99000103	123
124	Rua de teste 21	40	Bairro de teste 6	99000104	124
125	Rua de teste 21	50	Bairro de teste 6	99000105	125
126	Rua de teste 22	60	Bairro de teste 6	99000106	126
127	Rua de teste 22	70	Bairro de teste 6	99000107	127
128	Rua de teste 22	80	Bairro de teste 6	99000108	128
129	Rua de teste 22	90	Bairro de teste 6	99000109	129
130	Rua de teste 22	100	Bairro de teste 6	99000110	130
131	Rua de teste 23	110	Bairro de teste 6	99000111	131
132	Rua de teste 23	120	Bairro de teste 6	99000112	132
133	Rua de teste 23	130	Bairro de teste 6	99000113	133
134	Rua de teste 23	140	Bairro de teste 6	99000114	134
135	Rua de teste 23	150	Bairro de teste 6	99000115	135
136	Rua de teste 24	160	Bairro de teste 6	99000116	136
137	Rua de teste 24	170	Bairro de teste 6	99000117	137
138	Rua de teste 24	180	Bairro de teste 6	99000118	138
139	Rua de teste 24	190	Bairro de teste 6	99000119	139
140	Rua de teste 24	200	Bairro de teste 6	99000120	140
141	Rua de teste 25	10	Bairro de teste 7	99000121	141
142	Rua de teste 25	20	Bairro de teste 7	99000122	142
143	Rua de teste 25	30	Bairro de teste 7	99000123	143
144	Rua de teste 25	40	Bairro de teste 7	99000124	144
145	Rua de teste 25	50	Bairro de teste 7	99000125	145
146	Rua de teste 26	60	Bairro de teste 7	99000126	146
147	Rua de teste 26	70	Bairro de teste 7	99000127	147
148	Rua de teste 26	80	Bairro de teste 7	99000128	148
149	Rua de teste 26	90	Bairro de teste 7	99000129	149
150	Rua de teste 26	100	Bairro de teste 7	99000130	150
151	Rua de teste 27	110	Bairro de teste 7	99000131	151
152	Rua de teste 27	120	Bairro de teste 7	99000132	152
153	Rua de teste 27	130	Bairro de teste 7	99000133	153
154	Rua de teste 27	140	Bairro de teste 7	99000134	154
155	Rua de teste 27	150	Bairro de teste 7	99000135	155
156	Rua de teste 28	160	Bairro de teste 7	99000136	156
157	Rua de teste 28	170	Bairro de teste 7	99000137	157
158	Rua de teste 28	180	Bairro de teste 7	99000138	158
159	Rua de teste 28	190	Bairro de teste 7	99000139	159
160	Rua de teste 28	200	Bairro de teste 7	99000140	160
161	Rua de teste 29	10	Bairro de teste 8	99000141	161
162	Rua de teste 29	20	Bairro de teste 8	99000142	162
163	Rua de teste 29	30	Bairro de teste 8	99000143	163
164	Rua de teste 29	40	Bairro de teste 8	99000144	164
165	Rua de teste 29	50	Bairro de teste 8	99000145	165
166	Rua de teste 30	60	Bairro de teste 8	99000146	166
167	Rua de teste 30	70	Bairro de teste 8	99000147	167
168	Rua de teste 30	80	Bairro de teste 8	99000148	168
169	Rua de teste 30	90	Bairro de teste 8	99000149	169
170	Rua de teste 30	100	Bairro de teste 8	99000150	170
171	Rua de teste 31	110	Bairro de teste 8	99000151	171
172	Rua de teste 31	120	Bairro de teste 8	99000152	172
173	Rua de teste 31	130	Bairro de teste 8	99000153	173
174	Rua de teste 31	140	Bairro de teste 8	99000154	174
175	Rua de teste 31	150	Bairro de teste 8	99000155	175
176	Rua de teste 32	160	Bairro de teste 8	99000156	176
177	Rua de teste 32	170	Bairro de teste 8	99000157	177
178	Rua de teste 32	180	Bairro de teste 8	99000158	178
179	Rua de teste 32	190	Bairro de teste 8	99000159	179
180	Rua de teste 32	200	Bairro de teste 8	99000160	180
181	Rua de teste 33	10	Bairro de teste 9	99000161	181
182	Rua de teste 33	20	Bairro de teste 9	99000162	182
183	Rua de teste 33	30	Bairro de teste 9	99000163	183
184	Rua de teste 33	40	Bairro de teste 9	99000164	184
185	Rua de teste 33	50	Bairro de teste 9	99000165	185
186	Rua de teste 34	60	Bairro de teste 9	99000166	186
187	Rua de teste 34	70	Bairro de teste 9	99000167	187
188	Rua de teste 34	80	Bairro de teste 9	99000168	188
189	Rua de teste 34	90	Bairro de teste 9	99000169	189
190	Rua de teste 34	100	Bairro de teste 9	99000170	190
191	Rua de teste 35	110	Bairro de teste 9	99000171	191
192	Rua de teste 35	120	Bairro de teste 9	99000172	192
193	Rua de teste 35	130	Bairro de teste 9	99000173	193
194	Rua de teste 35	140	Bairro de teste 9	99000174	194
195	Rua de teste 35	150	Bairro de teste 9	99000175	195
196	Rua de teste 36	160	Bairro de teste 9	99000176	196
197	Rua de teste 36	170	Bairro de teste 9	99000177	197
198	Rua de teste 36	180	Bairro de teste 9	99000178	198
199	Rua de teste 36	190	Bairro de teste 9	99000179	199
200	Rua de teste 36	200	Bairro de teste 9	99000180	200
\.


--
-- Data for Name: enfermeiro; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.enfermeiro (equipe_medica_id, coren) FROM stdin;
3	COREN-SP 45678
7	COREN-DEMO-1
11	COREN-DEMO-2
15	COREN-DEMO-3
19	COREN-DEMO-4
23	COREN-DEMO-5
27	COREN-DEMO-6
31	COREN-DEMO-7
35	COREN-DEMO-8
39	COREN-DEMO-9
\.


--
-- Data for Name: equipe_medica; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.equipe_medica (id, funcionario_id) FROM stdin;
1	1
2	2
3	3
4	4
5	7
6	8
7	9
8	10
9	13
10	14
11	15
12	16
13	19
14	20
15	21
16	22
17	25
18	26
19	27
20	28
21	31
22	32
23	33
24	34
25	37
26	38
27	39
28	40
29	43
30	44
31	45
32	46
33	49
34	50
35	51
36	52
37	55
38	56
39	57
40	58
\.


--
-- Data for Name: ficha_anamnese; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ficha_anamnese (atendimento_id, queixa_principal, historico_medico, observacoes) FROM stdin;
1	Dor de cabeça há 3 dias	Hipertenso, em acompanhamento	Paciente relatou melhora com repouso
2	Febre e tosse	Sem histórico relevante	Suspeita de virose comum
5	Cansaço relatado	Histórico fictício	Registro de demonstração
6	Desconforto abdominal relatado	Histórico fictício	Registro de demonstração
9	Cansaço relatado	Histórico fictício	Registro de demonstração
10	Desconforto abdominal relatado	Histórico fictício	Registro de demonstração
13	Cansaço relatado	Histórico fictício	Registro de demonstração
14	Desconforto abdominal relatado	Histórico fictício	Registro de demonstração
17	Cansaço relatado	Histórico fictício	Registro de demonstração
18	Desconforto abdominal relatado	Histórico fictício	Registro de demonstração
21	Cansaço relatado	Histórico fictício	Registro de demonstração
22	Desconforto abdominal relatado	Histórico fictício	Registro de demonstração
25	Cansaço relatado	Histórico fictício	Registro de demonstração
26	Desconforto abdominal relatado	Histórico fictício	Registro de demonstração
29	Cansaço relatado	Histórico fictício	Registro de demonstração
30	Desconforto abdominal relatado	Histórico fictício	Registro de demonstração
33	Cansaço relatado	Histórico fictício	Registro de demonstração
34	Desconforto abdominal relatado	Histórico fictício	Registro de demonstração
37	Cansaço relatado	Histórico fictício	Registro de demonstração
38	Desconforto abdominal relatado	Histórico fictício	Registro de demonstração
\.


--
-- Data for Name: funcionario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.funcionario (id, pessoa_id, matricula) FROM stdin;
1	1	F0001
2	5	F0002
3	7	F0003
4	9	F0004
5	11	F0005
6	14	F0006
7	21	DEMO-1-1
8	25	DEMO-1-5
9	27	DEMO-1-7
10	29	DEMO-1-9
11	31	DEMO-1-11
12	34	DEMO-1-14
13	41	DEMO-2-1
14	45	DEMO-2-5
15	47	DEMO-2-7
16	49	DEMO-2-9
17	51	DEMO-2-11
18	54	DEMO-2-14
19	61	DEMO-3-1
20	65	DEMO-3-5
21	67	DEMO-3-7
22	69	DEMO-3-9
23	71	DEMO-3-11
24	74	DEMO-3-14
25	81	DEMO-4-1
26	85	DEMO-4-5
27	87	DEMO-4-7
28	89	DEMO-4-9
29	91	DEMO-4-11
30	94	DEMO-4-14
31	101	DEMO-5-1
32	105	DEMO-5-5
33	107	DEMO-5-7
34	109	DEMO-5-9
35	111	DEMO-5-11
36	114	DEMO-5-14
37	121	DEMO-6-1
38	125	DEMO-6-5
39	127	DEMO-6-7
40	129	DEMO-6-9
41	131	DEMO-6-11
42	134	DEMO-6-14
43	141	DEMO-7-1
44	145	DEMO-7-5
45	147	DEMO-7-7
46	149	DEMO-7-9
47	151	DEMO-7-11
48	154	DEMO-7-14
49	161	DEMO-8-1
50	165	DEMO-8-5
51	167	DEMO-8-7
52	169	DEMO-8-9
53	171	DEMO-8-11
54	174	DEMO-8-14
55	181	DEMO-9-1
56	185	DEMO-9-5
57	187	DEMO-9-7
58	189	DEMO-9-9
59	191	DEMO-9-11
60	194	DEMO-9-14
\.


--
-- Data for Name: funcionario_administrativo; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.funcionario_administrativo (id, funcionario_id, funcao) FROM stdin;
1	1	gestao
2	5	administracao
3	6	seguranca
4	7	gestao
5	11	administracao
6	12	seguranca
7	13	gestao
8	17	administracao
9	18	seguranca
10	19	gestao
11	23	administracao
12	24	seguranca
13	25	gestao
14	29	administracao
15	30	seguranca
16	31	gestao
17	35	administracao
18	36	seguranca
19	37	gestao
20	41	administracao
21	42	seguranca
22	43	gestao
23	47	administracao
24	48	seguranca
25	49	gestao
26	53	administracao
27	54	seguranca
28	55	gestao
29	59	administracao
30	60	seguranca
\.


--
-- Data for Name: medico; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.medico (equipe_medica_id, crm) FROM stdin;
1	CRM-SP 123456
2	CRM-SP 654321
5	CRM-DEMO-1-1
6	CRM-DEMO-1-2
9	CRM-DEMO-2-1
10	CRM-DEMO-2-2
13	CRM-DEMO-3-1
14	CRM-DEMO-3-2
17	CRM-DEMO-4-1
18	CRM-DEMO-4-2
21	CRM-DEMO-5-1
22	CRM-DEMO-5-2
25	CRM-DEMO-6-1
26	CRM-DEMO-6-2
29	CRM-DEMO-7-1
30	CRM-DEMO-7-2
33	CRM-DEMO-8-1
34	CRM-DEMO-8-2
37	CRM-DEMO-9-1
38	CRM-DEMO-9-2
\.


--
-- Data for Name: paciente; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.paciente (id, pessoa_id) FROM stdin;
1	2
2	3
3	4
4	6
5	8
6	10
7	12
8	21
9	22
10	23
11	26
12	28
13	30
14	32
15	41
16	42
17	43
18	46
19	48
20	50
21	52
22	61
23	62
24	63
25	66
26	68
27	70
28	72
29	81
30	82
31	83
32	86
33	88
34	90
35	92
36	101
37	102
38	103
39	106
40	108
41	110
42	112
43	121
44	122
45	123
46	126
47	128
48	130
49	132
50	141
51	142
52	143
53	146
54	148
55	150
56	152
57	161
58	162
59	163
60	166
61	168
62	170
63	172
64	181
65	182
66	183
67	186
68	188
69	190
70	192
\.


--
-- Data for Name: participa; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.participa (atendimento_id, equipe_medica_id, papel) FROM stdin;
1	1	avaliacao
1	3	triagem
2	2	avaliacao
2	4	auxilio
3	1	avaliacao
4	3	triagem
5	5	avaliacao
5	7	triagem
6	6	avaliacao
6	8	auxilio
7	5	avaliacao
8	7	triagem
9	9	avaliacao
9	11	triagem
10	10	avaliacao
10	12	auxilio
11	9	avaliacao
12	11	triagem
13	13	avaliacao
13	15	triagem
14	14	avaliacao
14	16	auxilio
15	13	avaliacao
16	15	triagem
17	17	avaliacao
17	19	triagem
18	18	avaliacao
18	20	auxilio
19	17	avaliacao
20	19	triagem
21	21	avaliacao
21	23	triagem
22	22	avaliacao
22	24	auxilio
23	21	avaliacao
24	23	triagem
25	25	avaliacao
25	27	triagem
26	26	avaliacao
26	28	auxilio
27	25	avaliacao
28	27	triagem
29	29	avaliacao
29	31	triagem
30	30	avaliacao
30	32	auxilio
31	29	avaliacao
32	31	triagem
33	33	avaliacao
33	35	triagem
34	34	avaliacao
34	36	auxilio
35	33	avaliacao
36	35	triagem
37	37	avaliacao
37	39	triagem
38	38	avaliacao
38	40	auxilio
39	37	avaliacao
40	39	triagem
\.


--
-- Data for Name: pessoa; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pessoa (id, cpf, nome_completo, data_nascimento) FROM stdin;
1	23195941082	Marcelo De Oliveira	2000-02-01
2	68657930307	Maria Fernanda Souza Lima	1985-03-12
3	11954083157	João Pedro Santos Oliveira	1992-07-30
4	02685509216	Ana Beatriz Costa Ribeiro	1978-11-05
5	79623379072	Carlos Eduardo Martins Silva	1969-01-22
6	29531048525	Juliana Pereira Almeida	1995-09-14
7	26295062822	Ricardo Henrique Gomes Ferreira	1988-04-08
8	23967071162	Fernanda Lima Cardoso	2001-12-19
9	14982770638	Paulo Roberto Rocha Nunes	1955-06-27
10	79077994653	Luciana Mendes Barbosa	1990-02-11
11	11005335320	Thiago Moreira Azevedo	1997-08-03
12	72660053960	Patricia Gonçalves Duarte	1983-10-25
13	79528593232	Marcelo Vieira Ramos	1975-05-16
14	95797051605	Camila Rodrigues Freitas	1999-07-07
15	58558286116	Bruno Teixeira Machado	1986-03-29
16	09334985607	Aline Barbosa Correia	1993-11-21
17	63403650600	Felipe Carvalho Monteiro	1981-09-02
18	45303511065	Renata Dias Cavalcanti	1970-04-13
19	03412639664	Gustavo Filho Pinto	2003-01-09
20	03199452353	Vanessa Santana Rocha	1989-06-18
21	90000000175	Pessoa de teste 001	1957-09-10
22	90000000256	Pessoa de teste 002	1960-05-20
23	90000000337	Pessoa de teste 003	1963-01-28
24	90000000418	Pessoa de teste 004	1965-10-07
25	90000000507	Pessoa de teste 005	1968-06-16
26	90000000680	Pessoa de teste 006	1971-02-24
27	90000000760	Pessoa de teste 007	1973-11-03
28	90000000841	Pessoa de teste 008	1976-07-13
29	90000000922	Pessoa de teste 009	1979-03-23
30	90000001066	Pessoa de teste 010	1981-11-30
31	90000001147	Pessoa de teste 011	1984-08-09
32	90000001228	Pessoa de teste 012	1987-04-19
33	90000001309	Pessoa de teste 013	1989-12-27
34	90000001490	Pessoa de teste 014	1992-09-05
35	90000001570	Pessoa de teste 015	1995-05-16
36	90000001651	Pessoa de teste 016	1998-01-23
37	90000001732	Pessoa de teste 017	2000-10-02
38	90000001813	Pessoa de teste 018	2003-06-12
39	90000001902	Pessoa de teste 019	2006-02-19
40	90000002038	Pessoa de teste 020	2008-10-29
41	90000002119	Pessoa de teste 021	2011-07-09
42	90000002208	Pessoa de teste 022	2014-03-18
43	90000002380	Pessoa de teste 023	1956-12-10
44	90000002461	Pessoa de teste 024	1959-08-20
45	90000002542	Pessoa de teste 025	1962-04-29
46	90000002623	Pessoa de teste 026	1965-01-06
47	90000002704	Pessoa de teste 027	1967-09-16
48	90000002895	Pessoa de teste 028	1970-05-26
49	90000002976	Pessoa de teste 029	1973-02-02
50	90000003000	Pessoa de teste 030	1975-10-13
51	90000003190	Pessoa de teste 031	1978-06-22
52	90000003271	Pessoa de teste 032	1981-03-01
53	90000003352	Pessoa de teste 033	1983-11-09
54	90000003433	Pessoa de teste 034	1986-07-19
55	90000003514	Pessoa de teste 035	1989-03-28
56	90000003603	Pessoa de teste 036	1991-12-06
57	90000003786	Pessoa de teste 037	1994-08-15
58	90000003867	Pessoa de teste 038	1997-04-24
59	90000003948	Pessoa de teste 039	2000-01-02
60	90000004081	Pessoa de teste 040	2002-09-11
61	90000004162	Pessoa de teste 041	2005-05-21
62	90000004243	Pessoa de teste 042	2008-01-29
63	90000004324	Pessoa de teste 043	2010-10-08
64	90000004405	Pessoa de teste 044	2013-06-17
65	90000004596	Pessoa de teste 045	1956-03-11
66	90000004677	Pessoa de teste 046	1958-11-19
67	90000004758	Pessoa de teste 047	1961-07-29
68	90000004839	Pessoa de teste 048	1964-04-07
69	90000004910	Pessoa de teste 049	1966-12-16
70	90000005053	Pessoa de teste 050	1969-08-25
71	90000005134	Pessoa de teste 051	1972-05-04
72	90000005215	Pessoa de teste 052	1975-01-12
73	90000005304	Pessoa de teste 053	1977-09-21
74	90000005487	Pessoa de teste 054	1980-05-31
75	90000005568	Pessoa de teste 055	1983-02-08
76	90000005649	Pessoa de teste 056	1985-10-18
77	90000005720	Pessoa de teste 057	1988-06-27
78	90000005800	Pessoa de teste 058	1991-03-07
79	90000005991	Pessoa de teste 059	1993-11-14
80	90000006025	Pessoa de teste 060	1996-07-24
81	90000006106	Pessoa de teste 061	1999-04-03
82	90000006297	Pessoa de teste 062	2001-12-11
83	90000006378	Pessoa de teste 063	2004-08-20
84	90000006459	Pessoa de teste 064	2007-04-30
85	90000006530	Pessoa de teste 065	2010-01-07
86	90000006610	Pessoa de teste 066	2012-09-16
87	90000006700	Pessoa de teste 067	1955-06-11
88	90000006882	Pessoa de teste 068	1958-02-18
89	90000006963	Pessoa de teste 069	1960-10-28
90	90000007005	Pessoa de teste 070	1963-07-08
91	90000007188	Pessoa de teste 071	1966-03-17
92	90000007269	Pessoa de teste 072	1968-11-24
93	90000007340	Pessoa de teste 073	1971-08-04
94	90000007420	Pessoa de teste 074	1974-04-13
95	90000007501	Pessoa de teste 075	1976-12-21
96	90000007692	Pessoa de teste 076	1979-08-31
97	90000007773	Pessoa de teste 077	1982-05-10
98	90000007854	Pessoa de teste 078	1985-01-17
99	90000007935	Pessoa de teste 079	1987-09-27
100	90000008079	Pessoa de teste 080	1990-06-06
101	90000008150	Pessoa de teste 081	1993-02-13
102	90000008230	Pessoa de teste 082	1995-10-24
103	90000008311	Pessoa de teste 083	1998-07-03
104	90000008400	Pessoa de teste 084	2001-03-12
105	90000008583	Pessoa de teste 085	2003-11-20
106	90000008664	Pessoa de teste 086	2006-07-30
107	90000008745	Pessoa de teste 087	2009-04-08
108	90000008826	Pessoa de teste 088	2011-12-17
109	90000008907	Pessoa de teste 089	2014-08-26
110	90000009040	Pessoa de teste 090	1957-05-20
111	90000009121	Pessoa de teste 091	1960-01-28
112	90000009202	Pessoa de teste 092	1962-10-07
113	90000009393	Pessoa de teste 093	1965-06-16
114	90000009474	Pessoa de teste 094	1968-02-24
115	90000009555	Pessoa de teste 095	1970-11-03
116	90000009636	Pessoa de teste 096	1973-07-13
117	90000009717	Pessoa de teste 097	1976-03-22
118	90000009806	Pessoa de teste 098	1978-11-30
119	90000009989	Pessoa de teste 099	1981-08-09
120	90000010057	Pessoa de teste 100	1984-04-18
121	90000010138	Pessoa de teste 101	1986-12-27
122	90000010219	Pessoa de teste 102	1989-09-05
123	90000010308	Pessoa de teste 103	1992-05-15
124	90000010480	Pessoa de teste 104	1995-01-23
125	90000010561	Pessoa de teste 105	1997-10-02
126	90000010642	Pessoa de teste 106	2000-06-11
127	90000010723	Pessoa de teste 107	2003-02-19
128	90000010804	Pessoa de teste 108	2005-10-29
129	90000010995	Pessoa de teste 109	2008-07-08
130	90000011029	Pessoa de teste 110	2011-03-18
131	90000011100	Pessoa de teste 111	2013-11-25
132	90000011290	Pessoa de teste 112	1956-08-19
133	90000011371	Pessoa de teste 113	1959-04-29
134	90000011452	Pessoa de teste 114	1962-01-06
135	90000011533	Pessoa de teste 115	1964-09-15
136	90000011614	Pessoa de teste 116	1967-05-26
137	90000011703	Pessoa de teste 117	1970-02-02
138	90000011886	Pessoa de teste 118	1972-10-12
139	90000011967	Pessoa de teste 119	1975-06-22
140	90000012009	Pessoa de teste 120	1978-03-01
141	90000012181	Pessoa de teste 121	1980-11-08
142	90000012262	Pessoa de teste 122	1983-07-19
143	90000012343	Pessoa de teste 123	1986-03-28
144	90000012424	Pessoa de teste 124	1988-12-05
145	90000012505	Pessoa de teste 125	1991-08-15
146	90000012696	Pessoa de teste 126	1994-04-24
147	90000012777	Pessoa de teste 127	1997-01-01
148	90000012858	Pessoa de teste 128	1999-09-11
149	90000012939	Pessoa de teste 129	2002-05-21
150	90000013072	Pessoa de teste 130	2005-01-28
151	90000013153	Pessoa de teste 131	2007-10-08
152	90000013234	Pessoa de teste 132	2010-06-17
153	90000013315	Pessoa de teste 133	2013-02-24
154	90000013404	Pessoa de teste 134	1955-11-19
155	90000013587	Pessoa de teste 135	1958-07-29
156	90000013668	Pessoa de teste 136	1961-04-07
157	90000013749	Pessoa de teste 137	1963-12-16
158	90000013820	Pessoa de teste 138	1966-08-25
159	90000013900	Pessoa de teste 139	1969-05-04
160	90000014044	Pessoa de teste 140	1972-01-12
161	90000014125	Pessoa de teste 141	1974-09-21
162	90000014206	Pessoa de teste 142	1977-05-31
163	90000014397	Pessoa de teste 143	1980-02-08
164	90000014478	Pessoa de teste 144	1982-10-18
165	90000014559	Pessoa de teste 145	1985-06-27
166	90000014630	Pessoa de teste 146	1988-03-06
167	90000014710	Pessoa de teste 147	1990-11-14
168	90000014800	Pessoa de teste 148	1993-07-24
169	90000014982	Pessoa de teste 149	1996-04-02
170	90000015016	Pessoa de teste 150	1998-12-11
171	90000015105	Pessoa de teste 151	2001-08-20
172	90000015288	Pessoa de teste 152	2004-04-29
173	90000015369	Pessoa de teste 153	2007-01-07
174	90000015440	Pessoa de teste 154	2009-09-16
175	90000015520	Pessoa de teste 155	2012-05-26
176	90000015601	Pessoa de teste 156	1955-02-18
177	90000015792	Pessoa de teste 157	1957-10-28
178	90000015873	Pessoa de teste 158	1960-07-07
179	90000015954	Pessoa de teste 159	1963-03-17
180	90000016098	Pessoa de teste 160	1965-11-24
181	90000016179	Pessoa de teste 161	1968-08-03
182	90000016250	Pessoa de teste 162	1971-04-13
183	90000016330	Pessoa de teste 163	1973-12-21
184	90000016411	Pessoa de teste 164	1976-08-30
185	90000016500	Pessoa de teste 165	1979-05-10
186	90000016683	Pessoa de teste 166	1982-01-17
187	90000016764	Pessoa de teste 167	1984-09-26
188	90000016845	Pessoa de teste 168	1987-06-06
189	90000016926	Pessoa de teste 169	1990-02-13
190	90000017060	Pessoa de teste 170	1992-10-23
191	90000017140	Pessoa de teste 171	1995-07-03
192	90000017221	Pessoa de teste 172	1998-03-12
193	90000017302	Pessoa de teste 173	2000-11-19
194	90000017493	Pessoa de teste 174	2003-07-30
195	90000017574	Pessoa de teste 175	2006-04-08
196	90000017655	Pessoa de teste 176	2008-12-16
197	90000017736	Pessoa de teste 177	2011-08-26
198	90000017817	Pessoa de teste 178	2014-05-05
199	90000017906	Pessoa de teste 179	1957-01-27
200	90000018031	Pessoa de teste 180	1959-10-07
\.


--
-- Data for Name: receita; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.receita (id, data_emissao, conteudo, atendimento_id, medico_id) FROM stdin;
1	2026-10-05	Dipirona 500mg - 1 cp de 8/8h por 3 dias, se dor	1	1
2	2026-10-12	Paracetamol 750mg - 1 cp de 6/6h por 5 dias	3	1
3	2026-10-05	Amoxicilina 500mg - 1 cp de 12/12h por 7 dias	2	2
4	2026-08-03	Prescrição fictícia A para demonstração do sistema	5	5
5	2026-08-04	Prescrição fictícia B para demonstração do sistema	6	6
6	2026-08-05	Prescrição fictícia de retorno	7	5
7	2026-08-10	Prescrição fictícia A para demonstração do sistema	9	9
8	2026-08-11	Prescrição fictícia B para demonstração do sistema	10	10
9	2026-08-12	Prescrição fictícia de retorno	11	9
10	2026-08-17	Prescrição fictícia A para demonstração do sistema	13	13
11	2026-08-18	Prescrição fictícia B para demonstração do sistema	14	14
12	2026-08-19	Prescrição fictícia de retorno	15	13
13	2026-08-24	Prescrição fictícia A para demonstração do sistema	17	17
14	2026-08-25	Prescrição fictícia B para demonstração do sistema	18	18
15	2026-08-26	Prescrição fictícia de retorno	19	17
16	2026-08-31	Prescrição fictícia A para demonstração do sistema	21	21
17	2026-09-01	Prescrição fictícia B para demonstração do sistema	22	22
18	2026-09-02	Prescrição fictícia de retorno	23	21
19	2026-09-07	Prescrição fictícia A para demonstração do sistema	25	25
20	2026-09-08	Prescrição fictícia B para demonstração do sistema	26	26
21	2026-09-09	Prescrição fictícia de retorno	27	25
22	2026-09-14	Prescrição fictícia A para demonstração do sistema	29	29
23	2026-09-15	Prescrição fictícia B para demonstração do sistema	30	30
24	2026-09-16	Prescrição fictícia de retorno	31	29
25	2026-09-21	Prescrição fictícia A para demonstração do sistema	33	33
26	2026-09-22	Prescrição fictícia B para demonstração do sistema	34	34
27	2026-09-23	Prescrição fictícia de retorno	35	33
28	2026-09-28	Prescrição fictícia A para demonstração do sistema	37	37
29	2026-09-29	Prescrição fictícia B para demonstração do sistema	38	38
30	2026-09-30	Prescrição fictícia de retorno	39	37
\.


--
-- Data for Name: tecnico_enfermagem; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tecnico_enfermagem (equipe_medica_id, identificacao_funcao) FROM stdin;
4	Técnico em enfermagem - centro cirúrgico
8	Técnico de enfermagem - demonstração
12	Técnico de enfermagem - demonstração
16	Técnico de enfermagem - demonstração
20	Técnico de enfermagem - demonstração
24	Técnico de enfermagem - demonstração
28	Técnico de enfermagem - demonstração
32	Técnico de enfermagem - demonstração
36	Técnico de enfermagem - demonstração
40	Técnico de enfermagem - demonstração
\.


--
-- Data for Name: telefone; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.telefone (id, numero, pessoa_id) FROM stdin;
1	11987654321	1
2	1134567890	1
3	11976543210	2
4	11965432109	3
5	11911112222	3
6	11954321098	5
7	11943210987	7
8	11932109876	9
9	1133334444	9
10	11921098765	10
11	00000000001	21
12	00000000002	21
13	00000000003	22
14	00000000004	23
15	00000000005	23
16	00000000006	25
17	00000000007	27
18	00000000008	29
19	00000000009	29
20	00000000010	30
21	00000000011	41
22	00000000012	41
23	00000000013	42
24	00000000014	43
25	00000000015	43
26	00000000016	45
27	00000000017	47
28	00000000018	49
29	00000000019	49
30	00000000020	50
31	00000000021	61
32	00000000022	61
33	00000000023	62
34	00000000024	63
35	00000000025	63
36	00000000026	65
37	00000000027	67
38	00000000028	69
39	00000000029	69
40	00000000030	70
41	00000000031	81
42	00000000032	81
43	00000000033	82
44	00000000034	83
45	00000000035	83
46	00000000036	85
47	00000000037	87
48	00000000038	89
49	00000000039	89
50	00000000040	90
51	00000000041	101
52	00000000042	101
53	00000000043	102
54	00000000044	103
55	00000000045	103
56	00000000046	105
57	00000000047	107
58	00000000048	109
59	00000000049	109
60	00000000050	110
61	00000000051	121
62	00000000052	121
63	00000000053	122
64	00000000054	123
65	00000000055	123
66	00000000056	125
67	00000000057	127
68	00000000058	129
69	00000000059	129
70	00000000060	130
71	00000000061	141
72	00000000062	141
73	00000000063	142
74	00000000064	143
75	00000000065	143
76	00000000066	145
77	00000000067	147
78	00000000068	149
79	00000000069	149
80	00000000070	150
81	00000000071	161
82	00000000072	161
83	00000000073	162
84	00000000074	163
85	00000000075	163
86	00000000076	165
87	00000000077	167
88	00000000078	169
89	00000000079	169
90	00000000080	170
91	00000000081	181
92	00000000082	181
93	00000000083	182
94	00000000084	183
95	00000000085	183
96	00000000086	185
97	00000000087	187
98	00000000088	189
99	00000000089	189
100	00000000090	190
\.


--
-- Name: atendimento_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.atendimento_id_seq', 40, true);


--
-- Name: endereco_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.endereco_id_seq', 200, true);


--
-- Name: equipe_medica_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.equipe_medica_id_seq', 40, true);


--
-- Name: funcionario_administrativo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.funcionario_administrativo_id_seq', 30, true);


--
-- Name: funcionario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.funcionario_id_seq', 60, true);


--
-- Name: paciente_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.paciente_id_seq', 70, true);


--
-- Name: pessoa_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pessoa_id_seq', 200, true);


--
-- Name: receita_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.receita_id_seq', 30, true);


--
-- Name: telefone_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.telefone_id_seq', 100, true);


--
-- Name: atendimento atendimento_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.atendimento
    ADD CONSTRAINT atendimento_pkey PRIMARY KEY (id);


--
-- Name: endereco endereco_pessoa_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.endereco
    ADD CONSTRAINT endereco_pessoa_id_key UNIQUE (pessoa_id);


--
-- Name: endereco endereco_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.endereco
    ADD CONSTRAINT endereco_pkey PRIMARY KEY (id);


--
-- Name: enfermeiro enfermeiro_coren_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.enfermeiro
    ADD CONSTRAINT enfermeiro_coren_key UNIQUE (coren);


--
-- Name: enfermeiro enfermeiro_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.enfermeiro
    ADD CONSTRAINT enfermeiro_pkey PRIMARY KEY (equipe_medica_id);


--
-- Name: equipe_medica equipe_medica_funcionario_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.equipe_medica
    ADD CONSTRAINT equipe_medica_funcionario_id_key UNIQUE (funcionario_id);


--
-- Name: equipe_medica equipe_medica_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.equipe_medica
    ADD CONSTRAINT equipe_medica_pkey PRIMARY KEY (id);


--
-- Name: ficha_anamnese ficha_anamnese_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ficha_anamnese
    ADD CONSTRAINT ficha_anamnese_pkey PRIMARY KEY (atendimento_id);


--
-- Name: funcionario_administrativo funcionario_administrativo_funcionario_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.funcionario_administrativo
    ADD CONSTRAINT funcionario_administrativo_funcionario_id_key UNIQUE (funcionario_id);


--
-- Name: funcionario_administrativo funcionario_administrativo_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.funcionario_administrativo
    ADD CONSTRAINT funcionario_administrativo_pkey PRIMARY KEY (id);


--
-- Name: funcionario funcionario_matricula_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.funcionario
    ADD CONSTRAINT funcionario_matricula_key UNIQUE (matricula);


--
-- Name: funcionario funcionario_pessoa_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.funcionario
    ADD CONSTRAINT funcionario_pessoa_id_key UNIQUE (pessoa_id);


--
-- Name: funcionario funcionario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.funcionario
    ADD CONSTRAINT funcionario_pkey PRIMARY KEY (id);


--
-- Name: medico medico_crm_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medico
    ADD CONSTRAINT medico_crm_key UNIQUE (crm);


--
-- Name: medico medico_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medico
    ADD CONSTRAINT medico_pkey PRIMARY KEY (equipe_medica_id);


--
-- Name: paciente paciente_pessoa_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paciente
    ADD CONSTRAINT paciente_pessoa_id_key UNIQUE (pessoa_id);


--
-- Name: paciente paciente_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paciente
    ADD CONSTRAINT paciente_pkey PRIMARY KEY (id);


--
-- Name: pessoa pessoa_cpf_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pessoa
    ADD CONSTRAINT pessoa_cpf_key UNIQUE (cpf);


--
-- Name: pessoa pessoa_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pessoa
    ADD CONSTRAINT pessoa_pkey PRIMARY KEY (id);


--
-- Name: participa pk_participa; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.participa
    ADD CONSTRAINT pk_participa PRIMARY KEY (atendimento_id, equipe_medica_id);


--
-- Name: receita receita_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receita
    ADD CONSTRAINT receita_pkey PRIMARY KEY (id);


--
-- Name: tecnico_enfermagem tecnico_enfermagem_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tecnico_enfermagem
    ADD CONSTRAINT tecnico_enfermagem_pkey PRIMARY KEY (equipe_medica_id);


--
-- Name: telefone telefone_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.telefone
    ADD CONSTRAINT telefone_pkey PRIMARY KEY (id);


--
-- Name: atendimento_pessoa_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX atendimento_pessoa_idx ON public.atendimento USING btree (paciente_id);


--
-- Name: participa_equipe_medica_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX participa_equipe_medica_idx ON public.participa USING btree (equipe_medica_id);


--
-- Name: receita_atendimento_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX receita_atendimento_idx ON public.receita USING btree (atendimento_id);


--
-- Name: receita_medico_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX receita_medico_idx ON public.receita USING btree (medico_id);


--
-- Name: telefone_pessoa_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX telefone_pessoa_idx ON public.telefone USING btree (pessoa_id);


--
-- Name: pessoa trg_pessoa_valida_cpf; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_pessoa_valida_cpf BEFORE INSERT OR UPDATE OF cpf ON public.pessoa FOR EACH ROW EXECUTE FUNCTION public.fn_valida_cpf();


--
-- Name: pessoa trg_pessoa_valida_data_nascimento; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_pessoa_valida_data_nascimento BEFORE INSERT OR UPDATE OF data_nascimento ON public.pessoa FOR EACH ROW EXECUTE FUNCTION public.fn_valida_nascimento();


--
-- Name: funcionario_administrativo fk_administrativo_funcionario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.funcionario_administrativo
    ADD CONSTRAINT fk_administrativo_funcionario FOREIGN KEY (funcionario_id) REFERENCES public.funcionario(id);


--
-- Name: atendimento fk_atendimento_paciente; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.atendimento
    ADD CONSTRAINT fk_atendimento_paciente FOREIGN KEY (paciente_id) REFERENCES public.paciente(id);


--
-- Name: endereco fk_endereco_pessoa; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.endereco
    ADD CONSTRAINT fk_endereco_pessoa FOREIGN KEY (pessoa_id) REFERENCES public.pessoa(id);


--
-- Name: enfermeiro fk_enfermeiro_equipe; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.enfermeiro
    ADD CONSTRAINT fk_enfermeiro_equipe FOREIGN KEY (equipe_medica_id) REFERENCES public.equipe_medica(id);


--
-- Name: equipe_medica fk_equipe_funcionario; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.equipe_medica
    ADD CONSTRAINT fk_equipe_funcionario FOREIGN KEY (funcionario_id) REFERENCES public.funcionario(id);


--
-- Name: ficha_anamnese fk_ficha_atendimento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ficha_anamnese
    ADD CONSTRAINT fk_ficha_atendimento FOREIGN KEY (atendimento_id) REFERENCES public.atendimento(id);


--
-- Name: funcionario fk_funcionario_pessoa; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.funcionario
    ADD CONSTRAINT fk_funcionario_pessoa FOREIGN KEY (pessoa_id) REFERENCES public.pessoa(id);


--
-- Name: medico fk_medico_equipe; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medico
    ADD CONSTRAINT fk_medico_equipe FOREIGN KEY (equipe_medica_id) REFERENCES public.equipe_medica(id);


--
-- Name: paciente fk_paciente_pessoa; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paciente
    ADD CONSTRAINT fk_paciente_pessoa FOREIGN KEY (pessoa_id) REFERENCES public.pessoa(id);


--
-- Name: participa fk_participa_atendimento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.participa
    ADD CONSTRAINT fk_participa_atendimento FOREIGN KEY (atendimento_id) REFERENCES public.atendimento(id);


--
-- Name: participa fk_participa_equipe; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.participa
    ADD CONSTRAINT fk_participa_equipe FOREIGN KEY (equipe_medica_id) REFERENCES public.equipe_medica(id);


--
-- Name: receita fk_receita_atendimento; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receita
    ADD CONSTRAINT fk_receita_atendimento FOREIGN KEY (atendimento_id) REFERENCES public.atendimento(id);


--
-- Name: receita fk_receita_medico; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receita
    ADD CONSTRAINT fk_receita_medico FOREIGN KEY (medico_id) REFERENCES public.medico(equipe_medica_id);


--
-- Name: tecnico_enfermagem fk_tecnico_equipe; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tecnico_enfermagem
    ADD CONSTRAINT fk_tecnico_equipe FOREIGN KEY (equipe_medica_id) REFERENCES public.equipe_medica(id);


--
-- Name: telefone fk_telefone_pessoa; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.telefone
    ADD CONSTRAINT fk_telefone_pessoa FOREIGN KEY (pessoa_id) REFERENCES public.pessoa(id);


--
-- PostgreSQL database dump complete
--

\unrestrict xupmIloEbpg2OaMBtIaNSnXkAyt0sBoaAKt54hskZlSNlg1PX5Ctoac9La10PS2

