# 📖 Dicionário de Dados — Origin Farmaceuticals S.A.

Este documento descreve a estrutura física das tabelas do banco de dados relacional da **Origin Farmaceuticals S.A.** em **PostgreSQL**, derivado do Diagrama Entidade-Relacionamento (DER) Conceitual.

---

## 1. `representantes`
Armazena o cadastro da força de vendas responsável pelas negociações comerciais.

| Coluna                | Tipo (PostgreSQL) | Restrições                              | Descrição                                                           |
| :-------------------- | :---------------- | :-------------------------------------- | :------------------------------------------------------------------ |
| `id_representante`    | `SERIAL`          | `PRIMARY KEY`                           | Identificador único do representante comercial.                     |
| `nome_completo`       | `VARCHAR(120)`    | `NOT NULL`                              | Nome completo do representante.                                     |
| `cpf`                 | `CHAR(11)`        | `UNIQUE`, `NOT NULL`                    | CPF do representante (apenas dígitos).                              |
| `regiao_atuacao`      | `VARCHAR(50)`     | `NOT NULL`                              | Região geográfica sob responsabilidade do representante.            |
| `telefone`            | `VARCHAR(20)`     | `NOT NULL`                              | Telefone de contato profissional.                                   |
| `email`               | `VARCHAR(150)`    | `UNIQUE`, `NOT NULL`                    | Endereço de e-mail corporativo.                                     |
| `comissao_percentual` | `NUMERIC(5, 2)`   | `NOT NULL`, `CHECK (BETWEEN 0 AND 100)` | Percentual de comissão aplicado sobre as vendas efetuadas.          |
| `data_contratacao`    | `DATE`            | `NOT NULL`                              | Data de admissão na empresa.                                        |
| `data_nascimento`     | `DATE`            | `NOT NULL`                              | Data de nascimento do representante.                                |
| `ativo`               | `BOOLEAN`         | `NOT NULL`, `DEFAULT TRUE`              | Indica se o representante está ativo (`TRUE`) ou inativo (`FALSE`). |

---

## 2. `clientes`
Cadastro centralizado de clientes corporativos (B2B) e órgãos públicos (B2G).

| Coluna          | Tipo (PostgreSQL) | Restrições                         | Descrição                                                                   |
| :-------------- | :---------------- | :--------------------------------- | :-------------------------------------------------------------------------- |
| `id_cliente`    | `SERIAL`          | `PRIMARY KEY`                      | Identificador único do cliente.                                             |
| `razao_social`  | `VARCHAR(150)`    | `NOT NULL`                         | Nome jurídico oficial da instituição.                                       |
| `nome_fantasia` | `VARCHAR(150)`    | `NULL`                             | Nome comercial do cliente (opcional para órgãos públicos).                  |
| `cnpj`          | `CHAR(14)`        | `UNIQUE`, `NOT NULL`               | CNPJ do cliente (apenas dígitos).                                           |
| `segmento`      | `VARCHAR(10)`     | `NOT NULL`, `CHECK ('B2B', 'B2G')` | Segmento de atuação (privado ou público).                                   |
| `tipo_cliente`  | `VARCHAR(30)`     | `NOT NULL`                         | Classificação do cliente (ex.: Hospital, Clínica, Farmácia, Órgão Público). |
| `data_cadastro` | `DATE`            | `NOT NULL`, `DEFAULT CURRENT_DATE` | Data de registro do cliente na base.                                        |

---

## 3. `contatos_clientes`
Registra os múltiplos pontos de contato (compradores, financeiro, diretoria) associados a cada cliente.

| Coluna              | Tipo (PostgreSQL) | Restrições                              | Descrição                                         |
| :------------------ | :---------------- | :-------------------------------------- | :------------------------------------------------ |
| `id_contato`        | `SERIAL`          | `PRIMARY KEY`                           | Identificador único do contato.                   |
| `id_cliente`        | `INTEGER`         | `NOT NULL`, `FK → clientes(id_cliente)` | Cliente ao qual o contato pertence.               |
| `nome_contato`      | `VARCHAR(120)`    | `NOT NULL`                              | Nome da pessoa de contato.                        |
| `cargo_setor`       | `VARCHAR(60)`     | `NOT NULL`                              | Cargo ou departamento (ex.: Compras, Financeiro). |
| `email`             | `VARCHAR(120)`    | `NOT NULL`                              | E-mail de contato.                                |
| `telefone`          | `VARCHAR(20)`     | `NOT NULL`                              | Telefone ou celular de contato.                   |
| `contato_principal` | `BOOLEAN`         | `NOT NULL`, `DEFAULT FALSE`             | Indica se é o contato prioritário do cliente.     |

---

## 4. `enderecos_clientes`
Armazena os múltiplos endereços (matriz, filiais, centros de distribuição) vinculados a cada cliente.

| Coluna          | Tipo (PostgreSQL) | Restrições                              | Descrição                                                             |
| :-------------- | :---------------- | :-------------------------------------- | :-------------------------------------------------------------------- |
| `id_endereco`   | `SERIAL`          | `PRIMARY KEY`                           | Identificador único do endereço.                                      |
| `id_cliente`    | `INTEGER`         | `NOT NULL`, `FK → clientes(id_cliente)` | Cliente proprietário do endereço.                                     |
| `tipo_endereco` | `VARCHAR(30)`     | `NOT NULL`                              | Classificação do local (ex.: Matriz, Filial, Centro de Distribuição). |
| `logradouro`    | `VARCHAR(150)`    | `NOT NULL`                              | Rua, avenida e número do endereço.                                    |
| `bairro`        | `VARCHAR(80)`     | `NOT NULL`                              | Bairro do endereço.                                                   |
| `cidade`        | `VARCHAR(80)`     | `NOT NULL`                              | Município de entrega.                                                 |
| `uf`            | `CHAR(2)`         | `NOT NULL`                              | Sigla da Unidade Federativa (estado).                                 |
| `cep`           | `CHAR(8)`         | `NOT NULL`                              | Código Postal (apenas dígitos).                                       |

---

## 5. `produtos`
Catálogo estruturado de medicamentos comercializados pela companhia.

| Coluna            | Tipo (PostgreSQL) | Restrições                 | Descrição                                                      |
| :---------------- | :---------------- | :------------------------- | :------------------------------------------------------------- |
| `id_produto`      | `SERIAL`          | `PRIMARY KEY`              | Identificador único do medicamento.                            |
| `registro_anvisa` | `VARCHAR(20)`     | `UNIQUE`, `NOT NULL`       | Número de registro sanitário na ANVISA.                        |
| `nome_produto`    | `VARCHAR(150)`    | `NOT NULL`                 | Nome comercial ou genérico com dosagem.                        |
| `principio_ativo` | `VARCHAR(150)`    | `NOT NULL`                 | Substância ativa do medicamento.                               |
| `categoria`       | `VARCHAR(50)`     | `NOT NULL`                 | Classe terapêutica (ex.: Antibiótico, Analgésico, Oncológico). |
| `apresentacao`    | `VARCHAR(60)`     | `NOT NULL`                 | Formato de embalagem/venda (ex.: Caixa c/ 30 comp.).           |
| `custo_unitario`  | `NUMERIC(10, 2)`  | `NOT NULL`, `CHECK (>= 0)` | Custo unitário de aquisição/produção.                          |
| `preco_unitario`  | `NUMERIC(10, 2)`  | `NOT NULL`, `CHECK (>= 0)` | Preço unitário de tabela atual.                                |

---

## 6. `vendas`
Cabeçalho das operações comerciais realizadas com os clientes.

| Coluna | Tipo (PostgreSQL) | Restrições | Descrição |
| :--- | :--- | :--- | :--- |
| `id_venda` | `SERIAL` | `PRIMARY KEY` | Identificador único da venda. |
| `numero_pedido` | `VARCHAR(30)` | `UNIQUE`, `NOT NULL` | Código interno do pedido ou número de empenho. |
| `id_cliente` | `INTEGER` | `NOT NULL`, `FK → clientes(id_cliente)` | Cliente que realizou a compra. |
| `id_representante` | `INTEGER` | `NOT NULL`, `FK → representantes(id_representante)` | Representante comercial responsável pela venda. |
| `data_venda` | `DATE` | `NOT NULL`, `DEFAULT CURRENT_DATE` | Data da efetivação da venda. |
| `condicao_pagamento_dias` | `SMALLINT` | `NOT NULL`, `CHECK (>= 0)` | Prazo acordado para pagamento em dias (ex.: `0`, `30`, `60`). |
| `valor_total` | `NUMERIC(12, 2)` | `NOT NULL`, `CHECK (>= 0)` | Valor monetário total da venda. |

---

## 7. `itens_venda`
Tabela associativa gerada a partir do relacionamento **N:N** (`Possui`) entre `vendas` e `produtos`. Preserva o preço praticado no momento da venda.

| Coluna | Tipo (PostgreSQL) | Restrições | Descrição |
| :--- | :--- | :--- | :--- |
| `id_venda` | `INTEGER` | `PRIMARY KEY`, `FK → vendas(id_venda)` | Referência à venda. |
| `id_produto` | `INTEGER` | `PRIMARY KEY`, `FK → produtos(id_produto)` | Referência ao produto vendido. |
| `quantidade` | `INTEGER` | `NOT NULL`, `CHECK (> 0)` | Quantidade de unidades vendidas do produto. |
| `preco` | `NUMERIC(10, 2)` | `NOT NULL`, `CHECK (>= 0)` | Preço unitário praticado na data da venda (histórico). |

---

## 8. `titulos_receber`
Controle financeiro e rastreamento do histórico de inadimplência, gerado a partir de cada venda (relação **1:1**).

| Coluna | Tipo (PostgreSQL) | Restrições | Descrição |
| :--- | :--- | :--- | :--- |
| `id_fatura` | `SERIAL` | `PRIMARY KEY` | Identificador único do título/fatura. |
| `id_venda` | `INTEGER` | `UNIQUE`, `NOT NULL`, `FK → vendas(id_venda)` | Venda que originou o título (`UNIQUE` garante a relação 1:1). |
| `data_emissao` | `DATE` | `NOT NULL` | Data de emissão da cobrança. |
| `data_vencimento` | `DATE` | `NOT NULL` | Data limite para pagamento sem atraso. |
| `data_pagamento` | `DATE` | `NULL` | Data efetiva da quitação (`NULL` enquanto estiver em aberto). |
| `status_fatura` | `VARCHAR(20)` | `NOT NULL`, `CHECK ('ABERTA', 'PAGA', 'ATRASADA', 'CANCELADA')` | Status atual da fatura para controle financeiro e cobrança. |
