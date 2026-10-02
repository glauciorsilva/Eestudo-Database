import kagglehub as kh
from kagglehub import KaggleDatasetAdapter
import os
import pandas as pd
import numpy as np

# path = kh.dataset_download("uciml/iris")

# print("Path to dataset files:", path)

df = pd.read_csv("Iris.csv")

# Apresentação do dataset
print("Esse documento possui:", df.shape[0],
      "linhas e", df.shape[1], "colunas.\n")
print(df.head())
print("\nA quantidade de linhas duplicadas é:", df.duplicated().sum(), "\n")
print("A quantidade de colunas duplicadas é:", df.T.duplicated().sum(), "\n")
print("A quantidade de dados ausentes é:", df.isna().sum(), "\n")
print("A quantidade de valores nulos é:", df.isnull().sum().sum(), "\n")

# Limpeza de daddos

if "Id" or "id" in df.columns:
    df.drop(columns=["Id"], inplace=True)
    print("Coluna 'Id' removida com sucesso.\n")

if df.duplicated().sum() > 0:
    df.drop_duplicates(inplace=True)
    print("Linhas duplicadas removidas com sucesso.\n")

"""if df.isna().sum().sum() > 0:
    df.dropna(inplace=True)
    print("Valores ausentes removidos com sucesso.\n")
    OS VALORES AUSENTES SERÃO PREENCHIDOS COM A MÉDIA DA COLUNA, POIS O DATASET POSSUI POUCOS DADOS AUSENTES."""


if df.isnull().sum().sum() > 0:
    df.dropna(inplace=True)
    print("Valores nulos removidos com sucesso.\n")

# Organizando o dataset

if "Especies" in df.columns:
    df.rename(columns={"Species": "species"}, inplace=True)
    print("Coluna 'Species' renomeada para 'species' com sucesso.\n")

columns_number = df.select_dtypes(include=['number']).columns
for column in columns_number:
    df[column] = df[column].astype(float)
    print(f"Coluna '{column}' convertida para float com sucesso.\n")

df[columns_number] = df[columns_number].fillna(df[columns_number].median())

# Salvando o dataset limpo em um novo arquivo CSV
df.to_csv("Iris_limpo.csv", index=False)
print(f"\nResumo das colunas nemericas:\n{df.describe()}\n")
print("Dataset limpo salvo em 'Iris_limpo.csv' com sucesso.")
