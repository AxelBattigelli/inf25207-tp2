# INF38215 - TP 2

Projet du TP 2 : procédures stockées, déclencheurs et Hibernate, autour d’une base `bibliotheque`.

## Prérequis

Communs aux deux systèmes :

- JDK 11 ou plus récent (`java` et `javac` dans le `PATH`)
- MariaDB 10.6+ (ou MySQL 8.0+), accessible en local
- Client en ligne de commande `mariadb` ou `mysql`
- Les bibliothèques Java sont déjà dans `lib/` (Hibernate 5.6.15 et pilote MariaDB)

La connexion Java est définie dans `src/hibernate.cfg.xml` :

- hôte : `127.0.0.1`
- port : `3306`
- base : `bibliotheque`
- utilisateur : `root`
- mot de passe : ``

Si MariaDB écoute sur un autre port, ou si le mot de passe est différent, modifier ce fichier avant de lancer le programme Java.

### Linux

Installer par exemple :

- Fedora : `sudo dnf install java-17-openjdk-devel mariadb`
- Ubuntu / Debian : `sudo apt install openjdk-17-jdk mariadb-client`

MariaDB peut tourner en local, ou dans un conteneur publié sur le port `3306` :

```bash
docker run -d --name mariadb-biblio -e MARIADB_ALLOW_EMPTY_ROOT_PASSWORD=1 -p 3306:3306 mariadb:10.11
```

### Windows

Installer :

- un JDK 11+ (Temurin, Oracle, etc.), puis vérifier avec `java -version` et `javac -version`
- MariaDB Server, ou Docker Desktop
- le client `mariadb` / `mysql`, ajouté au `PATH`

Dans PowerShell, les commandes SQL ci-dessous fonctionnent avec `Get-Content` plutôt qu’avec `<`.

MariaDB écoute par défaut sur le port `3306`.

## Préparer la base

Depuis la racine du projet, dans cet ordre.

Linux :

```bash
mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root < bibliotheque.sql
mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root bibliotheque < creation.sql
mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root bibliotheque < tests.sql
```

Windows (cmd) :

```bat
mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root < bibliotheque.sql
mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root bibliotheque < creation.sql
mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root bibliotheque < tests.sql
```

Windows (PowerShell) :

```powershell
Get-Content bibliotheque.sql | mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root
Get-Content creation.sql | mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root bibliotheque
Get-Content tests.sql | mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root bibliotheque
```

`bibliotheque.sql` recrée la base et les données. `creation.sql` ajoute les procédures, la fonction, la table journal et les déclencheurs. `tests.sql` lance les tests SQL des exercices 1 à 6.

Avant d’exécuter le programme Java, recharger la base pour retrouver les données d’origine :

Linux :

```bash
mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root < bibliotheque.sql
mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root bibliotheque < creation.sql
```

Windows (PowerShell) :

```powershell
Get-Content bibliotheque.sql | mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root
Get-Content creation.sql | mariadb --skip-ssl -h 127.0.0.1 -P 3306 -u root bibliotheque
```

Ne pas relancer `tests.sql` juste avant Java : ce script modifie les stocks et les emprunts.

## Compiler et lancer le programme Java

Linux :

```bash
./run.sh
java -cp "out:lib/*:src" bibliotheque.Main
```

Windows (cmd ou PowerShell) :

```bat
mkdir out
javac --release 11 -encoding UTF-8 -cp "lib\*" -d out src\bibliotheque\*.java
java -cp "out;lib\*;src" bibliotheque.Main
```

`Main` exécute les exercices 8, 9 et 10, puis le bonus `frais_retard`. Relancer le programme sans recharger la base peut faire échouer l’exercice 10, parce que le livre 2 n’a plus d’exemplaire disponible.

## Fichiers utiles

- `bibliotheque.sql` : création et peuplement de la base
- `creation.sql` : procédures, fonction, journal et déclencheurs
- `tests.sql` : tests SQL
- `src/` : code Java et `hibernate.cfg.xml`
- `RAPPORT.md` : notes du rapport
