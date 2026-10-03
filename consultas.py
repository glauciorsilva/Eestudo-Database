"""
Etapa 3 — Executa as consultas do arquivo consultas.sql e mostra o resultado.

Uso:
    python consultas.py        -> roda todas as consultas
    python consultas.py 4      -> roda só a consulta número 4
"""

import sqlite3
import sys
from pathlib import Path

import pandas as pd

PASTA = Path(__file__).resolve().parent
BANCO = PASTA / "iris.db"
ARQUIVO_SQL = PASTA / "consultas.sql"

if not BANCO.exists():
    sys.exit("Banco não encontrado. Rode primeiro: python banco.py")


def carregar_consultas(caminho):
    """Separa o arquivo .sql em uma lista de (título, sql) pelo marcador '-- name:'."""
    consultas = []
    titulo, linhas = None, []
    for linha in caminho.read_text(encoding="utf-8").splitlines():
        if linha.startswith("-- name:"):
            if titulo:
                consultas.append((titulo, "\n".join(linhas).strip()))
            titulo, linhas = linha.removeprefix("-- name:").strip(), []
        elif titulo and not linha.startswith("--"):
            linhas.append(linha)
    if titulo:
        consultas.append((titulo, "\n".join(linhas).strip()))
    return consultas


consultas = carregar_consultas(ARQUIVO_SQL)
if len(sys.argv) > 1:
    escolhida = sys.argv[1]
    consultas = [c for c in consultas if c[0].split(".")[0] == escolhida]

pd.set_option("display.width", 120)

with sqlite3.connect(BANCO) as conn:
    for titulo, sql in consultas:
        print("=" * 70)
        print(titulo)
        print("-" * 70)
        print(sql)
        print("-" * 70)
        print(pd.read_sql_query(sql, conn).to_string(index=False))
        print()
