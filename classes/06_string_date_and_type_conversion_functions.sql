
USE db_vendas;

-- ============================================================
-- ARQUIVO: 06_string_date_and_type_conversion_functions.sql
-- TEMA: Funções de texto, datas e conversão de tipos
-- DESCRIÇÃO:
-- Consultas que utilizam funções SQL para manipular strings,
-- converter tipos de dados, extrair informações de datas
-- e formatar valores para apresentação.
--
-- CONCEITOS:
-- LOWER, UPPER, CONCAT, TRIM, LEFT, RIGHT, POSITION,
-- SUBSTRING, CAST, DECIMAL, DATE, NOW, CURDATE, DATEDIFF,
-- YEAR, MONTH, DAY, DATE_FORMAT, FORMAT
--
-- BANCO DE DADOS: db_vendas
-- ============================================================


-- ============================================================
-- 01. CONSULTA INICIAL DAS TABELAS
-- ============================================================
-- Retorna uma amostra de registros das dimensões de clientes
-- e produtos.
--
-- LIMIT restringe a quantidade de registros retornados.
-- ============================================================

SELECT
    nome,
    email,
    telefone,
    data_cadastro
FROM dim_cliente
LIMIT 10;

SELECT
    nome_produto,
    categoria,
    preco_lista
FROM dim_produto
LIMIT 10;


-- ============================================================
-- 02. CONSULTANDO A ESTRUTURA DAS TABELAS
-- ============================================================
-- DESCRIBE apresenta informações sobre a estrutura da tabela,
-- incluindo nomes das colunas, tipos de dados e restrições.
--
-- Útil para conhecer os dados antes de realizar consultas
-- ou operações de transformação.
-- ============================================================

DESCRIBE dim_cliente;

DESCRIBE dim_produto;


-- ============================================================
-- 03. ALTERAÇÃO DE MAIÚSCULAS E MINÚSCULAS
-- ============================================================
-- LOWER converte todos os caracteres de uma string para
-- letras minúsculas.
--
-- UPPER converte todos os caracteres para letras maiúsculas.
--
-- As funções são úteis para padronizar textos e facilitar
-- comparações entre valores.
-- ============================================================

SELECT
    nome,
    LOWER(nome) AS nome_minusculo,
    UPPER(nome) AS nome_maiusculo
FROM dim_cliente
LIMIT 10;


-- ============================================================
-- 04. CONCATENAÇÃO E REMOÇÃO DE ESPAÇOS
-- ============================================================
-- CONCAT combina duas ou mais strings em um único texto.
--
-- TRIM remove espaços em branco no início e no final
-- de uma string.
--
-- A consulta utiliza colchetes para facilitar a visualização
-- dos espaços antes e depois da aplicação de TRIM.
--
-- WHERE nome <> TRIM(nome) retorna apenas registros
-- que possuem espaços extras no início ou no final do nome.
-- ============================================================

SELECT
    nome,
    CONCAT('[', nome, ']') AS antes,
    CONCAT('[', TRIM(nome), ']') AS depois
FROM dim_cliente
WHERE nome <> TRIM(nome)
LIMIT 10;


-- ============================================================
-- 05. EXTRAÇÃO DE CARACTERES COM LEFT E RIGHT
-- ============================================================
-- LEFT retorna uma quantidade determinada de caracteres
-- a partir do início da string.
--
-- RIGHT retorna caracteres a partir do final da string.
--
-- Neste exemplo:
--   LEFT(..., 8)  -> primeiros 8 caracteres
--   RIGHT(..., 5) -> últimos 5 caracteres
-- ============================================================

SELECT
    nome_produto,
    LEFT(nome_produto, 8) AS codigo,
    RIGHT(nome_produto, 5) AS ultimos_5
FROM dim_produto
LIMIT 10;


-- ============================================================
-- 06. POSIÇÃO E EXTRAÇÃO DE SUBSTRINGS
-- ============================================================
-- POSITION identifica a posição da primeira ocorrência
-- de um caractere ou trecho de texto dentro de uma string.
--
-- SUBSTRING extrai parte de uma string a partir de uma
-- posição determinada.
--
-- Neste exemplo:
--   POSITION(' ' IN nome_produto) -> posição do primeiro espaço
--   SUBSTRING(nome_produto, 10)   -> texto a partir do 10º caractere
--
-- A posição inicial da extração é 1.
-- ============================================================

SELECT
    nome_produto,
    POSITION(' ' IN nome_produto) AS posicao_espaco,
    SUBSTRING(nome_produto, 10) AS nome_sem_codigo
FROM dim_produto
LIMIT 10;


-- ============================================================
-- 07. CONVERSÃO DE TIPOS COM CAST: VALORES NUMÉRICOS
-- ============================================================
-- CAST converte um valor de um tipo de dado para outro.
--
-- DECIMAL(10, 2):
--   10 -> quantidade máxima de dígitos
--   2  -> quantidade de casas decimais
--
-- A conversão permite trabalhar com o preço em um formato
-- numérico decimal com duas casas.
--
-- ORDER BY organiza os resultados pelo preço em ordem
-- decrescente.
-- ============================================================

SELECT
    nome_produto,
    CAST(preco_lista AS DECIMAL(10, 2)) AS preco
FROM dim_produto
ORDER BY preco DESC
LIMIT 100;


-- ============================================================
-- 08. CONVERSÃO DE DATETIME PARA DATE
-- ============================================================
-- CAST também pode ser utilizado para converter tipos
-- relacionados a datas.
--
-- Neste exemplo, data_cadastro é convertida para DATE,
-- removendo a informação de horário, caso exista.
-- ============================================================

SELECT
    data_cadastro,
    CAST(data_cadastro AS DATE) AS cadastro_como_data
FROM dim_cliente
LIMIT 3;


-- ============================================================
-- 09. FUNÇÕES DE DATA E HORA
-- ============================================================
-- NOW() retorna a data e a hora atuais.
--
-- CURDATE() retorna somente a data atual.
--
-- DATEDIFF calcula a diferença entre duas datas em dias.
--
-- Neste exemplo, calcula quantos dias se passaram entre
-- a data de cada venda e a data atual.
-- ============================================================

SELECT
    data_venda,
    NOW() AS agora,
    CURDATE() AS hoje,
    DATEDIFF(CURDATE(), data_venda) AS dias_desde_a_venda
FROM fato_vendas
LIMIT 10;


-- ============================================================
-- 10. EXTRAÇÃO DE COMPONENTES DE UMA DATA
-- ============================================================
-- YEAR extrai o ano de uma data.
-- MONTH extrai o mês.
-- DAY extrai o dia do mês.
--
-- Essas funções permitem criar agrupamentos e análises
-- temporais, como vendas por ano, mês ou dia.
-- ============================================================

SELECT
    data_venda,
    YEAR(data_venda) AS ano,
    MONTH(data_venda) AS mes,
    DAY(data_venda) AS dia
FROM fato_vendas
LIMIT 10;


-- ============================================================
-- 11. FORMATAÇÃO DE DATAS
-- ============================================================
-- DATE_FORMAT transforma uma data em uma string formatada.
--
-- %d -> dia com dois dígitos
-- %m -> mês com dois dígitos
-- %Y -> ano com quatro dígitos
--
-- O resultado utiliza o formato DD/MM/AAAA.
-- ============================================================

SELECT
    data_venda,
    DATE_FORMAT(data_venda, '%d/%m/%Y') AS data_formatada
FROM fato_vendas
LIMIT 10;


-- ============================================================
-- 12. FORMATAÇÃO DE VALORES NUMÉRICOS
-- ============================================================
-- FORMAT formata um número com a quantidade de casas decimais
-- especificada.
--
-- Neste exemplo, os valores são apresentados com duas casas
-- decimais e separadores de milhares conforme a localidade
-- padrão da função.
--
-- ATENÇÃO:
-- FORMAT retorna uma string, não um valor numérico.
-- É mais indicado para apresentação do que para cálculos.
-- ============================================================

SELECT
    valor_total,
    FORMAT(valor_total, 2) AS valor_formatado
FROM fato_vendas
LIMIT 5;
