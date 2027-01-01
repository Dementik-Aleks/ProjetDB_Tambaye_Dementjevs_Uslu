

-- =====================  PROJECTIONS ET SÉLECTIONS  ===================

-- Q1  Pays représentés sur la plateforme (valeurs uniques, triées)
SELECT DISTINCT pays
FROM Participant
ORDER BY pays;

-- Q2  Participants français inscrits avant le 1er avril 2025, du plus ancien au plus récent
SELECT pseudo, pays, date_inscription
FROM Participant
WHERE pays = 'France' AND date_inscription < '2025-04-01'
ORDER BY date_inscription, pseudo;

-- Q3  Épreuves difficiles des domaines Web ou Cryptographie, les plus rentables d'abord
SELECT titre, domaine, niveau, points
FROM Epreuves
WHERE niveau = 'difficile' AND domaine IN ('Web', 'Cryptographie')
ORDER BY points DESC, titre;

-- Q4  Événements organisés à partir de 2026, dans l'ordre chronologique
SELECT nom, debut, fin
FROM Evenement
WHERE debut >= '2026-01-01'
ORDER BY debut;

-- Q5  Les différents coûts d'indices pratiqués (valeurs uniques, triées)
SELECT DISTINCT cout
FROM Indice
ORDER BY cout;

-- Q6 Disqualifications prononcées, de la plus ancienne à la plus récente
SELECT id_equipe, id_evenement, date_disqualification, motif
FROM participer
WHERE date_disqualification IS NOT NULL
ORDER BY date_disqualification;

-- Q7 Équipes dont le nom contient « Lynx », par ordre alphabétique
SELECT id_equipe, nom
FROM Equipe
WHERE nom LIKE '%Lynx%'
ORDER BY nom;

-- ==================  AGRÉGATS, GROUP BY ET HAVING  ===================

-- Q8  Pays comptant au moins 5 participants
SELECT pays, COUNT(*) AS nb_participants
FROM Participant
GROUP BY pays
HAVING COUNT(*) >= 5
ORDER BY nb_participants DESC, pays;

-- Q9  Statistiques des épreuves par niveau (nombre, points moyen, min, max)
SELECT niveau,
       COUNT(*)    AS nb_epreuves,
       AVG(points) AS points_moyens,
       MIN(points) AS points_min,
       MAX(points) AS points_max
FROM Epreuves
GROUP BY niveau
ORDER BY points_moyens;

-- Q10  Domaines proposant au moins 10 épreuves
SELECT domaine, COUNT(*) AS nb_epreuves, SUM(points) AS total_points
FROM Epreuves
GROUP BY domaine
HAVING COUNT(*) >= 10
ORDER BY nb_epreuves DESC, domaine;

-- Q11  Épreuves disposant d'au moins 3 indices, avec le coût cumulé de ces indices
SELECT id_epreuve, COUNT(*) AS nb_indices, SUM(cout) AS cout_total
FROM Indice
GROUP BY id_epreuve
HAVING COUNT(*) >= 3
ORDER BY cout_total DESC, id_epreuve;

-- Q12  Équipes comptant au moins 4 membres
SELECT id_equipe, COUNT(*) AS nb_membres
FROM rejoindre
GROUP BY id_equipe
HAVING COUNT(*) >= 4
ORDER BY nb_membres DESC, id_equipe;

-- ============================  JOINTURES  ============================

-- Q13  Chaque équipe avec son capitaine (pseudo, e-mail, pays)
SELECT e.nom AS equipe, p.pseudo AS capitaine, p.email, p.pays
FROM Equipe e
JOIN Joueur j      ON j.pseudo = e.pseudo
JOIN Participant p ON p.pseudo = j.pseudo_1
ORDER BY e.nom;

-- Q14  Membres de l'équipe « Les Lynx Furtifs » avec leur date d'arrivée
SELECT e.nom AS equipe, p.pseudo, p.pays, r.date_arrivee
FROM Equipe e
JOIN rejoindre r   ON r.id_equipe = e.id_equipe
JOIN Joueur j      ON j.pseudo = r.pseudo
JOIN Participant p ON p.pseudo = j.pseudo_1
WHERE e.nom = 'Les Lynx Furtifs'
ORDER BY r.date_arrivee, p.pseudo;

-- Q15  Épreuves difficiles validées pendant l'événement EV05 (équipe, joueur, date)
SELECT e.nom AS equipe, r.pseudo AS joueur, ep.titre AS epreuve, s.date_heure
FROM Soumission s
JOIN soumettre st ON st.id_soumission = s.id_soumission
JOIN rejoindre r  ON r.pseudo = st.pseudo
JOIN Equipe e     ON e.id_equipe = r.id_equipe
JOIN Epreuves ep  ON ep.id_epreuve = s.id_epreuve
WHERE s.resultat = 'valide'
  AND ep.niveau = 'difficile'
  AND ep.id_evenement = 'EV05'
ORDER BY s.date_heure;

-- Q16  Équipes disqualifiées avec le nom de l'événement et le motif
SELECT e.nom AS equipe, ev.nom AS evenement, p.date_disqualification, p.motif
FROM participer p
JOIN Equipe e     ON e.id_equipe = p.id_equipe
JOIN Evenement ev ON ev.id_evenement = p.id_evenement
WHERE p.date_disqualification IS NOT NULL
ORDER BY p.date_disqualification;

-- Q17  Points gagnés dans l'événement EV05 par les équipes non disqualifiées
--           ayant au moins 500 points (une épreuve n'est validée qu'une fois par équipe)
SELECT e.nom AS equipe, SUM(ep.points) AS points_gagnes
FROM Soumission s
JOIN soumettre st ON st.id_soumission = s.id_soumission
JOIN rejoindre r  ON r.pseudo = st.pseudo
JOIN Equipe e     ON e.id_equipe = r.id_equipe
JOIN Epreuves ep  ON ep.id_epreuve = s.id_epreuve
JOIN participer p ON p.id_equipe = e.id_equipe AND p.id_evenement = ep.id_evenement
WHERE s.resultat = 'valide'
  AND ep.id_evenement = 'EV05'
  AND p.date_disqualification IS NULL
GROUP BY e.id_equipe, e.nom
HAVING SUM(ep.points) >= 500
ORDER BY points_gagnes DESC, e.nom;

-- Q18  Joueurs les plus actifs : au moins 40 soumissions, dont le nombre de validées
SELECT st.pseudo AS joueur,
       COUNT(*)                   AS nb_soumissions,
       SUM(s.resultat = 'valide') AS nb_valides
FROM soumettre st
JOIN Soumission s ON s.id_soumission = st.id_soumission
GROUP BY st.pseudo
HAVING COUNT(*) >= 40
ORDER BY nb_soumissions DESC, joueur;

-- Q19  Événements ayant réuni au moins 15 équipes
SELECT ev.nom AS evenement, COUNT(*) AS nb_equipes
FROM Evenement ev
JOIN participer p ON p.id_evenement = ev.id_evenement
GROUP BY ev.id_evenement, ev.nom
HAVING COUNT(*) >= 15
ORDER BY nb_equipes DESC, ev.nom;

-- Q20  Épreuves ayant reçu au moins 50 soumissions, avec leur taux de réussite (%)
SELECT ep.titre AS epreuve, ep.niveau,
       COUNT(*)                                        AS nb_soumissions,
       SUM(s.resultat = 'valide')                      AS nb_valides,
       ROUND(100 * SUM(s.resultat = 'valide') / COUNT(*), 1) AS taux_reussite
FROM Epreuves ep
JOIN Soumission s ON s.id_epreuve = ep.id_epreuve
GROUP BY ep.id_epreuve, ep.titre, ep.niveau
HAVING COUNT(*) >= 50
ORDER BY taux_reussite, ep.titre;

-- Q21  Équipes ayant dépensé au moins 500 points en indices
SELECT e.nom AS equipe, COUNT(*) AS nb_indices, SUM(i.cout) AS cout_total
FROM Equipe e
JOIN debloquer d ON d.id_equipe = e.id_equipe
JOIN Indice i    ON i.id_indice = d.id_indice
GROUP BY e.id_equipe, e.nom
HAVING SUM(i.cout) >= 500
ORDER BY cout_total DESC, e.nom;
