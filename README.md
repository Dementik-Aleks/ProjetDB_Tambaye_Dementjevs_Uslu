# Projet XTI107 – Base de données pour une plateforme de CTF
 
**Partie 1 : conception du MCD (méthode MERISE)**
 
- **Sujet choisi** : n°1 – CTF (Capture The Flag)
- **Groupe** : [Prénom NOM], [Prénom NOM], [Prénom NOM]
- **Outil de modélisation** : Looping (fichier source : [`Looping1.loo`](MCD/Looping1.loo))
 
---
 
## Sommaire
 
1. [Présentation du projet](#1-présentation-du-projet)
2. [Le MCD](#2-le-mcd)
3. [Dictionnaire de données](#3-dictionnaire-de-données)
4. [Associations et cardinalités](#4-associations-et-cardinalités)
5. [Choix de modélisation](#5-choix-de-modélisation)
6. [Justification de la 3FN](#6-justification-de-la-3fn)
7. [Règles de gestion non exprimables dans le MCD](#7-règles-de-gestion-non-exprimables-dans-le-mcd)
8. [Organisation du travail](#8-organisation-du-travail)
9. [Structure du dépôt](#9-structure-du-dépôt)
 
---
 
## 1. Présentation du projet
 
Une association étudiante de cybersécurité souhaite organiser des CTF toute l'année sur sa propre plateforme. Des équipes de joueurs s'inscrivent à des événements, résolvent des épreuves en soumettant des flags, peuvent débloquer des indices contre une pénalité de points, et sont classées selon leur score.
 
Cette première partie consiste à produire un **MCD normalisé en 3FN** qui couvre toutes les règles de gestion de l'énoncé. Les parties suivantes en dériveront le MLD, le MPD (SQL), le jeu de données et les requêtes DML.
 
---
 
## 2. Le MCD
 
![MCD de la plateforme CTF](images/MCD.png)
 
> Notation : les cardinalités `(min,max)` sont écrites du côté de l'entité concernée.
 
---
 
## 3. Dictionnaire de données
 
Les identifiants sont soulignés dans le MCD ; ils sont indiqués ici en **gras**.
 
### Participant
 
| Attribut | Description | Remarque |
|---|---|---|
| **pseudo** | Pseudo du participant | Identifiant, unique |
| mot_de_passe_hash | Empreinte hachée du mot de passe | Chaîne de taille fixe, jamais le mot de passe en clair |
| email | Adresse e-mail | Unique |
| pays | Pays du participant | Facultatif |
| date_inscription | Date d'inscription sur la plateforme | |
 
### Joueur et Organisateur
 
Chacune de ces deux entités ne porte que l'identifiant **pseudo**, qui est celui du participant correspondant.
 
### Equipe
 
| Attribut | Description | Remarque |
|---|---|---|
| **id_equipe** | Identifiant de l'équipe | |
| nom | Nom de l'équipe | Unique |
 
### Evenement
 
| Attribut | Description |
|---|---|
| **id_evenement** | Identifiant de l'événement |
| nom | Nom de l'événement |
| description | Description |
| debut | Date et heure de début |
| fin | Date et heure de fin |
 
### Epreuves
 
| Attribut | Description | Remarque |
|---|---|---|
| **id_epreuve** | Identifiant de l'épreuve | |
| titre | Titre | |
| enonce | Énoncé | |
| niveau | Difficulté | `facile`, `moyen` ou `difficile` |
| points | Points rapportés par l'épreuve | |
| flag_hash | Flag attendu, stocké haché | |
| domaine | Domaine de cybersécurité | Web, Cryptographie, Reverse engineering, Forensics, OSINT… |
 
### Soumission
 
| Attribut | Description | Remarque |
|---|---|---|
| **id_soumission** | Identifiant de la tentative | |
| date_heure | Date et heure de la tentative | |
| flag_propose | Flag proposé par le joueur | |
| resultat | Résultat de la tentative | `valide` ou `invalide` |
 
### Indice
 
| Attribut | Description |
|---|---|
| **id_indice** | Identifiant de l'indice |
| texte | Texte de l'indice |
| cout | Coût en points du déblocage |
 
---
 
## 4. Associations et cardinalités
 
| Association | Entités reliées (cardinalités) | Attributs portés | Règle de gestion traduite |
|---|---|---|---|
| **devenir** | Joueur (1,1) – Participant (0,1) | | Un joueur est un participant |
| **etre** | Organisateur (1,1) – Participant (0,1) | | Un organisateur est un participant |
| **rejoindre** | Joueur (0,1) – Equipe (1,5) | date_arrivee | Un joueur est dans une seule équipe à la fois (ou aucune) ; une équipe a de 1 à 5 membres |
| **diriger** | Joueur (0,n) – Equipe (1,1) | | Une équipe est créée par un seul joueur, qui en est le capitaine |
| **participer** | Equipe (0,n) – Evenement (0,n) | date_inscription, date_disqualification, motif | Inscription d'une équipe à un événement, et disqualification éventuelle |
| **créer** | Organisateur (0,n) – Evenement (1,1) | date_creation | Un événement est créé par un seul organisateur |
| **rédiger** | Organisateur (0,n) – Epreuves (1,1) | date_creation | Une épreuve est créée par un organisateur |
| **proposer** | Evenement (1,n) – Epreuves (1,1) | | Un événement propose au moins une épreuve ; une épreuve appartient à un seul événement |
| **soumettre** | Joueur (0,n) – Soumission (1,1) | | Une tentative est faite par un joueur |
| **recevoir** | Epreuves (0,n) – Soumission (1,1) | | Une tentative porte sur une épreuve |
| **appartenir** | Epreuves (0,n) – Indice (1,1) | | Une épreuve a de 0 à plusieurs indices |
| **debloquer** | Equipe (0,n) – Indice (0,n) | date_deblocage | Une équipe débloque des indices |
 
---
 
## 5. Choix de modélisation
 
### 5.1 Participant, Joueur et Organisateur
 
L'énoncé impose qu'un participant soit **soit joueur, soit organisateur**. Plusieurs modélisations étaient possibles.
 
- **Un attribut `role` dans Participant** aurait été le plus simple, mais il aurait empêché d'exprimer par les cardinalités que *seuls les joueurs* rejoignent une équipe, dirigent une équipe ou soumettent des flags, et que *seuls les organisateurs* créent des événements et des épreuves. Ces règles auraient été reportées dans des contraintes externes.
- **Deux entités distinctes**, Joueur et Organisateur, reliées à Participant par des associations (1,1)–(0,1), permettent de rattacher chaque association à la bonne population. Par exemple « rédiger » ne concerne que Organisateur. L'identifiant (`pseudo`) est partagé : il devient une clé étrangère lors du passage au MLD, sans duplication d'information.
 
Le prix de ce choix est que l'**exclusivité** (un participant ne peut pas être à la fois joueur et organisateur) n'est pas garantie par le MCD. Elle sera imposée plus tard par une contrainte (voir [§7](#7-règles-de-gestion-non-exprimables-dans-le-mcd)).
 
### 5.2 Le capitaine : une association, pas un attribut
 
Stocker le capitaine dans un attribut de Equipe aurait créé une redondance avec le lien entre l'équipe et ses membres, et aurait permis un capitaine inexistant. Utiliser l'association **diriger**, de cardinalité (1,1) côté Equipe, garantit que chaque équipe a **exactement un** capitaine et que celui-ci est un joueur existant. Cette association deviendra une clé étrangère dans Equipe au MLD.
 
### 5.3 L'appartenance à une équipe : « rejoindre » avec `date_arrivee`
 
La date d'arrivée dépend du couple (joueur, équipe) : c'est une propriété de l'association, pas de l'une des entités. La cardinalité (0,1) côté Joueur exprime la règle « une seule équipe à la fois (ou aucune) », et la cardinalité (1,5) côté Equipe exprime directement « entre 1 et 5 membres ».
 
On ne stocke donc **pas** de `nb_membres` dans Equipe : cette valeur se déduit du nombre de joueurs liés à l'équipe, et la conserver demanderait de la mettre à jour à chaque arrivée ou départ, avec un risque d'incohérence.
 
### 5.4 Pas d'entités Score ni Classement
 
Le score et le classement sont des **données calculées**. Les stocker serait une redondance : elles deviendraient fausses dès qu'une soumission est validée ou qu'un indice est débloqué. Les relations existantes suffisent à les obtenir par requête :
 
- **Points gagnés** par une équipe pour un événement : somme des `points` des épreuves *distinctes* de cet événement pour lesquelles au moins une soumission au résultat `valide` a été faite par un membre de l'équipe. Le « distinct » garantit qu'une épreuve n'est comptée qu'une seule fois, même si plusieurs membres la valident.
- **Points perdus** : somme des `cout` des indices débloqués par l'équipe (association *debloquer*).
- **Score** = points gagnés − points perdus.
- **Classement d'un événement** : équipes triées par score décroissant, **hors équipes disqualifiées** (celles dont `date_disqualification` est renseignée dans *participer*). En cas d'égalité, on classe d'abord l'équipe qui a atteint son score en premier, c'est-à-dire celle dont la dernière validation utile (`date_heure` de la soumission) est la plus ancienne.
 
Ces calculs seront écrits en SQL en partie 2 (requête ou vue).
 
### 5.5 Soumission : une entité plutôt qu'une association avec attributs
 
Un joueur peut tenter **plusieurs fois** la même épreuve. Une association porteuse d'attributs entre Joueur et Epreuves ne permettrait de conserver qu'**une seule** occurrence par couple (joueur, épreuve), puisque le couple en serait l'identifiant. Faire de la tentative une **entité** dotée de son propre identifiant `id_soumission` permet d'en conserver autant que nécessaire, avec leur date, le flag proposé et le résultat. Les associations *soumettre* et *recevoir* en (1,1) lient chaque tentative à un joueur et à une épreuve.
 
Le résultat est un seul attribut `resultat` (valide/invalide) plutôt que deux attributs, car il s'agit d'une seule information à deux valeurs possibles. L'événement et l'équipe ne sont pas stockés dans la soumission : ils se déduisent de l'épreuve (qui appartient à un seul événement) et de l'équipe actuelle du joueur.
 
### 5.6 Indice : une entité dépendante de l'épreuve, un déblocage par association
 
Un indice est un objet propre (texte, coût) qui appartient à une seule épreuve : *appartenir* est en (1,1) côté Indice, ce qui impose qu'aucun indice n'existe sans épreuve. Le **déblocage** est en revanche un événement ponctuel qui lie une équipe à un indice à une date donnée. Une équipe ne débloquant un indice qu'une seule fois, le couple (équipe, indice) identifie le déblocage : une **association avec attribut** `date_deblocage` suffit, sans entité supplémentaire.
 
### 5.7 Inscription et disqualification dans la même association « participer »
 
L'inscription d'une équipe à un événement et sa disqualification éventuelle concernent le **même couple** (équipe, événement). On porte donc `date_inscription` et, de façon facultative, `date_disqualification` et `motif` par l'association *participer*.
 
Les alternatives étaient :
 
- une **association ternaire** Organisateur–Equipe–Evenement, qui aurait permis de conserver l'organisateur ayant prononcé la sanction, mais l'énoncé ne demande pas cette information et la ternaire alourdit le modèle et le MLD ;
- une **entité Disqualification**, inutile puisqu'une équipe ne peut être disqualifiée qu'une fois d'un événement donné.
 
Les deux attributs facultatifs sont renseignés ensemble ou pas du tout (voir [§7](#7-règles-de-gestion-non-exprimables-dans-le-mcd)). Une équipe disqualifiée garde son inscription mais sort du classement.
 
### 5.8 Créateur d'un événement et d'une épreuve : deux associations séparées
 
Créer un événement et rédiger une épreuve sont deux faits différents. Une association ternaire Organisateur–Evenement–Epreuves aurait laissé entendre un lien entre ces trois éléments qui n'existe pas, et aurait permis des combinaisons incohérentes (organisateur de l'épreuve différent de celui qui la rédige, par exemple). Deux associations binaires, **créer** et **rédiger**, toutes deux en (1,1) côté créé, expriment exactement « un seul créateur » dans chaque cas. L'attribut `date_creation` est un ajout facultatif par rapport à l'énoncé, qui permet de tracer l'historique de la plateforme.
 
### 5.9 Niveau et domaine : attributs à valeurs restreintes
 
- Le **niveau** (`facile`, `moyen`, `difficile`) est un attribut : il n'a aucune information propre qui justifierait une entité.
- Le **domaine** (Web, Cryptographie, Reverse engineering, Forensics, OSINT…) est également un attribut d'Epreuves. Un domaine ne porte aucune information autre que son nom, donc il n'y a pas de dépendance transitive qui violerait la 3FN, et une entité supplémentaire n'apporterait rien au modèle. Les valeurs seront cadrées au niveau SQL (contrainte `CHECK` sur la liste des domaines, ou table de référence si on souhaite des domaines évolutifs). Le passage à une entité reste possible plus tard sans remettre en cause le reste du MCD.
 
### 5.10 Identifiants
 
- `pseudo` identifie les participants : il est déjà unique par énoncé et naturel pour les utilisateurs.
- `id_equipe`, `id_evenement`, `id_epreuve`, `id_indice` et `id_soumission` sont des **identifiants artificiels**. L'énoncé ne dit pas que le nom d'un événement, le titre d'une épreuve ou le texte d'un indice sont uniques ; l'unicité du nom d'équipe est, elle, garantie par une contrainte, mais un identifiant numérique reste plus stable si le nom change.
 
### 5.11 Données sensibles
 
Le mot de passe et le flag attendu ne sont **jamais stockés en clair** : `mot_de_passe_hash` et `flag_hash` contiennent une empreinte de taille fixe, par exemple 64 caractères hexadécimaux pour SHA-256. Le flag proposé lors d'une soumission est conservé tel que saisi, car l'énoncé demande d'enregistrer « le flag proposé ».
 
---
 
## 6. Justification de la 3FN
 
- **1FN** : tous les attributs sont atomiques (pas de liste ni de valeur composée). Les valeurs multiples (membres d'une équipe, indices d'une épreuve, soumissions) sont portées par des associations.
- **2FN** : toutes les entités ont un identifiant simple, donc aucun attribut ne peut dépendre d'une partie seulement de l'identifiant. Pour les associations avec attributs, chaque attribut dépend du couple complet : `date_arrivee` dépend de (joueur, équipe), `date_inscription` et la disqualification dépendent de (équipe, événement), `date_deblocage` dépend de (équipe, indice).
- **3FN** : aucun attribut non clé ne dépend d'un autre attribut non clé.
  - Les `points` figurent dans Epreuves et non dans Soumission : ils dépendent de l'épreuve, pas de la tentative.
  - Aucun score, classement, `nb_membres` ni capitaine n'est stocké : ils se déduisent du reste.
  - Les informations de l'événement ne sont pas recopiées dans les épreuves, elles sont atteintes par l'association *proposer*.
  - Les informations du participant (e-mail, pays…) ne sont pas dupliquées dans Joueur et Organisateur.
 
---
 
## 7. Règles de gestion non exprimables dans le MCD
 
Ces règles seront mises en œuvre en partie 2 (contraintes SQL, triggers, requêtes).
 
1. **Unicité** de `pseudo` (identifiant), de `email` et du `nom` d'équipe.
2. **Exclusivité des rôles** : un participant ne peut pas être à la fois joueur et organisateur.
3. **Capitaine membre de son équipe** : le joueur relié par *diriger* doit aussi être relié à cette équipe par *rejoindre*.
4. **Au moins un membre par équipe** : la règle (1,5) impose un ordre de création (création de l'équipe et inscription du capitaine dans la même opération).
5. **Soumission valide uniquement pour un événement inscrit** : l'équipe du joueur doit être inscrite à l'événement de l'épreuve visée. Idem pour le déblocage d'un indice.
6. **Soumission pendant l'événement** : `date_heure` doit être comprise entre `debut` et `fin` de l'événement.
7. **Cohérence de la disqualification** : `date_disqualification` et `motif` sont renseignés ensemble, et la date n'est pas antérieure à `date_inscription`.
8. **Épreuve comptée une seule fois** dans le score d'une équipe, même si plusieurs membres la valident (géré dans la requête de score).
9. **Chronologie** : `fin` postérieure à `debut` ; `date_inscription` d'une équipe à un événement antérieure à la fin de celui-ci.
10. **Domaine de valeurs** : `niveau` ∈ {`facile`, `moyen`, `difficile`} ; `resultat` ∈ {`valide`, `invalide`} ; `points` et `cout` positifs ou nuls.
11. **Un déblocage unique par équipe et par indice** : garanti par l'identifiant de l'association *debloquer*.
 
---
 
## 8. Organisation du travail
 
| Membre | Contributions |
|---|---|
| [Prénom NOM] | [à compléter] |
| [Prénom NOM] | [à compléter] |
| [Prénom NOM] | [à compléter] |
 
---
 
## 9. Structure du dépôt
 
```
.
├── README.md          # ce rapport
├── Looping1.loo   # fichier source Looping
└── images/
    └── mcd.png        # capture d'écran du MCD
```
 
