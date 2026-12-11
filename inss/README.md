# Benefícios concedidos do INSS no MySQL

Estudo de **importação, tratamento e análise** dos dados abertos do INSS usando só o **MySQL Workbench**, sem VS Code nem Python.

## Fonte dos dados
- Portal de Dados Abertos do INSS → *Benefícios concedidos – Plano de Dados Abertos Jun/2023 a dez/2027*
- https://dadosabertos.inss.gov.br/dataset/beneficios-concedidos-plano-de-dados-abertos-jun-2023-a-dez-2027
- Arquivo mensal em **XLSX**, convertido para **CSV UTF-8** no Excel
- Mês usado: **outubro/2026**, com 749.312 benefícios e 26 colunas

## Estrutura
```
inss/
├── dados_brutos/   ← XLSX e CSV originais (NÃO vão para o GitHub: são grandes demais)
├── sql/
│   ├── 01_criar_banco_e_tabelas.sql
│   ├── 02_importar_csv.sql
│   ├── 03_tratamento.sql
│   └── 04_verificacao_e_consultas.sql
├── resultados/     ← consultas exportadas em CSV (pequenas)
└── README.md
```

## Como reproduzir
1. Baixe o XLSX do mês no portal e salve em `inss/dados_brutos/`.
2. Abra no Excel → *Salvar como* → **CSV UTF-8 (Delimitado por vírgulas)**.
3. No MySQL Workbench, rode os scripts `01` → `02` → `03` → `04`, nessa ordem.

## Tratamentos aplicados
| Problema encontrado | Tratamento |
|---|---|
| 1ª linha é título e 3 linhas de rodapé no fim | `IGNORE 2 LINES` + filtro `competencia REGEXP '^[0-9]{6}$'` |
| Datas em texto `dd/mm/aaaa` | `STR_TO_DATE(..., '%d/%m/%Y')` |
| Decimal com vírgula (`2,697`) | `REPLACE` de `.` e `,` e depois `CAST` para `DECIMAL` |
| Código e nome juntos (`17017 - DUQUE DE CAXIAS`) | separados com `SUBSTRING_INDEX` / `LOCATE` |
| `000000` / `ZERADO` = sem CID | convertidos em `NULL` com `NULLIF` |
| 245 benefícios com início antes do nascimento e 2 acima de 110 anos | marcados com `suspeito = 1`, sem apagar |

## Achados
- A coluna **UF** é o estado da **agência**, não o da residência. O DF aparece inflado por causa da Unidade de Processamento Automático.
- Para analisar um município, use o **código de residência**. Exemplo: Duque de Caxias é `17017`, com 2.953 concessões pela residência contra 2.341 se o filtro for a UF da agência.

> Dados públicos e anonimizados. Credenciais do banco nunca são versionadas.
