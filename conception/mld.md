# MLD - Cluedo

**Gras** : clé primaire. `#` : clé étrangère. `*` : champ facultatif.

- joueur (**id_joueur**, pseudo, nom, prenom, email)
- categorie (**id_categorie**, libelle)
- carte (**id_carte**, nom, description, #id_categorie)
- partie (**id_partie**, date_creation, date_debut\*, date_fin\*, etat, #id_vainqueur\*)
- participation (**id_participation**, ordre_jeu, #id_partie, #id_joueur)
- proposition (**id_proposition**, date_proposition, #id_participation, #id_refutateur\*, #id_carte_montree\*)
- accusation (**id_accusation**, date_accusation, est_correcte, #id_participation)
- solution (**#id_partie, #id_carte**)
- posseder (**#id_participation, #id_carte**)
- proposition_carte (**#id_proposition, #id_carte**)
- accusation_carte (**#id_accusation, #id_carte**)

## Unicité

- joueur : pseudo
- categorie : libelle
- carte : nom
- participation : (id_partie, id_joueur) et (id_partie, ordre_jeu)
- accusation : id_participation

## Clés renommées par rapport au MLD de Looping

| Table | Association du MCD | Nom dans Looping | Nom retenu |
|---|---|---|---|
| partie | gagner | id_joueur | id_vainqueur |
| proposition | refuter | id_participation ou id_participation_1 | id_refutateur |
| proposition | montrer | id_carte | id_carte_montree |