--  Les six resultats finaux
USE EntrepotNorthwind;
GO
SELECT N'DimProduit' AS NomTable, COUNT_BIG(*) AS NombreLignes FROM dbo.DimProduit
UNION ALL SELECT N'DimClient', COUNT_BIG(*) FROM dbo.DimClient
UNION ALL SELECT N'DimDate', COUNT_BIG(*) FROM dbo.DimDate
UNION ALL SELECT N'FaitVente', COUNT_BIG(*) FROM dbo.FaitVente
UNION ALL SELECT N'VenteMois', COUNT_BIG(*) FROM dbo.VenteMois
UNION ALL SELECT N'RejetsVente', COUNT_BIG(*) FROM dbo.RejetsVente;
GO
