CREATE TABLE IF NOT EXISTS Chauffeur (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    prenom VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Tracteur (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    modele VARCHAR(100) NOT NULL,
    recette_minimum REAL NOT NULL
);

CREATE TABLE IF NOT EXISTS Parcelle (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom VARCHAR(100) NOT NULL,
    surface REAL NOT NULL
);

CREATE TABLE IF NOT EXISTS Affectation (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    jour DATE NOT NULL,
    tracteur_id INTEGER NOT NULL,
    chauffeur_id INTEGER NOT NULL,

    FOREIGN KEY (tracteur_id) REFERENCES Tracteur(id),
    FOREIGN KEY (chauffeur_id) REFERENCES Chauffeur(id),

    UNIQUE (jour, tracteur_id), 
    -- un tracteur ne peut pas avoir deux chauffeurs dans la même journée.
    UNIQUE (jour, chauffeur_id)
    -- un chauffeur ne peut pas conduire deux tracteurs dans la même journée.
);
-- Parce qu'une journée peut comporter plusieurs interventions.

CREATE TABLE IF NOT EXISTS Panne (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tracteur_id INTEGER NOT NULL,
    date_debut DATE NOT NULL,
    date_fin DATE NOT NULL,

    FOREIGN KEY (tracteur_id) REFERENCES Tracteur(id),

    CHECK (date_fin >= date_debut)
);

CREATE TABLE IF NOT EXISTS TauxSalaire (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    pourcentage_min REAL NOT NULL,
    pourcentage_max REAL NOT NULL,
    date_debut DATE NOT NULL,

    CHECK (pourcentage_min >= 0),
    CHECK (pourcentage_max >= 0)
);


PRAGMA foreign_keys = ON;

-- Table manquante pour stocker les interventions (plusieurs possibles par jour)
CREATE TABLE IF NOT EXISTS Intervention (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    affectation_id INTEGER NOT NULL,
    parcelle_id INTEGER NOT NULL,
    type_travail VARCHAR(100) NOT NULL,
    surface_realisee REAL NOT NULL,
    recette REAL NOT NULL,

    FOREIGN KEY (affectation_id) REFERENCES Affectation(id),
    FOREIGN KEY (parcelle_id) REFERENCES Parcelle(id)
);

-- 1. 3 chauffeurs (id 1 à 3)
INSERT INTO Chauffeur (prenom) VALUES
    ('Jean'),
    ('Paul'),
    ('Marc');

-- 2. 3 tracteurs (id 1 à 3)
INSERT INTO Tracteur (modele, recette_minimum) VALUES
    ('John Deere 6120M', 150000.0),
    ('Massey Ferguson 5710', 120000.0),
    ('New Holland T5.110', 135000.0);

-- Parcelles d'exemple (id 1 à 5)
INSERT INTO Parcelle (nom, surface) VALUES
    ('Parcelle Nord', 12.5),
    ('Parcelle Sud', 8.0),
    ('Champ des Collines', 15.0),
    ('Plaine Est', 10.0),
    ('Rive Ouest', 6.5);

-- Affectations sur 3 jours (2026-12-14, 2026-12-15, 2026-12-16)
-- Jour 1 : 2026-12-14 (id 1, 2, 3)
INSERT INTO Affectation (jour, tracteur_id, chauffeur_id) VALUES
    ('2026-12-14', 1, 1),
    ('2026-12-14', 2, 2),
    ('2026-12-14', 3, 3);

-- Jour 2 : 2026-12-15 (id 4, 5, 6)
INSERT INTO Affectation (jour, tracteur_id, chauffeur_id) VALUES
    ('2026-12-15', 1, 2),
    ('2026-12-15', 2, 3),
    ('2026-12-15', 3, 1);

-- Jour 3 : 2026-12-16 (id 7, 8, 9)
INSERT INTO Affectation (jour, tracteur_id, chauffeur_id) VALUES
    ('2026-12-16', 1, 3),
    ('2026-12-16', 2, 1),
    ('2026-12-16', 3, 2);

-- 3. 10 interventions réparties sur les 3 jours (4 + 3 + 3 = 10)
-- Jour 1 (affectation_id 1 à 3) : 4 interventions
INSERT INTO Intervention (affectation_id, parcelle_id, type_travail, surface_realisee, recette) VALUES
    (1, 1, 'Labour', 6.5, 97500.0),
    (1, 2, 'Hersage', 8.0, 64000.0),
    (2, 3, 'Semis', 7.5, 90000.0),
    (3, 4, 'Labour', 5.0, 75000.0);

-- Jour 2 (affectation_id 4 à 6) : 3 interventions
INSERT INTO Intervention (affectation_id, parcelle_id, type_travail, surface_realisee, recette) VALUES
    (4, 1, 'Labour', 6.0, 90000.0),
    (5, 3, 'Roulage', 7.5, 45000.0),
    (6, 5, 'Semis', 6.5, 78000.0);

-- Jour 3 (affectation_id 7 à 9) : 3 interventions
INSERT INTO Intervention (affectation_id, parcelle_id, type_travail, surface_realisee, recette) VALUES
    (7, 4, 'Hersage', 5.0, 40000.0),
    (8, 2, 'Semis', 8.0, 96000.0),
    (9, 3, 'Labour', 7.5, 112500.0);

ALTER TABLE Intervention
ADD COLUMN montant_gasoil REAL NOT NULL DEFAULT 0.0;

ALTER TABLE Intervention
RENAME COLUMN surface_realisee TO hectares_travailles;

ALTER TABLE Intervention
RENAME COLUMN recette TO montant_recette;