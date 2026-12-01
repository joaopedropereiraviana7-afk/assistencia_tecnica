DROP DATABASE IF EXISTS assistencia_tecnica;
CREATE DATABASE assistencia_tecnica;
USE assistencia_tecnica;

CREATE TABLE clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    cpf_cnpj VARCHAR(20) UNIQUE,
    whatsapp VARCHAR(20) NOT NULL,
    email VARCHAR(100),
    endereco TEXT,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE tecnicos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    especialidade VARCHAR(80),
    telefone VARCHAR(20),
    ativo BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE aparelhos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    marca VARCHAR(50) NOT NULL,
    modelo VARCHAR(100) NOT NULL,
    numero_serie VARCHAR(100),
    cor VARCHAR(30),
    estado_fisico TEXT,
    FOREIGN KEY (cliente_id) REFERENCES clientes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE pecas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(50) UNIQUE,
    nome VARCHAR(120) NOT NULL,
    estoque_atual INT NOT NULL DEFAULT 0,
    estoque_minimo INT DEFAULT 2,
    preco_custo DECIMAL(10, 2) NOT NULL,
    preco_venda DECIMAL(10, 2) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE servicos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    preco_padrao DECIMAL(10, 2) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE ordens_servico (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    aparelho_id INT NOT NULL,
    tecnico_id INT,
    status VARCHAR(30) NOT NULL DEFAULT 'Em análise',
    defeito_relatado TEXT NOT NULL,
    diagnostico TEXT,
    acessorios TEXT,
    senha_desbloqueio VARCHAR(50),
    garantia_dias INT DEFAULT 90,
    valor_total DECIMAL(10, 2) DEFAULT 0.00,
    entrada_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    previsao_entrega DATE,
    entregue_em TIMESTAMP NULL,
    FOREIGN KEY (cliente_id) REFERENCES clientes(id),
    FOREIGN KEY (aparelho_id) REFERENCES aparelhos(id),
    FOREIGN KEY (tecnico_id) REFERENCES tecnicos(id)
) ENGINE=InnoDB;

CREATE TABLE os_pecas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ordem_servico_id INT NOT NULL,
    peca_id INT NOT NULL,
    quantidade INT NOT NULL DEFAULT 1,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (ordem_servico_id) REFERENCES ordens_servico(id) ON DELETE CASCADE,
    FOREIGN KEY (peca_id) REFERENCES pecas(id)
) ENGINE=InnoDB;

CREATE TABLE os_servicos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ordem_servico_id INT NOT NULL,
    servico_id INT NOT NULL,
    preco_cobrado DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (ordem_servico_id) REFERENCES ordens_servico(id) ON DELETE CASCADE,
    FOREIGN KEY (servico_id) REFERENCES servicos(id)
) ENGINE=InnoDB;

CREATE TABLE pagamentos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ordem_servico_id INT NOT NULL,
    forma_pagamento VARCHAR(30) NOT NULL,
    parcelas INT DEFAULT 1,
    valor DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) DEFAULT 'Pago',
    pago_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ordem_servico_id) REFERENCES ordens_servico(id)
) ENGINE=InnoDB;

INSERT INTO clientes (nome, cpf_cnpj, whatsapp, email, endereco) VALUES
('Carlos Eduardo Mendes', '321.654.987-00', '11991234567', 'carlos.mendes@email.com', 'Rua Augusta, 450 - São Paulo, SP'),
('Fernanda Oliveira', '456.789.123-11', '11982345678', 'fernanda.oli@email.com', 'Av. Paulista, 1200 - São Paulo, SP'),
('Roberto Almeida', '789.123.456-22', '11973456789', 'roberto.almeida@email.com', 'Rua Vergueiro, 890 - São Paulo, SP');

INSERT INTO tecnicos (nome, especialidade, telefone, ativo) VALUES
('Marcos Vinícius', 'Smartphones e Apple', '11961112222', TRUE),
('Juliana Costa', 'Notebooks e Placas', '11963334444', TRUE);

INSERT INTO aparelhos (cliente_id, tipo, marca, modelo, numero_serie, cor, estado_fisico) VALUES
(1, 'Celular', 'Apple', 'iPhone 15 Pro', '356938035643809', 'Branco', 'Tela trincada na parte superior e riscos leves na lateral'),
(2, 'Notebook', 'Dell', 'Inspiron 15 3520', 'CN0987654321', 'Prata', 'Tampa inferior sem 2 parafusos e marcas de uso'),
(3, 'Console', 'Sony', 'PlayStation 5', 'S01-998877665', 'Branco', 'Sem avarias externas, lacre intacto');

INSERT INTO pecas (codigo, nome, estoque_atual, estoque_minimo, preco_custo, preco_venda) VALUES
('PEC-001', 'Tela OLED iPhone 15 Pro', 5, 2, 850.00, 1450.00),
('PEC-002', 'SSD NVMe 512GB Kingston', 8, 3, 180.00, 320.00),
('PEC-003', 'Pasta Térmica Thermal Grizzly', 12, 3, 45.00, 90.00);

INSERT INTO servicos (nome, preco_padrao) VALUES
('Troca de Tela Smartphone', 250.00),
('Formatação e Instalação de Sistema', 120.00),
('Limpeza Interna e Troca de Pasta Térmica', 150.00);

INSERT INTO ordens_servico (cliente_id, aparelho_id, tecnico_id, status, defeito_relatado, diagnostico, acessorios, senha_desbloqueio, garantia_dias, valor_total, previsao_entrega, entregue_em) VALUES
(1, 1, 1, 'Concluído', 'Aparelho caiu no chão e a tela não dá imagem', 'Display OLED danificado, placa-mãe sem curtos', 'Capa transparente', '2580', 90, 1700.00, '2026-12-03', '2026-12-01 14:00:00'),
(2, 2, 2, 'Em manutenção', 'Notebook muito lento e travando ao iniciar', 'HD antigo com setores defeituosos, recomendado upgrade para SSD', 'Carregador original', 'dell123', 90, 440.00, '2026-12-04', NULL),
(3, 3, 2, 'Aguardando aprovação', 'Desliga sozinho após 15 minutos de jogo', 'Superaquecimento por acúmulo de poeira e pasta térmica ressecada', 'Cabo de força', NULL, 90, 240.00, '2026-12-05', NULL);

INSERT INTO os_pecas (ordem_servico_id, peca_id, quantidade, preco_unitario) VALUES
(1, 1, 1, 1450.00),
(2, 2, 1, 320.00),
(3, 3, 1, 90.00);

INSERT INTO os_servicos (ordem_servico_id, servico_id, preco_cobrado) VALUES
(1, 1, 250.00),
(2, 2, 120.00),
(3, 3, 150.00);

INSERT INTO pagamentos (ordem_servico_id, forma_pagamento, parcelas, valor, status) VALUES
(1, 'Cartão de Crédito', 3, 1700.00, 'Pago'),
(2, 'PIX', 1, 440.00, 'Pago');aparelhos