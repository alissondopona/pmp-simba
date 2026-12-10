# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Load Packages
library(httr)
library(xml2)
library(tibble)
library(purrr)
library(dplyr)
library(lubridate)
library(sf)
library(ggplot2)

# https://www.youtube.com/watch?v=MrFxr75Mot8&t=69s 
# Estudar Paginação API com Limite e Offset

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Criando a função
# Função para coletar as ocorrências. Nela, os argumentos são os filtros utilizados

get_ocorrencias <- function(instituicao = NULL, 
                            municipio = NULL,
                            praia = NULL,
                            data_inicio = NULL,
                            data_final = NULL,
                            classe = NULL,
                            ordem = NULL,
                            familia = NULL,
                            genero = NULL,
                            especie = NULL,
                            sexo = NULL, 
                            limite = 1000, # Limite de observações em 1000 como padrão. 
                            off_set = 0){
  
  # URL base da API
  url_base <- "https://simba.petrobras.com.br/simba/web/api/v1/occurrences/public"
  
  # Essa api retorna dados no formato XLM. A Raiz é `SimpleDarwinCoreSet`. Cada registro de Ocorrência é nomeado como `SimpleDarwinCore`. Os termos seguem o seguinte padrão:
  ns <- c(sdr = "http://rs.tdwg.org/dwc/xsd/simpledarwincore/",
          dwc = "http://rs.tdwg.org/dwc/terms/", # Termos de biodiversidade
          dc  = "http://purl.org/dc/terms/")
  
                                    # Query permite formatação correta da url da API
  query_simba <- list(
    "institution_code" = instituicao,
    "municipality" = municipio,
    "beach" = praia,
    "start_date" = data_inicio,
    "end_date" = data_final,
    "class" = classe,
    "order" = ordem,
    "family" = familia,
    "genus" = genero,
    "scientific_name" = especie,
    "gender" = sexo,
    "limit" = limite,
    "offset" = off_set
  )                                 # Acessando a API. Ele elimina elementos NULL da query.
                                    
  response <- httr::GET(url_base,
                        query = query_simba
                        )
  
  httr::stop_for_status(response)
  
                                    # Acessando o resultado do acesso
  conteudo <- content(response,
          as = "text",
          encoding = "UTF-8")
  
                                    # Algumas espécies são raras, e alguns caracteres podem confundir os padrões de escrita da XML. Os códigos abaixo tentam resolver isso.
  conteudo <- gsub("<(?![A-Za-z_/?!])", "&lt;", 
                   conteudo, 
                   perl = TRUE) # Alguns registros aparece `<`, o que confunde a chamada
  conteudo <- gsub("&(?!(amp|lt|gt|quot|apos|#[0-9]+|#x[0-9A-Fa-f]+);)", 
                   "&amp;", 
                   conteudo, 
                   perl = TRUE) # O mesmo, mas no caso para `&`, o que confunde a chamada
  
                                    # Lendo o conteúdo
  dados <- read_xml(conteudo)
  
                                    # Acessando as ocorrências
  records <- xml_find_all(dados, "//sdr:SimpleDarwinRecord", 
                          ns) # Apelido `sdr` foi dado por mim
  
                                    # Transforma em um dataframe
  resultado <- map_dfr(records, function(r) {
    campos <- xml_children(r) # Aqui ele seleciona os "filhos" da ocorrência
    v <- setNames(xml_text(campos), 
                  xml_name(campos)) # Extrai o texto e o nome da coluna
    as.list(v[!duplicated(names(v))]) # Evita campo duplicado.
  }) |> 
    select("datasetName",
           "ownerInstitutionCode",
           "organismQuantityType",
           "organismID",
           "event",
           "eventDate",
           "stateProvince",
           "municipality",
           "locality",
           "decimalLatitude",
           "decimalLongitude",
           "geodeticDatum",
           "habitat",
           "scientificName",
           "sex",
           "lifeStage",
           "phylum",
           "class",
           "order",
           "family",
           "genus",
           "taxonRank"
    ) |>  
    mutate(across(where(is.character), 
                  as.factor),            #Transforma as variáveis em factor
           decimalLatitude = as.numeric(as.character(decimalLatitude)),
           decimalLongitude = as.numeric(as.character(decimalLongitude)),
           eventDate = ymd_hms(eventDate),
           month = month(eventDate),
           year = year(eventDate)               # Transformando as datas
      ) |> 
    st_as_sf(coords = c("decimalLongitude",
                        "decimalLatitude"),
             crs = 4674)                   # Transforma as coordenadas geográficas
  
  return(resultado)
  
}

dados <- get_ocorrencias(ordem = "Testudines")

nrow(dados)



