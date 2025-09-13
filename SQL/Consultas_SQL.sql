-- Usar la base de datos del Data Warehouse
USE ChinookDW;
GO

---------------------------------------------------------
-- 1. Total de ventas por cliente
---------------------------------------------------------
SELECT 
    c.FullName AS Cliente,
    SUM(f.TotalLine) AS TotalVentas
FROM FactSales f
INNER JOIN DimCustomer c 
    ON f.CustomerSK = c.CustomerSK
GROUP BY c.FullName
ORDER BY TotalVentas DESC;
GO

---------------------------------------------------------
-- 2. Total de ventas por género musical
---------------------------------------------------------
SELECT 
    t.GenreName AS Genero,
    SUM(f.TotalLine) AS TotalVentas
FROM FactSales f
INNER JOIN DimTrack t 
    ON f.TrackSK = t.TrackSK
GROUP BY t.GenreName
ORDER BY TotalVentas DESC;
GO

---------------------------------------------------------
-- 3. Total de ventas por artista
---------------------------------------------------------
SELECT 
    t.ArtistName AS Artista,
    SUM(f.TotalLine) AS TotalVentas
FROM FactSales f
INNER JOIN DimTrack t 
    ON f.TrackSK = t.TrackSK
GROUP BY t.ArtistName
ORDER BY TotalVentas DESC;
GO

---------------------------------------------------------
-- 4. Total de ventas por país
---------------------------------------------------------
SELECT 
    c.Country AS Pais,
    SUM(f.TotalLine) AS TotalVentas
FROM FactSales f
INNER JOIN DimCustomer c 
    ON f.CustomerSK = c.CustomerSK
GROUP BY c.Country
ORDER BY TotalVentas DESC;
GO
