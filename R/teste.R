# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Load Packages
library(httr)
library(xml2)
library(tibble)
library(purrr)
library(dplyr)
library(lubridate)
library(sf)
library(ggplot2)

# O segredo pode estar em offset
  
  # URL base da API
  url_base <- "https://simba.petrobras.com.br/simba/web/api/v1/occurrences/public"
  
  ns <- c(sdr = "http://rs.tdwg.org/dwc/xsd/simpledarwincore/",
          dwc = "http://rs.tdwg.org/dwc/terms/", # Termos de biodiversidade
          dc  = "http://purl.org/dc/terms/")
  
  query_simba <- list(
    "municipality" = "Ilha Comprida",
    "order" = "Testudines",
    "limit" = 1000,
    "offset" = 0
  )                                 
  
  #### ACREDITO QUE O WHILE TENHA QUE VIR AQUI, MANIPULANDO O offset PARA CONFIGURAR A PAGINAÇÃO. ALGO COMO: SE O LIMITE É 1000, ENTÃO PODEMOS CONFIGURAR O offset PARA COLOCAR + 1000 A CADA REPETIÇÃO, E PARAR QUANDO O RETORNO DESSA CHAMADA VIER < 1000.
  query_simba$offset + 1000
  
  # HÁ OUTRA ESTRATÉGIA DE PAGINAÇÃO CHAMADA cursos-based pagination QUE SE BASEA EM POSIÇÃO LÓGICA, E NÃO EM POSIONAMENTO NUMÉRICO COMO NO CASO DO offset. ELA USA O VALOR DE UM CURSOR, QUE É O VALOR DE UMA COLUNA ORDENÁVEL COMO REFERÊNCIA (POR EXEMPLO DATA). UMA MUDANÇA QUE OCORRE TAMBÉM, É QUE MUDA O CONCEITO DE PÁGINA (O QUE SERIA DE 1000 EM 1000), MAS COM A IDEIA DE PRÓXIMA PÁGINA E PÁGINA ANTERIOR. e ESSA MUDANÇA É CRÍTICA PARA O DESEMPENHO DA APLICAÇÃO, E DA API. ACREDITO QUE ESSE NÃO É O CASO AQUI, PQ O QUE TEMOS DE PARÂMETROS É limit E offset.
  
  
  
  response <- httr::GET(url_base,
                        query = query_simba
  )
  
  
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
  
}




