CREATE FUNCTION nb_victoires(joueur_id INT)
RETURNS INT
READS SQL DATA
RETURN (SELECT COUNT(*) FROM partie WHERE partie.id_vainqueur = joueur_id);

CREATE FUNCTION verifier_accusation(partie_id INT, suspect_id INT, arme_id INT, lieu_id INT)
RETURNS BOOLEAN
READS SQL DATA
RETURN (
    SELECT COUNT(*) = 3
    FROM solution
    WHERE solution.id_partie = partie_id
    AND solution.id_carte IN (suspect_id, arme_id, lieu_id)
);

DELIMITER //

CREATE PROCEDURE enregistrer_proposition(partie_id INT, joueur_id INT, suspect_id INT, arme_id INT, lieu_id INT)
BEGIN
    DECLARE etat_partie VARCHAR(20);
    DECLARE participation_id INT;
    DECLARE proposition_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT etat INTO etat_partie FROM partie WHERE id_partie = partie_id;

    IF etat_partie IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cette partie n''existe pas';
    END IF;

    IF etat_partie <> 'EN_COURS' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cette partie n''est pas en cours';
    END IF;

    SELECT id_participation INTO participation_id
    FROM participation
    WHERE id_partie = partie_id AND id_joueur = joueur_id;

    IF participation_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ce joueur ne participe pas à cette partie';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM carte
        JOIN categorie ON categorie.id_categorie = carte.id_categorie
        WHERE (carte.id_carte = suspect_id AND categorie.libelle = 'Suspect')
        OR (carte.id_carte = arme_id AND categorie.libelle = 'Arme')
        OR (carte.id_carte = lieu_id AND categorie.libelle = 'Lieu')
    ) <> 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Il faut un suspect, une arme et un lieu valides';
    END IF;

    START TRANSACTION;

    INSERT INTO proposition (id_participation) VALUES (participation_id);
    SET proposition_id = LAST_INSERT_ID();

    INSERT INTO proposition_carte (id_proposition, id_carte) VALUES
        (proposition_id, suspect_id),
        (proposition_id, arme_id),
        (proposition_id, lieu_id);

    COMMIT;

    SELECT 'Proposition enregistrée' AS resultat;
END //

CREATE PROCEDURE enregistrer_accusation(partie_id INT, joueur_id INT, suspect_id INT, arme_id INT, lieu_id INT)
BEGIN
    DECLARE etat_partie VARCHAR(20);
    DECLARE participation_id INT;
    DECLARE accusation_id INT;
    DECLARE correcte BOOLEAN;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT etat INTO etat_partie FROM partie WHERE id_partie = partie_id;

    IF etat_partie IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cette partie n''existe pas';
    END IF;

    IF etat_partie <> 'EN_COURS' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cette partie n''est pas en cours';
    END IF;

    SELECT id_participation INTO participation_id
    FROM participation
    WHERE id_partie = partie_id AND id_joueur = joueur_id;

    IF participation_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ce joueur ne participe pas à cette partie';
    END IF;

    IF EXISTS (SELECT * FROM accusation WHERE id_participation = participation_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ce joueur a déjà fait une accusation dans cette partie';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM carte
        JOIN categorie ON categorie.id_categorie = carte.id_categorie
        WHERE (carte.id_carte = suspect_id AND categorie.libelle = 'Suspect')
        OR (carte.id_carte = arme_id AND categorie.libelle = 'Arme')
        OR (carte.id_carte = lieu_id AND categorie.libelle = 'Lieu')
    ) <> 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Il faut un suspect, une arme et un lieu valides';
    END IF;

    SET correcte = verifier_accusation(partie_id, suspect_id, arme_id, lieu_id);

    START TRANSACTION;

    INSERT INTO accusation (est_correcte, id_participation) VALUES (correcte, participation_id);
    SET accusation_id = LAST_INSERT_ID();

    INSERT INTO accusation_carte (id_accusation, id_carte) VALUES
        (accusation_id, suspect_id),
        (accusation_id, arme_id),
        (accusation_id, lieu_id);

    IF correcte THEN
        UPDATE partie
        SET etat = 'TERMINEE', date_fin = NOW(), id_vainqueur = joueur_id
        WHERE id_partie = partie_id;
    END IF;

    COMMIT;

    IF correcte THEN
        SELECT 'Accusation correcte, la partie est gagnée' AS resultat;
    ELSE
        SELECT 'Accusation incorrecte, le joueur ne peut plus accuser' AS resultat;
    END IF;
END //

DELIMITER ;
