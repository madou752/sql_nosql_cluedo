CREATE TABLE joueur (
    id_joueur INT AUTO_INCREMENT,
    pseudo VARCHAR(50) NOT NULL,
    nom VARCHAR(50) NOT NULL,
    prenom VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    CONSTRAINT pk_joueur PRIMARY KEY (id_joueur),
    CONSTRAINT uq_joueur_pseudo UNIQUE (pseudo)
) ENGINE = InnoDB;

CREATE TABLE categorie (
    id_categorie INT AUTO_INCREMENT,
    libelle VARCHAR(20) NOT NULL,
    CONSTRAINT pk_categorie PRIMARY KEY (id_categorie),
    CONSTRAINT uq_categorie_libelle UNIQUE (libelle)
) ENGINE = InnoDB;

CREATE TABLE carte (
    id_carte INT AUTO_INCREMENT,
    nom VARCHAR(50) NOT NULL,
    description VARCHAR(255) NOT NULL,
    id_categorie INT NOT NULL,
    CONSTRAINT pk_carte PRIMARY KEY (id_carte),
    CONSTRAINT uq_carte_nom UNIQUE (nom),
    CONSTRAINT fk_carte_categorie FOREIGN KEY (id_categorie) REFERENCES categorie (id_categorie)
) ENGINE = InnoDB;

CREATE TABLE partie (
    id_partie INT AUTO_INCREMENT,
    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_debut DATETIME NULL,
    date_fin DATETIME NULL,
    etat VARCHAR(20) NOT NULL DEFAULT 'EN_PREPARATION',
    id_vainqueur INT NULL,
    CONSTRAINT pk_partie PRIMARY KEY (id_partie),
    CONSTRAINT fk_partie_vainqueur FOREIGN KEY (id_vainqueur) REFERENCES joueur (id_joueur),
    CONSTRAINT ck_partie_etat CHECK (etat IN ('EN_PREPARATION', 'EN_COURS', 'TERMINEE', 'ABANDONNEE')),
    CONSTRAINT ck_partie_dates CHECK (date_debut >= date_creation AND date_fin >= date_creation AND date_fin >= date_debut),
    CONSTRAINT ck_partie_vainqueur CHECK (id_vainqueur IS NULL OR etat = 'TERMINEE')
) ENGINE = InnoDB;

CREATE TABLE participation (
    id_participation INT AUTO_INCREMENT,
    ordre_jeu INT NOT NULL,
    id_partie INT NOT NULL,
    id_joueur INT NOT NULL,
    CONSTRAINT pk_participation PRIMARY KEY (id_participation),
    CONSTRAINT uq_participation_joueur UNIQUE (id_partie, id_joueur),
    CONSTRAINT uq_participation_ordre UNIQUE (id_partie, ordre_jeu),
    CONSTRAINT fk_participation_partie FOREIGN KEY (id_partie) REFERENCES partie (id_partie),
    CONSTRAINT fk_participation_joueur FOREIGN KEY (id_joueur) REFERENCES joueur (id_joueur),
    CONSTRAINT ck_participation_ordre CHECK (ordre_jeu BETWEEN 1 AND 6)
) ENGINE = InnoDB;

CREATE TABLE proposition (
    id_proposition INT AUTO_INCREMENT,
    date_proposition DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_participation INT NOT NULL,
    id_refutateur INT NULL,
    id_carte_montree INT NULL,
    CONSTRAINT pk_proposition PRIMARY KEY (id_proposition),
    CONSTRAINT fk_proposition_participation FOREIGN KEY (id_participation) REFERENCES participation (id_participation),
    CONSTRAINT fk_proposition_refutateur FOREIGN KEY (id_refutateur) REFERENCES participation (id_participation),
    CONSTRAINT fk_proposition_carte_montree FOREIGN KEY (id_carte_montree) REFERENCES carte (id_carte),
    CONSTRAINT ck_proposition_refutation CHECK ((id_refutateur IS NULL) = (id_carte_montree IS NULL)),
    CONSTRAINT ck_proposition_refutateur CHECK (id_refutateur <> id_participation)
) ENGINE = InnoDB;

CREATE TABLE accusation (
    id_accusation INT AUTO_INCREMENT,
    date_accusation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    est_correcte BOOLEAN NOT NULL,
    id_participation INT NOT NULL,
    CONSTRAINT pk_accusation PRIMARY KEY (id_accusation),
    CONSTRAINT uq_accusation_participation UNIQUE (id_participation),
    CONSTRAINT fk_accusation_participation FOREIGN KEY (id_participation) REFERENCES participation (id_participation)
) ENGINE = InnoDB;

CREATE TABLE solution (
    id_partie INT NOT NULL,
    id_carte INT NOT NULL,
    CONSTRAINT pk_solution PRIMARY KEY (id_partie, id_carte),
    CONSTRAINT fk_solution_partie FOREIGN KEY (id_partie) REFERENCES partie (id_partie),
    CONSTRAINT fk_solution_carte FOREIGN KEY (id_carte) REFERENCES carte (id_carte)
) ENGINE = InnoDB;

CREATE TABLE posseder (
    id_participation INT NOT NULL,
    id_carte INT NOT NULL,
    CONSTRAINT pk_posseder PRIMARY KEY (id_participation, id_carte),
    CONSTRAINT fk_posseder_participation FOREIGN KEY (id_participation) REFERENCES participation (id_participation),
    CONSTRAINT fk_posseder_carte FOREIGN KEY (id_carte) REFERENCES carte (id_carte)
) ENGINE = InnoDB;

CREATE TABLE proposition_carte (
    id_proposition INT NOT NULL,
    id_carte INT NOT NULL,
    CONSTRAINT pk_proposition_carte PRIMARY KEY (id_proposition, id_carte),
    CONSTRAINT fk_proposition_carte_proposition FOREIGN KEY (id_proposition) REFERENCES proposition (id_proposition),
    CONSTRAINT fk_proposition_carte_carte FOREIGN KEY (id_carte) REFERENCES carte (id_carte)
) ENGINE = InnoDB;

CREATE TABLE accusation_carte (
    id_accusation INT NOT NULL,
    id_carte INT NOT NULL,
    CONSTRAINT pk_accusation_carte PRIMARY KEY (id_accusation, id_carte),
    CONSTRAINT fk_accusation_carte_accusation FOREIGN KEY (id_accusation) REFERENCES accusation (id_accusation),
    CONSTRAINT fk_accusation_carte_carte FOREIGN KEY (id_carte) REFERENCES carte (id_carte)
) ENGINE = InnoDB;
