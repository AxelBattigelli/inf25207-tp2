-- INF38215 — TP 2
-- Tests des exercices 1 à 6.
-- À exécuter après tp02_bibliotheque.sql puis creation.sql.

-- Exercice 1
CALL livres_populaires(2025, 2);
CALL livres_populaires(2026, 3);

-- Exercice 2
SELECT frais_retard(1) AS frais_1,
       frais_retard(2) AS frais_2,
       frais_retard(4) AS frais_4,
       frais_retard(8) AS frais_8,
       frais_retard(999) AS frais_999;

-- Exercice 3
CALL emprunter_livre(7, 2, @m);
SELECT @m AS message_membre_7;
CALL emprunter_livre(1, 5, @m);
SELECT @m AS message_livre_5;
CALL emprunter_livre(2, 3, @m);
SELECT @m AS message_limite_membre_2;
CALL emprunter_livre(1, 2, @m);
SELECT @m AS message_accepte;

-- Exercice 4 : le dernier CALL a créé un emprunt en cours du livre 2
SELECT id_livre, nb_disponibles AS dispo_apres_emprunt
FROM livre
WHERE id_livre = 2;

SET @id_nouvel_emprunt = LAST_INSERT_ID();

UPDATE emprunt
SET date_retour_effective = CURDATE()
WHERE id_emprunt = @id_nouvel_emprunt;

SELECT id_livre, nb_disponibles AS dispo_apres_retour
FROM livre
WHERE id_livre = 2;

UPDATE emprunt
SET date_retour_effective = CURDATE()
WHERE id_emprunt = @id_nouvel_emprunt;

SELECT id_livre, nb_disponibles AS dispo_apres_second_retour
FROM livre
WHERE id_livre = 2;

-- Exercice 5 : INSERT direct refusé (le bloc capture le SIGNAL pour poursuivre le script)
DELIMITER $$
BEGIN NOT ATOMIC
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 @sqlstate = RETURNED_SQLSTATE, @msg = MESSAGE_TEXT;
        SELECT @sqlstate AS sqlstate_ex5, @msg AS message_ex5;
    END;

    INSERT INTO emprunt (id_membre, id_livre, date_emprunt, date_retour_prevue, date_retour_effective)
    VALUES (1, 5, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 14 DAY), NULL);
END $$
DELIMITER ;

SELECT COUNT(*) AS emprunts_livre_5_en_cours
FROM emprunt
WHERE id_livre = 5
  AND date_retour_effective IS NULL
  AND date_emprunt = CURDATE();

-- Exercice 6 : journal des opérations déjà produites, puis une suppression
SELECT operation, id_emprunt, ancienne_date_retour, nouvelle_date_retour, utilisateur, horodatage
FROM journal_emprunt
ORDER BY id_journal;

DELETE FROM emprunt
WHERE id_emprunt = @id_nouvel_emprunt;

SELECT operation, id_emprunt, ancienne_date_retour, nouvelle_date_retour
FROM journal_emprunt
WHERE id_emprunt = @id_nouvel_emprunt
ORDER BY id_journal;
