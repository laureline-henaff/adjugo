-- =====================================================================
-- Renomme la base ENI_ENCHERES en adjugo (SQL Server)
--
-- À exécuter une seule fois, depuis SQL Server Management Studio ou sqlcmd,
-- avec un compte ayant le droit ALTER sur la base (par exemple sa).
-- L'application doit être arrêtée : les connexions ouvertes sont coupées.
-- Pensez à faire une sauvegarde avant.
-- =====================================================================

USE master;
GO

-- Passage en mode mono-utilisateur pour libérer la base (coupe les connexions en cours)
ALTER DATABASE ENI_ENCHERES SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

ALTER DATABASE ENI_ENCHERES MODIFY NAME = adjugo;
GO

ALTER DATABASE adjugo SET MULTI_USER;
GO

-- Vérification : doit renvoyer une ligne "adjugo"
SELECT name FROM sys.databases WHERE name = 'adjugo';
GO

-- ---------------------------------------------------------------------
-- Facultatif : les fichiers physiques (.mdf/.ldf) et leurs noms logiques
-- gardent l'ancien nom. Cela n'a aucun effet sur le fonctionnement.
-- Pour voir les noms logiques actuels :
--   SELECT name, physical_name FROM adjugo.sys.database_files;
-- Puis, pour renommer un nom logique (remplacer <ancien_nom>) :
--   ALTER DATABASE adjugo MODIFY FILE (NAME = <ancien_nom>, NEWNAME = adjugo);
-- ---------------------------------------------------------------------
