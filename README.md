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
| Spring Boot | 4.2.0 (Web, Thymeleaf, Security, Data JDBC, Validation, DevTools) |
| Sécurité | Spring Security, mots de passe hachés en BCrypt, extras Thymeleaf Spring Security 6 |
| Base de données | Microsoft SQL Server (pilote `mssql-jdbc`) |
| Build | Gradle 8.14.9 (wrapper fourni) |
| Interface | Thymeleaf + une feuille de style unique `static/css/theme.css`, responsive |

## Démarrage

### Prérequis

- JDK 17 ou plus récent
- Une instance SQL Server contenant la base `adjugo` avec les tables `UTILISATEURS`, `ARTICLES_VENDUS`, `ENCHERES`, `CATEGORIES`, `RETRAITS` et les procédures stockées `SelectUserSQLSpringSecurity` et `SelectRoleSQLSpringSecurity` (utilisées par Spring Security pour l'authentification)

> Le script de création de la base n'est pas inclus dans ce dépôt.

> **Données de démonstration :** le script [`sql/donnees-demo.sql`](sql/donnees-demo.sql) ajoute des catégories, cinq membres (mot de passe `motdepasse`, aucun administrateur) et quatorze articles illustrés par les photos de `static/images`. Il n'ajoute que ce qui manque et peut donc être relancé. À éviter sur une base de production.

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

L'interface est traduite en français (par défaut) et en anglais. On change de langue avec les boutons FR / EN de l'en-tête, ou en ajoutant `?language=fr` / `?language=en` à l'URL.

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
├── templates/                 pages Thymeleaf (view_*.html) et fragments (en-tête, pied de page, layout, icônes SVG)
├── static/css/theme.css       feuille de style de toute l'application
├── static/images/             photos (accueil, connexion, articles de démonstration), favicon et envois des membres
└── messages*.properties       traductions

sql/
├── renommer-base-adjugo.sql   renommage de l'ancienne base ENI_ENCHERES en adjugo
└── donnees-demo.sql           données de démonstration (membres, articles, enchères)
```

## Photos

Les photos de `static/images` sont libres de droits (CC0 ou domaine public). Leur citation n'est pas obligatoire, mais leurs auteurs sont indiqués ci-dessous.

| Fichier | Auteur | Source | Licence |
|---|---|---|---|
| `accueil-brocante.jpg` | Skitter Photo | [stocksnap.io](https://stocksnap.io/photo/antiques-shops-E64E613130) | CC0 |
| `connexion-brocante.jpg` | harlemstaples | [flickr.com](https://www.flickr.com/photos/199866859@N06/55652517168) | Domaine public |
| `article-pc-portable.jpg` | Image Catalog | [flickr.com](https://www.flickr.com/photos/132795455@N08/17652700524) | CC0 |
| `article-velo.jpg` | Amsterdam free photos & pictures of the Dutch city | [flickr.com](https://www.flickr.com/photos/104736837@N03/10903156366) | CC0 |
| `article-canape.jpg` | Anonyme | [rawpixel.com](https://www.rawpixel.com/image/5969574/sofa-couch) | CC0 |
| `article-guitare.jpg` | Thomas Kelley | [stocksnap.io](https://stocksnap.io/photo/electric-guitar-SQ2DL1GFQF) | CC0 |
| `article-appareil-photo.jpg` | XavierAP | [flickr.com](https://www.flickr.com/photos/30784528@N04/21575697304) | CC0 |
| `article-veste-jean.jpg` | Anonyme | [rawpixel.com](https://www.rawpixel.com/image/5975282/photo-image-public-domain-bike) | CC0 |
| `article-chaussures.jpg` | Anonyme | [rawpixel.com](https://www.rawpixel.com/image/6023074/photo-image-public-domain-nature-fashion) | CC0 |
| `article-lampe.jpg` | Image Catalog | [flickr.com](https://www.flickr.com/photos/132795455@N08/22834299902) | CC0 |
| `article-platine.jpg` | Jp Valery | [stocksnap.io](https://stocksnap.io/photo/turntable-vintage-4TEIRZ1U5L) | CC0 |
| `article-expresso.jpg` | Nilo Velez | [wordpress.org](https://wordpress.org/photos/photo/97767858db/) | CC0 |
| `article-chaises-rotin.jpg` | Nilo Velez | [wordpress.org](https://wordpress.org/photos/photo/7356639cc7/) | CC0 |
| `article-casque.jpg` | Michael Burridge | [wordpress.org](https://wordpress.org/photos/photo/55861f0042/) | CC0 |
| `article-table-basse.jpg` | Kristin Hardwick | [stocksnap.io](https://stocksnap.io/photo/coffee-table-8JQITZ05LX) | CC0 |

## Bot de migrations

Le workflow **Migrations Java et Spring Boot** propose les deux types de migration. Pour Spring Boot,
il conserve le passage par chaque version mineure et applique les recettes OpenRewrite disponibles.
Pour Java, il propose les JDK Temurin LTS dans l’ordre prévu (17 → 21 → 25). Il aligne la toolchain
Gradle et les prérequis, et met à jour le wrapper Gradle avec la somme de contrôle officielle si le
JDK cible l’exige.

Le workflow s’exécute chaque lundi. Un lancement manuel permet de choisir Java, Spring Boot ou les
deux, et d’activer la simulation pour valider un candidat sans ouvrir de PR. Le candidat est compilé et
testé avant publication. Le bot fusionne une PR validée lorsque GitHub l’autorise et laisse en
brouillon une migration dont la compilation ou les tests échouent.

## Limites connues

- Les photos envoyées sont copiées dans `static/images` sur le classpath : elles sont perdues à chaque recompilation et l'envoi échoue si l'application tourne depuis un `.jar`.
- La modification d'une vente ne met pas à jour l'adresse de retrait en base.
- Le test `AdjugoApplicationTests` vérifie le chargement du contexte avec H2 en mémoire. Les parcours propres à SQL Server se vérifient sur une instance SQL Server.
- Les journaux applicatifs sont écrits dans le dossier `EVENT/` (ignoré par git).
