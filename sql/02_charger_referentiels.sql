-- Charge les deux référentiels géographiques publics (régions, communes).
-- À lancer depuis la racine du dépôt.
\copy region  FROM 'data/01_region.csv'  WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
\copy commune FROM 'data/02_commune.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
