# INF38215 — TP 2 : co-routines, déclencheurs et Hibernate

Versions utilisées : compilation `javac --release 11` (JDK 25 installé), Hibernate ORM 5.6.15 (`javax.persistence`), pilote MariaDB 3.3.3, client MariaDB 12.3. Le projet suit le gabarit du cours : `src/`, `lib/`, `build.sh`. `hbm2ddl.auto` reste à `none`.

Le script `tp02_bibliotheque.sql` n’était pas dans le dossier du TP. `creation.sql` et `tests.sql` sont prêts à être lancés juste après ce script. Les sorties ci-dessous sont celles attendues par l’énoncé ; colle les captures réelles après exécution.

## Exercice 1 — `livres_populaires`

La procédure joint `emprunt` et `livre`, filtre l’année de `date_emprunt`, groupe par livre et ne garde que les titres dont le nombre d’emprunts atteint `p_min_emprunts`. Le tri est le nombre d’emprunts décroissant, puis le titre.

Attendu : `CALL livres_populaires(2025, 2)` → Clean Code (4), Le Petit Prince (4), Introduction to Algorithms (2). `CALL livres_populaires(2026, 3)` → Kamouraska (3).

## Exercice 2 — `frais_retard`

0,25 $ par jour entre `date_retour_prevue` et `date_retour_effective`, ou `CURDATE()` si le livre n’est pas rendu. Plancher 0,00 $, plafond 10,00 $, `NULL` si l’emprunt n’existe pas.

Attendu : 1 → 0.00 ; 2 → 2.00 ; 4 → 6.25 ; 8 → 10.00 ; 999 → NULL.

## Exercice 3 — `emprunter_livre`

Les cinq contrôles sont dans l’ordre de l’énoncé. Seul le cas accepté insère une ligne (date du jour, retour prévu à J+14). `nb_disponibles` n’est pas modifié ici.

Les quatre appels demandés sont dans `tests.sql` : membre 7 refusé (inexistant ou inactif), livre 5 refusé (aucun exemplaire), membre 2 refusé (déjà 3 emprunts en cours), membre 1 / livre 2 accepté.

## Exercice 4 — stock

`emprunt_after_insert_stock` retire 1 à `nb_disponibles` seulement si le nouvel emprunt est en cours (`date_retour_effective` NULL). `emprunt_after_update_stock` ajoute 1 seulement quand cette date passe de NULL à une date. Une deuxième écriture de la même date ne change plus le stock.

Attendu après `emprunter_livre(1, 2, @m)` : le livre 2 passe de 2 à 1, puis revient à 2 au retour.

## Exercice 5 — refus à l’insertion

`emprunt_before_insert_validation` fait `SIGNAL SQLSTATE '45000'` pour un membre inactif et pour un livre sans exemplaire disponible. Un `INSERT` direct du livre 5 (L’Étranger) échoue avec « Emprunt refusé : aucun exemplaire disponible » et n’ajoute aucune ligne. `tests.sql` capture cette erreur dans un bloc pour que le script continue.

## Exercice 6 — journal

`journal_emprunt` reçoit une ligne à chaque ajout, modification et suppression d’`emprunt` : opération (`AJOUT`, `MODIFICATION`, `SUPPRESSION`), identifiant, ancienne et nouvelle `date_retour_effective`, `USER()` et `NOW()`.

Plusieurs déclencheurs pour le même événement ont été créés (stock et journal en `AFTER INSERT` et `AFTER UPDATE`). Chaque déclencheur ne fait qu’une chose, ce qui reste lisible quand on recharge `creation.sql`. MariaDB les exécute dans l’ordre de création ; le journal n’a pas besoin du stock, donc les séparer n’introduit pas de dépendance.

## Exercice 7 — entités

`Membre`, `Livre` et `Emprunt` mappent les tables existantes. Les dates sont des `LocalDate`. Dans `Emprunt`, `id_membre` et `id_livre` sont des `@ManyToOne`. Les clés sont `GenerationType.IDENTITY`. `HibernateUtil` construit la `SessionFactory` depuis `src/hibernate.cfg.xml`, sur le modèle de la démo du cours (registre de services Hibernate 5.6). Identifiant de connexion : utilisateur `axel`, mot de passe vide (à ajuster ; ne pas mettre un mot de passe dans l’archive). Compilation : `./build.sh`, puis `java -cp "out:lib/*:src" bibliotheque.Main`.

## Exercice 8 — CRUD

`exercice8Crud` crée « Le Matou » (Yves Beauchemin, 1981, ISBN 9780000000999, 1 exemplaire), le relit par `session.get`, incrémente exemplaires et disponibles, le supprime, puis montre qu’une relecture retourne `null`. Chaque écriture est dans une transaction.

## Exercice 9 — HQL

1. Emprunts en cours du membre `:idMembre`, triés par date de retour prévue, avec le titre. Attendu pour le membre 2 : Le Petit Prince, L’Étranger, Clean Code.
2. Livres dont `nbDisponibles` vaut 0. Attendu : L’Étranger.

## Exercice 10

La méthode charge le livre 2, enregistre un emprunt du membre 1, affiche `nbDisponibles` avant le commit, après le commit, puis après `session.refresh`. Elle tente ensuite un emprunt du livre 5, fait un rollback et affiche le message du déclencheur.

**Q10.1.** Après le `commit`, la ligne en base a été mise à jour par le déclencheur, mais l’objet `Livre` déjà chargé reste dans le cache de la session avec l’ancienne valeur. `refresh` relit la ligne et aligne l’objet sur la base : c’est la troisième valeur qui est à jour.

**Q10.2.** Un emprunt du membre 2 fait avec `persist` ne serait pas refusé. La limite de 3 emprunts en cours n’existe que dans `emprunter_livre`, et Hibernate insère directement dans `emprunt`. Pour que la règle s’applique toujours, y compris hors procédure, il faut la placer dans un déclencheur `BEFORE INSERT` (comme le contrôle du membre inactif et du stock à l’exercice 5).

## Bonus

`bonusFraisRetard` appelle `SELECT frais_retard(:id)` en requête native. Attendu pour l’emprunt 4 : 6.25.

## Contribution et IA

À compléter par l’équipe (pourcentages). L’assistant Cursor a rédigé `creation.sql`, `tests.sql` et le projet Java à partir de l’énoncé du TP.

## Références

- Énoncé du TP 2 (co-routines, déclencheurs, Hibernate).
- Documentation MariaDB : procédures stockées, `SIGNAL`, déclencheurs.
- Documentation Hibernate 5.6 : configuration XML, HQL, requêtes natives.
