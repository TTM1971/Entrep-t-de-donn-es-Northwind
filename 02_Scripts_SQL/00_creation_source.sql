
-- 00_creation_source.sql
-- Objectif : creer la base SQL Server qui accueillera les tables Northwind.
-- Les donnees de Nwind.accdb doivent ensuite etre importees avec
-- SQL Server Import and Export Wizard (Import Data), pas avec ce script.

USE master;
GO

IF DB_ID(N'NorthwindSource') IS NULL
BEGIN
    CREATE DATABASE NorthwindSource;
END;
GO
