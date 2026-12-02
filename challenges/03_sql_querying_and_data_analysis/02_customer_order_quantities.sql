USE vendas_lab2_db;

-- =============================================================
-- TAREFA 2: Liste cada cliente e a quantidade total de produtos
-- solicitados, ordenados pela maior quantidade total.
-- =============================================================

SELECT cli.nome_cliente, SUM(ped.quantidade) AS quantidade_total
FROM pedidos ped
INNER JOIN clientes cli ON ped.id_cliente = cli.id_cliente
GROUP BY cli.nome_cliente
ORDER BY quantidade_total DESC;
