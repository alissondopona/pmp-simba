CREATE DATABASE pmp_simba

CREATE TABLE IF NOT EXISTS public.instituicao
    (
    instituicao_id character varying(30) NOT NULL,
    datasetname character varying(20) NOT NULL,
    PRIMARY KEY (instituicao_id)
    );

CREATE TABLE IF NOT EXISTS public.fauna
    (
    especie character varying(50) NOT NULL,
    genero character varying(25),
    familia character varying(20),
    ordem character varying(20),
    classe character varying(20),
    tax_rank character varying(50),
    PRIMARY KEY (especie)
    );

CREATE TABLE IF NOT EXISTS public.ocorrencia
    (
    ocorrencia_id integer NOT NULL,
    sexo character varying(15),
    habitat character varying(10),
    estagio_desenvolvimento character varying(15),
    esforco character varying(15),
    quantidade_organismo integer,
    individual_count integer,
    estado character varying(25),
    cidade character varying(75),
    praia character varying(110),
    lat DOUBLE PRECISION,
    long DOUBLE PRECISION,
    data date,
    mes integer,
    ano integer,
    instituicao_fk character varying(25),
    especie_fk character varying(30),
    PRIMARY KEY (ocorrencia_id)
    );

CREATE TABLE IF NOT EXISTS public.biometria
    (
    biometria_id integer NOT NULL,
    data_biometria date,
    valor numeric,
    tipo character varying(25),
    unidade character varying(15),
    ocorrencia_id_fk integer,
    PRIMARY KEY (biometria_id)
    );

ALTER TABLE IF EXISTS public.ocorrencia
    ADD CONSTRAINT intituicao_fk FOREIGN KEY (instituicao_fk)
    REFERENCES public.instituicao (instituicao_id) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION
    NOT VALID;


ALTER TABLE IF EXISTS public.ocorrencia
    ADD CONSTRAINT especie_fk FOREIGN KEY (especie_fk)
    REFERENCES public.fauna (especie) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION
    NOT VALID;


ALTER TABLE IF EXISTS public.biometria
    ADD CONSTRAINT ocorrencia_id_fk FOREIGN KEY (ocorrencia_id_fk)
    REFERENCES public.ocorrencia (ocorrencia_id) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION
    NOT VALID;

