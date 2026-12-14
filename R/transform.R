# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#                           Script para a transformação dos dados
# 
# O objetivo desse script é realizar a extração dos dados do Programa de Monitoramento das Prais
# através da API pública do Sistema de Informação de Monitoramento da Bióta Aquática (SIMBA)
# construindo uma função para acessar a API com alguns filtros possíveis.
#
# Ao salvar a geometria, precisaremos carregar o pacote `sf` para carregar os dados
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# As seguintes variáveis foram removidas por não serem necessárias para o atual exercício
#
#     Variável `type` - tem apenas um nível
#     Variável `modified` pois é a data da última modificação
#     Variável `languade` - tem apenas um nível
#     Variável `ownerInstitutionCode` e `ownerInstitutionCode` na prática são as mesmas.
#     Variável `basisOfRecord` tem apenas um nível
#     Variável `dynamicProperties` tem dados adicionais em formato JSON. Há dados de desova.
#     Variável `occurrenceID` é o ID da ocorrência, mas n entendi realmente o que ela é.
#     Variável `recordNumber` é a mesma de `organismID`
#     Variável `recordedBy` é o nome da pessoa que fez o registro
#     Variável `organismQuantityType` tem só um nível
#     Variável `associatedMedia` é de mídia
#     Variável `occurrenceRemarks` é de observações
#     Variável `organismScope` tem apenas um nível
#     Variável `eventID` é a identificação do acionamento/monitoramento
#     Variável `parentEventID` parece ser a mesma do organismID
#     Variavel `fieldNumber` é o número da ficha
#     Variável `eventRemarks` mostra informações sobre o evento
#     Variável `locationID` é o trecho da praia que ocorreu a ocorrência
#     Variável `continent` é o continente tem apenas um nível
#     Variável `country` é o país tem apenas um nível
#     Variável `countryCode` é o código do país tem apenas um nível
#     Variável `geodeticDatum` indica o datum geodésico. tem apenas um nível7
#     Variável `kingdom` representa o reino taxnômico, que no caso é só um
#     Variável `phylum` representa o filo, que no caso é só um: cordata
#     Variável `specificEpithet` é o epìfeto, ou seja, a espécie sem gênero.
#     variável `measurementDeterminedBy` é o nome de quem fez a biometria

# ~~~~~~~~~~~ Load the packages
library(sf)
library(lubridate)
library(dplyr)
library(DBI)
library(RPostgres)
library(usethis)


# ~~~~~~~~~~ Load environment variables
readRenviron("~/.Renviron")

# ~~~~~~~~~~ Load the dataset

dados <- readRDS("data/raw/simba_data_raw.rds")


dados1 <- dados |> # Retirando NAs
  filter(!is.na(class)) |> # Selecionando as variáveis
  select(
    "institutionCode",
    "datasetName",
    "individualCount",
    "organismQuantity",
    "organismID",
    "event",
    "eventDate",
    "stateProvince",
    "municipality",
    "locality",
    "decimalLatitude",
    "decimalLongitude",
    "habitat",
    "scientificName",
    "sex",
    "lifeStage",
    "kingdom",
    "phylum",
    "class",
    "order",
    "family",
    "genus",
    "taxonRank",
    "measurementID",
    "measurementType",
    "measurementValue",
    "measurementUnit",
    "measurementDeterminedDate",
  ) |> # Renomeando as variáveis selecionadas
  rename(
    instituicao_id = institutionCode,
    datasetname = datasetName,
    individual_count = individualCount,
    quantidade_organismo = organismQuantity,
    ocorrencia_id = organismID,
    esforco = event,
    data = eventDate,
    estado = stateProvince,
    cidade = municipality,
    praia = locality,
    lat = decimalLatitude,
    long = decimalLongitude,
    sexo = sex,
    estagio_desenvolvimento = lifeStage,
    habitat = habitat,
    especie = scientificName,
    reino = kingdom,
    filo = phylum,
    classe = class,
    ordem = order,
    familia = family,
    genero = genus,
    tax_rank = taxonRank,
    biometria_id = measurementID,
    tipo = measurementType,
    valor = measurementValue,
    unidade = measurementUnit,
    data_biometria = measurementDeterminedDate
  ) |> # Transformando o tipo dos dados
  mutate(
         lat = as.numeric(as.character(lat)),
         long = as.numeric(as.character(long)),
         data = date(data),
         month = month(data),
         year = year(data),
         individual_count = as.integer(individual_count),
         quantidade_organismo = as.integer(quantidade_organismo)
  ) |> # Padronizando os nomes das instituições
    mutate(instituicao_id = 
             recode(
      instituicao_id,
    "Ambipar Response" = "Ambipar",
    "Argonauta" = "Argonauta",
    "Associação de Pesquisa e Preservação de Ecossistemas Aquáticos - AQUASIS" = "Aquasis",
    "BIOPESCA" = "Biopesca",
    "Biota" = "Biota",
    "CTA Meio Ambiente" = "CTA",
    "FMA" = "FMA",
    "Fundação Projeto Tamar - FPT" = "Tamar",
    "GREMAR" = "Gremar",
    "IMA" = "IMA",
    "Instituto Albatroz" = "Instituto Albatroz",
    "Instituto Baleia Jubarte - IBJ" = "Instituto Baleia Jubarte",
    "Instituto BW para a Conservação e Medicina da Fauna Marinha - IBW / Grupo de Estudos de Mamíferos Marinhos - GEMM Lagos" = "IBW",
    "Instituto de Pesquisa e Conservação Marinha - IPCMar" = "IPCMar",
    "Instituto de Pesquisa e Reabilitação de Animais Marinhos - IPRAM" = "IPRAM",
    "Instituto Orca" = "Instituto Orca",
    "IOUSP" = "IOUSP",
    "IPeC" = "IPeC",
    "PBF - Instituto Australis" = "Instituto Australis",
    "R3 ANIMAL" = "R3 Animal",
    "Rede de Encalhes de Mamíferos Aquáticos do Sudeste" = "REMAS",
    "REMASE" = "REMASE",
    "TAMAR" = "Tamar",
    "Trecho 01" = "UDESC",
    "Trecho 02" = "Instituto Australis",
    "Trecho 03" = "R3 Animal",
    "Trecho 04" = "Univali",
    "Trecho 05" = "Univille",
    "Trecho 06" = "UFPR",
    "Trecho 07" = "IPeC",
    "Trecho 08" = "Biopesca",
    "Trecho 09" = "Gremar",
    "Trecho 10" = "Argonauta",
    "Trecho 11 - Econservation" = "Econservation",
    "Trecho 12 - Econservation" = "Econservation",
    "Trecho 13 -  Econservation" = "Econservation",
    "Trecho 14 - Econservation" = "Econservation",
    "Trecho 15 - Econservation" = "Econservation",
    "UDESC" = "UDESC",
    "UFPR" = "UFPR",
    "Univali" = "Univali",
    "Universidade do Estado do Rio Grande do Norte - UERN" = "UERN",
    "UNIVILLE" = "Univille",
    "Visão Ambiental Consultoria Ltda" = "VAC",
  ))


# ~~~~~~~~~~~ Salvando o arquivo
saveRDS(dados1, 
        file.path("/home/alisson/MEGA/Projects/pmp-simba/data/processed/simba_processed.rds"))
  
# ~~~~~~~~~~~~~~~~~ Creating Database
con <- DBI::dbConnect(
  RPostgres::Postgres(),
  dbname = "postgres",
  host = Sys.getenv("DB_HOST"),
  port = 5432,
  user = Sys.getenv("DB_USER"),
  password = Sys.getenv("DB_PASSWORD")
)

DBI::dbExecute(con,
               "CREATE DATABASE pmp_simba")

dbDisconnect(con)

simba_bd <- DBI::dbConnect(
  RPostgres::Postgres(),
  dbname = "pmp_simba",
  host = Sys.getenv("DB_HOST"),
  port = 5432,
  user = Sys.getenv("DB_USER"),
  password = Sys.getenv("DB_PASSWORD")
)

dbGetQuery(simba_bd,
    "CREATE TABLE IF NOT EXISTS public.instituicao
    (
    instituicao_id character varying(30) NOT NULL,
    datasetname character varying(20) NOT NULL,
    PRIMARY KEY (instituicao_id)
    );"
  )
    
dbGetQuery(simba_bd,
    "CREATE TABLE IF NOT EXISTS public.fauna
    (
    especie character varying(50) NOT NULL,
    genero character varying(25),
    familia character varying(20),
    ordem character varying(20),
    classe character varying(20),
    tax_ranck character varying(50),
    PRIMARY KEY (especie)
    );"
  )

dbGetQuery(simba_bd,
           "CREATE TABLE IF NOT EXISTS public.ocorrencia
    (
    ocorrencia_id integer NOT NULL,
    sexo character varying(15),
    habitat character varying(10),
    estagio_desenvolvimento character varying(15),
    esforco character varying(15),
    quantidade_organismo integer,
    individual_count integer,
    estado character varying(20),
    cidade character varying(25),
    praia character varying(25),
    lat integer,
    long integer,
    data date,
    instituicao_fk character varying(30),
    especie_fk character varying(50),
    PRIMARY KEY (ocorrencia_id)
    );"
  )

dbGetQuery(simba_bd,
    "CREATE TABLE IF NOT EXISTS public.biometria
    (
    biometria_id integer NOT NULL,
    data_biometria date,
    valor numeric,
    tipo character varying(25),
    unidade character varying(15),
    ocorrencia_id_fk integer,
    PRIMARY KEY (biometria_id)
    );"
  )


dbGetQuery(simba_bd,
    "ALTER TABLE IF EXISTS public.ocorrencia
    ADD CONSTRAINT intituicao_fk FOREIGN KEY (instituicao_fk)
    REFERENCES public.instituicao (instituicao_id) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION
    NOT VALID;"
           )

dbGetQuery(simba_bd,
    "ALTER TABLE IF EXISTS public.ocorrencia
    ADD CONSTRAINT especie_fk FOREIGN KEY (especie_fk)
    REFERENCES public.fauna (especie) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION
    NOT VALID;"
    )

dbGetQuery(simba_bd,
    "ALTER TABLE IF EXISTS public.biometria
    ADD CONSTRAINT ocorrencia_id_fk FOREIGN KEY (ocorrencia_id_fk)
    REFERENCES public.ocorrencia (ocorrencia_id) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION
    NOT VALID;"
    )



# Para adicionar o dataframe no banco de dados
# dbAppendTable(simba_bd, "instituicao", instituicao)








