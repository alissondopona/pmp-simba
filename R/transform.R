# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#                           Script para a transformação dos dados
# 
# O objetivo desse script é realizar a extração dos dados do Programa de Monitoramento das Prais
# através da API pública do Sistema de Informação de Monitoramento da Bióta Aquática (SIMBA)
# construindo uma função para acessar a API com alguns filtros possíveis.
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


# Salvando o arquivo
saveRDS(dados1, 
        file.path("/home/alisson/MEGA/Projects/pmp-simba/data/processed/simba_processed.rds"))
  
# Salvando a geometria, nós seremos brigado a carregar o pacote `sf` para carregar os dados.





