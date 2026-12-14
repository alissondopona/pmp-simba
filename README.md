# SIMBA Data Pipeline — ETL & Interactive Dashboard

Neste repositório, compartilho o processo de implementação de uma Pipeline ETL para a criação de um _dashboard_ com os dados do Programa de Monitoramento das Praias (PMP) disponível através da API pública do  Sistema de Informação de Monitoramento da Biota Aquática ([SIMBA](https://simba.petrobras.com.br/simba/web/)).

O _dashboard_ permitirá visualizar tendências temporais e distribuição espacial dos encalhes registrado pelo PMP na costa brasileira.

Mais precisamente, do projeto consiste em realizar a Extração, Transformação e Carregamento de dados (ETL da sigla em ingês para _Extract, Transform and Load_) automatizado com scripts R (_Pipeline_) diretamente da API pública do PMP (SIMBA) e, com os dados tratados, a alimentação do _dashboard_.

## Proposta

A ideia deste projeto é praticar e desenvolvier algumas habilidades enquando aprendo criação de _dashboards_ em Shiny. Algumas dessas habilidades são: acesso a API pública, manipulação de diferentes tipos de dados, organização e padronização de dados, integração de R com Banco de Dados relacionais, como PostgreSQL e o _dashboard_ interativo. Sendo, portanto, um projeto clássico de Engenharia de Dados totalmente desenvolvido com ferramentas _opnesource_.

## Arquitetura do projeto

O projeto está dividido em quatro etapas principais:

1. Extração

Construção da função de extração de dados da API do SIMBA, disponível no script `extract.R` presente no diretório `R`. A função utiliza um laço de paginação para recuperar todos os registros disponíveis e armazenar os dados brutos no diretório `data/raw`.

2. Transformação

Organização e tratamento dos dados extraídos, incluindo a adequação de características e tipos de variáveis, como datas e informações geoespaciais.

3. Carregamento

Criação de um banco de dados PostgreSQL para armazenamento dos dados transformados. Os dados geoespaciais serão armazenados utilizando a extensão PostGIS.

4. Painel interativo

Desenvolvimento de um painel interativo (_dashboard_) para visualização e exploração dos dados.

## Etapas do projeto

- [x] Função de extração da API
- [x] Limpeza e transformação dos dados
- [ ] Criação e integração do BD PostgreSQL
- [ ] Automatização do ETL (_Pipeline_)
- [ ] Desenvolvimento do _dashboard_ Shiny

_Status: desenvolvendo o postgresql para o armazenamento dos dados_

## Banco de dados

Modelo conceitual do banco de dados para armazenar as informações extraídas da API

<p align="center">
  <img height="700" width="700" src=modelos/modelo_conceitual.png />
</p>

Modelo Lógico do banco de dados

<p align="center">
  <img height="700" width="700" src=modelos/modelo_logico.png />
</p>

> [!WARNING]
> Os dados coletados durante o desenvolvimento deste projeto não estão amarzenado neste repositório remoto, devido ao impedimento do arquivo .gitignore. 
>
> O objetivo é estabelecer o ETL de forma automática, interagindo as funções dos três scrpits para o armazenenamento dos dados diretamente no Banco de Dados, sem precisar de armazenamento em arquivos.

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
  


