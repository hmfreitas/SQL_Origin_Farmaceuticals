-- Criação da Tabela representantes

CREATE TABLE representantes ( -- CREATE TABLE É A FUNÇÃO PARA CRIAR TABELA, ANTECEDE O NOME_TABELA()
    id_representante    SERIAL PRIMARY KEY, -- SERIAL É COMO POSTGREE CRIA VARIAVEIS INTEIRAS UNICAS PARA PK
    nome_completo       VARCHAR(120) NOT NULL,
    cpf                 CHAR(11) UNIQUE NOT NULL,
    regiao_atuacao      VARCHAR(50) NOT NULL,
    telefone            VARCHAR(20) NOT NULL,
    email               VARCHAR(150) UNIQUE NOT NULL,
    comissao_percentual NUMERIC(5, 2) NOT NULL CHECK (comissao_percentual BETWEEN 0 AND 100),
    data_contratacao    DATE NOT NULL,
    data_nascimento     DATE NOT NULL,
    ativo               BOOLEAN NOT NULL DEFAULT TRUE -- Para não perder informações de ex-funcionário, caso algum seja demitido iremos inativá-lo invés de excluir
);

--Criação tabela clientes

CREATE TABLE clientes (
    id_cliente      SERIAL PRIMARY KEY,
    razao_social    VARCHAR(150) NOT NULL,
    nome_fantasia   VARCHAR(150),
    cnpj            CHAR(14) UNIQUE NOT NULL,
    segmento        VARCHAR(10) NOT NULL CHECK (segmento IN ('B2B', 'B2G')), -- Vendas para CNPJs Privados ou Governamentais
    tipo_cliente    VARCHAR(30) NOT NULL,
    data_cadastro   DATE NOT NULL DEFAULT CURRENT_DATE -- caso não seja preenchido usará a data de inserção
);

--Criação tabela contatos_clientes

CREATE TABLE contatos_clientes (
    id_contato          SERIAL PRIMARY KEY,
    id_cliente          INTEGER NOT NULL, -- Iremos incluir a informação de chave estrangeira mais para frente do projeto (Com ALTER)
    nome_contato        VARCHAR(120) NOT NULL,
    cargo_setor         VARCHAR(60) NOT NULL,
    email               VARCHAR(120) NOT NULL,
    telefone            VARCHAR(20) NOT NULL,
    contato_principal   BOOLEAN NOT NULL DEFAULT FALSE
);

--Criação tabela enderecos_clientes

CREATE TABLE enderecos_clientes ( -- Neste projeto estamos considerando formatos brasileiros de endereço
    id_endereco     SERIAL PRIMARY KEY, -- Apesar de adotar um formato genérico pode deixar o projeto mais escalonável
    id_cliente      INTEGER NOT NULL, -- Não é objetivo deste projeto.
    tipo_endereco   VARCHAR(30) NOT NULL,
    logradouro      VARCHAR(150) NOT NULL,
    bairro          VARCHAR(80) NOT NULL,
    cidade          VARCHAR(80) NOT NULL,
    uf              CHAR(2) NOT NULL,
    cep             CHAR(8) NOT NULL
);

--Criação tabela produtos

CREATE TABLE produtos (
    id_produto      SERIAL PRIMARY KEY,
    registro_anvisa VARCHAR(20) UNIQUE NOT NULL,
    nome_produto    VARCHAR(150) NOT NULL,
    principio_ativo VARCHAR(150) NOT NULL,
    categoria       VARCHAR(50) NOT NULL,
    apresentacao    VARCHAR(60) NOT NULL,
    custo_unitario  NUMERIC(10, 2) NOT NULL CHECK (custo_unitario >= 0), -- check para que custo não seja negativo ATENÇÃO! No mercado farmaceutico há compras bonificadas de pedido, aonde custo pode ser zero. 
    preco_unitario  NUMERIC(10, 2) NOT NULL CHECK (preco_unitario > 0) -- preco_unitário é apenas o preço de referência, NÃO É O PREÇO efetivo da venda, veremos mais a frente no projeto na tabela itens_venda.
);


--Criação tabela vendas

CREATE TABLE vendas ( --TABELA DE FATOS
    id_venda                SERIAL PRIMARY KEY,
    numero_pedido           VARCHAR(30) UNIQUE NOT NULL, --número de pedido é um código, mais acessível a compreensão humana, assim não limitamos a PK
    id_cliente              INTEGER NOT NULL, -- FK serão definidas por ALTER
    id_representante        INTEGER NOT NULL, -- FK serão definidas por ALTER
    data_venda              DATE NOT NULL DEFAULT CURRENT_DATE,
    condicao_pagamento_dias SMALLINT NOT NULL CHECK (condicao_pagamento_dias >= 0), -- 0 representa pagamentos à vista.
    valor_total             NUMERIC(12, 2) NOT NULL CHECK (valor_total >= 0) -- valor total pode ser 0 no caso de doações.
);

--Criação tabela clientes

CREATE TABLE itens_venda ( --Tabela Associativa: Itens da Venda (N:N entre Vendas e Produtos)
    id_venda    INTEGER NOT NULL, -- FK serão definidas por ALTER
    id_produto  INTEGER NOT NULL, -- FK serão definidas por ALTER
    quantidade  INTEGER NOT NULL CHECK (quantidade > 0),
    preco       NUMERIC(10, 2) NOT NULL CHECK (preco >= 0),-- preco de venda pode ser 0 caso seja doação.
    PRIMARY KEY (id_venda, id_produto) -- Definindo as PK visto que diferente de outras tabelas, não são geradas com SERIAL, visto que são ambas FK
);


--Criação tabela titulos_receber

CREATE TABLE titulos_receber (
    id_fatura       SERIAL PRIMARY KEY,
    id_venda        INTEGER UNIQUE NOT NULL,
    data_emissao    DATE NOT NULL,
    data_vencimento DATE NOT NULL,
    data_pagamento  DATE,
    status_fatura   VARCHAR(20) NOT NULL DEFAULT 'ABERTA'
                    CHECK (status_fatura IN ('ABERTA', 'PAGA', 'ATRASADA', 'CANCELADA'))
); -- LISTA DE STATUS, Aqui optei por padrão deixar a Fatura Aberta, ao inserir adicionaremos um TRIGGER aonde fará checagem a partir da data de pagamento em comparação ao vencimento.


