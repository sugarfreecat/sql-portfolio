
USE db_vendas;

-- ============================================================
-- ARQUIVO: conditional_logic_and_data_classification.sql
-- TEMA: Condicionais e classificação de dados
-- DESCRIÇÃO:
-- Consultas que utilizam estruturas condicionais para classificar
-- vendas, criar categorias, tratar valores nulos e personalizar
-- a ordenação de resultados.
--
-- CONCEITOS:
-- CASE, CASE WHEN, IF, IFNULL, condições AND, ELSE,
-- CASE aninhado, classificação de dados, ordenação condicional
--
-- BANCO DE DADOS: db_vendas
-- ============================================================


-- ============================================================
-- 01. CONSULTA INICIAL DE VENDAS
-- ============================================================
-- Retorna o identificador e o valor total das vendas.
-- LIMIT restringe a saída aos primeiros 10 registros.
-- ============================================================

SELECT
    id_venda,
    valor_total
FROM fato_vendas
LIMIT 10;


-- ============================================================
-- 02. CLASSIFICAÇÃO DE VENDAS POR FAIXA DE VALOR (CASE)
-- ============================================================
-- CASE WHEN permite criar classificações com base em condições.
--
-- Regras:
--   valor_total >= 1000 -> Alto
--   valor_total >= 200  -> Médio
--   demais valores      -> Baixo
--
-- As condições são avaliadas sequencialmente. Quando uma condição
-- é satisfeita, sua classificação é retornada.
-- ============================================================

SELECT
    id_venda,
    valor_total,
    CASE
        WHEN valor_total >= 1000 THEN 'Alto'
        WHEN valor_total >= 200 THEN 'Médio'
        ELSE 'Baixo'
    END AS faixa_valor
FROM fato_vendas
LIMIT 10;


-- ============================================================
-- 03. CLASSIFICAÇÃO DE DEVOLUÇÕES POR VALOR
-- ============================================================
-- Combina condições utilizando AND.
--
-- Regras:
--   Pedido devolvido com valor >= 1000 -> Devolução Grande
--   Pedido devolvido                 -> Devolução
--   Demais casos                    -> Venda Mantida
--
-- A primeira condição identifica devoluções de maior valor.
-- A segunda captura as demais devoluções.
-- ============================================================

SELECT
    id_venda,
    valor_total,
    CASE
        WHEN status_pedido = 'Devolvido'
             AND valor_total >= 1000
            THEN 'Devolução Grande'
        WHEN status_pedido = 'Devolvido'
            THEN 'Devolução'
        ELSE 'Venda Mantida'
    END AS faixa_valor
FROM fato_vendas
LIMIT 10;


-- ============================================================
-- 04. CLASSIFICAÇÃO DE LOJAS POR TIPO DE CANAL
-- ============================================================
-- Classifica os canais de venda em duas categorias:
--
--   Online e App -> Digital
--   Demais canais -> Presencial
--
-- Utiliza CASE WHEN com uma condição IN para verificar
-- se o canal pertence a uma lista de valores.
-- ============================================================

SELECT
    nome_loja,
    canal,
    CASE
        WHEN canal IN ('Online', 'App') THEN 'Digital'
        ELSE 'Presencial'
    END AS tipo_venda
FROM dim_loja;


-- ============================================================
-- 05. CLASSIFICAÇÃO DE VENDAS UTILIZANDO IF
-- ============================================================
-- IF funciona como uma estrutura condicional simplificada.
--
-- Sintaxe:
-- IF(condição, valor_se_verdadeiro, valor_se_falso)
--
-- Neste caso:
--   valor_total >= 1000 -> Alto
--   caso contrário      -> Normal
-- ============================================================

SELECT
    id_venda,
    valor_total,
    IF(valor_total >= 1000, 'Alto', 'Normal') AS faixa_valor
FROM fato_vendas
LIMIT 10;


-- ============================================================
-- 06. TRATAMENTO DE VALORES NULOS COM IFNULL
-- ============================================================
-- IFNULL retorna o segundo argumento caso o primeiro seja NULL.
--
-- Aqui, os identificadores de clientes ausentes são
-- substituídos por zero.
--
-- ORDER BY id_cliente ordena os registros considerando
-- os identificadores dos clientes.
-- ============================================================

SELECT
    id_venda,
    IFNULL(id_cliente, 0) AS id_cliente_ou_zero
FROM fato_vendas
ORDER BY id_cliente
LIMIT 10;


-- ============================================================
-- 07. CLASSIFICAÇÃO UTILIZANDO CASE ANINHADO
-- ============================================================
-- Um CASE pode ser utilizado dentro de outro CASE.
--
-- Regras:
--   Pedido Entregue:
--       valor >= 1000 -> Entregue - alto valor
--       demais valores -> Entregue - valor normal
--
--   Outros status -> Devolvido
--
-- O CASE interno classifica o valor somente quando o pedido
-- atende à condição do CASE externo.
-- ============================================================

SELECT
    id_venda,
    status_pedido,
    valor_total,
    CASE
        WHEN status_pedido = 'Entregue' THEN
            CASE
                WHEN valor_total >= 1000
                    THEN 'Entregue - alto valor'
                ELSE 'Entregue - valor normal'
            END
        ELSE 'Devolvido'
    END AS classificacao
FROM fato_vendas
LIMIT 10;


-- ============================================================
-- 08. ORDENAÇÃO PERSONALIZADA UTILIZANDO CASE
-- ============================================================
-- CASE também pode ser utilizado dentro de ORDER BY
-- para definir uma ordem específica para os registros.
--
-- Ordem desejada:
--   1. Online
--   2. App
--   3. Demais canais
--
-- Dentro de cada grupo, as lojas são ordenadas alfabeticamente.
-- ============================================================

SELECT
    nome_loja,
    canal
FROM dim_loja
ORDER BY
    CASE canal
        WHEN 'Online' THEN 1
        WHEN 'App' THEN 2
        ELSE 3
    END,
    nome_loja
LIMIT 6;
