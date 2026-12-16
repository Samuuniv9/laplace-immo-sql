-- Données INVENTÉES, pour essayer les requêtes sans les vraies ventes.
-- 5 000 biens et 5 000 ventes tirés au hasard (graine fixe) dans les vraies communes.
-- Les résultats obtenus avec ces lignes n'ont aucune signification immobilière.
SELECT setseed(0.42);

INSERT INTO bien (id_bien, voie, total_piece, surface_carrez, surface_local, type_local, id_codedep_codecommune)
SELECT n, 'ADRESSE INVENTEE', pieces, pieces * 20 + 5, pieces * 20 + 6,
       CASE WHEN tirage < 0.9 THEN 'Appartement' ELSE 'Maison' END,
       communes.ids[1 + floor(random() * cardinality(communes.ids))::int]
FROM (SELECT n, 1 + floor(random() * 6)::int AS pieces, random() AS tirage
      FROM generate_series(1, 5000) AS n) AS t
CROSS JOIN (SELECT array_agg(id_codedep_codecommune ORDER BY id_codedep_codecommune) AS ids FROM commune) AS communes;

INSERT INTO vente (id_vente, date_vente, valeur_fonciere, id_bien)
SELECT id_bien, DATE '2020-01-01' + floor(random() * 182)::int,
       round((surface_carrez * (1500 + random() * 4000))::numeric, 2), id_bien
FROM bien;
