# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#                           Script para a extração dos dados
# 
# O objetivo desse script é realizar a extração dos dados do Programa de Monitoramento das Prais
# através da API pública do Sistema de Informação de Monitoramento da Bióta Aquática (SIMBA)
# construindo uma função para acessar a API com alguns filtros possíveis.
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# ~~~~~ Load the packages
library(httr)
library(xml2)
library(purrr)
library(dplyr)

# O formato da data para consulta é AAAA-MM-DD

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
                            limite = 1000,
                            off_set = 0){ # Limite de observações em 1000 como padrão. 
  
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
  )
  
  # Criando a consulta como lista
  consultas <- list()
  
  # Criando o loop para extrair dados e parar até que as respostas venham com menos de 1000
  repeat{
    response <- httr::GET(url_base, query = query_simba)
    httr::stop_for_status(response)
    
    
    conteudo <- content(response, as = "text", encoding = "UTF-8")
    
    # Declarando caracteres que podem confundir os padrões de escrita XML impedindo a correta leitura dos dados
    conteudo <- gsub(
        "<(?!/?(?:(?:dc|dwc|sdr):[A-Za-z_][\\w.-]*|SimpleDarwinRecordSet|SimpleDarwinRecord)[\\s/>]|\\?xml|!)",
        "&lt;",
        conteudo,
        perl = TRUE
      )
    conteudo <- gsub(
        "&(?!(?:amp|lt|gt|quot|apos|#[0-9]+|#x[0-9A-Fa-f]+);)",
        "&amp;",
        conteudo,
        perl = TRUE
      )
    
    dados <- read_xml(conteudo)
    
    # Mostrando onde as informações coletadas iniciam
    records <- xml_find_all(dados, "//sdr:SimpleDarwinRecord", ns) 
    
    # Transformando em Data Frame
    resultado <- map_dfr(records, function(r) {
      campos <- xml_children(r) 
      v <- setNames(xml_text(campos), 
                    xml_name(campos)) 
      as.list(v[!duplicated(names(v))])
    })
    
    consultas[[length(consultas) + 1]] <- resultado
    # Mostrando a condição que o loop deve parar.
    if(nrow(resultado) < limite) break
    query_simba$offset <- query_simba$offset + query_simba$limit
    Sys.sleep(0.5)
  }
  bind_rows(consultas) 
}


# Ajuste o período de consulta
anos <- 2015:2026 #

# Loop para extrair os dados. Aqui ele vai pegar os dados de 01/01/2015 até 31/12/2026. Mesmo o PMP iniciando em agosto de 2015 e essa consulta sendo feita dia 12/12/2026

dados <- purrr::map_dfr(anos, function(a) {
  message("Baixando ", a, "...")
  get_ocorrencias(
    data_inicio = paste0(a, "-01-01"),
    data_final  = paste0(a, "-12-31")
  )
})

# Salvando os dados brutos
saveRDS(dados, 
        file.path("/home/alisson/MEGA/Projects/pmp-simba/data/raw/simba_data_raw.rds"))


# Preciso pensar em como fazer a atualização do banco de dados sem precisar extrair tudo novamente, começando de onde parei. Para ai sim ser um pipeline.
