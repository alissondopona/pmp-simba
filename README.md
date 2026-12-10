# PMP Simba

Neste repositório, irei compartilhar todo o processo de criação de um _Dashboard_ em Shiny utilizando os dados do Projeto de Monitoramento das Prais (PMP) disponível no Sistema de Informação de Monitoramento da Biota Aquática ([SIMBA](https://simba.petrobras.com.br/simba/web/)) disponibilizado através de uma API pública.

A ideia é simples: realizar um processo de Extração, Transformação e Carregamento de dados na prática. Este processo é o processo ETL (da sigla em ingês para _Extract, Transform and Load_) é muito comum em Engenharia de Dados e requer a aplicação de diversass habiliades: Acessar API, manipular diferentes tipos de dados, organizá-los, padronizá-los para, finalmente, carregá-los em um produto, que no caso, será um _Dashboard_ em Shiny. 

<p align= "center" >
  <img src="scheme.png" alt="App Screenshot" width="500">
</p>

A ideia está sendo abordar algumas partes : 
 - Explorando criação de funções: 
                        1. Extração de ocorrências com base em filtros;
                        2. Extração uma ocorrência em específico através do seu número de identificação;
                        3. Acesso a biometria através número do indivíduo
                        
 - Manipulação e tratamento dos dados
 - Criação de um Dashboar para vizualização dos dados.
 
 
 A ideia desse projeto é praticar e desenvolver algumas habilidades, ao mesmo tempo que contribuo disponibilizando os scripts e os dashboars para uso comum.