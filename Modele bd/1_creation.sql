USE CTF;

CREATE TABLE Participant(
   pseudo VARCHAR(50),
   mot_de_passe_hash VARCHAR(50),
   email VARCHAR(50),
   pays VARCHAR(50),
   date_inscription DATE,
   PRIMARY KEY(pseudo)
);

CREATE TABLE Evenement(
   id_evenement VARCHAR(50),
   nom VARCHAR(50) NOT NULL,
   description VARCHAR(511),
   debut DATETIME,
   fin DATETIME,
   PRIMARY KEY(id_evenement)
);

CREATE TABLE Epreuves(
   id_epreuve VARCHAR(50),
   niveau VARCHAR(50),
   titre VARCHAR(255),
   enonce VARCHAR(255),
   points INT,
   flag_hash VARCHAR(255),
   domaine VARCHAR(255),
   id_evenement VARCHAR(50) NOT NULL,
   PRIMARY KEY(id_epreuve),
   FOREIGN KEY(id_evenement) REFERENCES Evenement(id_evenement)
);

CREATE TABLE Soumission(
   id_soumission VARCHAR(50),
   date_heure DATETIME NOT NULL,
   flag_propose VARCHAR(255) NOT NULL,
   resultat VARCHAR(50) NOT NULL,
   id_epreuve VARCHAR(50) NOT NULL,
   PRIMARY KEY(id_soumission),
   FOREIGN KEY(id_epreuve) REFERENCES Epreuves(id_epreuve)
);

CREATE TABLE Indice(
   id_indice VARCHAR(50),
   texte VARCHAR(255) NOT NULL,
   cout INT,
   id_epreuve VARCHAR(50) NOT NULL,
   PRIMARY KEY(id_indice),
   FOREIGN KEY(id_epreuve) REFERENCES Epreuves(id_epreuve)
);

CREATE TABLE Organisateur(
   pseudo VARCHAR(50),
   pseudo_1 VARCHAR(50) NOT NULL,
   PRIMARY KEY(pseudo),
   UNIQUE(pseudo_1),
   FOREIGN KEY(pseudo_1) REFERENCES Participant(pseudo)
);

CREATE TABLE Joueur(
   pseudo VARCHAR(255),
   pseudo_1 VARCHAR(50) NOT NULL,
   PRIMARY KEY(pseudo),
   UNIQUE(pseudo_1),
   FOREIGN KEY(pseudo_1) REFERENCES Participant(pseudo)
);

CREATE TABLE Equipe(
   id_equipe INT,
   nom VARCHAR(50),
   pseudo VARCHAR(255) NOT NULL,
   PRIMARY KEY(id_equipe),
   FOREIGN KEY(pseudo) REFERENCES Joueur(pseudo)
);

CREATE TABLE rejoindre(
   pseudo VARCHAR(255),
   date_arrivee DATE,
   id_equipe INT NOT NULL,
   PRIMARY KEY(pseudo),
   FOREIGN KEY(pseudo) REFERENCES Joueur(pseudo),
   FOREIGN KEY(id_equipe) REFERENCES Equipe(id_equipe)
);

CREATE TABLE participer(
   id_equipe INT,
   id_evenement VARCHAR(50),
   date_inscription DATE NOT NULL,
   date_disqualification DATE,
   motif VARCHAR(255),
   PRIMARY KEY(id_equipe, id_evenement),
   FOREIGN KEY(id_equipe) REFERENCES Equipe(id_equipe),
   FOREIGN KEY(id_evenement) REFERENCES Evenement(id_evenement)
);

CREATE TABLE créer(
   id_evenement VARCHAR(50),
   date_création DATE,
   pseudo VARCHAR(50) NOT NULL,
   PRIMARY KEY(id_evenement),
   FOREIGN KEY(id_evenement) REFERENCES Evenement(id_evenement),
   FOREIGN KEY(pseudo) REFERENCES Organisateur(pseudo)
);

CREATE TABLE soumettre(
   id_soumission VARCHAR(50),
   pseudo VARCHAR(255) NOT NULL,
   PRIMARY KEY(id_soumission),
   FOREIGN KEY(id_soumission) REFERENCES Soumission(id_soumission),
   FOREIGN KEY(pseudo) REFERENCES Joueur(pseudo)
);

CREATE TABLE debloquer(
   id_equipe INT,
   id_indice VARCHAR(50),
   date_deblocage DATE,
   PRIMARY KEY(id_equipe, id_indice),
   FOREIGN KEY(id_equipe) REFERENCES Equipe(id_equipe),
   FOREIGN KEY(id_indice) REFERENCES Indice(id_indice)
);

CREATE TABLE rediger(
   id_epreuve VARCHAR(50),
   date_creation DATE,
   pseudo VARCHAR(50) NOT NULL,
   PRIMARY KEY(id_epreuve),
   FOREIGN KEY(id_epreuve) REFERENCES Epreuves(id_epreuve),
   FOREIGN KEY(pseudo) REFERENCES Organisateur(pseudo)
);
