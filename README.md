# adjugo

> Adjugé, vendu ! Une application web d'enchères entre particuliers.

**adjugo** permet de mettre des objets en vente aux enchères et d'enchérir avec des points. C'est une application Spring Boot avec un rendu serveur Thymeleaf et une base SQL Server, disponible en français et en anglais.

## Fonctionnalités

**Visiteur**
- Parcourir les enchères en cours, rechercher par nom et filtrer par catégorie
- Créer un compte, se connecter (option « Rester connecté »), réinitialiser son mot de passe

**Utilisateur connecté**
- Mettre un article en vente : photo, description, catégorie, mise à prix, dates de début et de fin, adresse de retrait
- Modifier ou annuler une vente, consulter la liste des enchérisseurs
- Enchérir sur un article ; la meilleure offre en cours est affichée sur la fiche
- Filtrer ses **achats** (enchères ouvertes, en cours, remportées) et ses **ventes** (en cours, non commencées, terminées)
- Consulter et modifier son profil, acheter des points de crédit

**Administration** (rôles `ADMIN` et `SUPER_ADMIN`)
- Gérer les catégories (création, modification, suppression)
- Gérer les utilisateurs : activer / désactiver, modifier, supprimer (y compris en lot)
- `SUPER_ADMIN` uniquement : promouvoir un utilisateur administrateur ou le rétrograder

> Les comptes sont créés **inactifs** : un administrateur doit les activer avant qu'ils puissent mettre un article en vente.

## Stack technique

| Élément | Version / détail |
|---|---|
| Java | 17 |
| Spring Boot | 3.2.3 (Web, Thymeleaf, Security, Data JDBC, Validation, DevTools) |
| Sécurité | Spring Security, mots de passe hachés en BCrypt, extras Thymeleaf Spring Security 6 |
| Base de données | Microsoft SQL Server (pilote `mssql-jdbc`) |
| Build | Gradle 8.6 (wrapper fourni) |
| Interface | Thymeleaf + une feuille de style unique `static/css/theme.css`, responsive |

## Démarrage

### Prérequis

- JDK 17 ou plus récent
- Une instance SQL Server contenant la base `adjugo` avec les tables `UTILISATEURS`, `ARTICLES_VENDUS`, `ENCHERES`, `CATEGORIES`, `RETRAITS` et les procédures stockées `SelectUserSQLSpringSecurity` et `SelectRoleSQLSpringSecurity` (utilisées par Spring Security pour l'authentification)

> Le script de création de la base n'est pas inclus dans ce dépôt.

> **Base existante nommée `ENI_ENCHERES` ?** Exécutez une fois le script [`sql/renommer-base-adjugo.sql`](sql/renommer-base-adjugo.sql) pour la renommer en `adjugo`, puis mettez à jour `databasename` dans votre `application.properties`.

### Configuration

Le fichier `application.properties` n'est pas versionné, car il contient les identifiants de la base. Partez de l'exemple fourni :

```bash
cp src/main/resources/application.properties.example src/main/resources/application.properties
```

Puis renseignez l'URL JDBC, l'utilisateur et le mot de passe (`spring.datasource.*`).

### Lancement

```bash
./gradlew bootRun
```

L'application est alors disponible sur http://localhost:8080. On se connecte avec son **adresse email** et son mot de passe.

Sous Windows, utilisez `gradlew.bat bootRun`.

## Langues

L'interface est traduite en français (par défaut) et en anglais. On change de langue avec les drapeaux de l'en-tête, ou en ajoutant `?language=fr` / `?language=en` à l'URL.

Les textes sont dans `src/main/resources/` :

- `messages_fr.properties`, encodé en **ISO-8859-1** : conservez cet encodage, sinon les accents s'affichent mal
- `messages.properties` : anglais, utilisé aussi par défaut

Les messages de validation des formulaires (`validation.*`) y sont également, sous forme de clés référencées depuis les annotations des classes `bo/`.

## Structure du projet

```
src/main/java/fr/adjugo/
├── AdjugoApplication.java     point d'entrée Spring Boot
├── Controlleur/               contrôleurs MVC (enchères, ventes, utilisateurs, catégories, connexion)
├── bll/                       services métier (interfaces + Impl/)
├── dal/                       accès aux données (DAO, JdbcTemplate)
├── bo/                        objets métier (article, enchère, utilisateur, catégorie, retrait)
├── configuration/             sécurité, langues, convertisseurs
├── exceptions/                exceptions et codes métier
├── Logger/                    journalisation dans EVENT/ (Trace_INFO.log, Trace_ERROR.log)
└── Tools/                     utilitaires (BCrypt, conversion de dates, upload)

src/main/resources/
├── templates/                 pages Thymeleaf (view_*.html) et fragments (en-tête, pied de page, layout)
├── static/css/theme.css       feuille de style de toute l'application
├── static/images/             icônes et photos des articles
└── messages*.properties       traductions

sql/
└── renommer-base-adjugo.sql   renommage de l'ancienne base ENI_ENCHERES en adjugo
```

## Limites connues

- Les photos envoyées sont copiées dans `static/images` sur le classpath : elles sont perdues à chaque recompilation et l'envoi échoue si l'application tourne depuis un `.jar`.
- La modification d'une vente ne met pas à jour l'adresse de retrait en base.
- Le fichier de test `AdjugoApplicationTests` charge tout le contexte et nécessite donc une base SQL Server accessible.
- Les journaux applicatifs sont écrits dans le dossier `EVENT/` (ignoré par git).
