# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Load Packages
library(httr)
library(xml2)
library(tibble)
library(purrr)
library(dplyr)
library(lubridate)
library(sf)
library(ggplot2)

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Acessando a API
url_base <- "https://simba.petrobras.com.br/simba/web/api/v1/occurrences/public"

# Essa api retorna dados no formato XLM. A Raiz é `SimpleDarwinCoreSet`. Cada registro de Ocorrência é nomeado como `SimpleDarwinCore`. Os termos seguem o seguinte padrão:
ns <- c(sdr = "http://rs.tdwg.org/dwc/xsd/simpledarwincore/",
        dwc = "http://rs.tdwg.org/dwc/terms/", # Termos de biodiversidade
        dc  = "http://purl.org/dc/terms/") # Termos de metadados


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
  )                                 # Acessando a API
                                    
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
                   perl = TRUE) # Alguns registros aparec `<`, o que confunde a chamada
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
    v <- setNames(xml_text(campos), xml_name(campos)) # Extrai o texto e o nome da coluna
    as.list(v[!duplicated(names(v))]) # Evita campo duplicado.
  })
  
                                    # Seleciona as variáveis de interesse e transforma em factor
  resultado |> 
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
           "taxonRank",
    ) |>  
    mutate(across(where(is.character), as.factor))
  
}

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Chamando a função
dados <- get_ocorrencias(municipio = "Ilha Comprida",
                especie = "Arctocephalus tropicalis")

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Transformando os dados
# Transformando as datas
resultado$eventDate <- ymd_hms(resultado$eventDate)

# Transformando as coordenadas geográficas
dados <- st_as_sf(dados,
                  coords = c('decimalLongitude','decimalLatitude'),
                  crs = 4674)

# Análise espacial

litoral_sul <- read_municipality(code_muni = 
                                   c(3520426, 3520301, 3509908),
                                 year = 2025)

dados |> 
  ggplot()+
  geom_sf()

