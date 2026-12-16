-- =====================================================================
-- DataImmo / Laplace Immo — POC 1er semestre 2020
-- Script de création v2 (PostgreSQL 14+ / pgAdmin 4)
-- Aligné sur : Dictionnaire_donnees_Laplace_Immo_v2.xlsx
--              (onglet « Modèle physique PostgreSQL »)
-- Changements v2 : ids BIEN/VENTE en INTEGER, montants et surfaces en
-- NUMERIC, id commune = code INSEE 5 caractères (DOM : 97127…),
-- contraintes CHECK issues des règles de gestion.
-- =====================================================================

-- 0. Remise à zéro (ordre inverse des dépendances)
DROP TABLE IF EXISTS vente;
DROP TABLE IF EXISTS bien;
DROP TABLE IF EXISTS commune;
DROP TABLE IF EXISTS region;

-- 1. REGION -----------------------------------------------------------
CREATE TABLE region (
    id_region   VARCHAR(2)  NOT NULL,
    nom_region  VARCHAR(50) NOT NULL,
    CONSTRAINT pk_region PRIMARY KEY (id_region),
    CONSTRAINT uq_region_nom UNIQUE (nom_region),
    CONSTRAINT ck_region_id CHECK (char_length(id_region) = 2)
);

-- 2. COMMUNE ----------------------------------------------------------
CREATE TABLE commune (
    id_codedep_codecommune VARCHAR(5)  NOT NULL,
    code_departement       VARCHAR(3)  NOT NULL,
    code_commune           VARCHAR(3)  NOT NULL,
    code_postal            VARCHAR(5)  NOT NULL,
    nom_commune            VARCHAR(60) NOT NULL,
    population_totale      INTEGER     NOT NULL,
    id_region              VARCHAR(2)  NOT NULL,
    CONSTRAINT pk_commune PRIMARY KEY (id_codedep_codecommune),
    CONSTRAINT uq_commune_dep_com UNIQUE (code_departement, code_commune),
    CONSTRAINT fk_commune_region FOREIGN KEY (id_region)
        REFERENCES region (id_region),
    CONSTRAINT ck_commune_id CHECK (char_length(id_codedep_codecommune) = 5),
    CONSTRAINT ck_commune_cp CHECK (code_postal ~ '^[0-9]{5}$'),
    CONSTRAINT ck_commune_pop CHECK (population_totale >= 0)
);

-- 3. BIEN -------------------------------------------------------------
CREATE TABLE bien (
    id_bien                INTEGER      NOT NULL,
    no_voie                INTEGER,
    btq                    VARCHAR(1),
    type_voie              VARCHAR(4),
    voie                   VARCHAR(50)  NOT NULL,
    total_piece            INTEGER      NOT NULL,
    surface_carrez         NUMERIC(8,2),
    surface_local          INTEGER      NOT NULL,
    type_local             VARCHAR(11)  NOT NULL,
    id_codedep_codecommune VARCHAR(5)   NOT NULL,
    CONSTRAINT pk_bien PRIMARY KEY (id_bien),
    CONSTRAINT fk_bien_commune FOREIGN KEY (id_codedep_codecommune)
        REFERENCES commune (id_codedep_codecommune),
    CONSTRAINT ck_bien_no_voie CHECK (no_voie IS NULL OR no_voie >= 1),
    CONSTRAINT ck_bien_piece CHECK (total_piece >= 0),
    CONSTRAINT ck_bien_carrez CHECK (surface_carrez IS NULL OR surface_carrez > 0),
    CONSTRAINT ck_bien_surface CHECK (surface_local > 0),
    CONSTRAINT ck_bien_type CHECK (type_local IN ('Appartement', 'Maison'))
);

-- 4. VENTE ------------------------------------------------------------
CREATE TABLE vente (
    id_vente        INTEGER       NOT NULL,
    date_vente      DATE          NOT NULL,
    valeur_fonciere NUMERIC(12,2),
    id_bien         INTEGER       NOT NULL,
    CONSTRAINT pk_vente PRIMARY KEY (id_vente),
    CONSTRAINT fk_vente_bien FOREIGN KEY (id_bien)
        REFERENCES bien (id_bien),
    CONSTRAINT ck_vente_valeur CHECK (valeur_fonciere IS NULL OR valeur_fonciere > 0)
);

-- Index sur les clés étrangères (jointures des requêtes d'analyse)
CREATE INDEX idx_commune_region ON commune (id_region);
CREATE INDEX idx_bien_commune   ON bien (id_codedep_codecommune);
CREATE INDEX idx_vente_bien     ON vente (id_bien);
