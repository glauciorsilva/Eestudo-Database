-- =====================================================================
-- 03 - TRATAMENTO: da tabela bruta (texto) para a tabela tratada
-- =====================================================================

USE inss_dados;

-- Para poder reexecutar sem duplicar: apaga da tabela tratada só o(s) mês(es)
-- que está(ão) na tabela bruta agora. Outros meses já carregados ficam intactos.
DELETE FROM concedidos
WHERE id > 0
  AND competencia IN (SELECT DISTINCT TRIM(competencia) FROM stg_concedidos);

INSERT INTO concedidos (
  competencia, aps_codigo, aps_nome, especie_codigo, especie_nome,
  cid_codigo, cid_nome, despacho_codigo, despacho_nome,
  data_nascimento, idade_na_dib, sexo, clientela,
  municipio_codigo, municipio_nome, uf, vinculo_dependente, forma_filiacao,
  qtd_salarios_minimos, ramo_atividade, dcb, ddb, dib,
  pais_acordo, classificador_pa, cnae, grau_instrucao, anos_contribuicao
)
SELECT
  TRIM(competencia),
  TRIM(aps_codigo),
  -- "04022070 - AGÊNCIA ... ITABERABA"  ->  "AGÊNCIA ... ITABERABA"
  TRIM(SUBSTRING(aps_codigo_nome, LOCATE(' - ', aps_codigo_nome) + 3)),
  TRIM(especie_codigo),
  TRIM(especie_nome),
  -- 000000 / ZERADO significam "sem CID" -> NULL (vazio de verdade)
  NULLIF(TRIM(cid_codigo), '000000'),
  NULLIF(TRIM(cid_nome), 'ZERADO'),
  TRIM(despacho_codigo),
  TRIM(despacho_nome),
  -- datas: texto dd/mm/aaaa -> DATE
  STR_TO_DATE(NULLIF(TRIM(data_nascimento), ''), '%d/%m/%Y'),
  TIMESTAMPDIFF(YEAR,
    STR_TO_DATE(NULLIF(TRIM(data_nascimento), ''), '%d/%m/%Y'),
    STR_TO_DATE(NULLIF(TRIM(dib), ''), '%d/%m/%Y')),
  TRIM(sexo),
  TRIM(clientela),
  -- "15041 - CARUARU" -> código "15041" e nome "CARUARU"
  TRIM(SUBSTRING_INDEX(municipio_codigo_nome, ' - ', 1)),
  TRIM(SUBSTRING(municipio_codigo_nome, LOCATE(' - ', municipio_codigo_nome) + 3)),
  TRIM(uf),
  TRIM(vinculo_dependente),
  TRIM(forma_filiacao),
  -- "2,697" (padrão brasileiro) -> 2.697 (padrão do banco)
  CAST(REPLACE(REPLACE(NULLIF(TRIM(qtd_salarios_minimos), ''), '.', ''), ',', '.') AS DECIMAL(10,3)),
  TRIM(ramo_atividade),
  STR_TO_DATE(NULLIF(TRIM(dcb), ''), '%d/%m/%Y'),
  STR_TO_DATE(NULLIF(TRIM(ddb), ''), '%d/%m/%Y'),
  STR_TO_DATE(NULLIF(TRIM(dib), ''), '%d/%m/%Y'),
  TRIM(pais_acordo),
  TRIM(classificador_pa),
  TRIM(cnae),
  TRIM(grau_instrucao),
  CAST(NULLIF(TRIM(anos_contribuicao), '') AS UNSIGNED)
FROM stg_concedidos
-- descarta as linhas de rodapé (só entram linhas com competência AAAAMM)
WHERE competencia REGEXP '^[0-9]{6}$';

-- Conferência: o número tem de ser igual ao da tabela bruta
-- Em outubro/2026: 749315 brutas, 749312 tratadas (3 de rodapé descartadas)
SELECT
  (SELECT COUNT(*) FROM stg_concedidos) AS linhas_brutas,
  (SELECT COUNT(*) FROM concedidos
    WHERE competencia IN (SELECT TRIM(competencia) FROM stg_concedidos)) AS linhas_tratadas;
