-- =====================================================================
-- 01 - CRIAR O BANCO E AS TABELAS
-- Projeto: Benefícios concedidos INSS (dados abertos) no MySQL
-- Rode este arquivo UMA vez, no MySQL Workbench (raio ⚡ = executar tudo)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS inss_dados
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

USE inss_dados;

-- ---------------------------------------------------------------------
-- Tabela "bruta" (staging): recebe o CSV exatamente como veio.
-- Tudo é texto, para nenhuma linha ser recusada na importação.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS stg_concedidos;
CREATE TABLE stg_concedidos (
  aps_codigo              VARCHAR(20),
  aps_codigo_nome         VARCHAR(255),
  competencia             VARCHAR(10),
  especie_codigo          VARCHAR(10),
  especie_nome            VARCHAR(255),
  cid_codigo              VARCHAR(20),
  cid_nome                VARCHAR(255),
  despacho_codigo         VARCHAR(10),
  despacho_nome           VARCHAR(255),
  data_nascimento         VARCHAR(20),
  sexo                    VARCHAR(30),
  clientela               VARCHAR(30),
  municipio_codigo_nome   VARCHAR(255),
  vinculo_dependente      VARCHAR(100),
  forma_filiacao          VARCHAR(100),
  uf                      VARCHAR(60),
  qtd_salarios_minimos    VARCHAR(30),
  ramo_atividade          VARCHAR(100),
  dcb                     VARCHAR(20),
  ddb                     VARCHAR(20),
  dib                     VARCHAR(20),
  pais_acordo             VARCHAR(100),
  classificador_pa        VARCHAR(150),
  cnae                    VARCHAR(20),
  grau_instrucao          VARCHAR(100),
  anos_contribuicao       VARCHAR(20)
);

-- ---------------------------------------------------------------------
-- Tabela tratada: tipos corretos, nomes limpos, campos separados.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS concedidos;
CREATE TABLE concedidos (
  id                    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  competencia           CHAR(6)       NOT NULL,   -- AAAAMM (ex.: 202610)
  aps_codigo            CHAR(8),
  aps_nome              VARCHAR(150),
  especie_codigo        CHAR(3),
  especie_nome          VARCHAR(150),
  cid_codigo            VARCHAR(6),               -- NULL quando veio 000000
  cid_nome              VARCHAR(255),             -- NULL quando veio ZERADO
  despacho_codigo       CHAR(3),
  despacho_nome         VARCHAR(150),
  data_nascimento       DATE,
  idade_na_dib          SMALLINT,                 -- calculada no tratamento (pode sair negativa se a data vier errada)
  sexo                  VARCHAR(20),
  clientela             VARCHAR(20),
  municipio_codigo      VARCHAR(10),
  municipio_nome        VARCHAR(100),
  uf                    VARCHAR(40),
  vinculo_dependente    VARCHAR(60),
  forma_filiacao        VARCHAR(60),
  qtd_salarios_minimos  DECIMAL(10,3),
  ramo_atividade        VARCHAR(60),
  dcb                   DATE,                     -- data de cessação
  ddb                   DATE,                     -- data de despacho
  dib                   DATE,                     -- data de início
  pais_acordo           VARCHAR(60),
  classificador_pa      VARCHAR(100),
  cnae                  VARCHAR(10),
  grau_instrucao        VARCHAR(60),
  anos_contribuicao     SMALLINT UNSIGNED,
  suspeito              TINYINT NOT NULL DEFAULT 0,  -- 1 = dado com problema (marcado no script 04)
  INDEX idx_competencia (competencia),
  INDEX idx_uf (uf),
  INDEX idx_especie (especie_codigo),
  INDEX idx_municipio (municipio_nome)
);
