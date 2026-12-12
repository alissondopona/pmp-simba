# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#                           Script para a transformação dos dados
# 
# O objetivo desse script é realizar a extração dos dados do Programa de Monitoramento das Prais
# através da API pública do Sistema de Informação de Monitoramento da Bióta Aquática (SIMBA)
# construindo uma função para acessar a API com alguns filtros possíveis.
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

library(sf)
library(lubridate)

# Acessa a função criada no arquivo `extract.R`
source("R/extract.R")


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


# Processo de transformação dos dados como fator, datas como data e as geometrias espaciais
dados <- dados |> select(colnames(dados)) |>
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

# Salvando o arquivo
saveRDS(dados, file.path("/home/alisson/MEGA/Projects/pmp-simba/data", 
                         paste0("simba_", 
                                Sys.Date(), 
                                ".rds")))




