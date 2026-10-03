"""
Etapa 1 — Limpeza do dataset Iris.

Lê o Iris.csv original, verifica a qualidade dos dados, corrige o que for
preciso e salva o resultado em Iris_limpo.csv.

Para baixar o dataset de novo pelo Kaggle (opcional):
    import kagglehub
    path = kagglehub.dataset_download("uciml/iris")
"""

from pathlib import Path

import pandas as pd

PASTA = Path(__file__).resolve().parent
ARQUIVO_ORIGINAL = PASTA / "Iris.csv"
ARQUIVO_LIMPO = PASTA / "Iris_limpo.csv"

df = pd.read_csv(ARQUIVO_ORIGINAL)

# ---------------------------------------------------------------------------
# 1. Apresentação do dataset
# ---------------------------------------------------------------------------
print(f"Esse documento possui {df.shape[0]} linhas e {df.shape[1]} colunas.\n")
print(df.head(), "\n")
print("Tipos de cada coluna:")
print(df.dtypes, "\n")

# ---------------------------------------------------------------------------
# 2. Diagnóstico de qualidade
#    (isna() e isnull() são a mesma coisa no pandas, basta usar um)
# ---------------------------------------------------------------------------
print("Linhas duplicadas (contando o Id):", df.duplicated().sum())
print("Colunas duplicadas:", df.T.duplicated().sum())
print("Valores ausentes por coluna:")
print(df.isna().sum(), "\n")

# ---------------------------------------------------------------------------
# 3. Limpeza
# ---------------------------------------------------------------------------

# 3.1 Remove a coluna Id: ela é só um contador e esconde duplicatas,
#     porque duas linhas iguais com Ids diferentes não parecem repetidas.
colunas_id = [c for c in df.columns if c.lower() == "id"]
if colunas_id:
    df = df.drop(columns=colunas_id)
    print(f"Coluna(s) {colunas_id} removida(s).")

# 3.2 Sem o Id, as duplicatas reais aparecem
duplicadas = df.duplicated().sum()
if duplicadas > 0:
    df = df.drop_duplicates().reset_index(drop=True)
    print(f"{duplicadas} linha(s) duplicada(s) removida(s).")

# 3.3 Valores ausentes: nas colunas numéricas, preenche com a mediana
#     (perde menos dados que apagar a linha); se faltar a espécie, apaga.
colunas_numericas = df.select_dtypes(include="number").columns
ausentes = df[colunas_numericas].isna().sum().sum()
if ausentes > 0:
    df[colunas_numericas] = df[colunas_numericas].fillna(
        df[colunas_numericas].median())
    print(f"{ausentes} valor(es) numérico(s) ausente(s) preenchido(s) com a mediana.")

if df["Species"].isna().any():
    df = df.dropna(subset=["Species"])
    print("Linhas sem espécie removidas.")

# 3.4 Padroniza tipos
df[colunas_numericas] = df[colunas_numericas].astype(float)
df["Species"] = df["Species"].str.strip()

# 3.5 Validação: medidas de flor não podem ser zero nem negativas
invalidas = (df[colunas_numericas] <= 0).any(axis=1).sum()
print(f"Linhas com medidas inválidas (<= 0): {invalidas}")

# ---------------------------------------------------------------------------
# 4. Resultado
# ---------------------------------------------------------------------------
df.to_csv(ARQUIVO_LIMPO, index=False)

print(f"\nDataset final: {df.shape[0]} linhas e {df.shape[1]} colunas.")
print("\nQuantidade por espécie:")
print(df["Species"].value_counts(), "\n")
print("Resumo das colunas numéricas:")
print(df.describe().round(2), "\n")
print(f"Dataset limpo salvo em '{ARQUIVO_LIMPO.name}'.")
