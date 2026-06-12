 CRIAÇÃO DAS TABELAS ESTRUTURAIS (DADOS BRUTOS)
-- ====================================================================
CREATE TABLE lojas (
    id SERIAL PRIMARY KEY,
    nome_loja VARCHAR(100) NOT NULL,
    cnpj VARCHAR(20) NOT NULL
);

CREATE TABLE vendas (
    id SERIAL PRIMARY KEY,
    loja_id INT REFERENCES lojas(id) ON DELETE CASCADE,
    data_venda TIMESTAMP NOT NULL,
    valor_bruto NUMERIC(10, 2) NOT NULL,
    desconto NUMERIC(10, 2) DEFAULT 0.00
);



INSERT INTO lojas (nome_loja, cnpj) VALUES 
('  loja CENTRO - rio de janeiro   ', '12.345.678/0001-99'),
('LOJA COPACABANA LITORAL   ', '987654321000188'),
('   barra da tijuca - FRANQUIA', '11222333000144'),
('botafogo_shopping_master', '22.333.444/0001-55'),
('  TIJUCA praca saens pena  ', '33444555000166'),
('LoJa MeIeR dIaAs CrUz', '44.555.666/0001-77'),
('   NITEROI ICARAI MASTER  ', '55666777000188'),
('madureira_polo_grup', '66.777.888/0001-99'),
('  CAMPO GRANDE WEST  ', '77888999000100'),
(' fraldinha_leblon_gourmet ', '88.999.000/0001-11');


INSERT INTO vendas (loja_id, data_venda, valor_bruto, desconto) VALUES 
-- Histórico de Meses Passados (Abril e Maio)
(4, '2026-04-10 10:15:00', 1500.00, 50.00),    
(4, '2026-04-18 16:45:00', -2300.50, 0.00),   
(1, '2026-05-02 11:30:00', 4100.00, 4500.00), 
(9, '2026-05-15 14:20:00', 950.00, 50.00),     
(1, '2026-05-28 19:10:00', -1250.80, 25.80),  

-- Movimentações de HOJE
(4, CURRENT_DATE + TIME '09:15:00', 350.00, 0.00),    -
(2, CURRENT_DATE + TIME '11:45:00', 1950.00, 150.00),   
(4, CURRENT_DATE + TIME '14:30:00', 850.00, 20.00),    
(1, CURRENT_DATE + TIME '16:00:00', -500.00, 10.00),  
(2, CURRENT_DATE + TIME '17:22:00', 3100.00, 300.00);

CREATE OR REPLACE VIEW vw_geral_vendas_tratadas AS
WITH lojas_tratadas AS (
    SELECT
        id,
        nome_loja AS nome_antigo,
        INITCAP(TRIM(nome_loja)) AS nome_tratado,
        cnpj AS cnpj_antigo,
        CASE 
            WHEN cnpj IS NULL OR REGEXP_REPLACE(cnpj, '\D', '', 'g') = '' THEN 'cnpj não informado'
            ELSE REGEXP_REPLACE(
                LPAD(REGEXP_REPLACE(cnpj, '\D', '', 'g'), 14, '0'),
                '^(\d{2})(\d{3})(\d{3})(\d{4})(\d{2})$',
                '\1.\2.\3/\4-\5'
            )
        END AS cnpj_tratado
    FROM lojas
),
vendas_tratadas AS (
    SELECT 
        id AS venda_id,
        loja_id,
        data_venda, 
        valor_bruto AS valor_bruto_antigo,
        desconto AS desconto_antigo,
        CASE 
            WHEN valor_bruto < 0 THEN valor_bruto * -1
            ELSE valor_bruto
        END AS valor_bruto_tratado,
        CASE 
            WHEN desconto > ABS(valor_bruto) THEN 0.00
            ELSE desconto
        END AS desconto_tratado
    FROM vendas 
)
SELECT 
    lt.id AS loja_id,
    lt.nome_tratado,
    lt.cnpj_tratado,
    vt.venda_id,
    vt.data_venda,
    vt.valor_bruto_antigo,
    vt.valor_bruto_tratado,
    vt.desconto_antigo,
    vt.desconto_tratado,
    (vt.valor_bruto_tratado - vt.desconto_tratado) AS faturamento_liquido
FROM lojas_tratadas AS lt
INNER JOIN vendas_tratadas AS vt ON vt.loja_id = lt.id;


CREATE OR REPLACE VIEW vw_relatorio_diario AS
SELECT 
    loja_id,
    nome_tratado AS loja_nome,
    COUNT(venda_id) AS total_vendas_hoje,
    SUM(faturamento_liquido) AS faturamento_total_hoje
FROM vw_geral_vendas_tratadas
WHERE data_venda::DATE = CURRENT_DATE
GROUP BY loja_id, nome_tratado;


CREATE OR REPLACE VIEW vw_relatorio_mensal AS
SELECT 
    loja_id,
    nome_tratado AS loja_nome,
    TO_CHAR(data_venda, 'YYYY-MM') AS ano_mes,
    COUNT(venda_id) AS total_vendas_mes,
    SUM(faturamento_liquido) AS faturamento_total_mes
FROM vw_geral_vendas_tratadas
GROUP BY loja_id, nome_tratado, TO_CHAR(data_venda, 'YYYY-MM')
ORDER BY ano_mes DESC, faturamento_total_mes DESC;