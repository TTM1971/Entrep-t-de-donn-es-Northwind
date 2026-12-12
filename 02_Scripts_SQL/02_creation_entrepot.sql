
-- Creation de l'entrepot de ventes Northwind


-- 1. CREATION DE LA BASE DE DONNEES

USE master;
GO

IF DB_ID('EntrepotNorthwind') IS NULL
BEGIN
    EXEC('CREATE DATABASE EntrepotNorthwind');
END;
GO

USE EntrepotNorthwind;
GO



-- 2. DIMENSION PRODUIT


IF OBJECT_ID('dbo.DimProduit', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimProduit (
        ProduitKey INT IDENTITY(1,1) PRIMARY KEY,
        ProductIDSource INT NOT NULL UNIQUE,
        NomProduit NVARCHAR(100),
        Categorie NVARCHAR(100)
    );
END;
GO



-- 3. DIMENSION CLIENT


IF OBJECT_ID('dbo.DimClient', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimClient (
        ClientKey INT IDENTITY(1,1) PRIMARY KEY,
        CustomerIDSource NVARCHAR(10) NOT NULL UNIQUE,
        NomClient NVARCHAR(100),
        Adresse NVARCHAR(255),
        Ville NVARCHAR(100),
        Pays NVARCHAR(100)
    );
END;
GO



-- 4. DIMENSION DATE


IF OBJECT_ID('dbo.DimDate', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimDate (
        DateKey INT PRIMARY KEY,
        DateComplete DATE NOT NULL UNIQUE,
        Annee INT NOT NULL,
        Trimestre INT NOT NULL,
        Mois INT NOT NULL,
        Jour INT NOT NULL
    );
END;
GO



-- 5. TABLE DE FAITS : VENTES


IF OBJECT_ID('dbo.FaitVente', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.FaitVente (
        VenteKey INT IDENTITY(1,1) PRIMARY KEY,

        DateKey INT NOT NULL,
        ProduitKey INT NOT NULL,
        ClientKey INT NOT NULL,

        OrderID INT NOT NULL,

        Quantite INT NOT NULL,
        PrixUnitaire DECIMAL(19,4) NOT NULL,
        TauxRemise DECIMAL(9,4) NOT NULL,

        MontantBrut DECIMAL(19,4) NOT NULL,
        MontantRemise DECIMAL(19,4) NOT NULL,
        MontantNet DECIMAL(19,4) NOT NULL,

        CONSTRAINT FK_FaitVente_Date
            FOREIGN KEY (DateKey)
            REFERENCES dbo.DimDate(DateKey),

        CONSTRAINT FK_FaitVente_Produit
            FOREIGN KEY (ProduitKey)
            REFERENCES dbo.DimProduit(ProduitKey),

        CONSTRAINT FK_FaitVente_Client
            FOREIGN KEY (ClientKey)
            REFERENCES dbo.DimClient(ClientKey),

        CONSTRAINT UQ_FaitVente_CommandeProduit
            UNIQUE (OrderID, ProduitKey),

        CONSTRAINT CK_FaitVente_Quantite
            CHECK (Quantite > 0),

        CONSTRAINT CK_FaitVente_Prix
            CHECK (PrixUnitaire >= 0),

        CONSTRAINT CK_FaitVente_Remise
            CHECK (TauxRemise BETWEEN 0 AND 1)
    );
END;
GO



-- 6. TABLE DES VENTES REJETEES


IF OBJECT_ID('dbo.RejetsVente', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.RejetsVente (
        RejetID INT IDENTITY(1,1) PRIMARY KEY,

        OrderID INT NULL,
        ProductIDSource INT NULL,
        CustomerIDSource NVARCHAR(10) NULL,

        ValeurDate NVARCHAR(50) NULL,
        ValeurQuantite NVARCHAR(50) NULL,
        ValeurPrix NVARCHAR(50) NULL,
        ValeurRemise NVARCHAR(50) NULL,

        MotifRejet NVARCHAR(255) NOT NULL
    );
END;
GO



-- 7. TABLE DES VENTES MENSUELLES


IF OBJECT_ID('dbo.VenteMois', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.VenteMois (
        Annee INT NOT NULL,
        Mois INT NOT NULL,

        QuantiteTotale BIGINT NOT NULL,
        MontantBrutTotal DECIMAL(19,4) NOT NULL,
        MontantRemiseTotal DECIMAL(19,4) NOT NULL,
        MontantNetTotal DECIMAL(19,4) NOT NULL,

        CONSTRAINT PK_VenteMois
            PRIMARY KEY (Annee, Mois),

        CONSTRAINT CK_VenteMois_Mois
            CHECK (Mois BETWEEN 1 AND 12)
    );
END;
GO




-- 8. VERIFICATION DES TABLES CREEES


SELECT
    TABLE_NAME AS NomTable
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO
