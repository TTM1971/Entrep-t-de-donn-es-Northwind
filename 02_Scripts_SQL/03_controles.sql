
-- A executer APRES le chargement SSIS, dans SSMS.
-- Aucune modification de donnees : SELECT uniquement.
USE EntrepotNorthwind;
GO

-- C1. Conservation des lignes : source = faits + rejets
SELECT
    (SELECT COUNT_BIG(*) FROM NorthwindSource.dbo.[Order Details]) AS LignesSource,
    (SELECT COUNT_BIG(*) FROM dbo.FaitVente) AS LignesChargees,
    (SELECT COUNT_BIG(*) FROM dbo.RejetsVente) AS LignesRejetees,
    (SELECT COUNT_BIG(*) FROM NorthwindSource.dbo.[Order Details])
    - (SELECT COUNT_BIG(*) FROM dbo.FaitVente)
    - (SELECT COUNT_BIG(*) FROM dbo.RejetsVente) AS EcartLignes;
GO

-- C1. Aucune repetition du meme produit dans une commande
-- Attendu : 0 ligne.
SELECT OrderID, ProduitKey, COUNT_BIG(*) AS Nombre
FROM dbo.FaitVente
GROUP BY OrderID, ProduitKey
HAVING COUNT_BIG(*) > 1;
GO

-- C1. Integrite referentielle : references non trouvees
-- Attendu : 0 partout.
SELECT
    SUM(CASE WHEN d.DateKey IS NULL THEN 1 ELSE 0 END) AS DatesOrphelines,
    SUM(CASE WHEN p.ProduitKey IS NULL THEN 1 ELSE 0 END) AS ProduitsOrphelins,
    SUM(CASE WHEN c.ClientKey IS NULL THEN 1 ELSE 0 END) AS ClientsOrphelins
FROM dbo.FaitVente AS f
LEFT JOIN dbo.DimDate AS d ON f.DateKey = d.DateKey
LEFT JOIN dbo.DimProduit AS p ON f.ProduitKey = p.ProduitKey
LEFT JOIN dbo.DimClient AS c ON f.ClientKey = c.ClientKey;
GO

-- C2. Recalcul du net DIRECTEMENT depuis Order Details et Orders.
-- Reproduit les conversions decimales (19,4) et (9,4) utilisees dans SSIS.
-- Ne retient que les lignes valides dont les references dimensionnelles existent.
;WITH LignesSourceValides AS (
    SELECT
        od.OrderID,
        od.ProductID,
        CAST(od.Quantity AS INT) AS Quantite,
        CAST(od.UnitPrice AS DECIMAL(19,4)) AS PrixUnitaire,
        CAST(od.Discount AS DECIMAL(9,4)) AS TauxRemise
    FROM NorthwindSource.dbo.[Order Details] AS od
    INNER JOIN NorthwindSource.dbo.Orders AS o ON o.OrderID = od.OrderID
    INNER JOIN dbo.DimProduit AS p ON p.ProductIDSource = od.ProductID
    INNER JOIN dbo.DimClient AS c ON c.CustomerIDSource = o.CustomerID
    INNER JOIN dbo.DimDate AS d ON d.DateComplete = CAST(o.OrderDate AS DATE)
    WHERE od.Quantity > 0
      AND od.UnitPrice >= 0
      AND od.Discount >= 0 AND od.Discount <= 1
      AND o.OrderDate IS NOT NULL
      AND o.CustomerID IS NOT NULL
), Bruts AS (
    SELECT *, CAST(Quantite * PrixUnitaire AS DECIMAL(19,4)) AS MontantBrut
    FROM LignesSourceValides
), Montants AS (
    SELECT *, CAST(MontantBrut * TauxRemise AS DECIMAL(19,4)) AS MontantRemise
    FROM Bruts
), Attendu AS (
    SELECT COUNT_BIG(*) AS Lignes,
           COALESCE(SUM(CAST(MontantBrut - MontantRemise AS DECIMAL(19,4))), 0) AS MontantNetSource
    FROM Montants
), Charge AS (
    SELECT COUNT_BIG(*) AS Lignes,
           COALESCE(SUM(MontantNet), 0) AS MontantNetEntrepot
    FROM dbo.FaitVente
)
SELECT
    Attendu.Lignes AS LignesSourceValides,
    Charge.Lignes AS LignesFaitVente,
    Attendu.MontantNetSource,
    Charge.MontantNetEntrepot,
    Attendu.MontantNetSource - Charge.MontantNetEntrepot AS EcartMontantNet
FROM Attendu CROSS JOIN Charge;
GO

-- C3. Verifier la concordance de toutes les agregations mensuelles.
-- Attendu : 0 ligne.
;WITH Attendus AS (
    SELECT
        d.Annee, d.Mois,
        SUM(CAST(f.Quantite AS BIGINT)) AS QuantiteTotale,
        SUM(f.MontantBrut) AS MontantBrutTotal,
        SUM(f.MontantRemise) AS MontantRemiseTotal,
        SUM(f.MontantNet) AS MontantNetTotal
    FROM dbo.FaitVente AS f
    JOIN dbo.DimDate AS d ON d.DateKey = f.DateKey
    GROUP BY d.Annee, d.Mois
)
SELECT
    COALESCE(a.Annee, v.Annee) AS Annee,
    COALESCE(a.Mois, v.Mois) AS Mois,
    a.QuantiteTotale AS QuantiteAttendue,
    v.QuantiteTotale AS QuantiteEnregistree,
    a.MontantNetTotal AS NetAttendu,
    v.MontantNetTotal AS NetEnregistre
FROM Attendus AS a
FULL OUTER JOIN dbo.VenteMois AS v
    ON a.Annee = v.Annee AND a.Mois = v.Mois
WHERE a.Annee IS NULL OR v.Annee IS NULL
   OR a.QuantiteTotale <> v.QuantiteTotale
   OR a.MontantBrutTotal <> v.MontantBrutTotal
   OR a.MontantRemiseTotal <> v.MontantRemiseTotal
   OR a.MontantNetTotal <> v.MontantNetTotal;
GO

-- C4. Prendre une capture des resultats AVANT et APRES une deuxieme execution
-- de la meme source (package principal ou package FaitVente).
-- Nombre de ventes et montants doivent rester identiques.
SELECT COUNT_BIG(*) AS NombreVentes,
       COALESCE(SUM(MontantBrut), 0) AS SommeBrut,
       COALESCE(SUM(MontantRemise), 0) AS SommeRemise,
       COALESCE(SUM(MontantNet), 0) AS SommeNet
FROM dbo.FaitVente;
GO
