/*
===============================================================================
ARQUIVO: 02_joins_and_table_relationships.sql
TEMA: Relacionamentos entre tabelas e operações de JOIN
DESCRIÇÃO:
    Conjunto de consultas SQL para explorar relacionamentos entre tabelas
    do banco de dados db_vendas, utilizando diferentes tipos de JOIN para
    combinar registros, consultar informações relacionadas e identificar
    registros sem correspondência.

CONCEITOS PRATICADOS:
    - DESCRIBE
    - INNER JOIN
    - LEFT JOIN
    - RIGHT JOIN
    - FULL JOIN (simulação utilizando LEFT JOIN, RIGHT JOIN e UNION)
    - Aliases de tabelas
    - Condições de junção (ON)
    - Filtragem de registros relacionados (WHERE)
    - UNION

BANCO DE DADOS: db_vendas
===============================================================================
*/

USE db_vendas;


/* =============================================================================
   01. ESTRUTURA DA TABELA DE VENDAS
   -----------------------------------------------------------------------------
   Objetivo:
       Inspecionar a estrutura da tabela fato_vendas, identificando suas
       colunas, tipos de dados, chaves e demais características.

   Conceito:
       - DESCRIBE

   Essa consulta auxilia na compreensão da estrutura da tabela e na identificação
   de possíveis chaves utilizadas nos relacionamentos com outras tabelas.
============================================================================= */

DESCRIBE fato_vendas;


/* =============================================================================
   02. INNER JOIN — VENDAS E LOJAS
   -----------------------------------------------------------------------------
   Objetivo:
       Recuperar o identificador e o valor de cada venda, juntamente com
       o nome da loja responsável pela venda.

   Conceitos:
       - INNER JOIN
       - ON
       - Relacionamento entre tabelas

   INNER JOIN retorna somente registros que possuem correspondência entre
   as tabelas de acordo com a condição especificada em ON.

   Neste caso, o identificador da loja presente na tabela fato_vendas
   corresponde ao identificador da loja na dimensão dim_loja.

   LIMIT restringe o resultado às dez primeiras linhas.
============================================================================= */

SELECT
    fato_vendas.id_venda,
    fato_vendas.valor_total,
    dim_loja.nome_loja
FROM fato_vendas
INNER JOIN dim_loja
    ON dim_loja.id_loja = fato_vendas.id_loja
LIMIT 10;


/* =============================================================================
   03. INNER JOIN — RETORNO DE TODAS AS COLUNAS
   -----------------------------------------------------------------------------
   Objetivo:
       Explorar os registros de vendas associados às lojas, retornando todas
       as colunas das duas tabelas relacionadas.

   Conceitos:
       - INNER JOIN
       - SELECT *

   O asterisco (*) retorna todas as colunas das tabelas envolvidas na consulta.

   Esta abordagem é útil para explorar dados e conhecer a estrutura dos
   registros relacionados, embora em consultas analíticas seja geralmente
   preferível selecionar explicitamente as colunas necessárias.
============================================================================= */

SELECT
    *
FROM fato_vendas
INNER JOIN dim_loja
    ON dim_loja.id_loja = fato_vendas.id_loja
LIMIT 10;


/* =============================================================================
   04. INNER JOIN — UTILIZAÇÃO DE ALIASES
   -----------------------------------------------------------------------------
   Objetivo:
       Recuperar informações de vendas e lojas utilizando aliases para
       simplificar a escrita e a leitura da consulta.

   Conceitos:
       - INNER JOIN
       - Aliases de tabelas
       - ON

   Os aliases f e l representam, respectivamente, fato_vendas e dim_loja.
   Eles permitem referenciar as tabelas de maneira mais concisa, especialmente
   em consultas que envolvem várias tabelas e colunas.
============================================================================= */

SELECT
    f.id_venda,
    f.valor_total,
    l.nome_loja
FROM fato_vendas AS f
INNER JOIN dim_loja AS l
    ON l.id_loja = f.id_loja
LIMIT 10;


/* =============================================================================
   05. INNER JOIN — VENDAS E CLIENTES
   -----------------------------------------------------------------------------
   Objetivo:
       Recuperar os identificadores e valores das vendas juntamente com
       os nomes dos clientes que realizaram essas compras.

   Conceitos:
       - INNER JOIN
       - Aliases de tabelas
       - Relacionamento entre vendas e clientes

   A condição de junção relaciona o identificador do cliente presente na
   tabela fato_vendas ao identificador correspondente na dim_cliente.

   Somente vendas que possuem um cliente correspondente são retornadas.
============================================================================= */

SELECT
    f.id_venda,
    f.valor_total,
    c.nome
FROM fato_vendas AS f
INNER JOIN dim_cliente AS c
    ON c.id_cliente = f.id_cliente
LIMIT 10;


/* =============================================================================
   06. INNER JOIN — VENDAS REALIZADAS PELO CANAL ONLINE
   -----------------------------------------------------------------------------
   Objetivo:
       Recuperar vendas realizadas por lojas cujo canal de operação é Online,
       exibindo o identificador da venda, seu valor e o nome da loja.

   Conceitos:
       - INNER JOIN
       - WHERE
       - Aliases de tabelas

   A junção permite acessar o atributo canal da tabela dim_loja, enquanto
   WHERE filtra somente os registros associados ao canal Online.

   A filtragem é aplicada após o relacionamento entre as tabelas.
============================================================================= */

SELECT
    f.id_venda,
    f.valor_total,
    l.nome_loja
FROM fato_vendas AS f
INNER JOIN dim_loja AS l
    ON l.id_loja = f.id_loja
WHERE l.canal = 'Online'
LIMIT 10;


/* =============================================================================
   07. LEFT JOIN — VENDAS SEM CLIENTE CORRESPONDENTE
   -----------------------------------------------------------------------------
   Objetivo:
       Identificar vendas que não possuem um cliente correspondente
       na tabela dim_cliente.

   Conceitos:
       - LEFT JOIN
       - IS NULL
       - Identificação de registros sem correspondência

   LEFT JOIN retorna todos os registros da tabela à esquerda (fato_vendas)
   e os registros correspondentes da tabela à direita (dim_cliente).

   Quando não existe correspondência, as colunas da tabela à direita
   retornam NULL.

   A condição WHERE c.id_cliente IS NULL seleciona somente as vendas
   que não possuem um cliente correspondente.
============================================================================= */

SELECT
    f.id_venda,
    f.valor_total,
    c.nome
FROM fato_vendas AS f
LEFT JOIN dim_cliente AS c
    ON f.id_cliente = c.id_cliente
WHERE c.id_cliente IS NULL;


/* =============================================================================
   08. RIGHT JOIN — VENDAS E CLIENTES
   -----------------------------------------------------------------------------
   Objetivo:
       Retornar todos os clientes cadastrados, incluindo aqueles que não
       possuem vendas, e apresentar as vendas correspondentes quando existirem.

   Conceitos:
       - RIGHT JOIN
       - Relacionamento entre tabelas

   RIGHT JOIN preserva todos os registros da tabela à direita (dim_cliente),
   trazendo os registros correspondentes de fato_vendas.

   Clientes sem vendas também são retornados. Para esses registros,
   as colunas provenientes da tabela fato_vendas apresentam NULL.

   Diferentemente da consulta anterior, esta consulta não filtra os registros
   sem correspondência: ela demonstra a preservação dos registros da tabela
   posicionada à direita do JOIN.
============================================================================= */

SELECT
    f.id_venda,
    f.valor_total,
    c.nome
FROM fato_vendas AS f
RIGHT JOIN dim_cliente AS c
    ON f.id_cliente = c.id_cliente;


/* =============================================================================
   09. FULL JOIN — COMBINAÇÃO DE VENDAS E CLIENTES
   -----------------------------------------------------------------------------
   Objetivo:
       Combinar os registros de vendas e clientes, preservando tanto as vendas
       quanto os clientes, mesmo quando não existe correspondência entre eles.

   Conceitos:
       - LEFT JOIN
       - RIGHT JOIN
       - UNION
       - Simulação de FULL OUTER JOIN

   MySQL não oferece suporte nativo ao FULL OUTER JOIN.

   A primeira consulta LEFT JOIN retorna todas as vendas e seus clientes
   correspondentes, quando existentes.

   A segunda consulta RIGHT JOIN retorna todos os clientes e suas vendas
   correspondentes, quando existentes.

   UNION combina os resultados e elimina linhas duplicadas, simulando
   o comportamento de um FULL OUTER JOIN para os dados selecionados.

   Observação:
       UNION elimina duplicidades. Dependendo das colunas selecionadas e
       da natureza dos dados, isso pode influenciar o resultado da consulta.
============================================================================= */

SELECT
    f.id_venda,
    f.valor_total,
    c.nome
FROM fato_vendas AS f
LEFT JOIN dim_cliente AS c
    ON f.id_cliente = c.id_cliente

UNION

SELECT
    f.id_venda,
    f.valor_total,
    c.nome
FROM fato_vendas AS f
RIGHT JOIN dim_cliente AS c
    ON f.id_cliente = c.id_cliente;


/* =============================================================================
   10. FULL JOIN — IDENTIFICAÇÃO DE REGISTROS SEM CORRESPONDÊNCIA
   -----------------------------------------------------------------------------
   Objetivo:
       Identificar tanto as vendas sem clientes correspondentes quanto os
       clientes que não possuem vendas.

   Conceitos:
       - LEFT JOIN
       - RIGHT JOIN
       - IS NULL
       - UNION

   Primeiro bloco:
       Identifica vendas que não possuem correspondência na dim_cliente.

   Segundo bloco:
       Identifica clientes que não possuem correspondência na fato_vendas.

   UNION combina os dois conjuntos de registros, permitindo visualizar
   inconsistências ou registros sem relacionamento entre as tabelas.

   Esta consulta não retorna todos os registros relacionados entre vendas
   e clientes. Ela retorna especificamente os registros sem correspondência
   de ambos os lados, funcionando como uma análise de integridade referencial
   e identificação de dados não relacionados.
============================================================================= */

SELECT
    f.id_venda,
    f.valor_total,
    c.nome
FROM fato_vendas AS f
LEFT JOIN dim_cliente AS c
    ON f.id_cliente = c.id_cliente
WHERE c.id_cliente IS NULL

UNION

SELECT
    f.id_venda,
    f.valor_total,
    c.nome
FROM fato_vendas AS f
RIGHT JOIN dim_cliente AS c
    ON f.id_cliente = c.id_cliente
WHERE f.id_venda IS NULL;
