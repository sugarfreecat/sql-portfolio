-- ============================================================
-- ARQUIVO: joins_aggregations_and_sales_analysis.sql
-- TEMA: JOINs, agregações e análise de vendas
-- DESCRIÇÃO:
-- Consultas que combinam tabelas relacionais para analisar vendas,
-- clientes, produtos, lojas, canais e regiões.
--
-- CONCEITOS:
-- COALESCE, IFNULL, INNER JOIN, SUM, COUNT, COUNT DISTINCT,
-- AVG, ROUND, GROUP BY, HAVING, ORDER BY, LIMIT
--
-- BANCO DE DADOS: db_vendas
-- ============================================================

USE db_vendas;

-- ============================================================
-- 01. TRATAMENTO DE VALORES NULOS COM COALESCE
-- ============================================================
-- COALESCE retorna o primeiro valor não nulo entre os argumentos.
-- Aqui, caso o nome do cliente seja NULL, será exibida uma
-- mensagem alternativa.
--
-- O LEFT JOIN permite manter as vendas mesmo quando não há
-- correspondência na tabela de clientes.
-- ============================================================

SELECT
    f.id_venda,
    COALESCE(c.nome, 'Cliente não identificado') AS cliente
FROM fato_vendas AS f
LEFT JOIN dim_cliente AS c
    ON f.id_cliente = c.id_cliente
WHERE f.id_cliente IS NULL;


-- ============================================================
-- 02. TRATAMENTO DE VALORES NULOS COM IFNULL
-- ============================================================
-- IFNULL retorna o segundo argumento caso o primeiro seja NULL.
-- É uma alternativa ao COALESCE para tratar dois valores.
--
-- Neste exemplo, o nome do cliente será substituído por uma
-- mensagem caso não exista um valor disponível.
-- ============================================================

SELECT
    f.id_venda,
    IFNULL(c.nome, 'Cliente não identificado') AS cliente
FROM fato_vendas AS f
LEFT JOIN dim_cliente AS c
    ON f.id_cliente = c.id_cliente
WHERE f.id_cliente IS NULL;


-- ============================================================
-- 03. CONSULTA DE VENDAS COM INFORMAÇÕES RELACIONADAS
-- ============================================================
-- Combina a tabela de vendas com as dimensões de loja,
-- cliente e produto.
--
-- INNER JOIN retorna somente registros que possuem
-- correspondências em todas as tabelas relacionadas.
-- ============================================================

SELECT
    f.id_venda,
    f.valor_total,
    l.nome_loja,
    c.nome,
    p.nome_produto
FROM fato_vendas AS f
INNER JOIN dim_loja AS l
    ON f.id_loja = l.id_loja
INNER JOIN dim_cliente AS c
    ON f.id_cliente = c.id_cliente
INNER JOIN dim_produto AS p
    ON f.id_produto = p.id_produto;


-- ============================================================
-- 04. RECEITA TOTAL POR CANAL DE VENDA
-- ============================================================
-- Agrupa as vendas de acordo com o canal da loja e calcula
-- a receita total de cada grupo.
--
-- SUM calcula a soma dos valores das vendas.
-- GROUP BY cria um grupo para cada canal.
-- ============================================================

SELECT
    l.canal,
    SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_loja AS l
    ON f.id_loja = l.id_loja
GROUP BY l.canal;


-- ============================================================
-- 05. INDICADORES DE VENDAS POR CANAL
-- ============================================================
-- Calcula três indicadores para cada canal:
--
-- COUNT(*)                  -> quantidade de vendas
-- SUM(valor_total)          -> receita total
-- AVG(valor_total)          -> ticket médio
--
-- ROUND limita o ticket médio a duas casas decimais.
-- ============================================================

SELECT
    l.canal,
    COUNT(*) AS qtd_vendas,
    SUM(f.valor_total) AS receita,
    ROUND(AVG(f.valor_total), 2) AS ticket_medio
FROM fato_vendas AS f
INNER JOIN dim_loja AS l
    ON f.id_loja = l.id_loja
GROUP BY l.canal;


-- ============================================================
-- 06. INDICADORES DE VENDAS POR REGIÃO
-- ============================================================
-- Analisa o desempenho das regiões considerando:
-- quantidade de vendas, receita total e ticket médio.
--
-- ORDER BY receita DESC ordena os resultados da maior
-- para a menor receita.
-- ============================================================

SELECT
    l.regiao,
    COUNT(*) AS qtd_vendas,
    SUM(f.valor_total) AS receita,
    ROUND(AVG(f.valor_total), 2) AS ticket_medio
FROM fato_vendas AS f
INNER JOIN dim_loja AS l
    ON f.id_loja = l.id_loja
GROUP BY l.regiao
ORDER BY receita DESC;


-- ============================================================
-- 07. ANÁLISE DE VENDAS POR SUBCATEGORIA DE PRODUTO
-- ============================================================
-- Agrupa os produtos por subcategoria e calcula:
--
-- SUM(quantidade)           -> total de unidades vendidas
-- COUNT(DISTINCT ...)      -> quantidade de produtos diferentes
--
-- DISTINCT evita contar o mesmo produto mais de uma vez
-- dentro do grupo.
-- ============================================================

SELECT
    p.subcategoria,
    SUM(f.quantidade) AS unidades_vendidas,
    COUNT(DISTINCT p.id_produto) AS produtos_diferentes
FROM fato_vendas AS f
INNER JOIN dim_produto AS p
    ON f.id_produto = p.id_produto
GROUP BY p.subcategoria;


-- ============================================================
-- 08. TOP 5 PRODUTOS MAIS VENDIDOS
-- ============================================================
-- Agrupa as vendas por produto e soma as quantidades
-- vendidas de cada um.
--
-- ORDER BY unidades DESC ordena do maior volume de vendas
-- para o menor.
-- LIMIT 5 retorna apenas os cinco primeiros resultados.
-- ============================================================

SELECT
    p.nome_produto,
    SUM(f.quantidade) AS unidades
FROM fato_vendas AS f
INNER JOIN dim_produto AS p
    ON f.id_produto = p.id_produto
GROUP BY p.id_produto, p.nome_produto
ORDER BY unidades DESC
LIMIT 5;


-- ============================================================
-- 09. TOP 5 CLIENTES POR VALOR TOTAL GASTO
-- ============================================================
-- Calcula quanto cada cliente gastou no total.
--
-- GROUP BY identifica cada cliente.
-- SUM calcula o total gasto em suas compras.
-- ORDER BY DESC ordena os clientes por gasto total.
-- LIMIT 5 retorna os cinco clientes que mais gastaram.
-- ============================================================

SELECT
    c.nome,
    SUM(f.valor_total) AS gasto_total
FROM fato_vendas AS f
INNER JOIN dim_cliente AS c
    ON f.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome
ORDER BY gasto_total DESC
LIMIT 5;


-- ============================================================
-- 10. CLIENTES COM MAIS DE 40 COMPRAS
-- ============================================================
-- Conta a quantidade de compras realizadas por cliente.
--
-- HAVING filtra os grupos após a agregação, retornando
-- somente clientes com mais de 40 compras.
--
-- Diferentemente de WHERE, HAVING permite filtrar resultados
-- de funções de agregação, como COUNT.
-- ============================================================

SELECT
    c.nome,
    COUNT(*) AS compras
FROM fato_vendas AS f
INNER JOIN dim_cliente AS c
    ON f.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome
HAVING COUNT(*) > 40
ORDER BY compras DESC;


-- ============================================================
-- 11. CONSULTA DA DIMENSÃO DE CALENDÁRIO
-- ============================================================
-- DESCRIBE apresenta a estrutura da tabela, incluindo
-- nomes de colunas e tipos de dados.
--
-- SELECT * retorna todos os registros e todas as colunas.
-- ============================================================

DESCRIBE dim_calendario;

SELECT *
FROM dim_calendario;


-- ============================================================
-- 12. RECEITA TOTAL POR ANO
-- ============================================================
-- Relaciona a tabela de vendas à dimensão de calendário
-- para identificar o ano de cada venda.
--
-- SUM calcula a receita anual.
-- GROUP BY cria um grupo para cada ano.
-- ORDER BY organiza os anos em ordem crescente.
-- ============================================================

SELECT
    d.ano,
    SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_calendario AS d
    ON f.id_data = d.id_data
GROUP BY d.ano
ORDER BY d.ano;


-- ============================================================
-- 13. RECEITA POR REGIÃO E CANAL
-- ============================================================
-- Analisa a receita considerando simultaneamente duas dimensões:
-- região e canal de venda.
--
-- GROUP BY l.regiao, l.canal cria grupos para cada combinação
-- entre região e canal.
--
-- ORDER BY l.regiao organiza os resultados por região e,
-- dentro de cada região, pela receita em ordem decrescente.
-- ============================================================

SELECT
    l.regiao,
    l.canal,
    SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_loja AS l
    ON f.id_loja = l.id_loja
GROUP BY l.regiao, l.canal
ORDER BY l.regiao, receita DESC;
