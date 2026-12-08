-- =====================================================================
-- Données de démonstration d'adjugo (SQL Server)
--
-- Ajoute des catégories, cinq membres, quatorze articles avec leurs
-- photos (src/main/resources/static/images/article-*.jpg), les adresses
-- de retrait et quelques enchères. Les dates sont calculées à partir
-- de la date du jour : les ventes sont donc toujours en cours.
--
-- Le script peut être relancé : il n'ajoute que ce qui manque.
-- Les membres de démonstration ne sont pas administrateurs.
-- Mot de passe de tous les membres de démonstration : motdepasse
--
-- À exécuter sur la base adjugo, depuis SQL Server Management Studio
-- ou sqlcmd. À éviter sur une base de production.
-- =====================================================================

-- Catégories
INSERT INTO CATEGORIES (libelle)
SELECT v.libelle
FROM (VALUES ('Informatique'), ('Ameublement'), ('Vêtements'), ('Sport & Loisirs'), ('Divers')) AS v(libelle)
WHERE NOT EXISTS (SELECT 1 FROM CATEGORIES c WHERE c.libelle = v.libelle);

-- Membres (mot de passe : motdepasse)
INSERT INTO UTILISATEURS (pseudo, nom, prenom, email, telephone, rue, code_postal, ville, mot_de_passe, credit, administrateur, active)
SELECT v.pseudo, v.nom, v.prenom, v.email, v.telephone, v.rue, v.code_postal, v.ville,
       '{bcrypt}$2a$10$IMJ0OIuQQltdqh74LZvqmexY.f4t8QydGDdeLyxF/lFvWVr.0fhj2', v.credit, 0, v.active
FROM (VALUES
  ('claire35', 'Morel', 'Claire', 'claire@exemple.fr', '0611223344', '12 rue de Brest', '35000', 'Rennes', 640, 1),
  ('hugo.l', 'Lefèvre', 'Hugo', 'hugo@exemple.fr', '0622334455', '8 quai Duguay-Trouin', '35400', 'Saint-Malo', 820, 1),
  ('ines_g', 'Garnier', 'Inès', 'ines@exemple.fr', '0633445566', '27 rue de la Monnaie', '56000', 'Vannes', 410, 1),
  ('thomas.b', 'Bernard', 'Thomas', 'thomas@exemple.fr', '0644556677', '3 rue Crébillon', '44000', 'Nantes', 950, 1),
  ('lea.m', 'Moreau', 'Léa', 'lea@exemple.fr', '0655667788', '15 avenue Janvier', '35000', 'Rennes', 300, 0)
) AS v(pseudo, nom, prenom, email, telephone, rue, code_postal, ville, credit, active)
WHERE NOT EXISTS (SELECT 1 FROM UTILISATEURS u WHERE u.email = v.email);

-- Articles (état : 0 = pas commencée, 1 = en cours, 2 = terminée)
INSERT INTO ARTICLES_VENDUS (nom_article, description, date_debut_encheres, date_fin_encheres, prix_initial, prix_vente, no_utilisateur, no_categorie, photo_url, etat_article)
SELECT v.nom_article, v.description, DATEADD(day, v.debut, GETDATE()), DATEADD(day, v.fin, GETDATE()),
       v.prix_initial, v.prix_vente, u.no_utilisateur, c.no_categorie, v.photo_url, v.etat
FROM (VALUES
  ('Ordinateur portable 13 pouces', 'Portable 8 Go de RAM, SSD 256 Go, très bon état, chargeur fourni.', -3, 4, 250, 280, 'claire@exemple.fr', 'Informatique', '/images/article-pc-portable.jpg', 1),
  ('Vélo de ville', 'Vélo 7 vitesses avec porte-bagages et éclairage, révisé au printemps.', -2, 2, 120, 135, 'ines@exemple.fr', 'Sport & Loisirs', '/images/article-velo.jpg', 1),
  ('Canapé trois places', 'Canapé en tissu beige, déhoussable, à venir chercher sur place.', -1, 6, 180, 0, 'hugo@exemple.fr', 'Ameublement', '/images/article-canape.jpg', 1),
  ('Guitare demi-caisse', 'Guitare électrique demi-caisse avec housse et câble, très bon état.', -4, 1, 300, 340, 'claire@exemple.fr', 'Divers', '/images/article-guitare.jpg', 1),
  ('Appareil photo argentique', 'Compact 35 mm des années 60, objectif fixe, fonctionne parfaitement.', -1, 5, 90, 0, 'thomas@exemple.fr', 'Divers', '/images/article-appareil-photo.jpg', 1),
  ('Veste en jean', 'Veste en jean taille M, portée quelques fois.', -2, 3, 25, 30, 'ines@exemple.fr', 'Vêtements', '/images/article-veste-jean.jpg', 1),
  ('Chaussures de randonnée', 'Chaussures montantes pointure 42, imperméables.', -3, 2, 45, 0, 'hugo@exemple.fr', 'Sport & Loisirs', '/images/article-chaussures.jpg', 1),
  ('Lampe en laiton', 'Lampe à poser en laiton, abat-jour en tissu, style rétro.', -1, 4, 35, 0, 'thomas@exemple.fr', 'Ameublement', '/images/article-lampe.jpg', 1),
  ('Platine vinyle', 'Platine à entraînement direct, cellule neuve, quelques vinyles offerts.', -2, 6, 150, 160, 'claire@exemple.fr', 'Divers', '/images/article-platine.jpg', 1),
  ('Machine à expresso', 'Machine inox deux groupes avec buse vapeur, détartrée récemment.', -1, 3, 110, 0, 'hugo@exemple.fr', 'Divers', '/images/article-expresso.jpg', 1),
  ('Paire de chaises en rotin', 'Deux chaises bistrot en rotin, parfaites pour un balcon.', -2, 5, 70, 85, 'thomas@exemple.fr', 'Ameublement', '/images/article-chaises-rotin.jpg', 1),
  ('Casque audio', 'Casque fermé filaire, coussinets neufs, son très détaillé.', -1, 2, 80, 0, 'ines@exemple.fr', 'Informatique', '/images/article-casque.jpg', 1),
  ('Trottinette électrique', 'Trottinette pliable, autonomie 25 km, vendue avec chargeur.', 2, 9, 200, 0, 'claire@exemple.fr', 'Sport & Loisirs', NULL, 0),
  ('Table basse laquée', 'Table basse laquée blanche, piètement métal, 100 x 60 cm.', -12, -2, 60, 95, 'hugo@exemple.fr', 'Ameublement', '/images/article-table-basse.jpg', 2)
) AS v(nom_article, description, debut, fin, prix_initial, prix_vente, email, categorie, photo_url, etat)
JOIN UTILISATEURS u ON u.email = v.email
JOIN CATEGORIES c ON c.libelle = v.categorie
WHERE NOT EXISTS (SELECT 1 FROM ARTICLES_VENDUS a WHERE a.nom_article = v.nom_article AND a.no_utilisateur = u.no_utilisateur);

-- Retraits : à l'adresse du vendeur
INSERT INTO RETRAITS (no_article, rue, code_postal, ville)
SELECT a.no_article, u.rue, u.code_postal, u.ville
FROM ARTICLES_VENDUS a
JOIN UTILISATEURS u ON u.no_utilisateur = a.no_utilisateur
WHERE u.email IN ('claire@exemple.fr', 'hugo@exemple.fr', 'ines@exemple.fr', 'thomas@exemple.fr')
  AND NOT EXISTS (SELECT 1 FROM RETRAITS r WHERE r.no_article = a.no_article);

-- Enchères
INSERT INTO ENCHERES (no_utilisateur, no_article, montant_enchere, date_enchere)
SELECT e.no_utilisateur, a.no_article, v.montant, DATEADD(hour, v.heures, GETDATE())
FROM (VALUES
  ('ines@exemple.fr', 'Ordinateur portable 13 pouces', 'claire@exemple.fr', 260, -40),
  ('thomas@exemple.fr', 'Ordinateur portable 13 pouces', 'claire@exemple.fr', 280, -6),
  ('claire@exemple.fr', 'Vélo de ville', 'ines@exemple.fr', 135, -20),
  ('hugo@exemple.fr', 'Guitare demi-caisse', 'claire@exemple.fr', 320, -50),
  ('thomas@exemple.fr', 'Guitare demi-caisse', 'claire@exemple.fr', 340, -3),
  ('hugo@exemple.fr', 'Veste en jean', 'ines@exemple.fr', 30, -10),
  ('ines@exemple.fr', 'Platine vinyle', 'claire@exemple.fr', 160, -15),
  ('claire@exemple.fr', 'Paire de chaises en rotin', 'thomas@exemple.fr', 85, -8),
  ('claire@exemple.fr', 'Table basse laquée', 'hugo@exemple.fr', 95, -72)
) AS v(encherisseur, nom_article, vendeur, montant, heures)
JOIN UTILISATEURS e ON e.email = v.encherisseur
JOIN UTILISATEURS s ON s.email = v.vendeur
JOIN ARTICLES_VENDUS a ON a.nom_article = v.nom_article AND a.no_utilisateur = s.no_utilisateur
WHERE NOT EXISTS (SELECT 1 FROM ENCHERES x WHERE x.no_article = a.no_article AND x.no_utilisateur = e.no_utilisateur AND x.montant_enchere = v.montant);
