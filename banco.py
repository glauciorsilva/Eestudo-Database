"""
Etapa 2 — Criação do banco de dados SQLite.

Lê o Iris_limpo.csv e grava em iris.db usando duas tabelas relacionadas
(modelo normalizado):

    especies (id, nome)
    flores   (id, comprimento_sepala, largura_sepala,
              comprimento_petala, largura_petala, especie_id -> especies.id)

Também cria a view vw_flores, que junta as duas tabelas para facilitar
as consultas. Pode ser executado várias vezes: o banco é recriado do zero.
"""

import sqlite3
from pathlib import Path

import pandas as pd

PASTA = Path(__file__).resolve().parent
ARQUIVO_LIMPO = PASTA / "Iris_limpo.csv"
BANCO = PASTA / "iris.db"

ESQUEMA = """
DROP VIEW  IF EXISTS vw_flores;
DROP TABLE IF EXISTS flores;
DROP TABLE IF EXISTS especies;

CREATE TABLE especies (
    id   INTEGER PRIMARY KEY AUTOINCREMENT,
    nome TEXT    NOT NULL UNIQUE
);

CREATE TABLE flores (
    id                 INTEGER PRIMARY KEY AUTOINCREMENT,
    comprimento_sepala REAL    NOT NULL CHECK (comprimento_sepala > 0),
    largura_sepala     REAL    NOT NULL CHECK (largura_sepala > 0),
    comprimento_petala REAL    NOT NULL CHECK (comprimento_petala > 0),
    largura_petala     REAL    NOT NULL CHECK (largura_petala > 0),
    especie_id         INTEGER NOT NULL,
    FOREIGN KEY (especie_id) REFERENCES especies (id)
);

CREATE INDEX idx_flores_especie ON flores (especie_id);

CREATE VIEW vw_flores AS
SELECT f.id,
       f.comprimento_sepala,
       f.largura_sepala,
       f.comprimento_petala,
       f.largura_petala,
       e.nome AS especie
FROM flores f
JOIN especies e ON e.id = f.especie_id;
"""

df = pd.read_csv(ARQUIVO_LIMPO)

with sqlite3.connect(BANCO) as conn:
    conn.execute("PRAGMA foreign_keys = ON;")
    conn.executescript(ESQUEMA)

    # 1. Espécies (sem repetição)
    especies = sorted(df["Species"].unique())
    conn.executemany("INSERT INTO especies (nome) VALUES (?)",
                     [(nome,) for nome in especies])

    # 2. Mapa nome -> id para preencher a chave estrangeira
    mapa = {nome: id_ for id_, nome in conn.execute("SELECT id, nome FROM especies")}

    # 3. Flores
    linhas = [
        (r.SepalLengthCm, r.SepalWidthCm, r.PetalLengthCm, r.PetalWidthCm,
         mapa[r.Species])
        for r in df.itertuples(index=False)
    ]
    conn.executemany(
        """INSERT INTO flores (comprimento_sepala, largura_sepala,
                               comprimento_petala, largura_petala, especie_id)
           VALUES (?, ?, ?, ?, ?)""",
        linhas,
    )

    total_especies = conn.execute("SELECT COUNT(*) FROM especies").fetchone()[0]
    total_flores = conn.execute("SELECT COUNT(*) FROM flores").fetchone()[0]

print(f"Banco '{BANCO.name}' criado com sucesso.")
print(f"  especies: {total_especies} registros")
print(f"  flores:   {total_flores} registros")
print("  view:     vw_flores")
