USE vendas_lab2_db;

-- ================================================================
-- TAREFA 5:  Liste cada pedido com os três primeiros caracteres do
-- nome do cliente, o nome do produto e o valor total do pedido.
-- ================================================================

SELECT
	ped.id_pedido,
    LEFT(cli.nome_cliente, 3) AS nome_cliente_abreviado,
    prod.nome_produto,
    ped.total
FROM pedidos ped
INNER JOIN clientes cli ON ped.id_cliente = cli.id_cliente
INNER JOIN produtos prod ON ped.id_produto = prod.id_produto;
