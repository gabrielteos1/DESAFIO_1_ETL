-- 1. Crear la base de datos del Data Warehouse
IF NOT EXISTS (SELECT 1 FROM sys.databases WHERE name = 'ChinookDW')
BEGIN
    CREATE DATABASE [ChinookDW];
END
GO

USE [ChinookDW];
GO
USE [ChinookDW];
GO

-- DimDate (surrogate DateId)
CREATE TABLE dbo.DimDate (
    DateId INT IDENTITY(1,1) PRIMARY KEY,
    FullDate DATE NOT NULL UNIQUE,
    [Year] INT NOT NULL,
    [Month] INT NOT NULL,
    MonthName NVARCHAR(20),
    [Day] INT NOT NULL,
    DayOfWeek INT,
    IsWeekend BIT
);
GO

-- DimCustomer
CREATE TABLE dbo.DimCustomer (
    CustomerSK INT IDENTITY(1,1) PRIMARY KEY,
    CustomerId INT NOT NULL UNIQUE,     -- clave natural desde Chinook
    FirstName NVARCHAR(40),
    LastName NVARCHAR(40),
    FullName NVARCHAR(120),
    Company NVARCHAR(80),
    City NVARCHAR(40),
    State NVARCHAR(40),
    Country NVARCHAR(40),
    Email NVARCHAR(60),
    LoadDate DATETIME DEFAULT GETDATE()
);
GO

-- DimTrack
CREATE TABLE dbo.DimTrack (
    TrackSK INT IDENTITY(1,1) PRIMARY KEY,
    TrackId INT NOT NULL UNIQUE,        -- clave natural desde Chinook
    TrackName NVARCHAR(200),
    AlbumTitle NVARCHAR(160),
    ArtistName NVARCHAR(120),
    GenreName NVARCHAR(120),
    MediaTypeName NVARCHAR(120),
    Composer NVARCHAR(220),
    Milliseconds INT,
    Bytes INT,
    UnitPrice NUMERIC(10,2),
    LoadDate DATETIME DEFAULT GETDATE()
);
GO

-- FactSales
CREATE TABLE dbo.FactSales (
    FactSalesId INT IDENTITY(1,1) PRIMARY KEY,
    DateId INT NOT NULL,
    CustomerSK INT NOT NULL,
    TrackSK INT NOT NULL,
    InvoiceId INT NOT NULL,
    InvoiceLineId INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice NUMERIC(10,2) NOT NULL,
    TotalLine NUMERIC(10,2) NOT NULL,
    LoadDate DATETIME DEFAULT GETDATE()
);
GO

-- FK (opcional, útiles para integridad durante la carga inicial)
ALTER TABLE dbo.FactSales
    ADD CONSTRAINT FK_FactSales_DimDate FOREIGN KEY (DateId) REFERENCES dbo.DimDate(DateId);

ALTER TABLE dbo.FactSales
    ADD CONSTRAINT FK_FactSales_DimCustomer FOREIGN KEY (CustomerSK) REFERENCES dbo.DimCustomer(CustomerSK);

ALTER TABLE dbo.FactSales
    ADD CONSTRAINT FK_FactSales_DimTrack FOREIGN KEY (TrackSK) REFERENCES dbo.DimTrack(TrackSK);
GO

USE ChinookDW;
GO

IF OBJECT_ID('dbo.Stg_Errors') IS NOT NULL
    DROP TABLE dbo.Stg_Errors;
GO

CREATE TABLE dbo.Stg_Errors
(
    ErrorId INT IDENTITY(1,1) PRIMARY KEY,   -- identificador único
    SourceTable NVARCHAR(50) NOT NULL,       -- de dónde vino (ej. FactSales)
    ErrorMessage NVARCHAR(255) NOT NULL,     -- qué error tuvo (ej. InvalidQty)
    RawData NVARCHAR(MAX) NULL,              -- la fila en bruto (concatenada)
    ErrorDate DATETIME NOT NULL DEFAULT GETDATE()  -- cuándo ocurrió
);

