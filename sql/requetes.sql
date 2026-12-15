SELECT partie.date_creation, partie.etat, vainqueur.nom AS vainqueur,
    (SELECT COUNT(*) FROM participation WHERE participation.id_partie = partie.id_partie) AS nb_participants
FROM partie
JOIN participation ON participation.id_partie = partie.id_partie
JOIN joueur ON joueur.id_joueur = participation.id_joueur
LEFT JOIN joueur AS vainqueur ON vainqueur.id_joueur = partie.id_vainqueur
WHERE joueur.pseudo = 'detective59'
ORDER BY partie.date_creation DESC;

SELECT joueur.pseudo,
    COUNT(participation.id_partie) AS nb_parties,
    COUNT(partie.id_partie) AS nb_victoires,
    IFNULL(ROUND(COUNT(partie.id_partie) / COUNT(participation.id_partie) * 100, 2), 0) AS taux_victoire
FROM joueur
LEFT JOIN participation ON participation.id_joueur = joueur.id_joueur
LEFT JOIN partie ON partie.id_partie = participation.id_partie AND partie.id_vainqueur = joueur.id_joueur
GROUP BY joueur.id_joueur, joueur.pseudo
ORDER BY taux_victoire DESC, joueur.pseudo;

SELECT categorie.libelle, carte.nom, COUNT(*) AS nb_propositions
FROM proposition_carte
JOIN carte ON carte.id_carte = proposition_carte.id_carte
JOIN categorie ON categorie.id_categorie = carte.id_categorie
GROUP BY categorie.libelle, carte.id_carte, carte.nom
ORDER BY categorie.libelle, nb_propositions DESC;

SELECT participation.id_partie, COUNT(*) AS nb_propositions
FROM proposition
JOIN participation ON participation.id_participation = proposition.id_participation
GROUP BY participation.id_partie
HAVING COUNT(*) >= ALL (
    SELECT COUNT(*)
    FROM proposition
    JOIN participation ON participation.id_participation = proposition.id_participation
    GROUP BY participation.id_partie
);

SELECT joueur.pseudo, COUNT(*) AS nb_parties_terminees
FROM joueur
JOIN participation ON participation.id_joueur = joueur.id_joueur
JOIN partie ON partie.id_partie = participation.id_partie
WHERE partie.etat = 'TERMINEE'
GROUP BY joueur.id_joueur, joueur.pseudo
HAVING COUNT(*) >= 3
ORDER BY nb_parties_terminees DESC, joueur.pseudo;
