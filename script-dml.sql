-- SCRIPT DML - INSERCAO, ATUALIZACAO E EXCLUSAO DE DADOS
-- Projeto: Sistema de Gerenciamento de Estoque (SGE)
-- MySQL 8.0
-- Execute apos script-ddl.sql.

USE sistema_estoque;

-- =====================================================
-- PARTE 2: DML - INSERCAO E MANIPULACAO DOS DADOS
-- =====================================================

-- CENARIO 1: CONFIGURACAO INICIAL E CATALOGO
-- O proprietario cadastrou as categorias e fornecedores.

INSERT INTO categorias (nome, descricao) VALUES
('Eletronicos', 'Produtos eletronicos e acessorios'),
('Alimentos', 'Produtos alimenticios'),
('Vestuario', 'Roupas e acessorios'),
('Informatica', 'Equipamentos de informatica'),
('Limpeza', 'Produtos de limpeza');

INSERT INTO fornecedores
(nome, cnpj, telefone, email, cidade) VALUES
('Tech Distribuidora', '12.345.678/0001-90',
 '(84) 3333-1000', 'contato@tech.com', 'Natal'),
('Alimentos Nordeste', '23.456.789/0001-01',
 '(84) 3333-2000', 'vendas@alimentos.com', 'Parnamirim'),
('Moda Brasil', '34.567.890/0001-12',
 '(84) 3333-3000', 'contato@modabrasil.com', 'Recife'),
('Info Center', '45.678.901/0001-23',
 '(84) 3333-4000', 'vendas@infocenter.com', 'Natal'),
('Distribuidora Limpa', '56.789.012/0001-34',
 '(84) 3333-5000', 'contato@limpa.com', 'Joao Pessoa');


-- CENARIO 2: CONTRATACAO E CADASTRO DE CLIENTES
-- A loja contratou funcionarios e cadastrou seus clientes.

INSERT INTO funcionarios
(nome, cpf, cargo, salario, data_admissao) VALUES
('Carlos Eduardo', '111.111.111-11',
 'Gerente', 3500.00, '2026-01-02'),
('Ana Beatriz', '222.222.222-22',
 'Vendedora', 1900.00, '2026-01-03'),
('Pedro Henrique', '333.333.333-33',
 'Estoquista', 2000.00, '2026-01-03'),
('Mariana Costa', '444.444.444-44',
 'Vendedora', 1900.00, '2026-01-04'),
('Lucas Martins', '555.555.555-55',
 'Operador de caixa', 1800.00, '2026-01-04');

INSERT INTO clientes
(nome, cpf, telefone, email) VALUES
('Jose Silva', '666.666.666-66',
 '(84) 99999-1001', 'jose@email.com'),
('Maria Oliveira', '777.777.777-77',
 '(84) 99999-1002', 'maria@email.com'),
('Joao Pedro', '888.888.888-88',
 '(84) 99999-1003', 'joao@email.com'),
('Fernanda Lima', '999.999.999-99',
 '(84) 99999-1004', 'fernanda@email.com'),
('Rafael Santos', '123.456.789-10',
 '(84) 99999-1005', 'rafael@email.com');


-- CENARIO 3: CADASTRO DOS PRODUTOS
-- A loja cadastrou os produtos que serao comercializados.

INSERT INTO produtos
(nome, descricao, preco_venda, estoque_atual,
 estoque_minimo, id_categoria, id_fornecedor) VALUES
('Fone Bluetooth', 'Fone sem fio',
 30.00, 0, 5, 1, 1),
('Teclado Mecanico', 'Teclado USB para computador',
 40.00, 0, 5, 4, 4),
('Arroz 5kg', 'Pacote de arroz tipo 1',
 50.00, 0, 5, 2, 2),
('Camisa Polo', 'Camisa masculina tamanho M',
 30.00, 0, 5, 3, 3),
('Detergente', 'Detergente liquido 500ml',
 75.00, 0, 5, 5, 5);


-- CENARIO 4: RECEBIMENTO DE MERCADORIAS
-- Os fornecedores entregaram os primeiros produtos.

INSERT INTO compras
(id_fornecedor, id_funcionario, data_compra,
 valor_total, status) VALUES
(1, 1, '2026-01-05', 600.00, 'Recebida'),
(2, 3, '2026-01-07', 450.00, 'Recebida'),
(3, 3, '2026-01-10', 500.00, 'Recebida'),
(4, 1, '2026-01-15', 300.00, 'Recebida'),
(5, 3, '2026-01-20', 450.00, 'Recebida');

-- Registro dos itens recebidos em cada compra.

INSERT INTO itens_compra
(id_compra, id_produto, quantidade,
 preco_unitario, subtotal) VALUES
(1, 1, 10, 20.00, 200.00),
(1, 2, 10, 40.00, 400.00),
(2, 3, 10, 30.00, 300.00),
(2, 4, 10, 15.00, 150.00),
(3, 5, 10, 50.00, 500.00),
(4, 1, 5, 20.00, 100.00),
(4, 2, 5, 40.00, 200.00),
(5, 4, 10, 15.00, 150.00),
(5, 5, 6, 50.00, 300.00);

-- Atualizacao do estoque com os produtos recebidos.

UPDATE produtos p
SET estoque_atual = (
    SELECT COALESCE(SUM(ic.quantidade), 0)
    FROM itens_compra ic
    INNER JOIN compras c
    ON c.id_compra = ic.id_compra
    WHERE ic.id_produto = p.id_produto
    AND c.status = 'Recebida'
);


-- CENARIO 5: PRIMEIRAS VENDAS
-- Os clientes realizaram suas primeiras compras.

INSERT INTO vendas
(id_cliente, id_funcionario, data_venda,
 valor_total, forma_pagamento) VALUES
(1, 2, '2026-02-01', 180.00, 'Pix'),
(2, 4, '2026-02-02', 150.00, 'Cartao'),
(3, 2, '2026-02-03', 150.00, 'Dinheiro'),
(4, 4, '2026-02-04', 150.00, 'Pix'),
(5, 5, '2026-02-05', 150.00, 'Cartao');

-- Registro dos produtos vendidos.

INSERT INTO itens_venda
(id_venda, id_produto, quantidade,
 preco_unitario, subtotal) VALUES
(1, 1, 2, 30.00, 60.00),
(1, 2, 3, 40.00, 120.00),
(2, 3, 3, 50.00, 150.00),
(3, 4, 5, 30.00, 150.00),
(4, 5, 2, 75.00, 150.00),
(5, 1, 3, 30.00, 90.00),
(5, 4, 2, 30.00, 60.00);


-- CENARIO 6: ATUALIZACAO DO ESTOQUE
-- O sistema desconta os produtos vendidos.

UPDATE produtos p
SET estoque_atual = estoque_atual - (
    SELECT COALESCE(SUM(iv.quantidade), 0)
    FROM itens_venda iv
    INNER JOIN vendas v
    ON v.id_venda = iv.id_venda
    WHERE iv.id_produto = p.id_produto
);


-- =====================================================
-- PARTE 4: AJUSTES APOS A IMPLANTACAO
-- =====================================================

-- REGISTROS TEMPORARIOS PARA SIMULAR CADASTROS INVALIDOS.
-- A base original nao possui tres clientes claramente invalidos.
-- Por isso, sao criados tres registros de teste, sem vendas,
-- que serao identificados e removidos ao final deste script.
INSERT INTO clientes (nome, cpf, telefone, email) VALUES
('TESTE - CADASTRO INVALIDO 01', '000.000.000-01', NULL, NULL),
('TESTE - CADASTRO INVALIDO 02', '000.000.000-02', NULL, NULL),
('TESTE - CADASTRO INVALIDO 03', '000.000.000-03', NULL, NULL);

-- Categoria valida sem produtos: permite identificar categoria sem movimentacao
-- no relatorio LEFT JOIN ... IS NULL do script-dql.sql.
INSERT INTO categorias (nome, descricao)
VALUES ('Acessorios', 'Categoria aguardando cadastro de produtos');

-- ATUALIZACAO DE 8 REGISTROS EM 3 TABELAS.
-- Os valores abaixo representam ajustes operacionais simulados.

-- TABELA produtos: atualizar estoque minimo e localizacao (5 registros).
UPDATE produtos
SET estoque_minimo = 8, localizacao_estoque = 'A-01'
WHERE nome = 'Fone Bluetooth';

UPDATE produtos
SET estoque_minimo = 7, localizacao_estoque = 'A-02'
WHERE nome = 'Teclado Mecanico';

UPDATE produtos
SET estoque_minimo = 10, localizacao_estoque = 'B-01'
WHERE nome = 'Arroz 5kg';

UPDATE produtos
SET estoque_minimo = 8, localizacao_estoque = 'C-01'
WHERE nome = 'Camisa Polo';

UPDATE produtos
SET estoque_minimo = 6, localizacao_estoque = 'D-01'
WHERE nome = 'Detergente';

-- TABELA categorias: detalhar a descricao de 2 categorias.
UPDATE categorias
SET descricao = 'Equipamentos eletronicos, audio e acessorios'
WHERE nome = 'Eletronicos';

UPDATE categorias
SET descricao = 'Perifericos e equipamentos de informatica'
WHERE nome = 'Informatica';

-- TABELA funcionarios: atualizar o cargo de 1 funcionario.
UPDATE funcionarios
SET cargo = 'Gerente de Operacoes'
WHERE cpf = '111.111.111-11';

-- EXCLUSAO DE 3 CADASTROS TEMPORARIOS INVALIDOS.
-- Antes de executar este trecho, confira no script-dql.sql
-- a consulta de registros e a verificacao de dependencias.
-- O filtro usa CPF + nome para evitar apagar outro cliente.
DELETE FROM clientes
WHERE cpf IN (
    '000.000.000-01',
    '000.000.000-02',
    '000.000.000-03'
)
AND nome LIKE 'TESTE - CADASTRO INVALIDO%';
