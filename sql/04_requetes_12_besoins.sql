-- =====================================================================
-- Laplace Immo (DataImmo) — Les 12 besoins d'analyse du compte rendu
-- Base : dataimmo (PostgreSQL 18 / pgAdmin 4). Période : 1er semestre 2020.
-- Règle unique du prix au m² : valeur_fonciere / surface_carrez,
--   hors valeurs foncières NULL et hors surfaces Carrez incohérentes
--   (surface_carrez > 2 × surface_local, 241 biens).
-- Requêtes reprises des captures du support livré (diapositives 10 à 21),
--   puis relancées le 04/10/2026. Résultat attendu en commentaire.
-- =====================================================================

-- Q1 : Nombre total d'appartements vendus au 1er semestre 2020
-- Attendu : 31 378
SELECT COUNT(*) AS nb_appartements_vendus
FROM vente AS v
JOIN bien AS b ON b.id_bien = v.id_bien
WHERE b.type_local = 'Appartement'
  AND v.date_vente BETWEEN '2020-01-01' AND '2020-06-30';

-- Q2 : Nombre de ventes d'appartements par région (1er semestre 2020)
-- Attendu : Île-de-France en tête avec 13 995
SELECT r.nom_region,
       COUNT(*) AS nb_ventes_appartements
FROM vente AS v
JOIN bien    AS b ON b.id_bien = v.id_bien
JOIN commune AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
JOIN region  AS r ON r.id_region = c.id_region
WHERE b.type_local = 'Appartement'
  AND v.date_vente BETWEEN '2020-01-01' AND '2020-06-30'
GROUP BY r.nom_region
ORDER BY nb_ventes_appartements DESC;

-- Q3 : Proportion des ventes d'appartements par nombre de pièces
-- Sous-requête : total des ventes d'appartements, dénominateur de chaque ligne.
-- Attendu : 2 pièces = 31,18 %
SELECT b.total_piece AS nb_pieces,
       COUNT(*) AS nb_ventes,
       ROUND(100.0 * COUNT(*) / (
           SELECT COUNT(*)
           FROM vente AS v2
           JOIN bien AS b2 ON b2.id_bien = v2.id_bien
           WHERE b2.type_local = 'Appartement'
       ), 2) AS proportion_pct
FROM vente AS v
JOIN bien AS b ON b.id_bien = v.id_bien
WHERE b.type_local = 'Appartement'
GROUP BY b.total_piece
ORDER BY b.total_piece;

-- Q4 : Les 10 départements où le prix du m² est le plus élevé (tous types de biens)
-- Attendu : Paris (75) en tête, 12 056,12 €/m²
SELECT c.code_departement,
       ROUND(AVG(v.valeur_fonciere / b.surface_carrez), 2) AS prix_m2_moyen
FROM vente AS v
JOIN bien    AS b ON b.id_bien = v.id_bien
JOIN commune AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
WHERE v.valeur_fonciere IS NOT NULL
  AND b.surface_carrez <= 2 * b.surface_local
GROUP BY c.code_departement
ORDER BY prix_m2_moyen DESC
LIMIT 10;

-- Q5 : Prix moyen du m² d'une maison en Île-de-France (région 11)
-- Attendu : 3 755,07 €/m²
SELECT ROUND(AVG(v.valeur_fonciere / b.surface_carrez), 2) AS prix_m2_moyen_maison_idf
FROM vente AS v
JOIN bien    AS b ON b.id_bien = v.id_bien
JOIN commune AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
WHERE b.type_local = 'Maison'
  AND c.id_region = '11'
  AND v.valeur_fonciere IS NOT NULL
  AND b.surface_carrez <= 2 * b.surface_local;

-- Q6 : Les 10 appartements les plus chers, avec région et surface
-- NULLS LAST : en tri décroissant, PostgreSQL place les NULL en tête ;
-- sans cette clause, les 18 ventes sans valeur apparaîtraient en premier.
-- Attendu : maximum 9 000 000 €
SELECT v.id_vente,
       v.valeur_fonciere,
       b.surface_carrez AS surface_m2,
       c.nom_commune,
       r.nom_region
FROM vente AS v
JOIN bien    AS b ON b.id_bien = v.id_bien
JOIN commune AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
JOIN region  AS r ON r.id_region = c.id_region
WHERE b.type_local = 'Appartement'
ORDER BY v.valeur_fonciere DESC NULLS LAST
LIMIT 10;

-- Q7 : Taux d'évolution du nombre de ventes entre T1 et T2 2020
-- CTE : compte d'abord les ventes par trimestre, puis calcule (T2 - T1) / T1.
-- Attendu : 16 776 → 17 393, +3,68 %
WITH ventes_trimestre AS (
    SELECT COUNT(*) FILTER (WHERE v.date_vente BETWEEN '2020-01-01' AND '2020-03-31') AS nb_t1,
           COUNT(*) FILTER (WHERE v.date_vente BETWEEN '2020-04-01' AND '2020-06-30') AS nb_t2
    FROM vente AS v
)
SELECT nb_t1,
       nb_t2,
       ROUND(100.0 * (nb_t2 - nb_t1) / nb_t1, 2) AS taux_evolution_pct
FROM ventes_trimestre;

-- Q8 : Classement des régions selon le prix du m² des appartements
--      de plus de 4 pièces (strictement plus de 4 : total_piece > 4)
-- Attendu : Île-de-France 1re, 8 783,33 €/m²
SELECT RANK() OVER (ORDER BY AVG(v.valeur_fonciere / b.surface_carrez) DESC) AS rang,
       r.nom_region,
       ROUND(AVG(v.valeur_fonciere / b.surface_carrez), 2) AS prix_m2_moyen
FROM vente AS v
JOIN bien    AS b ON b.id_bien = v.id_bien
JOIN commune AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
JOIN region  AS r ON r.id_region = c.id_region
WHERE b.type_local = 'Appartement'
  AND b.total_piece > 4
  AND v.valeur_fonciere IS NOT NULL
  AND b.surface_carrez <= 2 * b.surface_local
GROUP BY r.nom_region
ORDER BY rang;

-- Q9 : Communes ayant eu au moins 50 ventes au 1er trimestre 2020
-- HAVING filtre sur le résultat de l'agrégat (WHERE agit avant).
-- Attendu : 48 communes, Paris 17e en tête (228)
SELECT c.nom_commune,
       c.code_departement,
       COUNT(*) AS nb_ventes_t1
FROM vente AS v
JOIN bien    AS b ON b.id_bien = v.id_bien
JOIN commune AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
WHERE v.date_vente BETWEEN '2020-01-01' AND '2020-03-31'
GROUP BY c.id_codedep_codecommune, c.nom_commune, c.code_departement
HAVING COUNT(*) >= 50
ORDER BY nb_ventes_t1 DESC, c.nom_commune;

-- Q10 : Différence en % du prix au m² entre un appartement de 2 pièces et de 3 pièces
-- Écart calculé par rapport au 3 pièces : (prix 2P - prix 3P) / prix 3P
-- Attendu : 2P 4 910,09 € ; 3P 4 300,51 € ; +14,17 %
WITH prix_par_pieces AS (
    SELECT AVG(v.valeur_fonciere / b.surface_carrez) FILTER (WHERE b.total_piece = 2) AS prix_m2_2p,
           AVG(v.valeur_fonciere / b.surface_carrez) FILTER (WHERE b.total_piece = 3) AS prix_m2_3p
    FROM vente AS v
    JOIN bien AS b ON b.id_bien = v.id_bien
    WHERE b.type_local = 'Appartement'
      AND v.valeur_fonciere IS NOT NULL
      AND b.surface_carrez <= 2 * b.surface_local
)
SELECT ROUND(prix_m2_2p, 2) AS prix_m2_2_pieces,
       ROUND(prix_m2_3p, 2) AS prix_m2_3_pieces,
       ROUND(100.0 * (prix_m2_2p - prix_m2_3p) / prix_m2_3p, 2) AS difference_pct
FROM prix_par_pieces;

-- Q11 : Moyennes des valeurs foncières pour le top 3 des communes
--       des départements 06, 13, 33, 59 et 69
-- RANK() numérote les communes dans chaque département (PARTITION BY).
-- Attendu : Saint-Jean-Cap-Ferrat en tête du 06 (968 750 €)
WITH moyenne_commune AS (
    SELECT c.code_departement,
           c.nom_commune,
           ROUND(AVG(v.valeur_fonciere), 2) AS valeur_fonciere_moyenne,
           RANK() OVER (PARTITION BY c.code_departement
                        ORDER BY AVG(v.valeur_fonciere) DESC) AS rang
    FROM vente AS v
    JOIN bien    AS b ON b.id_bien = v.id_bien
    JOIN commune AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
    WHERE c.code_departement IN ('06', '13', '33', '59', '69')
      AND v.valeur_fonciere IS NOT NULL
    GROUP BY c.code_departement, c.id_codedep_codecommune, c.nom_commune
)
SELECT code_departement,
       rang,
       nom_commune,
       valeur_fonciere_moyenne
FROM moyenne_commune
WHERE rang <= 3
ORDER BY code_departement, rang;

-- Q12 : Les 20 communes avec le plus de transactions pour 1 000 habitants
--       (communes de plus de 10 000 habitants)
-- 1000.0 force une division décimale (sinon division entière).
-- Attendu : Paris 2e en tête, 5,84 pour 1 000
SELECT c.nom_commune,
       c.code_departement,
       c.population_totale,
       COUNT(*) AS nb_ventes,
       ROUND(1000.0 * COUNT(*) / c.population_totale, 2) AS ventes_pour_1000_hab
FROM vente AS v
JOIN bien    AS b ON b.id_bien = v.id_bien
JOIN commune AS c ON c.id_codedep_codecommune = b.id_codedep_codecommune
WHERE c.population_totale > 10000
GROUP BY c.id_codedep_codecommune, c.nom_commune, c.code_departement, c.population_totale
ORDER BY ventes_pour_1000_hab DESC, c.nom_commune
LIMIT 20;
