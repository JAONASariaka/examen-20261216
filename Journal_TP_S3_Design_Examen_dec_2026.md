# Journal de travail – TP Préparation Examen (sujet B : coopérative de tracteurs)

> Fichier à remplir **en parallèle** du travail et à rendre avec le projet.
> Renseigner chaque section au fur et à mesure, sans attendre la fin. Les heures sont notées au moment réel de l'action.

---

## 1. Identification du groupe

| Champ | Valeur |
|---|---|
| Promotion |DSP6 |
| Groupe (numéro ou nom) | Kanto -Sariaka|
| Lien du dépôt Git | |
| SGBD choisi (MySQL ou PostgreSQL) | SQLite|
| Heure de début du TP |8:44 |
| Heure de fin du TP | |

### Membres du binôme

| Nom et prénom | Numéro d'étudiant | Adresse e-mail | Compte Git |
|---|---|---|---|
| Étudiant 1 |ETU004708 | kantorabeson6@gmail.com| |
| Étudiant 2 |ETU004764 |sariakamejaniavo@gmail.com | |

---

## 2. Répartition du travail

Indiquer pour chaque étape le responsable principal, l'heure de début et l'heure de fin.

| Étape | Responsable (E1, E2 ou les deux) | Début | Fin | Terminée (oui, non, partielle) |
|---|---|---|---|---|
| 1. Conception et base de données |les deux  | 8:46| 9:28| termine|
| 2. Requêtes SQL : activité et bénéfices | | | | |
| 3. Pannes et disponibilité | | | | |
| 4. Salaire et pourcentages modifiables | | | | |
| 5. Application web (3 pages) | | | | |
| Bonus : interventions les plus rentables | | | | |
| Bonus : taux de pannes mensuel | | | | |

### Commits principaux

| Heure | Auteur | Message du commit | Étape concernée |
|---|---|---|---|
|10h | 4764| Conception et base de données| Etape 1 |
| | | | |
| | | | |

---

## 3. Étape 1 – Conception et base de données

### 3.1 Tables identifiées

| Table | Rôle | Colonnes principales |
|---|---|---|
| affectation|pour savoir quel chauffeur conduit quel tracteur (jour) | id,jour , tracteur_id , chauffeur_id|
|chauffeur | pour savoir qui conduit le tracteur | id , prenom|
|panne | enregistrer les jours ou les tracteurs sont indisponibles | id , tracteur_id , dateDebut , dateFIN |
|parcelle |pour savoir la parcelle ou le tracteur travaille  | id , nom , surface |
|taux salaire  |pour calculer le taux de salaire des chauffeurs|id , pourcentageMin , pourentageMax |
|tracteur |pour connaitre le tracteur utilise |id,recetteMin, model|
|intervention |pour gerer les interventions | id ,affectation_id ,parcelle_id ,type_travail ,surface_realisee ,recette |
### 3.2 Schéma (MCD ou MLD)

Coller ici le schéma (image ou texte) :

```text

```

### 3.3 Choix de conception à justifier

- Où est enregistré le couple chauffeur et tracteur pour une journée ?
  Réponse :
- Comment est modélisée la panne (période avec date de début et date de fin) ?
  Réponse :
- Où est stocké le montant de recette minimum par tracteur ?
  Réponse :
- Où sont stockés les pourcentages de salaire (6 % et 20 %) ?
  Réponse :

### 3.4 Script de création et données de test

Fichiers du dépôt : `sql/` (indiquer les noms)

```sql
-- Coller ici les instructions principales (CREATE TABLE)
```

Jeu de données : nombre de tracteurs, de chauffeurs, d'interventions, de jours couverts.

---

## 4. Étape 2 – Requêtes SQL : activité et bénéfices

### Demande 1 – Liste par jour des tracteurs et du chauffeur (hectares, recette, gasoil)

```sql
SELECT
    a.jour,
    t.modele AS tracteur,
    c.prenom AS chauffeur,
    COALESCE(SUM(i.hectares_travailles), 0) AS hectares_travailles,
    COALESCE(SUM(i.montant_recette), 0) AS montant_recette,
    COALESCE(SUM(i.montant_gasoil), 0) AS montant_gasoil
FROM Affectation a
JOIN Tracteur t ON t.id = a.tracteur_id
JOIN Chauffeur c ON c.id = a.chauffeur_id
LEFT JOIN Intervention i ON i.affectation_id = a.id
GROUP BY a.jour, t.id, t.modele, c.id, c.prenom
ORDER BY a.jour, t.modele;
```

Résultat obtenu (copie du tableau ou capture) :

```text
2026-12-14  New Holland T5.110    Marc       5.0                  75000.0          0.0           
2026-12-15  John Deere 6120M      Paul       6.0                  90000.0          0.0           
2026-12-15  Massey Ferguson 5710  Marc       7.5                  45000.0          0.0           
2026-12-15  New Holland T5.110    Jean       6.5                  78000.0          0.0           
2026-12-16  John Deere 6120M      Marc       5.0                  40000.0          0.0           
2026-12-16  Massey Ferguson 5710  Jean       8.0                  96000.0          0.0           
2026-12-16  New Holland T5.110    Paul       7.5                  112500.0         0.0  
```

Difficultés rencontrées :

### Demande 2 – Total du bénéfice par tracteur

```sql
SELECT
    t.id,
    t.modele AS tracteur,
    COALESCE(SUM(i.montant_recette), 0) AS total_recette,
    COALESCE(SUM(i.montant_gasoil), 0) AS total_gasoil,
    COALESCE(SUM(i.montant_recette - i.montant_gasoil), 0) AS total_benefice
FROM Tracteur t
LEFT JOIN Affectation a ON a.tracteur_id = t.id
LEFT JOIN Intervention i ON i.affectation_id = a.id
GROUP BY t.id, t.modele
ORDER BY t.modele;
```

Résultat obtenu :

```text
id  tracteur              total_recette  total_gasoil  total_benefice
--  --------------------  -------------  ------------  --------------
1   John Deere 6120M      291500.0       0.0           291500.0      
2   Massey Ferguson 5710  231000.0       0.0           231000.0      
3   New Holland T5.110    265500.0       0.0           265500.0     
```

Vérification manuelle d'au moins un total (calcul à la main) :

### Demande 3 – Total du bénéfice par jour

```sql
SELECT
    a.jour,
    COALESCE(SUM(i.montant_recette), 0) AS total_recette,
    COALESCE(SUM(i.montant_gasoil), 0) AS total_gasoil,
    COALESCE(SUM(i.montant_recette - i.montant_gasoil), 0) AS total_benefice
FROM Affectation a
LEFT JOIN Intervention i ON i.affectation_id = a.id
GROUP BY a.jour
ORDER BY a.jour;
```

Résultat obtenu :

```text
jour        total_recette  total_gasoil  total_benefice
----------  -------------  ------------  --------------
2026-12-14  326500.0       0.0           326500.0      
2026-12-15  213000.0       0.0           213000.0      
2026-12-16  248500.0       0.0           248500.0   
```

---

## 5. Étape 3 – Pannes et disponibilité

### Demande 4 – Tracteurs disponibles à une date donnée

Dates testées (au moins une date avec panne, une date sans panne, une date en limite de période) :

| Date testée | Tracteurs attendus | Tracteurs obtenus | Conforme |
|---|---|---|---|
| | | | |
| | | | |
| | | | |

```sql

```

---

## 6. Étape 4 – Salaire des chauffeurs

### Demande 5 – Salaire journalier de chaque chauffeur

Règle appliquée : 20 % si recette journalière ≥ recette minimum, 6 % sinon.

```sql

```

Résultat obtenu :

```text

```

### Modification des pourcentages

Méthode choisie pour conserver les anciens salaires corrects (historique, date d'effet, autre) :

Schéma de la table des pourcentages :

```sql

```

Test réalisé (avant et après modification) :

| Chauffeur | Jour | Salaire avant modification | Salaire après modification | Identique pour les anciens jours |
|---|---|---|---|---|
| | | | | |
| | | | | |

---

## 7. Étape 5 – Application web (PHP Flight MVC)

### 7.1 Structure du projet

| Élément | Fichier ou dossier |
|---|---|
| Fichier de routes | |
| Contrôleurs | |
| Modèles ou accès base de données | |
| Vues | |
| Configuration de la base | |

### 7.2 Pages réalisées

| Page | Route | Contrôleur et méthode | Réalisée (oui, non, partielle) | Responsable |
|---|---|---|---|---|
| Saisie d'une intervention | | | | |
| Liste par jour avec filtre sur la date | | | | |
| Salaire journalier et modification des pourcentages | | | | |

### 7.3 Captures d'écran

Ajouter les images dans le dossier `captures/` du dépôt et les référencer :

- Saisie d'une intervention : `![saisie](captures/saisie.png)`
- Liste par jour : `![liste](captures/liste.png)`
- Salaire : `![salaire](captures/salaire.png)`

### 7.4 Fonctionnalités non terminées ou limites connues

-
-

---

## 8. Bonus (si le temps le permet)

### Interventions les plus rentables par jour

```sql

```

### Taux de pannes par mois (en pourcentage, 22 jours de travail par mois)

```sql

```

---

## 9. Usage de l'IA

Lister **chaque** prompt utilisé (assistant IA, moteur de recherche, forum), sans en omettre.

| N° | Heure | Étudiant | Outil | Prompt envoyé (copie intégrale) | Utilisation de la réponse (reprise telle quelle, adaptée, rejetée) |
|---|---|---|---|---|---|
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |

### Exemple de réponse de l'IA corrigée ou rejetée

Décrire un cas où la réponse proposée était fausse ou inadaptée, et la correction apportée :

---

## 10. Bilan

### Fonctionnalités opérationnelles

-

### Points bloquants restants

-

### Apprentissages principaux (3 lignes maximum par étudiant)

- Étudiant 1 :
- Étudiant 2 :

### Déclaration

Nous déclarons que chaque membre du binôme peut expliquer l'ensemble du code et des requêtes rendus.

Signatures (noms) : 
