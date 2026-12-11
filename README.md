# Estudo em Banco de Dados

| Projeto | Pasta | Ferramentas |
|---|---|---|
| Dataset Iris: do CSV ao banco, com análise e gráficos | raiz do repositório | Python, pandas, SQLite |
| Benefícios concedidos do INSS (dados abertos) | [`inss/`](inss/) | Excel, MySQL Workbench |

---

## Dataset Iris

Projeto de estudo que leva um dataset do arquivo CSV até um banco de dados
relacional, passando por limpeza, modelagem, consultas SQL e análise com gráficos.

Dataset: [Iris (UCI / Kaggle)](https://www.kaggle.com/datasets/uciml/iris) —
150 flores de 3 espécies, com 4 medidas cada (sépala e pétala, em cm).

## Etapas

| # | Script | O que faz | Gera |
|---|--------|-----------|------|
| 1 | `data.py` | Diagnostica e limpa os dados: remove o `Id`, apaga duplicatas, trata ausentes e valida as medidas | `Iris_limpo.csv` |
| 2 | `banco.py` | Cria o banco SQLite com duas tabelas relacionadas e uma view | `iris.db` |
| 3 | `consultas.py` | Roda as 10 consultas de `consultas.sql` e mostra os resultados | — |
| 4 | `analise.py` | Lê o banco via SQL e gera os gráficos | `graficos/*.png` |

## Como rodar

```bash
pip install -r requirements.txt

python data.py        # 1. limpeza
python banco.py       # 2. banco de dados
python consultas.py   # 3. todas as consultas  (ou: python consultas.py 4)
python analise.py     # 4. gráficos
```

## Modelo do banco

```
especies                     flores
---------                    ------------------
id   (PK)  <──────────┐      id                 (PK)
nome (UNIQUE)         │      comprimento_sepala
                      │      largura_sepala
                      │      comprimento_petala
                      │      largura_petala
                      └───── especie_id         (FK)
```

A espécie fica numa tabela própria (normalização): o nome é gravado uma vez só e
as flores apontam para ele pela chave estrangeira. A view `vw_flores` junta as duas
tabelas para simplificar as consultas. As colunas têm `CHECK (> 0)`, então o banco
recusa medidas inválidas.

## O que as consultas praticam

`SELECT`, `WHERE`, `ORDER BY`, `LIMIT`, `COUNT/AVG/MIN/MAX`, `GROUP BY`, `HAVING`,
`INNER JOIN`, subconsulta, `CASE`, coluna calculada e função de janela
(`ROW_NUMBER() OVER (PARTITION BY ...)`).

## Resultados

- A limpeza encontrou **3 flores duplicadas** (escondidas pelo `Id`). Ficaram 147 registros.
- Não há valores ausentes nem medidas inválidas.
- As **pétalas** separam bem as espécies: a *setosa* tem pétala bem menor que as outras duas.
- Comprimento e largura da pétala têm correlação de **0,96**; a largura da sépala
  quase não se relaciona com as outras medidas.

![Dispersão das pétalas](graficos/2_dispersao_petala.png)

## Próximos passos

- [ ] Treinar um classificador simples (ex.: `scikit-learn`, árvore de decisão) para prever a espécie
- [x] Repetir o fluxo com um dataset maior e mais "sujo" → [`inss/`](inss/) (749 mil benefícios do INSS no MySQL)
- [ ] Migrar o banco para PostgreSQL ou Supabase
