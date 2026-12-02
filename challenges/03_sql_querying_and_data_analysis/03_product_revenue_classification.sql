USE vendas_lab2_db;

-- ==============================================================
-- TAREFA 3: Exiba o nome de cada produto, seu total de vendas e 
-- classifique-o como “Receita Alta” se o total de vendas exceder 
-- R$ 300, caso contrário, “Receita Baixa”
-- ==============================================================

SELECT
	prod.nome_produto,
	SUM(ped.total) AS total_vendas,
    IF(SUM(ped.total) > 300, 'Receita Alta', 'Receita Baixa') AS categoria_receita
FROM pedidos ped
INNER JOIN produtos prod ON ped.id_produto = prod.id_produto
GROUP BY prod.nome_produto;
