USE vendas_lab2_db;

-- ================================================================
-- TAREFA 4: Encontre clientes que fizeram pelo menos dois pedidos
-- em dezembro de 2023, com cada pedido totalizando mais de R$ 100. 
-- Exiba seus nomes e o número de pedidos qualificados.
-- ================================================================

SELECT cli.nome_cliente, COUNT(ped.id_pedido) AS quantidade_pedidos
FROM pedidos ped
INNER JOIN clientes cli ON ped.id_cliente = cli.id_cliente
WHERE ped.total > 100
GROUP BY cli.nome_cliente
HAVING COUNT(ped.id_pedido) >= 2;
