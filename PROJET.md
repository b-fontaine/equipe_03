# Projet de l'équipe n° 3 : le registre d'un comptoir de Passeurs (thème A)


Nom de notre comptoir : L'octroi de Cendrelune

## Vision

- Pour qui : le greffe d'un comptoir de Passeurs des Marches de Cendrelune, à la demande de l'intendante des Marches (personnage fictif).
- Quel problème : le registre est tenu à la plume, les soldes sont contestées et personne ne sait expliquer le rang d'un passeur.
- Quel outil : un registre qui juge chaque traversée avec la même règle (même lune, même jugement) et garde l'historique de chaque passeur.
- Pour combien de temps : le temps d'une saison des brumes, puis export CSV et archivage du dépôt.
- Ce que l'outil ne fera pas : profiler les utilisateurs, ni tirer lui-même l'éclat de la lune dans la règle de jugement. Toutes les données sont fictives.

## User stories proposées

### Stories du socle (obligatoires)

Ces stories ne se choisissent pas : elles font partie du socle commun. L'équipe les planifie, elle ne les écarte pas.

- S1. En tant que greffier, je veux créer, consulter, modifier et supprimer les passeurs (CRUD, écrans Flutter dans Chrome), afin de tenir le registre du comptoir. Si l'équipe est en retard, le CRUD se limite à la création et à la lecture.
- S2. En tant que greffier ou passeur, je veux que mes droits dépendent de mon rôle : le `greffier` ouvre les routes, juge, corrige et accorde un repos ; le `passeur` lit tout et ne modifie que la fiche dont il est `proprietaire`. La garde `RequireRole` (couche domain) est testée par un test de refus.
- S3. En tant que greffier, je veux que le jugement d'une traversée applique les six règles du clou niveau 1 (voir les stories de règle ci-dessous), afin que les soldes ne soient plus contestées. Les cas d'acceptation sont écrits avant le code de l'agent.
- S4. En tant qu'équipe, nous voulons un jeu de démonstration (4 voies, 60 passeurs, 3 saisons, 30 routes, environ 600 traversées) généré avec une graine fixe, afin de montrer l'outil sans aucune donnée réelle.
- S5. En tant que greffier, je veux importer des passeurs depuis un fichier CSV (un seul fichier, pendant le sprint) et lire le rapport des lignes rejetées avec leur motif, afin de remplir le registre sans tout ressaisir.

Les libellés affichés du monde (noms des rangs, lieux, textes) se rangent dans un seul fichier, `lib/core/presentation/lexique.dart`. Le domaine ne connaît que les codes.

### US1 à US7 — La Coutume des Marches

Référence de validation — [thème A du cours, règles et sept exemples](https://github.com/b-fontaine/master-1-iti-dev/blob/9705db559e8fc165cade025716a6d319b56f6f91/cours/projets/themes.md#L197-L227).
Les exemples sont rejoués dans `test/features/traversees/domain/usecases/coutume_test.dart`.

#### US1 — Inscrire un passeur

En tant que greffier, je veux inscrire un passeur à son premier rang pour disposer d’une fiche prête à jouer.

- Saisir un nom non vide et une voie reconnue. Le renom démarre à zéro et le souffle au maximum du rang 1.
- Le propriétaire est un identifiant fictif distinct du nom. Sans propriétaire, seul le greffier peut renommer la fiche.
- Les aptitudes dépendent de la nature du péril.

| Voie | Bête | Terrain | Mirage | Faction | Souffle initial | Gain par rang |
|---|---:|---:|---:|---:|---:|---:|
| veneur | 5 | 1 | 0 | 0 | 30 | 10 |
| pisteur | 1 | 5 | 0 | 0 | 22 | 8 |
| lanternier | 0 | 1 | 5 | 1 | 16 | 6 |
| heraut | 1 | 0 | 1 | 5 | 24 | 8 |

#### US2 — Ouvrir une route

En tant que greffier, je veux définir une route pour que tous les jugements utilisent les mêmes caractéristiques.

- Choisir une des quatre natures du tableau. Renseigner un péril entier au moins égal à 1, une usure et un renom promis entiers positifs ou nuls.
- Une saisie refusée ne crée aucune route. Une route enregistrée est disponible pour le jugement.

#### US3 — Juger une traversée

En tant que greffier, je veux sélectionner un passeur et une route puis saisir l’éclat observé pour expliquer le résultat.

- Après contrôle du rôle, refuser d’abord l’épuisement, puis un éclat invalide. Un refus ne modifie ni la fiche ni l’historique.
- Additionner l’éclat, le rang avant le jugement et l’aptitude de la voie face au péril. Hors lunes franches, l’égalité avec le péril suffit pour réussir.
- Enregistrer la progression et la traversée dans la même transaction. Une erreur annule les deux écritures.

#### US4 — Appliquer les lunes franches

En tant que greffier, je veux que les deux valeurs extrêmes priment sur la comparaison au péril.

- L’éclat est un entier de 1 à 20, saisi sans tirage interne. À 1, le passage est rompu par lune noire. À 20, il est tenu en pleine cendrelune. Conserver le total dans les deux cas.

#### US5 — Gérer le souffle et le repos

En tant que greffier, je veux appliquer la perte réelle et accorder un repos aux passeurs épuisés.

- Aucun coût en réussite. Une rupture ordinaire coûte l’usure, une lune noire le double. La perte ne dépasse jamais le souffle disponible.
- À zéro, refuser tout nouveau jugement. Seul le greffier peut accorder un repos à un passeur épuisé. Rétablir son maximum au rang actuel, sans changer le rang ni le renom.

#### US6 — Expliquer la progression

En tant que greffier, je veux retrouver le gain et les seuils franchis après chaque traversée.

- Ajouter le renom promis en réussite ordinaire, ses trois demis en pleine lune et son quart en échec, y compris si le souffle tombe à zéro. Arrondir les fractions à l’entier inférieur.
- Les rangs 1 à 5 commencent à 0, 100, 300, 600 et 1 000. Franchir tous les seuils atteints sans rétrograder. Continuer à cumuler au rang 5.
- Ajouter le gain de souffle de la voie par rang franchi au maximum et au souffle courant. En cas d’épuisement après usure, seul le maximum augmente.

#### US7 — Relire une fiche et anticiper les promotions

En tant que passeur, je veux consulter ma fiche et comprendre mes traversées. En tant que greffier, je veux repérer les épuisés et les promotions possibles.

- Afficher le souffle courant et maximum, le rang, le renom et la distance au prochain seuil. Conserver la route, l’éclat, le total, l’issue, la perte réelle, le gain et les deux rangs dans l’historique.
- Le propriétaire peut renommer sa fiche sans changer la progression. Deux homonymes ne partagent aucun droit du seul fait de leur nom.
- Pour le greffier, afficher les épuisés et les promotions possibles en cas de réussite ordinaire sur la route choisie. Exclure les épuisés de la projection. Une simulation n’écrit rien.

### Exemples de contrôle du total (US3)

- Un veneur de rang 1, une route de nature `bete` de péril 17, un éclat de 11 : total 17 ≥ 17, passage tenu (`tenue`).
- Même passeur, même route, éclat 10 : total 16 < 17, passage rompu (`rompue`).
- Un héraut de rang 1, une route de nature `faction` de péril 10, un éclat de 10 : total 10 + 5 + 1 = 16 ≥ 10, passage tenu (`tenue`).

## Rôles dans l'équipe

À compléter. Dans une équipe de 3, les rôles se cumulent ; dans une équipe de 5, le dernier rôle s'ajoute. Dans tous les cas, chacun relit au moins une PR d'un autre.

| Rôle | Ce qu'il tient | Identifiant GitHub |

| Gardien produit et conformité | ce fichier, `docs/monde.md`, les cas d'acceptation, la fiche de conformité | mathieucampinchi1 |

| Gardien des données | modèle, migrations, seed, import CSV | Drago1809 |

| Gardien du harnais et de la CI | `AGENTS.md`, garde-fous de l'agent (permissions et hooks : `.claude/settings.json`, `.agents/hooks.json`), GitHub Actions, test d'architecture sur l'aléa | tanguy-29 |

| Gardien conformité (équipe de 4 ou 5) | fiche, pseudonymisation, originalité du monde, contact avec le RSSI | tomhondamontesa-ai |

| Gardien de la démonstration (équipe de 5) | README testé à froid, lexique et jeu de données de soutenance, scénario de démonstration | Waarlaxx |

## Mesures de conformité obligatoires

Elles sont comprises dans les 15 à 20 h de charge d'équipe.

- Mention d'information visible (art. 13 du RGPD).
- Cas d'usage de suppression documenté d'un utilisateur et de ses données (droit à l'effacement, art. 17).
- Pseudonymes uniquement ; journal technique sans nom d'utilisateur (identifiants numériques) ; un passeur ne modifie que sa fiche.

## Ce que l'outil ne fera pas / limites

- Il ne sert qu'une saison : à la fin, export CSV du registre, archivage du dépôt en lecture seule et arrêt du service.
- Il n'a pas d'authentification réelle : un utilisateur courant fictif porte l'un des deux rôles, `greffier` ou `passeur`.
- Il ne fait aucun profilage des utilisateurs et aucun classement public des « meilleurs passeurs » associé à des personnes sans leur accord.
- Le domaine ne tire jamais d'aléa et ne lit pas l'horloge : l'éclat de la lune arrive en paramètre.
- Le monde est original : aucun nom, lieu ou créature repris d'une œuvre existante, aucune personne réelle.
- Aucune donnée réelle : le dépôt et le build web sont publics. Les pseudonymes d'utilisateurs sont supprimés ou anonymisés à la clôture de la saison.
- Une mise en usage réelle demanderait une nouvelle fiche de conformité et une nouvelle validation du RSSI.

## Décisions de l'équipe

Une ligne par décision : date, ce qui est décidé, qui a décidé, pourquoi.

- JJ/MM/AAAA : à compléter.
