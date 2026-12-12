# SIMBA Data Pipeline — ETL & Interactive Dashboard

Neste repositório, irei compartilhar o processo de implementação de uma Pipeline ETL dos dados do Programa de Monitoramento das Praias (PMP) disponível através da API pública do  Sistema de Informação de Monitoramento da Biota Aquática ([SIMBA](https://simba.petrobras.com.br/simba/web/)).

Esse processo irá apoiar a análise espaço-temporal dos dados de biodiversidade através de um interativo _Dashboard_ desenvolvido em Shiny.

A ideia do projeto é realizar um processo de Extração, Transformação e Carregamento de dados (ETL da sigla em ingês para _Extract, Transform and Load_) com o R em um script de automatização, caracterizando um pipeline ETL muito comum em Engenharia de Dado. 

## Arquitetura do projeto

O projeto está dividido em quatro etapas principais:

1. Extração

Construção da função de extração de dados da API do SIMBA, disponível no script extract.R. A função utiliza um laço de paginação para recuperar todos os registros disponíveis e armazenar os dados brutos no diretório data/raw.

2. Transformação

Organização e tratamento dos dados extraídos, incluindo a adequação de características e tipos de variáveis, como datas e informações geoespaciais.

3. Carregamento

Criação de um banco de dados PostgreSQL para armazenamento dos dados transformados. Os dados geoespaciais serão armazenados utilizando a extensão PostGIS.

4. Painel interativo

Desenvolvimento de um painel interativo (Dashboard) para visualização e exploração dos dados.
          
A ideia deste projeto é praticar e desenvolvier algumas habilidades, como: acesso a API pública, manipulação de diferentes tipos de dados, organização e padronização de dados, integração de R com Banco de Dados relacionais, como PostgreSQL e a produção de um _Dashboard_ em Shiny. Sendo, portanto, um projeto desenvolvido inteiramente com ferramentas opnesource.

## Etapas do projeto

- [x] API extraction function
- [ ] Data cleaning and transformation
- [ ] PostgreSQL integration
- [ ] ETL automation
- [ ] Shiny dashboard development

## Tecnologias utilizadas

- R 4.6.1
- PostgreSQL 18.7
- Bibliotecas:
  - `httr`: Para consumir API
  - `xml2`: Para manipular dados `xml`
  - `purrr`: Para fazer laços
  - `dplyr`: Para manipulação e organização dos dados
  - `tibble`: Para organização em tabelas
  - `lubridate`: Para manipulação de dados no formato data
  - `sf`: Para manipulação de dados espaciais
  - `DBI`: Para manipulação de banco de dados
  - `RPostgre`: Para integração do R com o SGBD PostgreSQL
  - `ggplot2`: Para visualização de dados
  - `shiny`: Para criação do _dashboard_ interativo

