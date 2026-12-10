library(httr)
library(xml2)
library(tibble)
library(purrr)
library(dplyr)
library(lubridate)
library(sf)
library(ggplot2)
library(shiny)

# Carregando função auxiliar
source("R/R_SIMBA.R")

ui <- fluidPage(
  selectInput(
    inputId = "Ordem",
    label = "Escolha a Ordem",
    choices = c("Carnivora",
                "Cetacea", 
                "Charadriiformes", 
                "Procellariiformes", 
                "Sphenisciformes", 
                "Suliformes", 
                "Testudines")
  ),
  selectInput(
    inputId = "Espécie",
    label = "Escolha uma espécie",
    choices = c("Arctocephalus australis", "Arctocephalus tropicalis" ,"Ardenna gravis", 
                "Ardenna grisea","Calonectris diomedea","Caretta caretta","Chelonia mydas",
                "Dermochelys coriacea", "Eretmochelys imbricata","Eubalaena australis", 
                "Fregata magnificens","Larus dominicanus", "Lepidochelys olivacea",
                "Megaptera novaeangliae", "Nannopterum brasilianum","Phalacrocorax brasilianus",
                "Pontoporia blainvillei","Procellaria aequinoctialis", "Pterodroma lessonii",
                "Pterodroma mollis", "Puffinus puffinus","Sotalia guianensis", 
                "Spheniscus magellanicus","Stenella", "Stenella clymene","Sula leucogaster",
                "Thalassarche melanophris", "Thalasseus acuflavidus") 
  ),
  plotOutput(outputId = "tendencia")
)


# AS VEZES, UMA IDEIA É QUE QUANDO LOGAR O APP, JÁ FAÇA UMA REQUISIÇÃO NA API COM TODOS OS REGISTROS, E AI BASTA IR MANIPULANDO OS DADOS QUE FORAM COLETADOS DE ACORDO COM OS input DE QUEM ESTÁ INTERAGINDO.


server <- function(input, output, session) {
  
  dat <- reactive({
    get_ocorrencias(ordem = input$Ordem)
  })
  
  output$tendencia <- renderPlot({
    dat() |> 
      group_by(month,
               scientificName,
               year) |> 
      summarise(count = n(), .groups = "drop") |> 
      ggplot(aes(x = month, 
                 y = count, 
                 color = scientificName,
                 group = scientificName)) + 
      geom_point() +
      geom_line()+
      labs(x = "Mês", 
           y = "Número de encalhe",
           caption = "Fonte: SIMBA",
           color = "Grupo")+
      scale_x_continuous(breaks = seq(0, 12, by = 1))+
      facet_grid(year ~ . ,
                 scales = "free_y") +
      theme_minimal()+
      theme(legend.text = element_text(face = "italic")) 
  })
  
}


shinyApp(ui, server)
