-- INF38215 — TP 2
-- Création des procédures, de la fonction, de journal_emprunt et des déclencheurs.
-- À exécuter juste après tp02_bibliotheque.sql.

DELIMITER $$

CREATE PROCEDURE livres_populaires(IN p_annee INT, IN p_min_emprunts INT)
BEGIN
    SELECT l.id_livre,
           l.titre,
           COUNT(*) AS nb_emprunts
    FROM emprunt e
    JOIN livre l ON l.id_livre = e.id_livre
    WHERE YEAR(e.date_emprunt) = p_annee
    GROUP BY l.id_livre, l.titre
    HAVING COUNT(*) >= p_min_emprunts
    ORDER BY nb_emprunts DESC, l.titre ASC;
END$$

CREATE FUNCTION frais_retard(p_id_emprunt INT)
RETURNS DECIMAL(6,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_prevue DATE;
    DECLARE v_effective DATE;
    DECLARE v_fin DATE;
    DECLARE v_jours INT;
    DECLARE v_frais DECIMAL(6,2);
    DECLARE v_trouve INT DEFAULT 0;

    SELECT COUNT(*) INTO v_trouve
    FROM emprunt
    WHERE id_emprunt = p_id_emprunt;

    IF v_trouve = 0 THEN
        RETURN NULL;
    END IF;

    SELECT date_retour_prevue, date_retour_effective
    INTO v_prevue, v_effective
    FROM emprunt
    WHERE id_emprunt = p_id_emprunt;

    SET v_fin = IFNULL(v_effective, CURDATE());
    SET v_jours = DATEDIFF(v_fin, v_prevue);

    IF v_jours IS NULL OR v_jours <= 0 THEN
        RETURN 0.00;
    END IF;

    SET v_frais = v_jours * 0.25;
    IF v_frais > 10.00 THEN
        SET v_frais = 10.00;
    END IF;

    RETURN v_frais;
END$$

CREATE PROCEDURE emprunter_livre(
    IN p_id_membre INT,
    IN p_id_livre INT,
    OUT p_message VARCHAR(200)
)
MODIFIES SQL DATA
BEGIN
    DECLARE v_actif TINYINT;
    DECLARE v_nb_dispo INT;
    DECLARE v_livre_existe INT DEFAULT 0;
    DECLARE v_en_cours INT;
    DECLARE v_id INT;

    SELECT actif INTO v_actif
    FROM membre
    WHERE id_membre = p_id_membre;

    IF v_actif IS NULL OR v_actif = 0 THEN
        SET p_message = 'Refusé : membre inexistant ou inactif';
    ELSE
        SELECT COUNT(*) INTO v_livre_existe
        FROM livre
        WHERE id_livre = p_id_livre;

        IF v_livre_existe = 0 THEN
            SET p_message = 'Refusé : livre inexistant';
        ELSE
            SELECT nb_disponibles INTO v_nb_dispo
            FROM livre
            WHERE id_livre = p_id_livre;

            IF v_nb_dispo = 0 THEN
                SET p_message = 'Refusé : aucun exemplaire disponible';
            ELSE
                SELECT COUNT(*) INTO v_en_cours
                FROM emprunt
                WHERE id_membre = p_id_membre
                  AND date_retour_effective IS NULL;

                IF v_en_cours >= 3 THEN
                    SET p_message = 'Refusé : limite de 3 emprunts en cours atteinte';
                ELSE
                    INSERT INTO emprunt (
                        id_membre, id_livre, date_emprunt, date_retour_prevue, date_retour_effective
                    ) VALUES (
                        p_id_membre,
                        p_id_livre,
                        CURDATE(),
                        DATE_ADD(CURDATE(), INTERVAL 14 DAY),
                        NULL
                    );
                    SET v_id = LAST_INSERT_ID();
                    SET p_message = CONCAT('Accepté : emprunt n° ', v_id);
                END IF;
            END IF;
        END IF;
    END IF;
END$$

DELIMITER ;

CREATE TABLE journal_emprunt (
    id_journal INT NOT NULL AUTO_INCREMENT,
    operation VARCHAR(20) NOT NULL,
    id_emprunt INT NOT NULL,
    ancienne_date_retour DATE NULL,
    nouvelle_date_retour DATE NULL,
    utilisateur VARCHAR(255) NOT NULL,
    horodatage DATETIME NOT NULL,
    PRIMARY KEY (id_journal)
);

DELIMITER $$

CREATE TRIGGER emprunt_before_insert_validation
BEFORE INSERT ON emprunt
FOR EACH ROW
BEGIN
    DECLARE v_actif TINYINT;
    DECLARE v_nb_dispo INT;

    SELECT actif INTO v_actif
    FROM membre
    WHERE id_membre = NEW.id_membre;

    IF v_actif IS NOT NULL AND v_actif = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Emprunt refusé : membre inactif';
    END IF;

    SELECT nb_disponibles INTO v_nb_dispo
    FROM livre
    WHERE id_livre = NEW.id_livre;

    IF v_nb_dispo IS NOT NULL AND v_nb_dispo <= 0
       AND NEW.date_retour_effective IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Emprunt refusé : aucun exemplaire disponible';
    END IF;
END$$

CREATE TRIGGER emprunt_after_insert_stock
AFTER INSERT ON emprunt
FOR EACH ROW
BEGIN
    IF NEW.date_retour_effective IS NULL THEN
        UPDATE livre
        SET nb_disponibles = nb_disponibles - 1
        WHERE id_livre = NEW.id_livre;
    END IF;
END$$

CREATE TRIGGER emprunt_after_update_stock
AFTER UPDATE ON emprunt
FOR EACH ROW
BEGIN
    IF OLD.date_retour_effective IS NULL
       AND NEW.date_retour_effective IS NOT NULL THEN
        UPDATE livre
        SET nb_disponibles = nb_disponibles + 1
        WHERE id_livre = NEW.id_livre;
    END IF;
END$$

CREATE TRIGGER emprunt_after_insert_journal
AFTER INSERT ON emprunt
FOR EACH ROW
BEGIN
    INSERT INTO journal_emprunt (
        operation, id_emprunt, ancienne_date_retour, nouvelle_date_retour,
        utilisateur, horodatage
    ) VALUES (
        'AJOUT', NEW.id_emprunt, NULL, NEW.date_retour_effective,
        USER(), NOW()
    );
END$$

CREATE TRIGGER emprunt_after_update_journal
AFTER UPDATE ON emprunt
FOR EACH ROW
BEGIN
    INSERT INTO journal_emprunt (
        operation, id_emprunt, ancienne_date_retour, nouvelle_date_retour,
        utilisateur, horodatage
    ) VALUES (
        'MODIFICATION', NEW.id_emprunt, OLD.date_retour_effective, NEW.date_retour_effective,
        USER(), NOW()
    );
END$$

CREATE TRIGGER emprunt_after_delete_journal
AFTER DELETE ON emprunt
FOR EACH ROW
BEGIN
    INSERT INTO journal_emprunt (
        operation, id_emprunt, ancienne_date_retour, nouvelle_date_retour,
        utilisateur, horodatage
    ) VALUES (
        'SUPPRESSION', OLD.id_emprunt, OLD.date_retour_effective, NULL,
        USER(), NOW()
    );
END$$

DELIMITER ;
