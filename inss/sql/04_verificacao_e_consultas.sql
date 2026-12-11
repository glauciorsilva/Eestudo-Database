-- =====================================================================
-- 04 - VERIFICAÇÃO DE QUALIDADE E PRIMEIRAS ANÁLISES
-- Rode uma consulta por vez (Ctrl+Enter com o cursor sobre ela)
-- =====================================================================

USE inss_dados;

-- 1) Quantos campos importantes ficaram vazios?
SELECT
  SUM(data_nascimento IS NULL)       AS sem_nascimento,
  SUM(dib IS NULL)                   AS sem_dib,
  SUM(qtd_salarios_minimos IS NULL)  AS sem_valor,
  SUM(cid_codigo IS NULL)            AS sem_cid,
  SUM(dcb IS NULL)                   AS sem_data_cessacao
FROM concedidos;

-- 2) Idades impossíveis: negativa (benefício começou antes de a pessoa nascer),
--    vazia ou acima de 110 anos. Em out/2026 aparecem algumas centenas.
SELECT
  SUM(idade_na_dib < 0)      AS idade_negativa,
  SUM(idade_na_dib IS NULL)  AS idade_vazia,
  SUM(idade_na_dib > 110)    AS acima_de_110
FROM concedidos;

-- 2b) Veja alguns desses casos para entender o problema
SELECT id, especie_nome, data_nascimento, dib, idade_na_dib
FROM concedidos
WHERE idade_na_dib < 0
LIMIT 20;

-- 2c) Marcar os registros suspeitos, sem apagar nada (boa prática)
UPDATE concedidos SET suspeito = 1
WHERE id > 0 AND (idade_na_dib < 0 OR idade_na_dib IS NULL OR idade_na_dib > 110);

-- 3) Concessões por UF
-- ATENÇÃO: a coluna UF é o estado da AGÊNCIA que concedeu, não onde a pessoa mora.
-- O Distrito Federal aparece inflado porque lá fica a "Unidade de Processamento
-- Automático", que concede benefícios do Brasil inteiro.
SELECT uf, COUNT(*) AS concessoes
FROM concedidos
GROUP BY uf
ORDER BY concessoes DESC;

-- 4) As 10 espécies de benefício mais concedidas
SELECT especie_codigo, especie_nome, COUNT(*) AS concessoes
FROM concedidos
GROUP BY especie_codigo, especie_nome
ORDER BY concessoes DESC
LIMIT 10;

-- 5) A pegadinha da UF, na prática: Duque de Caxias (código de município 17017)
--    filtrando pela UF da agência x pelo município onde a pessoa mora
SELECT
  SUM(municipio_codigo = '17017' AND uf = 'RIO DE JANEIRO') AS caxias_pela_uf_da_agencia,
  SUM(municipio_codigo = '17017')                           AS caxias_pela_residencia
FROM concedidos;

-- 5b) Moradores do estado do RJ: municípios com código começando em 17 (top 15)
SELECT municipio_nome, COUNT(*) AS concessoes
FROM concedidos
WHERE municipio_codigo LIKE '17%'
GROUP BY municipio_nome
ORDER BY concessoes DESC
LIMIT 15;

-- 6) Duque de Caxias: espécies, idade média e valor médio (em salários mínimos)
SELECT especie_nome,
       COUNT(*)                            AS concessoes,
       ROUND(AVG(idade_na_dib), 1)         AS idade_media,
       ROUND(AVG(qtd_salarios_minimos), 2) AS media_sm
FROM concedidos
WHERE municipio_codigo = '17017'   -- Duque de Caxias (residência)
  AND suspeito = 0
GROUP BY especie_nome
ORDER BY concessoes DESC;

-- 7) Urbana x rural, por sexo
SELECT clientela, sexo, COUNT(*) AS concessoes
FROM concedidos
GROUP BY clientela, sexo
ORDER BY clientela, sexo;

-- 8) Visão (VIEW) salva no banco: resumo por UF e espécie
CREATE OR REPLACE VIEW vw_resumo_uf_especie AS
SELECT competencia, uf, especie_nome,
       COUNT(*)                            AS concessoes,
       ROUND(AVG(qtd_salarios_minimos), 2) AS media_sm
FROM concedidos
GROUP BY competencia, uf, especie_nome;

SELECT * FROM vw_resumo_uf_especie ORDER BY concessoes DESC LIMIT 20;
