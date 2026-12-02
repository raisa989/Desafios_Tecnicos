CREATE DATABASE IF NOT EXISTS vendas_lab2_db;
USE vendas_lab2_db;

-- Remove as tabelas antigas (pedidos primeiro, por causa das chaves estrangeiras)
DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS produtos;

-- Cria a tabela de produtos
CREATE TABLE produtos (
    id_produto    INT PRIMARY KEY,        -- identificador único do produto
    nome_produto  VARCHAR(100),           -- nome do produto
    preco         DECIMAL(10, 2)          -- preço unitário do produto
);

-- Insere os dados na tabela de produtos
INSERT INTO produtos (id_produto, nome_produto, preco)
VALUES
(1001, 'Produto A', 20.00),
(1002, 'Produto B', 30.00),
(1003, 'Produto C', 40.00),
(1004, 'Produto D', 50.00);

-- Cria a tabela de clientes
CREATE TABLE clientes (
    id_cliente    INT PRIMARY KEY,        -- identificador único do cliente
    nome_cliente  VARCHAR(100)            -- nome completo do cliente
);

-- Insere os dados na tabela de clientes
INSERT INTO clientes (id_cliente, nome_cliente)
VALUES
(101, 'John Doe'),
(102, 'Jane Smith'),
(103, 'Bob Johnson'),
(104, 'Alice Brown'),
(105, 'Mary Davis');

-- Cria a tabela de pedidos
CREATE TABLE pedidos (
    id_pedido    INT PRIMARY KEY,         -- identificador único do pedido
    data_pedido  DATE,                    -- data em que o pedido foi feito (AAAA-MM-DD)
    id_cliente   INT,                     -- cliente que fez o pedido (chave estrangeira)
    id_produto   INT,                     -- produto comprado (chave estrangeira)
    quantidade   INT,                     -- quantidade de unidades compradas
    total        DECIMAL(10, 2),          -- valor total do pedido
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
);

-- Insere os dados na tabela de pedidos
INSERT INTO pedidos (id_pedido, data_pedido, id_cliente, id_produto, quantidade, total)
VALUES
(1, '2023-12-01', 101, 1001, 10, 200.00),
(2, '2023-12-02', 102, 1002,  5, 150.00),
(3, '2023-12-03', 103, 1001,  3,  60.00),
(4, '2023-12-03', 104, 1003,  8, 240.00),
(5, '2023-12-05', 101, 1001, 15, 300.00),
(6, '2023-12-06', 102, 1004,  7, 350.00),
(7, '2023-12-07', 103, 1002,  6, 180.00),
(8, '2023-12-08', 104, 1003, 10, 400.00),
(9, '2023-12-09', 105, 1001, 12, 240.00);

-- Conferir se os dados foram carregados (opcional)
SELECT * FROM produtos;
SELECT * FROM clientes;
SELECT * FROM pedidos;


-- TAREFA 1
SELECT id_pedido, id_produto, quantidade, total
FROM pedidos
WHERE id_produto IN (SELECT id_produto FROM produtos WHERE preco >25);

-- TAREFA 2
SELECT c.nome_cliente, 
		(SELECT SUM(p.quantidade)
		FROM pedidos AS p
        WHERE p.id_cliente = c.id_cliente) AS quantidade_total
FROM clientes AS c
ORDER BY quantidade_total DESC;
        

-- TAREFA 3
SELECT pr.nome_produto,
       SUM(p.total) AS total_vendas,
       CASE
           WHEN SUM(p.total) > 300 THEN 'Receita Alta'
           ELSE 'Receita Baixa'
       END AS classificacao
FROM produtos AS pr
INNER JOIN pedidos AS p ON pr.id_produto = p.id_produto
GROUP BY pr.id_produto, pr.nome_produto;


-- TAREFA 4
SELECT c.nome_cliente,
       COUNT(p.id_pedido) AS total_pedidos
FROM clientes AS c
INNER JOIN pedidos AS p ON c.id_cliente = p.id_cliente
WHERE p.data_pedido >= '2023-12-01'
  AND p.data_pedido < '2024-01-01'
  AND p.total > 100
GROUP BY c.id_cliente, c.nome_cliente
HAVING COUNT(p.id_pedido) >= 2;

-- TAREFA 5
SELECT p.id_pedido,
       LEFT(c.nome_cliente, 3) AS nome_cliente_abreviado,
       pr.nome_produto,
       p.total
FROM pedidos AS p
INNER JOIN clientes AS c ON p.id_cliente = c.id_cliente
INNER JOIN produtos AS pr ON p.id_produto = pr.id_produto
ORDER BY pr.nome_produto, p.id_pedido;

-- TAREFA 6
SELECT LOWER(pr.nome_produto) AS nome_produto_minusculo,
       SUM(p.quantidade) AS quantidade_total_pedida
FROM pedidos AS p
INNER JOIN produtos AS pr ON p.id_produto = pr.id_produto
GROUP BY pr.id_produto, pr.nome_produto
ORDER BY nome_produto_minusculo ASC;