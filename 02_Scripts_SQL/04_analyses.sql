-- Requetes qui repondent aux trois questions (page 1).
USE EntrepotNorthwind;
GO

-- QUESTION 1 : Quel est le montant NET par annee et par mois ?
SELECT Annee, Mois, QuantiteTotale, MontantNetTotal
FROM dbo.VenteMois
ORDER BY Annee, Mois;
GO

-- QUESTION 2A : Quels sont les 10 PRODUITS qui generent le plus de ventes nettes ?
SELECT TOP (10)
    p.ProductIDSource,
    p.NomProduit,
    p.Categorie,
    SUM(CAST(f.Quantite AS BIGINT)) AS QuantiteVendue,
    SUM(f.MontantNet) AS TotalVentesNettes
FROM dbo.FaitVente AS f
JOIN dbo.DimProduit AS p ON p.ProduitKey = f.ProduitKey
GROUP BY p.ProductIDSource, p.NomProduit, p.Categorie
ORDER BY TotalVentesNettes DESC, p.NomProduit;
GO

-- QUESTION 2B : Quelles sont les CATEGORIES les plus vendeuses en montant net ?
SELECT
    p.Categorie,
    SUM(CAST(f.Quantite AS BIGINT)) AS QuantiteVendue,
    SUM(f.MontantNet) AS TotalVentesNettes
FROM dbo.FaitVente AS f
JOIN dbo.DimProduit AS p ON p.ProduitKey = f.ProduitKey
GROUP BY p.Categorie
ORDER BY TotalVentesNettes DESC, p.Categorie;
GO

-- QUESTION 3 : Quels sont les 10 CLIENTS qui generent le plus de ventes nettes ?
SELECT TOP (10)
    c.CustomerIDSource,
    c.NomClient,
    c.Ville,
    c.Pays,
    SUM(f.MontantNet) AS TotalVentesNettes
FROM dbo.FaitVente AS f
JOIN dbo.DimClient AS c ON c.ClientKey = f.ClientKey
GROUP BY c.CustomerIDSource, c.NomClient, c.Ville, c.Pays
ORDER BY TotalVentesNettes DESC, c.NomClient;
GO
