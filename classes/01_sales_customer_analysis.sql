/*
===============================================================================
ARQUIVO: 01_sales_customer_analysis.sql
TEMA: Agregação de dados e análise de vendas
DESCRIÇÃO:
    Conjunto de consultas SQL para análise de clientes, vendas, faturamento,
    métricas comerciais e distribuição de dados utilizando funções de agregação,
    agrupamentos, filtros e ordenação.

CONCEITOS PRATICADOS:
    - COUNT() e COUNT(DISTINCT)
    - SUM(), AVG(), MIN() e MAX()
    - GROUP BY
    - HAVING
    - WHERE
    - ORDER BY
    - LIMIT
    - DATE_FORMAT()
    - ROUND()

BANCO DE DADOS: db_vendas
===============================================================================
*/

USE db_vendas;


/* =============================================================================
   01. CONTAGEM DE CLIENTES DO ESTADO DE SÃO PAULO
   -----------------------------------------------------------------------------
   Objetivo:
       Contar quantos clientes estão cadastrados no estado de São Paulo (SP).

   Conceitos:
       - COUNT()
       - WHERE

   COUNT(*) contabiliza todas as linhas que atendem à condição estabelecida.
============================================================================= */

SELECT
    COUNT(*) AS total_clientes_SP
FROM dim_cliente
WHERE estado = 'SP';


/* =============================================================================
   02. RECEITA TOTAL ANUAL
   -----------------------------------------------------------------------------
   Objetivo:
       Calcular a receita total das vendas realizadas durante o ano de 2025.

   Conceitos:
       - SUM()
       - WHERE
       - Filtragem de intervalo de datas

   O intervalo considera datas a partir de 01/01/2025 e exclui 01/01/2026,
   garantindo que somente vendas de 2025 sejam contabilizadas.
============================================================================= */

SELECT
    SUM(valor_total) AS receita_total
FROM fato_vendas
WHERE data_venda >= '2025-01-01'
  AND data_venda < '2026-01-01';


/* =============================================================================
   03. MÉTRICAS DE VALOR DAS VENDAS
   -----------------------------------------------------------------------------
   Objetivo:
       Analisar os valores das vendas registradas, identificando o ticket médio,
       a maior venda e a menor venda.

   Conceitos:
       - AVG()
       - MAX()
       - MIN()
       - ROUND()

   ROUND() é utilizado para arredondar o ticket médio para duas casas decimais.
   As demais métricas retornam seus respectivos valores extremos.
============================================================================= */

SELECT
    ROUND(AVG(valor_total), 2) AS ticket_medio,
    MAX(valor_total) AS maior_venda,
    MIN(valor_total) AS menor_venda
FROM fato_vendas;


/* =============================================================================
   04. QUANTIDADE DE CLIENTES ÚNICOS QUE REALIZARAM COMPRAS
   -----------------------------------------------------------------------------
   Objetivo:
       Identificar quantos clientes distintos realizaram ao menos uma compra.

   Conceitos:
       - COUNT()
       - DISTINCT

   DISTINCT evita que o mesmo cliente seja contabilizado mais de uma vez,
   caso tenha realizado várias compras.
============================================================================= */

SELECT
    COUNT(DISTINCT id_cliente) AS compradores
FROM fato_vendas;


/* =============================================================================
   05. ESTADOS COM MAIOR QUANTIDADE DE CLIENTES CADASTRADOS
   -----------------------------------------------------------------------------
   Objetivo:
       Identificar os cinco estados com maior número de clientes cadastrados.

   Conceitos:
       - GROUP BY
       - COUNT()
       - ORDER BY
       - LIMIT

   Os clientes são agrupados por estado, contabilizados e ordenados de forma
   decrescente pela quantidade de clientes.

   Em caso de empate, os estados são ordenados alfabeticamente.
============================================================================= */

SELECT
    estado,
    COUNT(*) AS quantidade_clientes
FROM dim_cliente
GROUP BY estado
ORDER BY quantidade_clientes DESC, estado
LIMIT 5;


/* =============================================================================
   06. LOJAS COM MAIOR RECEITA
   -----------------------------------------------------------------------------
   Objetivo:
       Identificar as cinco lojas com maior receita acumulada.

   Conceitos:
       - SUM()
       - GROUP BY
       - ORDER BY
       - LIMIT

   A receita de todas as vendas é somada por loja. Os resultados são ordenados
   do maior para o menor faturamento, retornando somente as cinco primeiras.
============================================================================= */

SELECT
    id_loja,
    SUM(valor_total) AS receita
FROM fato_vendas
GROUP BY id_loja
ORDER BY receita DESC
LIMIT 5;


/* =============================================================================
   07. ESTADOS COM MAIS DE 15 CLIENTES DO GÊNERO FEMININO
   -----------------------------------------------------------------------------
   Objetivo:
       Identificar os estados que possuem mais de 15 clientes cadastradas
       do gênero feminino.

   Conceitos:
       - WHERE
       - GROUP BY
       - COUNT()
       - HAVING

   WHERE filtra os registros antes do agrupamento, considerando somente clientes
   do gênero feminino.

   HAVING filtra os grupos após a agregação, mantendo apenas os estados cuja
   quantidade de clientes atende ao critério estabelecido.
============================================================================= */

SELECT
    estado,
    COUNT(*) AS quantidade_clientes
FROM dim_cliente
WHERE genero = 'Feminino'
GROUP BY estado
HAVING COUNT(*) > 15;


/* =============================================================================
   08. LOJAS COM RECEITA SUPERIOR A 300.000
   -----------------------------------------------------------------------------
   Objetivo:
       Identificar as lojas cuja receita total ultrapassa 300.000.

   Conceitos:
       - SUM()
       - GROUP BY
       - HAVING

   As vendas são agrupadas por loja e suas receitas são somadas.
   HAVING filtra os grupos de acordo com o resultado da agregação,
   retornando somente lojas que superam o valor estabelecido.
============================================================================= */

SELECT
    id_loja,
    SUM(valor_total) AS receita
FROM fato_vendas
GROUP BY id_loja
HAVING receita > 300000;


/* =============================================================================
   09. FORMATAÇÃO DE DATAS DE VENDA
   -----------------------------------------------------------------------------
   Objetivo:
       Consultar os identificadores dos produtos e as datas das vendas,
       exibindo as datas no formato DD/MM/AAAA.

   Conceitos:
       - DATE_FORMAT()
       - LIMIT

   DATE_FORMAT() modifica a representação da data retornada pela consulta,
   utilizando o formato dia/mês/ano.

   LIMIT restringe o resultado às cinco primeiras linhas.
============================================================================= */

SELECT
    id_produto,
    DATE_FORMAT(data_venda, '%d/%m/%Y') AS data_venda
FROM fato_vendas
LIMIT 5;
