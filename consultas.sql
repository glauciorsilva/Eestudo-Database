-- =========================================================================
-- Consultas de estudo sobre o banco iris.db
-- Cada consulta começa com "-- name:" para o consultas.py saber separá-las.
-- Dá para rodar uma por uma no VS Code com a extensão SQLite Viewer/SQLTools.
-- =========================================================================

-- name: 1. SELECT simples — as 5 primeiras flores
SELECT * FROM flores LIMIT 5;

-- name: 2. WHERE — flores com pétala maior que 6 cm
SELECT id, comprimento_petala, especie
FROM vw_flores
WHERE comprimento_petala > 6
ORDER BY comprimento_petala DESC;

-- name: 3. COUNT + GROUP BY — quantas flores de cada espécie
SELECT especie, COUNT(*) AS quantidade
FROM vw_flores
GROUP BY especie;

-- name: 4. AVG / MIN / MAX — medidas da pétala por espécie
SELECT especie,
       ROUND(AVG(comprimento_petala), 2) AS media_comp_petala,
       MIN(comprimento_petala)           AS menor,
       MAX(comprimento_petala)           AS maior
FROM vw_flores
GROUP BY especie
ORDER BY media_comp_petala;

-- name: 5. JOIN explícito — o que a view faz por baixo
SELECT f.id, f.largura_sepala, e.nome AS especie
FROM flores f
INNER JOIN especies e ON e.id = f.especie_id
WHERE f.largura_sepala >= 4;

-- name: 6. HAVING — espécies com sépala média acima de 6 cm
SELECT especie, ROUND(AVG(comprimento_sepala), 2) AS media_sepala
FROM vw_flores
GROUP BY especie
HAVING AVG(comprimento_sepala) > 6;

-- name: 7. Subconsulta — flores acima da média geral da pétala
SELECT id, especie, comprimento_petala
FROM vw_flores
WHERE comprimento_petala > (SELECT AVG(comprimento_petala) FROM flores)
ORDER BY comprimento_petala
LIMIT 10;

-- name: 8. CASE — classificar o tamanho da pétala
SELECT especie,
       CASE
           WHEN comprimento_petala < 2 THEN 'pequena'
           WHEN comprimento_petala < 5 THEN 'média'
           ELSE 'grande'
       END AS tamanho_petala,
       COUNT(*) AS quantidade
FROM vw_flores
GROUP BY especie, tamanho_petala
ORDER BY especie, tamanho_petala;

-- name: 9. Coluna calculada — área aproximada da pétala (comprimento x largura)
SELECT especie,
       ROUND(AVG(comprimento_petala * largura_petala), 2) AS area_media_petala
FROM vw_flores
GROUP BY especie
ORDER BY area_media_petala DESC;

-- name: 10. Top 3 maiores sépalas de cada espécie (função de janela)
SELECT especie, id, comprimento_sepala, posicao
FROM (
    SELECT especie, id, comprimento_sepala,
           ROW_NUMBER() OVER (PARTITION BY especie
                              ORDER BY comprimento_sepala DESC) AS posicao
    FROM vw_flores
)
WHERE posicao <= 3;
