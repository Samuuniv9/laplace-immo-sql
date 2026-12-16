-- =====================================================================
-- 6. CONTRÔLES APRÈS IMPORT (résultats attendus en commentaire)
-- =====================================================================
-- Volumétrie : 17 / 3125 / 34169 / 34169
SELECT 'region' AS table_name, COUNT(*) AS nb_lignes FROM region
UNION ALL SELECT 'commune', COUNT(*) FROM commune
UNION ALL SELECT 'bien',    COUNT(*) FROM bien
UNION ALL SELECT 'vente',   COUNT(*) FROM vente;

-- Valeurs foncières NULL : 18
SELECT COUNT(*) AS nb_valeur_null FROM vente WHERE valeur_fonciere IS NULL;

-- Période : 2020-01-02 -> 2020-06-30
SELECT MIN(date_vente) AS premiere_vente, MAX(date_vente) AS derniere_vente FROM vente;

-- Communes DOM au format INSEE (31 lignes, ex. 97127, 97209)
SELECT id_codedep_codecommune, nom_commune
FROM commune
WHERE code_departement IN ('971', '972', '973', '974')
ORDER BY id_codedep_codecommune;

-- Anomalies documentées (conservées, exclues des calculs de prix au m²)
-- Surfaces Carrez incohérentes : 241
SELECT COUNT(*) AS nb_carrez_incoherente
FROM bien
WHERE surface_carrez > 2 * surface_local;
