-- =====================================================================
-- Bases de données II - TP : co-routines stockées, déclencheurs et Hibernate
-- Script de création et de peuplement de la base « bibliotheque »
-- SGBD visé : MariaDB 10.6+ (ou MySQL 8.0+)
-- Exécution avec la ligne de commande : mysql -u root -p < tp02_bibliotheque.sql
-- =====================================================================

DROP DATABASE IF EXISTS bibliotheque;
CREATE DATABASE bibliotheque CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bibliotheque;

-- ---------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------
CREATE TABLE membre (
  id_membre        INT          NOT NULL AUTO_INCREMENT,
  nom              VARCHAR(50)  NOT NULL,
  prenom           VARCHAR(50)  NOT NULL,
  courriel         VARCHAR(100) NOT NULL,
  date_inscription DATE         NOT NULL,
  actif            TINYINT(1)   NOT NULL DEFAULT 1,
  PRIMARY KEY (id_membre),
  UNIQUE KEY uk_membre_courriel (courriel)
) ENGINE = InnoDB;

CREATE TABLE livre (
  id_livre          INT          NOT NULL AUTO_INCREMENT,
  isbn              VARCHAR(13)  NOT NULL,
  titre             VARCHAR(150) NOT NULL,
  auteur            VARCHAR(100) NOT NULL,
  annee_publication SMALLINT     NULL,
  nb_exemplaires    INT          NOT NULL,
  nb_disponibles    INT          NOT NULL,
  PRIMARY KEY (id_livre),
  UNIQUE KEY uk_livre_isbn (isbn)
) ENGINE = InnoDB;

CREATE TABLE emprunt (
  id_emprunt            INT  NOT NULL AUTO_INCREMENT,
  id_membre             INT  NOT NULL,
  id_livre              INT  NOT NULL,
  date_emprunt          DATE NOT NULL,
  date_retour_prevue    DATE NOT NULL,
  date_retour_effective DATE NULL,
  PRIMARY KEY (id_emprunt),
  KEY idx_emprunt_membre (id_membre),
  KEY idx_emprunt_livre (id_livre),
  CONSTRAINT fk_emprunt_membre FOREIGN KEY (id_membre) REFERENCES membre (id_membre)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_emprunt_livre FOREIGN KEY (id_livre) REFERENCES livre (id_livre)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Données (fictives ; les ISBN sont inventés)
-- ---------------------------------------------------------------------
INSERT INTO membre (id_membre, nom, prenom, courriel, date_inscription, actif) VALUES
  (1, 'Tremblay', 'Julie',   'julie.tremblay@exemple.ca',   '2024-09-03', 1),
  (2, 'Gagnon',   'Marc',    'marc.gagnon@exemple.ca',      '2024-09-10', 1),
  (3, 'Roy',      'Amélie',  'amelie.roy@exemple.ca',       '2024-10-01', 1),
  (4, 'Côté',     'Samuel',  'samuel.cote@exemple.ca',      '2024-11-15', 1),
  (5, 'Bouchard', 'Léa',     'lea.bouchard@exemple.ca',     '2025-01-08', 1),
  (6, 'Gauthier', 'Olivier', 'olivier.gauthier@exemple.ca', '2025-02-20', 1),
  (7, 'Morin',    'Chloé',   'chloe.morin@exemple.ca',      '2025-03-12', 0),
  (8, 'Lavoie',   'Thomas',  'thomas.lavoie@exemple.ca',    '2025-08-25', 1);

-- nb_disponibles tient compte des emprunts en cours (date_retour_effective IS NULL)
INSERT INTO livre (id_livre, isbn, titre, auteur, annee_publication, nb_exemplaires, nb_disponibles) VALUES
  (1,  '9780000000011', 'Le Petit Prince',                      'Antoine de Saint-Exupéry', 1943, 3, 2),
  (2,  '9780000000028', 'Bonheur d''occasion',                  'Gabrielle Roy',            1945, 2, 2),
  (3,  '9780000000035', 'Maria Chapdelaine',                    'Louis Hémon',              1913, 2, 2),
  (4,  '9780000000042', 'Kamouraska',                           'Anne Hébert',              1970, 1, 1),
  (5,  '9780000000059', 'L''Étranger',                          'Albert Camus',             1942, 1, 0),
  (6,  '9780000000066', 'Les Misérables',                       'Victor Hugo',              1862, 2, 2),
  (7,  '9780000000073', 'Vingt mille lieues sous les mers',     'Jules Verne',              1870, 2, 1),
  (8,  '9780000000080', 'Le Survenant',                         'Germaine Guèvremont',      1945, 1, 1),
  (9,  '9780000000097', 'Agaguk',                               'Yves Thériault',           1958, 1, 1),
  (10, '9780000000103', 'Les Belles-sœurs',                     'Michel Tremblay',          1968, 2, 2),
  (11, '9780000000110', 'Clean Code',                           'Robert C. Martin',         2008, 3, 2),
  (12, '9780000000127', 'Introduction to Algorithms',           'Thomas H. Cormen et al.',  2009, 2, 1);

INSERT INTO emprunt (id_emprunt, id_membre, id_livre, date_emprunt, date_retour_prevue, date_retour_effective) VALUES
  -- 2025
  (1,  1, 1,  '2025-01-10', '2025-01-24', '2025-01-20'),
  (2,  2, 1,  '2025-02-03', '2025-02-17', '2025-02-25'),
  (3,  3, 11, '2025-02-15', '2025-03-01', '2025-02-28'),
  (4,  4, 11, '2025-03-02', '2025-03-16', '2025-04-10'),
  (5,  5, 2,  '2025-03-20', '2025-04-03', '2025-04-01'),
  (6,  1, 11, '2025-04-05', '2025-04-19', '2025-04-18'),
  (7,  6, 1,  '2025-05-12', '2025-05-26', '2025-05-26'),
  (8,  3, 6,  '2025-06-01', '2025-06-15', '2025-08-30'),
  (9,  8, 12, '2025-09-08', '2025-09-22', '2025-09-21'),
  (10, 2, 12, '2025-09-25', '2025-10-09', '2025-10-09'),
  (11, 4, 1,  '2025-10-14', '2025-10-28', '2025-11-02'),
  (12, 5, 11, '2025-11-03', '2025-11-17', '2025-11-15'),
  -- 2026
  (13, 1, 4,  '2026-01-12', '2026-01-26', '2026-01-22'),
  (14, 6, 4,  '2026-02-02', '2026-02-16', '2026-02-20'),
  (15, 3, 1,  '2026-02-10', '2026-02-24', '2026-02-23'),
  (16, 8, 11, '2026-03-01', '2026-03-15', '2026-03-14'),
  (17, 2, 10, '2026-04-04', '2026-04-18', '2026-04-17'),
  (18, 5, 4,  '2026-05-09', '2026-05-23', '2026-05-30'),
  (19, 4, 12, '2026-06-15', '2026-06-29', '2026-06-29'),
  -- emprunts en cours
  (20, 2, 1,  '2026-11-02', '2026-11-16', NULL),
  (21, 2, 5,  '2026-11-10', '2026-11-24', NULL),
  (22, 2, 11, '2026-11-16', '2026-11-30', NULL),
  (23, 3, 7,  '2026-11-18', '2026-12-02', NULL),
  (24, 6, 12, '2026-11-20', '2026-12-04', NULL);

ALTER TABLE emprunt AUTO_INCREMENT = 25;
