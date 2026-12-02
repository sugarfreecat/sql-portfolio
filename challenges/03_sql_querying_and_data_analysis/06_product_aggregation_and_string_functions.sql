USE vendas_lab2_db;

-- ==============================================================
-- TAREFA 6:  Agrupe os pedidos pelo nome do produto, converta os 
-- nomes dos produtos para minúsculas e mostre a quantidade total
-- pedida para cada produto, ordenando pelo nome do produto.
-- ==============================================================

SELECT
  LOWER(prod.nome_produto) nome_produto_minusculo,
  SUM(ped.quantidade) quantidade_total_pedida
FROM pedidos ped
INNER JOIN produtos prod ON ped.id_produto = prod.id_produto
GROUP BY prod.nome_produto
ORDER BY prod.nome_produto;
