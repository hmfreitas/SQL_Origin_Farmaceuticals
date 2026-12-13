# 💊 Origin Farmaceuticals S.A. — Modelagem de Banco de Dados e Análise de Negócio (PostgreSQL)
Modelagem de Banco de Dados e Análise de Negócio (PostgreSQL)

## 📌 Contexto do Negócio
A **Origin Farmaceuticals S.A.** é uma empresa do setor farmacêutico que passou por um forte ciclo de expansão comercial. Com o aumento no volume de pedidos e na base de clientes corporativos (hospitais, clínicas e redes de farmácias), os controles anteriores em planilhas e sistemas isolados tornaram-se insuficientes, gerando riscos de inconsistência, retrabalho e falta de visibilidade financeira.

Para sustentar o crescimento com segurança, a diretoria solicitou a **estruturação de um Banco de Dados Relacional em PostgreSQL**, projetado desde a concepção do negócio até a entrega de análises estratégicas para tomada de decisão.

---

## 🎯 Requisitos e Escopo do Projeto
A arquitetura de dados foi desenhada para garantir integridade referencial, escalabilidade e rastreabilidade nas seguintes frentes:

* **Gestão de Clientes (B2B / B2G):** Cadastro centralizado de clientes com suporte a múltiplos **contatos** (compradores, financeiro) e múltiplos **endereços de entrega** (matriz, filiais e centros de distribuição).
* **Força de Vendas:** Controle da carteira de **representantes comerciais** responsáveis pelas negociações e acompanhamento de metas.
* **Catálogo de Produtos:** Registro estruturado de medicamentos.
* **Operação de Vendas:** Histórico completo de pedidos realizados, detalhando itens, quantidades, valores praticados e datas.
* **Risco de Crédito e Inadimplência:** Armazenamento do **histórico de inadimplência** (faturas em atraso, datas de vencimento, quitações e status), permitindo à empresa avaliar o risco de crédito antes de novas vendas e agir preventivamente na cobrança.

---

## 🛠️ Etapas do Projeto
1. **Interpretação de Negócio e Regras:** Levantamento de requisitos e definição das relações entre entidades.
2. **Modelagem de Dados (DER):** Construção do Diagrama Entidade-Relacionamento normalizado.
3. **Criação da Estrutura (DDL):** Scripts em PostgreSQL utilizando `CREATE` e `ALTER` (chaves primárias, estrangeiras, restrições e boas práticas de tipagem).
4. **Carga de Dados (DML):** População da base com dados fictícios coerentes com a operação real.
5. **Inteligência de Negócio (DQL):** Resolução de **10 perguntas estratégicas de negócio** utilizando consultas SQL.
