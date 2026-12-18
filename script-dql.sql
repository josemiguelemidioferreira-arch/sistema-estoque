-- SCRIPT DQL - CONSULTAS E RELATORIOS
-- Projeto: Sistema de Gerenciamento de Estoque (SGE)
-- MySQL 8.0
-- Execute as consultas de investigacao antes dos UPDATEs/DELETEs.
-- Execute os relatorios gerenciais depois das alteracoes.

USE sistema_estoque;

-- =====================================================
-- PARTE 3: CONSULTAS PARA VALIDACAO DO SISTEMA
-- =====================================================

-- 1. CONSULTAR TODOS OS PRODUTOS
SELECT * FROM produtos;

-- 2. CONSULTAR PRODUTOS COM ESTOQUE BAIXO
SELECT nome, estoque_atual, estoque_minimo
FROM produtos
WHERE estoque_atual <= estoque_minimo;

-- 3. PRODUTOS E SUAS CATEGORIAS
SELECT
    p.nome AS produto,
    c.nome AS categoria,
    p.preco_venda,
    p.estoque_atual
FROM produtos p
INNER JOIN categorias c
ON p.id_categoria = c.id_categoria;

-- 4. HISTORICO DE VENDAS
SELECT
    v.id_venda,
    cl.nome AS cliente,
    f.nome AS funcionario,
    v.data_venda,
    v.valor_total,
    v.forma_pagamento
FROM vendas v
INNER JOIN clientes cl
ON v.id_cliente = cl.id_cliente
INNER JOIN funcionarios f
ON v.id_funcionario = f.id_funcionario;

-- 5. FATURAMENTO TOTAL
SELECT SUM(valor_total) AS faturamento
FROM vendas;

-- 6. QUANTIDADE DE REGISTROS EM CADA TABELA
SELECT 'categorias' AS tabela, COUNT(*) AS registros FROM categorias
UNION ALL
SELECT 'fornecedores', COUNT(*) FROM fornecedores
UNION ALL
SELECT 'clientes', COUNT(*) FROM clientes
UNION ALL
SELECT 'funcionarios', COUNT(*) FROM funcionarios
UNION ALL
SELECT 'produtos', COUNT(*) FROM produtos
UNION ALL
SELECT 'compras', COUNT(*) FROM compras
UNION ALL
SELECT 'itens_compra', COUNT(*) FROM itens_compra
UNION ALL
SELECT 'vendas', COUNT(*) FROM vendas
UNION ALL
SELECT 'itens_venda', COUNT(*) FROM itens_venda;

-- =====================================================
-- FIM DO PROJETO
-- =====================================================


-- =====================================================
-- PARTE 4: INVESTIGACOES ANTES DAS ALTERACOES
-- =====================================================
-- Execute estas consultas ANTES dos UPDATEs e do DELETE
-- adicionados em script-dml.sql.

-- 1. INVESTIGACAO DOS 5 PRODUTOS QUE SERAO ATUALIZADOS.
SELECT nome, estoque_atual, estoque_minimo, localizacao_estoque
FROM produtos
WHERE nome IN (
    'Fone Bluetooth', 'Teclado Mecanico', 'Arroz 5kg',
    'Camisa Polo', 'Detergente'
)
ORDER BY nome;

-- RESULTADO ESPERADO ANTES DOS UPDATEs:
-- Arroz 5kg         | estoque_atual 7  | estoque_minimo 5 | Nao definida
-- Camisa Polo       | estoque_atual 13 | estoque_minimo 5 | Nao definida
-- Detergente        | estoque_atual 14 | estoque_minimo 5 | Nao definida
-- Fone Bluetooth    | estoque_atual 10 | estoque_minimo 5 | Nao definida
-- Teclado Mecanico  | estoque_atual 12 | estoque_minimo 5 | Nao definida

-- 2. INVESTIGACAO DAS 2 CATEGORIAS QUE SERAO ATUALIZADAS.
SELECT nome, descricao
FROM categorias
WHERE nome IN ('Eletronicos', 'Informatica')
ORDER BY nome;

-- RESULTADO ESPERADO ANTES DOS UPDATEs:
-- Eletronicos | Produtos eletronicos e acessorios
-- Informatica | Equipamentos de informatica

-- 3. INVESTIGACAO DO FUNCIONARIO QUE SERA ATUALIZADO.
SELECT nome, cpf, cargo
FROM funcionarios
WHERE cpf = '111.111.111-11';

-- RESULTADO ESPERADO ANTES DO UPDATE:
-- Carlos Eduardo | 111.111.111-11 | Gerente

-- =====================================================
-- PARTE 5: INVESTIGACAO ANTES DAS EXCLUSOES
-- =====================================================
-- Execute estas consultas depois do INSERT dos tres clientes
-- temporarios e antes do DELETE em script-dml.sql.

-- 4. LOCALIZAR OS 3 CADASTROS INVALIDOS.
SELECT id_cliente, nome, cpf
FROM clientes
WHERE cpf IN (
    '000.000.000-01',
    '000.000.000-02',
    '000.000.000-03'
)
ORDER BY cpf;

-- RESULTADO ESPERADO:
-- TESTE - CADASTRO INVALIDO 01 | 000.000.000-01
-- TESTE - CADASTRO INVALIDO 02 | 000.000.000-02
-- TESTE - CADASTRO INVALIDO 03 | 000.000.000-03
-- (Os IDs sao gerados pelo AUTO_INCREMENT e nao foram presumidos.)

-- 5. VERIFICAR SE EXISTEM VENDAS VINCULADAS AOS CLIENTES.
SELECT
    c.nome,
    c.cpf,
    COUNT(v.id_venda) AS quantidade_vendas
FROM clientes c
LEFT JOIN vendas v
    ON v.id_cliente = c.id_cliente
WHERE c.cpf IN (
    '000.000.000-01',
    '000.000.000-02',
    '000.000.000-03'
)
GROUP BY c.id_cliente, c.nome, c.cpf
ORDER BY c.cpf;

-- RESULTADO ESPERADO:
-- TESTE - CADASTRO INVALIDO 01 | 000.000.000-01 | 0
-- TESTE - CADASTRO INVALIDO 02 | 000.000.000-02 | 0
-- TESTE - CADASTRO INVALIDO 03 | 000.000.000-03 | 0
-- Como nao possuem vendas, nao ha dependencias em vendas.

-- =====================================================
-- PARTE 6: RELATORIOS GERENCIAIS
-- =====================================================

-- RELATORIO 1: Quais vendas foram realizadas, por cliente,
-- funcionario e produto, para conferir o historico comercial?
-- INNER JOIN com 5 tabelas e dois criterios de ordenacao.
SELECT
    v.id_venda,
    v.data_venda,
    cl.nome AS cliente,
    f.nome AS funcionario,
    p.nome AS produto,
    iv.quantidade,
    iv.subtotal
FROM vendas v
INNER JOIN clientes cl
    ON cl.id_cliente = v.id_cliente
INNER JOIN funcionarios f
    ON f.id_funcionario = v.id_funcionario
INNER JOIN itens_venda iv
    ON iv.id_venda = v.id_venda
INNER JOIN produtos p
    ON p.id_produto = iv.id_produto
ORDER BY v.data_venda DESC, cl.nome ASC, p.nome ASC;

-- RESULTADO ESPERADO (7 linhas):
-- 5 | 2026-02-05 | Rafael Santos  | Lucas Martins  | Camisa Polo    | 2 | 60.00
-- 5 | 2026-02-05 | Rafael Santos  | Lucas Martins  | Fone Bluetooth | 3 | 90.00
-- 4 | 2026-02-04 | Fernanda Lima  | Mariana Costa  | Detergente     | 2 | 150.00
-- 3 | 2026-02-03 | Joao Pedro     | Ana Beatriz    | Camisa Polo    | 5 | 150.00
-- 2 | 2026-02-02 | Maria Oliveira | Mariana Costa  | Arroz 5kg      | 3 | 150.00
-- 1 | 2026-02-01 | Jose Silva     | Ana Beatriz    | Fone Bluetooth | 2 | 60.00
-- 1 | 2026-02-01 | Jose Silva     | Ana Beatriz    | Teclado Mecanico | 3 | 120.00

-- RELATORIO 2: Quais categorias ainda nao possuem produtos
-- cadastrados e, consequentemente, nao possuem movimentacao?
-- LEFT JOIN em 3 tabelas com filtro IS NULL.
SELECT
    c.id_categoria,
    c.nome AS categoria
FROM categorias c
LEFT JOIN produtos p
    ON p.id_categoria = c.id_categoria
LEFT JOIN itens_venda iv
    ON iv.id_produto = p.id_produto
WHERE p.id_produto IS NULL
ORDER BY c.nome;

-- RESULTADO ESPERADO APOS O INSERT de 'Acessorios':
-- Acessorios

-- RELATORIO 3: Qual o desempenho de vendas por produto e
-- categoria, considerando quantidade vendida e faturamento?
-- GROUP BY com duas agregacoes (SUM) e ordenacao decrescente.
SELECT
    c.nome AS categoria,
    p.nome AS produto,
    SUM(iv.quantidade) AS quantidade_vendida,
    SUM(iv.subtotal) AS faturamento,
    COUNT(DISTINCT v.id_venda) AS numero_vendas
FROM produtos p
INNER JOIN categorias c
    ON c.id_categoria = p.id_categoria
INNER JOIN itens_venda iv
    ON iv.id_produto = p.id_produto
INNER JOIN vendas v
    ON v.id_venda = iv.id_venda
GROUP BY c.nome, p.id_produto, p.nome
ORDER BY faturamento DESC, quantidade_vendida DESC;

-- RESULTADO ESPERADO:
-- Vestuario   | Camisa Polo       | 7 | 210.00 | 2
-- Eletronicos | Fone Bluetooth    | 5 | 150.00 | 2
-- Alimentos   | Arroz 5kg         | 3 | 150.00 | 1
-- Limpeza     | Detergente        | 2 | 150.00 | 1
-- Informatica | Teclado Mecanico  | 3 | 120.00 | 1
