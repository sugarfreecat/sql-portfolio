USE vendas_lab2_db;

-- =================================================================
-- TAREFA 1: Obtenha todos os pedidos de produtos que custam mais de
-- R$ 25, exibindo id_pedido, id_produto, quantidade e total.
-- =================================================================

SELECT pedidos.id_pedido, produtos.id_produto, pedidos.quantidade, pedidos.total
FROM pedidos
INNER JOIN produtos ON pedidos.id_produto = produtos.id_produto
WHERE produtos.preco > 25;
