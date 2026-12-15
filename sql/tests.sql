SELECT nb_victoires(1) AS sherlock, nb_victoires(2) AS la_fouine, nb_victoires(3) AS detective59, nb_victoires(999) AS joueur_inconnu;

SELECT verifier_accusation(1, 2, 11, 18) AS bonne_combinaison;
SELECT verifier_accusation(1, 2, 11, 14) AS mauvais_lieu;
SELECT verifier_accusation(1, 2, 2, 2) AS meme_carte_trois_fois;
SELECT verifier_accusation(999, 2, 11, 18) AS partie_inconnue;

CALL enregistrer_proposition(5, 3, 1, 7, 13);
CALL enregistrer_proposition(999, 3, 1, 7, 13);
CALL enregistrer_proposition(1, 3, 1, 7, 13);
CALL enregistrer_proposition(5, 2, 1, 7, 13);
CALL enregistrer_proposition(5, 3, 7, 1, 13);

CALL enregistrer_accusation(999, 5, 1, 7, 13);
CALL enregistrer_accusation(6, 2, 1, 7, 13);
CALL enregistrer_accusation(5, 2, 1, 7, 13);
CALL enregistrer_accusation(5, 5, 1, 7, 99);
CALL enregistrer_accusation(5, 5, 1, 7, 13);
CALL enregistrer_accusation(5, 5, 3, 12, 16);
CALL enregistrer_accusation(5, 6, 3, 12, 16);
CALL enregistrer_accusation(5, 3, 3, 12, 16);

SELECT partie.id_partie, partie.etat, partie.date_fin, joueur.pseudo AS vainqueur
FROM partie
JOIN joueur ON joueur.id_joueur = partie.id_vainqueur
WHERE partie.id_partie = 5;

SELECT nb_victoires(6) AS agatha;
