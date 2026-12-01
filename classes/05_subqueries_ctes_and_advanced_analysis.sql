
USE db_vendas;

-- ============================================================
-- ARQUIVO: 05_subqueries_ctes_and_advanced_analysis.sql
-- TEMA: Subqueries, CTEs e consultas avançadas
-- DESCRIÇÃO:
-- Consultas que utilizam subconsultas, operadores de existência,
-- CTEs, funções de janela e UNION para realizar análises de vendas.
--
-- CONCEITOS:
-- Subqueries, subqueries escalares, IN, EXISTS, DISTINCT,
-- JOIN, GROUP BY, HAVING, CTE, ROW_NUMBER, UNION, CASE
--
-- BANCO DE DADOS: db_vendas
-- ============================================================


-- ============================================================
-- 01. CÁLCULO DA MÉDIA GERAL DE VENDAS
-- ============================================================
-- AVG calcula a média de uma coluna numérica.
-- A consulta retorna um único valor: a média de todas as vendas.
--
-- Essa média será utilizada como referência em consultas posteriores.
-- ============================================================

SELECT
    AVG(valor_total)
FROM fato_vendas;


-- ============================================================
-- 02. FILTRANDO VENDAS ACIMA DA MÉDIA (VALOR FIXO)
-- ============================================================
-- Retorna vendas cujo valor total é maior que 768.52.
--
-- O valor foi utilizado como referência fixa para filtrar
-- registros com valores acima da média observada.
--
-- LIMIT restringe a saída aos primeiros 10 registros.
-- ============================================================

SELECT
    id_venda,
    valor_total
FROM fato_vendas
WHERE valor_total > 768.52
LIMIT 10;


-- ============================================================
-- 03. FILTRANDO VENDAS ACIMA DA MÉDIA (SUBQUERY)
-- ============================================================
-- A subquery calcula a média geral das vendas.
--
-- A consulta externa utiliza o resultado da subquery
-- como critério de comparação no WHERE.
--
-- Dessa forma, o filtro é dinâmico e não depende
-- de um valor de média inserido manualmente.
-- ============================================================

SELECT
    id_venda,
    valor_total
FROM fato_vendas
WHERE valor_total > (
    SELECT AVG(valor_total)
    FROM fato_vendas
)
LIMIT 10;


-- ============================================================
-- 04. CLIENTES QUE COMPRARAM PRODUTOS COM PREÇO UNITÁRIO > 5000
-- ============================================================
-- A subquery retorna os IDs dos clientes que realizaram vendas
-- de produtos com preço unitário superior a 5000.
--
-- IN verifica se o ID do cliente pertence à lista retornada.
--
-- DISTINCT evita IDs duplicados na lista da subquery.
-- ============================================================

SELECT
    id_cliente,
    nome
FROM dim_cliente
WHERE id_cliente IN (
    SELECT DISTINCT id_cliente
    FROM fato_vendas
    WHERE preco_unitario > 5000
)
ORDER BY id_cliente;


-- ============================================================
-- 05. ALTERNATIVA À SUBQUERY UTILIZANDO INNER JOIN
-- ============================================================
-- Retorna clientes que possuem vendas de produtos com preço
-- unitário superior a 5000.
--
-- INNER JOIN combina vendas e clientes por meio do ID.
-- DISTINCT evita que o mesmo cliente apareça várias vezes,
-- caso tenha realizado múltiplas vendas que atendam ao filtro.
--
-- Esta consulta apresenta uma alternativa à consulta anterior,
-- que utiliza IN e subquery.
-- ============================================================

SELECT DISTINCT
    dim_cliente.id_cliente,
    dim_cliente.nome
FROM fato_vendas
INNER JOIN dim_cliente
    ON fato_vendas.id_cliente = dim_cliente.id_cliente
WHERE fato_vendas.preco_unitario > 5000
ORDER BY dim_cliente.id_cliente;


-- ============================================================
-- 06. CLIENTES COM PEDIDOS DEVOLVIDOS (EXISTS)
-- ============================================================
-- EXISTS verifica se a subquery retorna pelo menos um registro.
--
-- A subquery é correlacionada com a consulta externa:
-- f.id_cliente = c.id_cliente
--
-- Para cada cliente, verifica se existe pelo menos uma venda
-- com status 'Devolvido'.
--
-- SELECT 1 é utilizado porque o EXISTS verifica a existência
-- de registros, não os valores retornados pela subquery.
-- ============================================================

SELECT
    c.id_cliente,
    c.nome
FROM dim_cliente AS c
WHERE EXISTS (
    SELECT 1
    FROM fato_vendas AS f
    WHERE f.id_cliente = c.id_cliente
      AND f.status_pedido = 'Devolvido'
)
LIMIT 10;


-- ============================================================
-- 07. CLIENTES QUE GASTARAM MAIS DO QUE O CLIENTE 1
-- ============================================================
-- A subquery calcula o total gasto pelo cliente de ID 1.
--
-- A consulta externa calcula o gasto total de cada cliente
-- e retorna somente aqueles cujo total supera o valor
-- de referência.
--
-- WHERE exclui registros sem ID de cliente.
-- GROUP BY agrega os gastos por cliente.
-- HAVING filtra os grupos com base no resultado da soma.
-- ============================================================

SELECT
    id_cliente,
    SUM(valor_total) AS gasto_total
FROM fato_vendas
WHERE id_cliente IS NOT NULL
GROUP BY id_cliente
HAVING SUM(valor_total) > (
    SELECT SUM(valor_total)
    FROM fato_vendas
    WHERE id_cliente = 1
)
ORDER BY gasto_total DESC
LIMIT 5;


-- ============================================================
-- 08. RANKING DE LOJAS POR RECEITA UTILIZANDO CTE
-- ============================================================
-- CTE (Common Table Expression) permite criar conjuntos
-- de resultados temporários nomeados dentro de uma consulta.
--
-- Neste exemplo, duas CTEs são utilizadas:
--
-- receita_loja:
-- Calcula a receita total de cada loja.
--
-- ranqueado:
-- Utiliza ROW_NUMBER para criar dois rankings:
--   pos_maior -> ordem decrescente de receita
--   pos_menor -> ordem crescente de receita
--
-- A consulta final retorna as cinco maiores e as cinco menores
-- receitas, identificando cada grupo por meio de CASE.
--
-- ROW_NUMBER atribui uma posição sequencial a cada registro.
-- ============================================================

WITH receita_loja AS (
    SELECT
        id_loja,
        SUM(valor_total) AS receita
    FROM fato_vendas
    GROUP BY id_loja
),

ranqueado AS (
    SELECT
        id_loja,
        receita,
        ROW_NUMBER() OVER (ORDER BY receita DESC) AS pos_maior,
        ROW_NUMBER() OVER (order by receita ASC) AS pos_menor
    FROM receita_loja
)

SELECT
    id_loja,
    receita,
    CASE
        WHEN pos_maior <= 5 AND pos_menor > 5
            THEN 'Top 5 maiores'
        WHEN pos_menor <= 5 AND pos_maior > 5
            THEN 'Top 5 menores'
        ELSE 'Top 5 maiores e menores'
    END AS ranking
FROM ranqueado
WHERE pos_maior <= 5
   OR pos_menor <= 5
ORDER BY receita DESC;


-- ============================================================
-- 09. CONSULTANDO A ESTRUTURA DA DIMENSÃO DE LOJAS
-- ============================================================
-- DESCRIBE apresenta a estrutura da tabela, incluindo
-- os nomes das colunas e seus tipos de dados.
-- ============================================================

DESCRIBE dim_loja;


-- ============================================================
-- 10. RANKING DAS 5 MAIORES E 5 MENORES LOJAS (UNION)
-- ============================================================
-- UNION combina os resultados de duas consultas.
--
-- Primeira consulta:
-- Retorna as cinco lojas com maior receita.
--
-- Segunda consulta:
-- Retorna as cinco lojas com menor receita.
--
-- Ambas as consultas possuem a mesma quantidade de colunas
-- e tipos compatíveis.
--
-- A coluna ranking identifica a origem de cada resultado.
-- UNION combina os conjuntos e elimina linhas duplicadas.
--
-- ORDER BY ranking, receita DESC organiza os resultados
-- por categoria de ranking e receita.
-- ============================================================

(
    SELECT
        l.id_loja,
        l.nome_loja,
        SUM(f.valor_total) AS receita,
        'Top 5 maiores' AS ranking
    FROM fato_vendas AS f
    JOIN dim_loja AS l
        ON l.id_loja = f.id_loja
    GROUP BY l.id_loja, l.nome_loja
    ORDER BY receita DESC
    LIMIT 5
)

UNION

(
    SELECT
        l.id_loja,
        l.nome_loja,
        SUM(f.valor_total) AS receita,
        'Top 5 menores' AS ranking
    FROM fato_vendas AS f
    JOIN dim_loja AS l
        ON l.id_loja = f.id_loja
    GROUP BY l.id_loja, l.nome_loja
    ORDER BY receita ASC
    LIMIT 5
)

ORDER BY ranking, receita DESC;
