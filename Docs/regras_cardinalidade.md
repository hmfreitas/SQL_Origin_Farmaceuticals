# 📐 Regras de Negócio e Cardinalidades — Origin Farmaceuticals S.A.

Este documento detalha as regras de negócio que orientaram a modelagem conceitual e lógica do banco de dados da **Origin Farmaceuticals S.A.**, bem como as cardinalidades entre entidades e as decisões arquiteturais adotadas para garantir integridade e escalabilidade em **PostgreSQL**.

---

## 🔗 Mapa de Relacionamentos e Cardinalidades

| Entidade A | Verbo | Entidade B | Cardinalidade | Implementação no Modelo Lógico |
| :--- | :---: | :--- | :---: | :--- |
| **`clientes`** | `pertence` | **`vendas`** | **1:N** (`1,1` ↔ `0,N`) | FK `id_cliente` em `vendas` |
| **`clientes`** | `possui` | **`contatos_clientes`** | **1:N** (`1,1` ↔ `1,N`) | FK `id_cliente` em `contatos_clientes` |
| **`clientes`** | `possui` | **`enderecos_clientes`** | **1:N** (`1,1` ↔ `1,N`) | FK `id_cliente` em `enderecos_clientes` |
| **`representantes`** | `efetua` | **`vendas`** | **1:N** (`1,1` ↔ `0,N`) | FK `id_representante` em `vendas` |
| **`vendas`** | `possui` | **`produtos`** | **N:N** (`0,N` ↔ `1,N`) | Tabela associativa `itens_venda` |
| **`vendas`** | `gera` | **`titulos_receber`** | **1:1** (`1,1` ↔ `1,1`) | FK `id_venda` com restrição `UNIQUE` em `titulos_receber` |

---

## 📋 Detalhamento das Cardinalidades

### 1. `clientes` ↔ `vendas` (1:N)
* **Regra:** Um cliente cadastrado pode ainda não ter realizado nenhuma compra ou ter realizado diversas compras ao longo do tempo (**0,N**). Por outro lado, toda venda registrada precisa estar vinculada obrigatoriamente a um único cliente (**1,1**).

### 2. `clientes` ↔ `contatos_clientes` (1:N)
* **Regra:** Todo cliente corporativo ou órgão público deve possuir obrigatoriamente ao menos um ponto de contato cadastrado (ex.: setor de compras ou financeiro), podendo manter vários (**1,N**). Cada registro de contato pertence exclusivamente a um único cliente (**1,1**).

### 3. `clientes` ↔ `enderecos_clientes` (1:N)
* **Regra:** Todo cliente deve ter obrigatoriamente ao menos um endereço registrado, com suporte a múltiplos locais como matriz, filiais e centros de distribuição (**1,N**). Cada endereço pertence a apenas um cliente (**1,1**), mesmo que ainda seja o mesmo Galpão compartilhado por mais clientes, eles recebem IDs diferentes e são tratados como únicos, visto que a administração, regras, horários podem ser diferentes.

### 4. `representantes` ↔ `vendas` (1:N)
* **Regra:** Um representante comercial pode ainda não ter fechado vendas (ex.: recém-contratado) ou ter efetuado inúmeras vendas (**0,N**). Toda venda é atribuída obrigatoriamente a um único representante responsável pela negociação e comissão (**1,1**).

### 5. `vendas` ↔ `produtos` (N:N → `itens_venda`)
* **Regra:** Uma venda deve conter obrigatoriamente ao menos um medicamento, podendo incluir vários itens diferentes no mesmo pedido (**1,N**). Um produto do catálogo pode nunca ter sido vendido ou constar em diversas vendas (**0,N**).
* **Resolução Lógica:** O relacionamento muitos-para-muitos origina a tabela associativa **`itens_venda`**, com chave primária composta (`id_venda`, `id_produto`), armazenando os atributos próprios da relação (`quantidade` e `preco`).

### 6. `vendas` ↔ `titulos_receber` (1:1)
* **Regra:** Cada venda concluída gera obrigatoriamente um único título financeiro a receber (**1,1**), e cada título está vinculado exclusivamente a uma única venda (**1,1**).

---

## 🧠 Decisões Arquiteturais e Regras de Negócio

* **Controle de Inadimplência Orientado a Datas (Sem Perda de Histórico):**
  Em vez de criar uma tabela isolada de inadimplência ou depender apenas de um campo booleano (`pago`), o rastreamento é feito na tabela **`titulos_receber`** por meio das colunas `data_vencimento`, `data_pagamento` e `status_fatura`. Isso permite identificar tanto a **inadimplência ativa** (`data_pagamento IS NULL AND data_vencimento < CURRENT_DATE`) quanto o **histórico de atrasos já quitados** (`data_pagamento > data_vencimento`), além de calcular com precisão os dias de atraso.
* **Eliminação de Redundância Financeira (3FN):**
  Como o escopo do projeto define títulos em parcela única (relação **1:1** com `vendas`) e não contempla cálculo dinâmico de juros/multas, o valor monetário é mantido exclusivamente em `vendas.valor_total`, evitando duplicidade de dados em `titulos_receber`.
* **Preservação do Preço Histórico:**
  A tabela `produtos` armazena o `preco_unitario` vigente de tabela, enquanto `itens_venda` grava o `preco` efetivamente praticado na data do pedido. Assim, reajustes futuros no catálogo não distorcem o faturamento histórico.
* **Segmentação B2B e B2G:**
  A tabela `clientes` distingue operações privadas (`B2B`) e públicas (`B2G`), viabilizando análises comparativas de prazo de pagamento, ticket médio e perfil de inadimplência entre os dois mercados.
* **Integridade Histórica da Força de Vendas:**
  Representantes que deixam a empresa não são excluídos fisicamente do banco; o controle é feito via flag lógica (`ativo = FALSE`), preservando a integridade referencial de todas as vendas passadas.
