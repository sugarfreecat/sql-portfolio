
USE db_vendas;

-- ============================================================
-- ARQUIVO: data_cleaning_and_table_transformation.sql
-- TEMA: Limpeza e transformação de dados
-- DESCRIÇÃO:
-- Operações de limpeza, padronização e transformação de dados
-- nas tabelas de clientes, produtos e vendas.
--
-- CONCEITOS:
-- SQL_SAFE_UPDATES, CREATE TABLE AS SELECT, UPDATE, CONCAT,
-- SUBSTRING, RIGHT, CHAR_LENGTH, LIKE, ALTER TABLE, MODIFY,
-- COLLATE, GROUP BY, CASE, POSITION, LEFT, INSERT, NOT NULL,
-- UNIQUE
--
-- BANCO DE DADOS: db_vendas
-- ============================================================


-- ============================================================
-- 01. CONFIGURAÇÃO PARA ATUALIZAÇÕES
-- ============================================================
-- SQL_SAFE_UPDATES é uma configuração do MySQL que restringe
-- determinadas operações UPDATE e DELETE sem condições
-- consideradas seguras.
--
-- Desativar essa configuração permite executar atualizações
-- sem as restrições do modo seguro.
--
-- ATENÇÃO:
-- Essa configuração não substitui o uso de WHERE.
-- Sempre confira quais registros serão modificados.
-- ============================================================

SET SQL_SAFE_UPDATES = 0;


-- ============================================================
-- 02. BACKUP DAS TABELAS ANTES DA LIMPEZA
-- ============================================================
-- CREATE TABLE ... AS SELECT cria novas tabelas contendo
-- os dados das tabelas originais.
--
-- Os backups permitem preservar uma cópia dos dados
-- antes das operações de transformação.
--
-- Foram incluídas as três tabelas que serão modificadas:
-- dim_cliente, dim_produto e fato_vendas.
--
-- ATENÇÃO:
-- Se as tabelas de backup já existirem, os comandos CREATE
-- TABLE abaixo apresentarão erro. Verifique antes de executar.
-- ============================================================

CREATE TABLE dim_produto_bkp AS
SELECT * FROM dim_produto;

CREATE TABLE dim_cliente_bkp AS
SELECT * FROM dim_cliente;

CREATE TABLE fato_vendas_bkp AS
SELECT * FROM fato_vendas;


-- ============================================================
-- 03. PADRONIZAÇÃO DOS NOMES DOS CLIENTES
-- ============================================================
-- UPDATE modifica os valores existentes em uma tabela.
--
-- CONCAT combina textos e valores em uma única string.
--
-- Neste exemplo, os nomes originais são substituídos por
-- identificadores padronizados, utilizando o ID do cliente.
--
-- ATENÇÃO:
-- Como não existe WHERE, todos os registros serão atualizados.
-- ============================================================

UPDATE dim_cliente
SET nome = CONCAT('Cliente ', id_cliente);


-- ============================================================
-- 04. PADRONIZAÇÃO DOS E-MAILS DOS CLIENTES
-- ============================================================
-- Cria e-mails padronizados utilizando o identificador
-- de cada cliente.
--
-- CONCAT combina o prefixo, o ID e o domínio do e-mail.
--
-- Exemplo:
-- cliente_10@cliente.com
--
-- ATENÇÃO:
-- Os e-mails originais são substituídos.
-- ============================================================

UPDATE dim_cliente
SET email = CONCAT('cliente_', id_cliente, '@cliente.com');


-- ============================================================
-- 05. VERIFICAÇÃO DOS DADOS ATUALIZADOS
-- ============================================================
-- Consulta uma amostra dos clientes após a padronização
-- dos nomes e e-mails.
-- ============================================================

SELECT *
FROM dim_cliente
LIMIT 10;


-- ============================================================
-- 06. IDENTIFICAÇÃO E PADRONIZAÇÃO DOS TELEFONES
-- ============================================================
-- A consulta demonstra como remover caracteres de formatação
-- de números telefônicos.
--
-- SUBSTRING extrai partes específicas do telefone:
--   SUBSTRING(telefone, 2, 2) -> DDD
--   SUBSTRING(telefone, 6, 5) -> primeiros 5 dígitos
--   RIGHT(telefone, 4)        -> últimos 4 dígitos
--
-- CONCAT une as partes em uma única string.
--
-- LIKE '(%' identifica telefones que começam com '('.
--
-- A consulta abaixo simula como o telefone ficará
-- após a transformação, sem modificar os dados.
-- ============================================================

SELECT
    telefone,
    CONCAT(
        SUBSTRING(telefone, 2, 2),
        SUBSTRING(telefone, 6, 5),
        RIGHT(telefone, 4)
    ) AS como_ficara
FROM dim_cliente
WHERE telefone LIKE '(%'
LIMIT 5;


-- ============================================================
-- 07. VERIFICAÇÃO DO COMPRIMENTO DOS TELEFONES
-- ============================================================
-- CHAR_LENGTH retorna a quantidade de caracteres de uma string.
--
-- Permite verificar o comprimento dos telefones antes
-- e depois da padronização.
-- ============================================================

SELECT
    CHAR_LENGTH(telefone)
FROM dim_cliente
WHERE telefone LIKE '(%'
LIMIT 5;


-- ============================================================
-- 08. ATUALIZAÇÃO DOS TELEFONES
-- ============================================================
-- Aplica a transformação apresentada anteriormente.
--
-- WHERE limita a atualização aos telefones que começam
-- com '('.
--
-- Os caracteres de formatação são removidos, mantendo
-- apenas os dígitos extraídos das partes selecionadas.
-- ============================================================

UPDATE dim_cliente
SET telefone = CONCAT(
    SUBSTRING(telefone, 2, 2),
    SUBSTRING(telefone, 6, 5),
    RIGHT(telefone, 4)
)
WHERE telefone LIKE '(%';


-- ============================================================
-- 09. VERIFICAÇÃO DOS CLIENTES APÓS A LIMPEZA
-- ============================================================
-- Consulta todos os registros da dimensão de clientes
-- para verificar as alterações realizadas.
-- ============================================================

SELECT *
FROM dim_cliente;


-- ============================================================
-- 10. ALTERAÇÃO DO TIPO E DA RESTRIÇÃO DE UMA COLUNA (DDL)
-- ============================================================
-- ALTER TABLE modifica a estrutura de uma tabela.
--
-- MODIFY altera a definição de uma coluna existente.
--
-- Neste exemplo:
--   data_cadastro passa a utilizar o tipo DATE.
--   NOT NULL impede que a coluna armazene valores nulos.
--
-- ATENÇÃO:
-- A operação pode falhar caso existam valores incompatíveis
-- com DATE ou registros com data_cadastro NULL.
-- ============================================================

ALTER TABLE dim_cliente
MODIFY data_cadastro DATE NOT NULL;


-- ============================================================
-- 11. VERIFICAÇÃO DA ESTRUTURA DA TABELA DE CLIENTES
-- ============================================================
-- DESCRIBE permite verificar o tipo de dado e as restrições
-- aplicadas à coluna data_cadastro após a alteração.
-- ============================================================

DESCRIBE dim_cliente;


-- ============================================================
-- 12. CONSULTA DOS PRODUTOS
-- ============================================================
-- Retorna todos os registros da dimensão de produtos
-- para inspeção antes das transformações.
-- ============================================================

SELECT *
FROM dim_produto;


-- ============================================================
-- 13. ANÁLISE DE CATEGORIAS CONSIDERANDO COLLATION BINÁRIA
-- ============================================================
-- COLLATE define as regras de comparação e ordenação
-- utilizadas para valores textuais.
--
-- utf8mb4_bin realiza comparações binárias, permitindo
-- distinguir valores que diferem em maiúsculas, minúsculas
-- ou representação dos caracteres.
--
-- GROUP BY agrupa as categorias considerando essa collation.
-- COUNT contabiliza a quantidade de registros em cada grupo.
--
-- A consulta ajuda a identificar possíveis variações
-- na escrita das categorias.
-- ============================================================

SELECT
    categoria COLLATE utf8mb4_bin AS categoria_gravada,
    COUNT(*) AS qtd
FROM dim_produto
GROUP BY categoria COLLATE utf8mb4_bin
ORDER BY categoria_gravada;


-- ============================================================
-- 14. AGRUPAMENTO DE CATEGORIAS COM COLLATION PADRÃO
-- ============================================================
-- Agrupa as categorias utilizando as regras de comparação
-- definidas para a coluna.
--
-- A comparação com a consulta anterior permite observar
-- como diferentes collations podem afetar o agrupamento.
-- ============================================================

SELECT
    categoria,
    COUNT(*) AS qtd
FROM dim_produto
GROUP BY categoria
ORDER BY categoria;


-- ============================================================
-- 15. PADRONIZAÇÃO DAS CATEGORIAS COM CASE
-- ============================================================
-- CASE permite definir transformações condicionais
-- para os valores da coluna categoria.
--
-- Cada categoria identificada recebe seu respectivo valor.
--
-- ELSE preserva valores que não correspondem às condições.
-- ============================================================

UPDATE dim_produto
SET categoria = CASE categoria
    WHEN 'Beleza' THEN 'Beleza'
    WHEN 'Casa e Decoração' THEN 'Casa e Decoração'
    WHEN 'Eletrônicos' THEN 'Eletrônicos'
    WHEN 'Esportes' THEN 'Esportes'
    WHEN 'Livros e Papelaria' THEN 'Livros e Papelaria'
    WHEN 'Moda' THEN 'Moda'
    ELSE categoria
END;


-- ============================================================
-- 16. VERIFICAÇÃO DAS CATEGORIAS ATUALIZADAS
-- ============================================================
-- Consulta os produtos após a aplicação das regras
-- de padronização das categorias.
-- ============================================================

SELECT *
FROM dim_produto;


-- ============================================================
-- 17. SEPARAÇÃO DO CÓDIGO E DO NOME DO PRODUTO
-- ============================================================
-- POSITION identifica a posição do primeiro espaço
-- dentro do nome do produto.
--
-- LEFT extrai o texto anterior ao primeiro espaço,
-- correspondente ao código do produto.
--
-- SUBSTRING extrai o restante do texto após o espaço,
-- correspondente ao nome do produto.
--
-- A consulta apenas demonstra a transformação,
-- sem modificar os registros.
-- ============================================================

SELECT
    LEFT(
        nome_produto,
        POSITION(' ' IN nome_produto) - 1
    ) AS codigo,
    SUBSTRING(
        nome_produto,
        POSITION(' ' IN nome_produto) + 1
    ) AS nome
FROM dim_produto
LIMIT 5;


-- ============================================================
-- 18. VERIFICAÇÃO DA ESTRUTURA DA TABELA DE PRODUTOS
-- ============================================================
-- Consulta a estrutura atual antes de adicionar
-- uma nova coluna à tabela.
-- ============================================================

DESCRIBE dim_produto;


-- ============================================================
-- 19. ADIÇÃO DA COLUNA DE CÓDIGO DO PRODUTO (DDL)
-- ============================================================
-- ALTER TABLE ADD COLUMN adiciona uma nova coluna.
--
-- VARCHAR(10) define uma coluna textual com capacidade
-- de armazenar até 10 caracteres.
--
-- AFTER id_produto posiciona a nova coluna imediatamente
-- após id_produto na estrutura da tabela.
-- ============================================================

ALTER TABLE dim_produto
ADD COLUMN codigo_produto VARCHAR(10) AFTER id_produto;


-- ============================================================
-- 20. VERIFICAÇÃO DA NOVA COLUNA
-- ============================================================
-- Confirma a presença da coluna codigo_produto
-- na dimensão de produtos.
-- ============================================================

SELECT *
FROM dim_produto;


-- ============================================================
-- 21. EXTRAÇÃO DOS CÓDIGOS DOS PRODUTOS
-- ============================================================
-- Extrai a parte inicial de nome_produto, considerando
-- que o código está antes do primeiro espaço.
--
-- UPDATE preenche a nova coluna codigo_produto
-- com os códigos extraídos.
-- ============================================================

UPDATE dim_produto
SET codigo_produto = LEFT(
    nome_produto,
    POSITION(' ' IN nome_produto) - 1
);


-- ============================================================
-- 22. EXTRAÇÃO DOS NOMES DOS PRODUTOS
-- ============================================================
-- Após extrair os códigos, atualiza nome_produto
-- para manter somente a parte correspondente ao nome.
--
-- SUBSTRING inicia a extração após o primeiro espaço.
--
-- ATENÇÃO:
-- A transformação pressupõe que todos os registros
-- possuem um código seguido de um espaço.
-- ============================================================

UPDATE dim_produto
SET nome_produto = SUBSTRING(
    nome_produto,
    POSITION(' ' IN nome_produto) + 1
);


-- ============================================================
-- 23. APLICAÇÃO DE RESTRIÇÕES À COLUNA DE CÓDIGO (DDL)
-- ============================================================
-- MODIFY altera a definição da coluna codigo_produto.
--
-- NOT NULL impede valores nulos.
-- UNIQUE impede valores duplicados.
--
-- Essas restrições garantem que cada produto possua
-- um código preenchido e exclusivo.
--
-- ATENÇÃO:
-- A operação falhará se existirem códigos nulos ou duplicados.
-- ============================================================

ALTER TABLE dim_produto
MODIFY codigo_produto VARCHAR(10) NOT NULL UNIQUE;


-- ============================================================
-- 24. PADRONIZAÇÃO DO TIPO DA COLUNA DE PREÇO (DDL)
-- ============================================================
-- Modifica preco_lista para DECIMAL(10, 2).
--
-- DECIMAL é apropriado para valores monetários porque
-- utiliza representação decimal de precisão fixa.
--
-- NOT NULL impede valores ausentes nessa coluna.
--
-- ATENÇÃO:
-- Verifique previamente a existência de valores NULL
-- ou incompatíveis com o tipo DECIMAL.
-- ============================================================

ALTER TABLE dim_produto
MODIFY preco_lista DECIMAL(10, 2) NOT NULL;


-- ============================================================
-- 25. VERIFICAÇÃO DA ESTRUTURA FINAL DOS PRODUTOS
-- ============================================================
-- Confirma os tipos de dados e restrições aplicados
-- à dimensão de produtos.
-- ============================================================

DESCRIBE dim_produto;


-- ============================================================
-- 26. CRIAÇÃO DE UM REGISTRO PARA CLIENTES NÃO IDENTIFICADOS
-- ============================================================
-- INSERT adiciona um novo registro à dimensão de clientes.
--
-- O ID -1 representa um cliente genérico utilizado
-- para identificar vendas sem cliente associado.
--
-- Os valores padronizados indicam que as informações
-- reais do cliente não estão disponíveis.
-- ============================================================

INSERT INTO dim_cliente
    (
        id_cliente,
        nome,
        email,
        telefone,
        genero,
        data_nascimento,
        cidade,
        estado,
        data_cadastro
    )
VALUES
    (
        -1,
        'Cliente não identificado',
        'nao.informado@semcadastro.com',
        '00000000000',
        'Não informado',
        '1900-01-01',
        'Não informado',
        'NA',
        '1900-01-01'
    );


-- ============================================================
-- 27. SUBSTITUIÇÃO DE CLIENTES NULOS NA TABELA DE VENDAS
-- ============================================================
-- Atualiza as vendas que não possuem um cliente associado.
--
-- O valor NULL de id_cliente é substituído pelo identificador
-- -1, que representa o cliente não identificado.
--
-- Essa abordagem evita a presença de chaves estrangeiras
-- nulas e permite manter as vendas nas análises.
-- ============================================================

UPDATE fato_vendas
SET id_cliente = -1
WHERE id_cliente IS NULL;


-- ============================================================
-- 28. VERIFICAÇÃO DAS VENDAS SEM CLIENTE IDENTIFICADO
-- ============================================================
-- Retorna as vendas associadas ao registro genérico
-- de cliente criado anteriormente.
-- ============================================================

SELECT *
FROM fato_vendas
WHERE id_cliente = -1;


-- ============================================================
-- 29. RESTRIÇÃO NOT NULL NA CHAVE DE CLIENTE (DDL)
-- ============================================================
-- Modifica id_cliente para impedir valores NULL.
--
-- A alteração é realizada após a substituição dos valores
-- nulos pelo identificador -1.
--
-- ATENÇÃO:
-- A coluna também deve permanecer compatível com o tipo
-- da chave correspondente em dim_cliente.
-- ============================================================

ALTER TABLE fato_vendas
MODIFY id_cliente INT NOT NULL;


-- ============================================================
-- 30. VERIFICAÇÃO DA ESTRUTURA DA TABELA DE VENDAS
-- ============================================================
-- Confirma a alteração aplicada à coluna id_cliente.
-- ============================================================

DESCRIBE fato_vendas;


-- ============================================================
-- 31. CÁLCULO DA RECEITA ASSOCIADA A CLIENTES NÃO IDENTIFICADOS
-- ============================================================
-- SUM calcula a receita total das vendas associadas
-- ao registro genérico de cliente.
--
-- Essa consulta permite quantificar o impacto financeiro
-- das vendas que não possuíam identificação de cliente.
-- ============================================================

SELECT
    SUM(valor_total) AS receita
FROM fato_vendas
WHERE id_cliente = -1;
