-- Script: 02_ddl_alter.sql
-- Descrição: Adição de Chaves Estrangeiras (FKs), constraints de integridade
-- e Trigger de atualização automática de status em titulos_receber

-- 1. Chaves Estrangeiras: contatos_clientes
ALTER TABLE contatos_clientes
    ADD CONSTRAINT fk_contatos_cliente
    FOREIGN KEY (id_cliente)
    REFERENCES clientes (id_cliente)
    ON DELETE CASCADE;

-- 2. Chaves Estrangeiras: enderecos_clientes
ALTER TABLE enderecos_clientes
    ADD CONSTRAINT fk_enderecos_cliente
    FOREIGN KEY (id_cliente)
    REFERENCES clientes (id_cliente)
    ON DELETE CASCADE;

-- 3. Chaves Estrangeiras: vendas
ALTER TABLE vendas
    ADD CONSTRAINT fk_vendas_cliente
    FOREIGN KEY (id_cliente)
    REFERENCES clientes (id_cliente)
    ON DELETE RESTRICT;

ALTER TABLE vendas
    ADD CONSTRAINT fk_vendas_representante
    FOREIGN KEY (id_representante)
    REFERENCES representantes (id_representante)
    ON DELETE RESTRICT;

-- 4. Chaves Estrangeiras: itens_venda
ALTER TABLE itens_venda
    ADD CONSTRAINT fk_itens_venda_venda
    FOREIGN KEY (id_venda)
    REFERENCES vendas (id_venda)
    ON DELETE CASCADE;

ALTER TABLE itens_venda
    ADD CONSTRAINT fk_itens_venda_produto
    FOREIGN KEY (id_produto)
    REFERENCES produtos (id_produto)
    ON DELETE RESTRICT;

-- 5. Chave Estrangeira e Regra de Data: titulos_receber
ALTER TABLE titulos_receber
    ADD CONSTRAINT fk_titulos_venda
    FOREIGN KEY (id_venda)
    REFERENCES vendas (id_venda)
    ON DELETE RESTRICT;

ALTER TABLE titulos_receber
    ADD CONSTRAINT chk_titulos_vencimento_emissao
    CHECK (data_vencimento >= data_emissao);

-- TRIGGER: Atualização automática de status_fatura em titulos_receber


CREATE OR REPLACE FUNCTION fn_atualizar_status_fatura()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status_fatura <> 'CANCELADA' THEN
        IF NEW.data_pagamento IS NOT NULL THEN
            NEW.status_fatura := 'PAGA';
        ELSIF NEW.data_vencimento < CURRENT_DATE THEN
            NEW.status_fatura := 'ATRASADA';
        ELSE
            NEW.status_fatura := 'ABERTA';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_atualizar_status_fatura
BEFORE INSERT OR UPDATE ON titulos_receber
FOR EACH ROW
EXECUTE FUNCTION fn_atualizar_status_fatura();
