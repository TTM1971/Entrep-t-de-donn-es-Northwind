
-- 01_verification_northwind.sql
-- Objectif : verifier que les cinq tables sources ont ete importees.
-- Executer apres l'importation de Nwind.accdb dans NorthwindSource.

USE NorthwindSource;
GO

SELECT 'Products' AS TableSource, COUNT(*) AS NombreLignes
FROM dbo.Products
UNION ALL
SELECT 'Categories', COUNT(*)
FROM dbo.Categories
UNION ALL
SELECT 'Customers', COUNT(*)
FROM dbo.Customers
UNION ALL
SELECT 'Orders', COUNT(*)
FROM dbo.Orders
UNION ALL
SELECT 'Order Details', COUNT(*)
FROM dbo.[Order Details];
GO

-- Resultats observes lors de notre verification :
-- Products      : 77
-- Categories    : 8
-- Customers     : 91
-- Orders        : 830
-- Order Details : 2155
