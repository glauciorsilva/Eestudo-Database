"""
Etapa 4 — Análise exploratória com gráficos.

Lê os dados direto do banco iris.db (via SQL) e salva os gráficos
na pasta graficos/.
"""

import sqlite3
from pathlib import Path

import matplotlib
matplotlib.use("Agg")  # salva os arquivos sem precisar abrir janela
import matplotlib.pyplot as plt
import pandas as pd

PASTA = Path(__file__).resolve().parent
BANCO = PASTA / "iris.db"
SAIDA = PASTA / "graficos"
SAIDA.mkdir(exist_ok=True)
pd.set_option("display.width", 140)
pd.set_option("display.max_columns", None)

with sqlite3.connect(BANCO) as conn:
    df = pd.read_sql_query("SELECT * FROM vw_flores", conn)

MEDIDAS = {
    "comprimento_sepala": "Comprimento da sépala (cm)",
    "largura_sepala": "Largura da sépala (cm)",
    "comprimento_petala": "Comprimento da pétala (cm)",
    "largura_petala": "Largura da pétala (cm)",
}
CORES = {"Iris-setosa": "#2a9d8f", "Iris-versicolor": "#e9c46a",
         "Iris-virginica": "#7b2cbf"}
especies = sorted(df["especie"].unique())

# 1. Histogramas de cada medida, separados por espécie
fig, eixos = plt.subplots(2, 2, figsize=(11, 8))
for eixo, (coluna, rotulo) in zip(eixos.flat, MEDIDAS.items()):
    for esp in especies:
        eixo.hist(df.loc[df["especie"] == esp, coluna], bins=12, alpha=0.6,
                  label=esp, color=CORES.get(esp))
    eixo.set_title(rotulo)
    eixo.set_ylabel("Quantidade")
eixos.flat[0].legend()
fig.suptitle("Distribuição das medidas por espécie")
fig.tight_layout()
fig.savefig(SAIDA / "1_histogramas.png", dpi=120)
plt.close(fig)

# 2. Dispersão: comprimento x largura da pétala
fig, eixo = plt.subplots(figsize=(8, 6))
for esp in especies:
    parte = df[df["especie"] == esp]
    eixo.scatter(parte["comprimento_petala"], parte["largura_petala"],
                 label=esp, alpha=0.75, color=CORES.get(esp))
eixo.set_xlabel(MEDIDAS["comprimento_petala"])
eixo.set_ylabel(MEDIDAS["largura_petala"])
eixo.set_title("Pétalas separam bem as espécies")
eixo.legend()
fig.tight_layout()
fig.savefig(SAIDA / "2_dispersao_petala.png", dpi=120)
plt.close(fig)

# 3. Boxplots (mostram mediana, quartis e outliers)
fig, eixos = plt.subplots(1, 4, figsize=(15, 5))
for eixo, (coluna, rotulo) in zip(eixos, MEDIDAS.items()):
    dados = [df.loc[df["especie"] == esp, coluna] for esp in especies]
    eixo.boxplot(dados, tick_labels=[e.replace("Iris-", "") for e in especies])
    eixo.set_title(rotulo, fontsize=10)
fig.suptitle("Boxplot das medidas por espécie")
fig.tight_layout()
fig.savefig(SAIDA / "3_boxplots.png", dpi=120)
plt.close(fig)

# 4. Correlação entre as medidas
correlacao = df[list(MEDIDAS)].corr()
fig, eixo = plt.subplots(figsize=(7, 6))
imagem = eixo.imshow(correlacao, cmap="RdBu_r", vmin=-1, vmax=1)
nomes = [n.replace("_", "\n") for n in MEDIDAS]
eixo.set_xticks(range(4), nomes, fontsize=8)
eixo.set_yticks(range(4), nomes, fontsize=8)
for i in range(4):
    for j in range(4):
        eixo.text(j, i, f"{correlacao.iloc[i, j]:.2f}", ha="center", va="center")
fig.colorbar(imagem)
eixo.set_title("Correlação entre as medidas")
fig.tight_layout()
fig.savefig(SAIDA / "4_correlacao.png", dpi=120)
plt.close(fig)

print("Correlação entre as medidas:")
print(correlacao.round(2), "\n")
print("Médias por espécie:")
print(df.groupby("especie")[list(MEDIDAS)].mean().round(2), "\n")
print(f"Gráficos salvos em '{SAIDA.name}/'.")
