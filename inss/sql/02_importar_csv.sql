-- =====================================================================
-- 02 - IMPORTAR O CSV PARA A TABELA BRUTA
-- Antes: troque o caminho do arquivo na linha LOAD DATA (use barras /)
-- =====================================================================

USE inss_dados;

-- Libera a importação de arquivos locais (precisa ser feito com o usuário root).
SET GLOBAL local_infile = 1;

-- Esvazia a tabela bruta (para poder repetir a importação sem duplicar)
TRUNCATE TABLE stg_concedidos;

LOAD DATA LOCAL INFILE 'E:/AREA DE TRABALHO/ESTUDO EM BANCO DE DADOS/inss/dados_brutos/concedidos_2026_10.csv'
INTO TABLE stg_concedidos
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 2 LINES;   -- pula a linha de título e a linha de cabeçalho

-- Conferência: outubro/2026 mostra 749315
-- (749312 benefícios + 3 linhas de rodapé que o INSS coloca no fim da planilha)
SELECT COUNT(*) AS linhas_importadas FROM stg_concedidos;

-- Veja o "lixo" do rodapé: linhas cuja competência não é AAAAMM
SELECT competencia, aps_codigo, aps_codigo_nome
FROM stg_concedidos
WHERE competencia NOT REGEXP '^[0-9]{6}$' OR competencia IS NULL;

-- Olhe as 10 primeiras linhas para ver se as colunas "caíram" no lugar certo
SELECT * FROM stg_concedidos LIMIT 10;
