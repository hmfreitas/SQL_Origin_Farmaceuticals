-- Desafios de Negócio em SQL — Origin Farmaceuticals S.A

-- Este roteiro reúne 10 perguntas práticas de negócio baseadas no banco relacional da Origin Farmaceuticals S.A.
-- As demandas simulam pedidos reais de gerentes e diretores da empresa.

-- --------------------------------------------------------------------------------------------------

-- Bloco 1 — Pedidos com prazo de pagamento estendido

--"Precisamos acompanhar mais de perto o nosso capital de giro. Levante todos os pedidos fechados nos últimos 90 dias que 
-- tiveram condição de pagamento superior a 60 dias, trazendo o número do pedido, a data da venda e o valor total, ordenados 
-- do maior valor para o menor." 

-- Solicitante: Gerência Financeira
-- Objetivo de negócio: Monitorar vendas recentes que pressionam o fluxo de caixa por terem prazo longo de recebimento.

-- Como base iremos assumir que o dia da solicitação é o dia da venda mais recente: '2026-12-08'

SELECT MAX(data_venda) FROM vendas; -- Query de consulta da última venda registrada

SELECT numero_pedido, data_venda, valor_total
FROM vendas
WHERE data_venda >= '2026-09-09'
  AND condicao_pagamento_dias > 60
ORDER BY valor_total DESC;
-------------------------------------------------------------------------------------------------------------------------------------

-- Bloco 2 — Movimentação recente dos representantes ativos

--"Estou montando a pauta da reunião semanal com o time de vendas. Preciso da relação de todos os pedidos realizados no último 
-- trimestre por representantes que continuam ativos na empresa, mostrando o nome do representante, a região de atuação, o número 
-- do pedido e o valor da venda."


-- Solicitante: Gerência Comercial
-- Objetivo de negócio:  Auditar as vendas recentes apenas da força de vendas ativa, evitando distorções por vendedores desligados.

SELECT
    representantes.nome_completo AS nome_representante,
    representantes.regiao_atuacao,
    vendas.numero_pedido,
    vendas.valor_total AS valor_venda
FROM vendas
INNER JOIN representantes ON vendas.id_representante = representantes.id_representante
WHERE vendas.data_venda >= '2026-09-09'
  AND representantes.ativo = 'true'
ORDER BY vendas.valor_total DESC;

--------------------------------------------------------------------------------------------------------------------------------------
-- Bloco 3 — Desempenho comparativo entre canais B2B e B2G

--"Quero entender o peso de cada canal na nossa receita deste ano. Para os segmentos B2B e B2G, qual foi o faturamento total, o ticket médio 
-- por pedido e o valor do maior pedido fechado em cada segmento?"

-- Solicitante: Diretoria Comercial
-- Objetivo de negócio:  Comparar o volume financeiro e o perfil de compra entre clientes privados (B2B) e governamentais (B2G).

SELECT 
	clientes.segmento,
	SUM(vendas.valor_total) AS faturamento_total,
	ROUND(AVG(vendas.valor_total), 2) AS ticket_medio,
	MAX(vendas.valor_total) AS maior_pedido
FROM vendas
JOIN clientes
ON vendas.id_cliente = clientes.id_cliente
WHERE vendas.data_venda BETWEEN '2026-01-01' AND '2026-12-31'
GROUP BY clientes.segmento

------------------------------------------------------------------------------------------------------------------------------------------
-- Bloco 4 — Clientes VIP para ação de relacionamento

--"Preciso de uma lista de clientes que gastaram mais de R$ 150.000,00 conosco neste ano, junto com o contato principal de cada um 
-- (nome do contato, cargo/setor e e-mail), para enviarmos uma mensagem agradecendo a parceria.

-- Solicitante: Gerência de Relacionamento
-- Objetivo de negócio: Reconhecer contas estratégicas de alto faturamento e direcionar a comunicação para o decisor correto.

SELECT 
	razao_social AS cliente,
	SUM(valor_total) AS faturamento_total_2026,
	contatos_clientes.nome_contato AS contato_principal,
    contatos_clientes.cargo_setor,
    contatos_clientes.email
FROM vendas
INNER JOIN clientes
ON vendas.id_cliente = clientes.id_cliente
INNER JOIN contatos_clientes 
ON clientes.id_cliente = contatos_clientes.id_cliente
WHERE data_venda BETWEEN '2026-01-01' AND '2026-12-31' AND contatos_clientes.contato_principal = 'true'
GROUP BY razao_social, contatos_clientes.nome_contato, contatos_clientes.cargo_setor, contatos_clientes.email
HAVING SUM(valor_total) > 150000.00
ORDER BY faturamento_total_2026 DESC;


------------------------------------------------------------------------------------------------------------------------------------------
-- Bloco 5 — Medicamentos de alto giro e alto ticket

--"Quais produtos do nosso catálogo tiveram pelo menos 500 unidades vendidas no acumulado e geraram uma receita média por pedido
-- superior a R$ 5.000,00? Quero ver o nome do medicamento, a categoria terapêutica e a margem unitária de tabela (preço unitário
-- menos custo unitário)."

-- Solicitante: Gestão de Produtos e Portfólio
-- Objetivo de negócio: Identificar os medicamentos âncora do catálogo que combinam volume expressivo e bom retorno por transação.

SELECT
    nome_produto AS medicamento,
    categoria,
    SUM(itens_venda.quantidade) AS total_unidades_vendidas,
    ROUND(AVG(itens_venda.quantidade * itens_venda.preco), 2) AS receita_media_pedido,
    ROUND(preco_unitario - custo_unitario, 2) AS Lucro_Bruto_p_Caixa
FROM itens_venda 
JOIN produtos ON itens_venda.id_produto = produtos.id_produto
GROUP BY produtos.id_produto, produtos.nome_produto, produtos.categoria, produtos.preco_unitario, produtos.custo_unitario
HAVING SUM(itens_venda.quantidade) >= 500
   AND AVG(itens_venda.quantidade * itens_venda.preco) > 5000.00
ORDER BY total_unidades_vendidas DESC;

------------------------------------------------------------------------------------------------------------------------------------
-- Bloco 6 — Clientes cadastrados sem histórico de compras

--"Temos hospitais, clínicas e farmácias cadastrados no sistema que ainda não compraram nada com a gente. Me passe a lista completa 
--dos clientes sem nenhuma venda registrada, informando razão social, segmento, tipo de cliente e data de cadastro, para o time 
--comercial montar uma campanha de ativação."

-- Solicitante: Gerência de Expansão / Pós-Venda
-- Objetivo de negócio: Converter contas já prospectadas e cadastradas que permanecem inativas comercialmente.

SELECT
	razao_social,
	segmento,
	tipo_cliente,
	data_cadastro
FROM clientes
LEFT JOIN vendas ON clientes.id_cliente = vendas.id_cliente
WHERE vendas.id_venda IS NULL
ORDER BY clientes.data_cadastro ASC

------------------------------------------------------------------------------------------------------------------------------------
-- Bloco 7 — Produtividade completa da força de vendas

--"Quero um painel justo de produtividade de todos os nossos representantes ativos, inclusive de quem ainda não fechou pedido. 
--Liste cada representante com a quantidade de pedidos realizados, o valor total vendido, o maior pedido individual e a 
--comissão total estimada sobre as vendas, garantindo que quem não vendeu apareça com valores zerados."

-- Solicitante: Gerência Comercial
-- Objetivo de negócio:  Avaliar a distribuição de resultados da equipe sem ocultar representantes que estão sem faturamento.

SELECT
	razao_social,
	segmento,
	tipo_cliente,
	data_cadastro
FROM clientes
LEFT JOIN vendas ON clientes.id_cliente = vendas.id_cliente
WHERE vendas.id_venda IS NULL
ORDER BY clientes.data_cadastro ASC

------------------------------------------------------------------------------------------------------------------------------------
-- Bloco 8 — Risco de crédito concentrado em inadimplentes

-- "Estou preocupado com clientes que concentram inadimplência relevante frente ao próprio histórico de compras. 
-- Liste os clientes que possuem faturas com status 'ATRASADA' cujo valor total em atraso ultrapassa 20% do valor 
-- total que esse cliente já comprou conosco, trazendo o contato financeiro (ou principal) para acionamento imediato."

-- Solicitante: Gerência de Crédito e Risco
-- Objetivo de negócio: Priorizar a cobrança não apenas pelo valor absoluto devido, mas pela exposição proporcional do cliente.

WITH TotalComprado AS (
    SELECT
        id_cliente,
        SUM(valor_total) AS total_comprado
    FROM vendas
    GROUP BY id_cliente
),
TotalAtrasado AS (
    SELECT
        vendas.id_cliente,
        SUM(vendas.valor_total) AS total_atrasado
    FROM titulos_receber 
    JOIN vendas ON titulos_receber.id_venda = vendas.id_venda
    WHERE titulos_receber.status_fatura = 'ATRASADA'
    GROUP BY vendas.id_cliente
)
SELECT
    razao_social AS cliente,
    ROUND(tc.total_comprado, 2) AS total_comprado,
    ROUND(ta.total_atrasado, 2) AS valor_em_atraso,
    ROUND((ta.total_atrasado / tc.total_comprado) * 100, 2) AS percentual_inadimplencia,
    cc.nome_contato,
    cc.cargo_setor,
    cc.email
FROM clientes c
JOIN TotalComprado tc ON c.id_cliente = tc.id_cliente
JOIN TotalAtrasado ta ON c.id_cliente = ta.id_cliente
LEFT JOIN contatos_clientes cc ON c.id_cliente = cc.id_cliente
    AND cc.contato_principal = 'true'
WHERE ta.total_atrasado > (0.20 * tc.total_comprado)
ORDER BY percentual_inadimplencia DESC, valor_em_atraso DESC;
-------------------------------------------------------------------------------------------------------------------------------------------
-- Bloco 9 — Estados acima da média nacional de faturamento

-- ""Quais estados (UF) de entrega estão puxando o nosso resultado para cima? Calcule o faturamento total e o ticket médio por UF, 
-- compare com a média nacional de faturamento entre os estados e liste apenas os estados que superam essa média — garantindo que 
-- estados com clientes cadastrados sem compras também entrem corretamente na base de cálculo."

-- Solicitante: Diretoria Executiva
-- Objetivo de negócio: Direcionar investimentos logísticos (como centros de distribuição) e metas regionais para praças com desempenho acima da média.

WITH FaturamentoPorUF AS (
    SELECT
        ec.uf,
        COALESCE(SUM(v.valor_total), 0) AS faturamento_total,
        COALESCE(AVG(v.valor_total), 0) AS ticket_medio
    FROM enderecos_clientes ec
    INNER JOIN clientes c ON ec.id_cliente = c.id_cliente
    LEFT JOIN vendas v ON c.id_cliente = v.id_cliente
    GROUP BY ec.uf
),
MediaNacional AS (
    SELECT
        AVG(faturamento_total) AS media_nacional
    FROM FaturamentoPorUF
)
SELECT
    f.uf,
    ROUND(f.faturamento_total, 2) AS faturamento_total,
    ROUND(media_nacional, 2) AS media_faturamento_nacional,
    ROUND(f.ticket_medio, 2) AS ticket_medio
FROM FaturamentoPorUF f
CROSS JOIN MediaNacional mn
WHERE f.faturamento_total > mn.media_nacional
ORDER BY f.faturamento_total DESC;
---------------------------------------------------------------------------------------------------------------------------------------------
-- Bloco 10 — Estados acima da média nacional de faturamento

-- "Para o nosso planejamento anual, preciso de uma visão consolidada por categoria de produto: faturamento realizado, margem bruta 
-- efetiva (preço praticado no item menos custo unitário do produto), número de clientes distintos atendidos, maior valor movimentado 
-- em um único item de pedido e qual percentual do faturamento daquela categoria está vinculado a vendas com títulos ainda em 'ABERTA' 
-- ou 'ATRASADA'. Traga apenas categorias que já faturaram mais de R$ 50.000,00."

-- Solicitante: Comitê Executivo (CEO / CFO / Diretoria Comercial)
-- Objetivo de negócio: Cruzar rentabilidade comercial com risco de recebimento por linha de produto antes de definir o orçamento do próximo ciclo.

WITH BaseDados AS (
    SELECT
        p.categoria,
        v.id_cliente,
        (iv.quantidade * iv.preco) AS faturamento_item,
        (iv.quantidade * (iv.preco - p.custo_unitario)) AS margem_bruta_item,
        tr.status_fatura
    FROM itens_venda iv
    JOIN produtos p ON iv.id_produto = p.id_produto
    JOIN vendas v ON iv.id_venda = v.id_venda
    LEFT JOIN titulos_receber tr ON v.id_venda = tr.id_venda
)
SELECT
    categoria,
    ROUND(SUM(faturamento_item), 2) AS faturamento_realizado,
    ROUND(SUM(margem_bruta_item), 2) AS margem_bruta_efetiva,
    COUNT(DISTINCT id_cliente) AS clientes_distintos,
    ROUND(MAX(faturamento_item), 2) AS maior_valor_item,
    ROUND((SUM(CASE WHEN status_fatura IN ('ABERTA', 'ATRASADA')
                    THEN faturamento_item
                    ELSE 0 END) / SUM(faturamento_item)) * 100, 2) AS percentual_exposicao_financeira
FROM BaseDados
GROUP BY categoria
HAVING SUM(faturamento_item) > 50000.00
ORDER BY faturamento_realizado DESC;












