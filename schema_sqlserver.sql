-- =====================================================
-- OccupancyManager — SQL Server Schema
-- =====================================================
-- Run this script on SQL Server if you prefer SQL Server
-- over the default SQLite. Then update appsettings.json
-- connection string and swap UseSqlite for UseSqlServer.
-- =====================================================

USE master;
GO

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'OccupancyManager')
    CREATE DATABASE OccupancyManager;
GO

USE OccupancyManager;
GO

-- ── Property Groups ──────────────────────────────────
IF OBJECT_ID('dbo.PropertyGroups', 'U') IS NULL
CREATE TABLE dbo.PropertyGroups (
    Id          INT           NOT NULL IDENTITY(1,1) PRIMARY KEY,
    Name        NVARCHAR(100) NOT NULL,
    Description NVARCHAR(500) NOT NULL DEFAULT ''
);
GO

-- ── Units ─────────────────────────────────────────────
IF OBJECT_ID('dbo.Units', 'U') IS NULL
CREATE TABLE dbo.Units (
    Id                INT            NOT NULL IDENTITY(1,1) PRIMARY KEY,
    PropertyGroupId   INT            NOT NULL,
    UnitNumber        NVARCHAR(20)   NOT NULL,
    StreetName        NVARCHAR(200)  NOT NULL,
    ResidentName      NVARCHAR(200)      NULL,
    CertificationDate DATE               NULL,
    RentPaidDate      DATE               NULL,
    Comments          NVARCHAR(1000)     NULL,
    LastUpdated       DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),

    CONSTRAINT FK_Units_PropertyGroups
        FOREIGN KEY (PropertyGroupId)
        REFERENCES dbo.PropertyGroups(Id)
        ON DELETE CASCADE
);
GO

CREATE INDEX IX_Units_PropertyGroupId ON dbo.Units (PropertyGroupId);
CREATE INDEX IX_Units_StreetName      ON dbo.Units (StreetName);
GO

-- ── Seed Data ─────────────────────────────────────────
INSERT INTO dbo.PropertyGroups (Name, Description) VALUES
    ('Affordable',    'Affordable Housing Units'),
    ('Linde Parkway', 'Linde Parkway Complex'),
    ('The',           'The Property Group');
GO

DECLARE @Affordable  INT = (SELECT Id FROM dbo.PropertyGroups WHERE Name = 'Affordable');
DECLARE @Linde       INT = (SELECT Id FROM dbo.PropertyGroups WHERE Name = 'Linde Parkway');
DECLARE @TheGroup    INT = (SELECT Id FROM dbo.PropertyGroups WHERE Name = 'The');

INSERT INTO dbo.Units
    (PropertyGroupId, UnitNumber, StreetName, ResidentName, CertificationDate, RentPaidDate, Comments)
VALUES
    -- Affordable
    (@Affordable, '101', 'Oak Street',    'Maria Gonzalez',   '2024-01-15', '2024-11-01', 'Lease renewed'),
    (@Affordable, '102', 'Oak Street',    'James Kim',        '2024-03-20', '2024-11-01', ''),
    (@Affordable, '103', 'Oak Street',    NULL,               NULL,         NULL,         'Vacant - painting'),
    (@Affordable, '201', 'Maple Avenue',  'Sandra Lee',       '2024-02-10', '2024-10-01', ''),
    (@Affordable, '202', 'Maple Avenue',  'Robert Davis',     '2024-05-05', '2024-11-03', 'Late payment history'),

    -- Linde Parkway
    (@Linde, '1A', 'Linde Parkway',  'Patricia White',  '2024-04-01', '2024-11-01', ''),
    (@Linde, '1B', 'Linde Parkway',  'Kevin Thompson',  '2024-06-15', NULL,         'Awaiting rent'),
    (@Linde, '2A', 'Linde Parkway',  NULL,              NULL,         NULL,         'Vacant'),
    (@Linde, '2B', 'Linde Parkway',  'Angela Reyes',    '2024-01-20', '2024-11-01', ''),
    (@Linde, '3A', 'Parkway Court',  'David Singh',     '2024-07-08', '2024-11-02', ''),

    -- The Group
    (@TheGroup, 'A1', 'Elm Drive',   'Barbara Scott',   '2024-02-28', '2024-11-01', ''),
    (@TheGroup, 'A2', 'Elm Drive',   'Charles Brown',   '2024-03-15', '2024-10-31', 'Lease expires Jan 2025'),
    (@TheGroup, 'B1', 'Cedar Lane',  NULL,              NULL,         NULL,         'Under renovation'),
    (@TheGroup, 'B2', 'Cedar Lane',  'Susan Martinez',  '2024-08-10', '2024-11-01', ''),
    (@TheGroup, 'C1', 'Cedar Lane',  'Michael Johnson', '2024-05-22', '2024-11-04', 'Accessibility accommodations');
GO

SELECT 'Schema created successfully. Units: ' + CAST(COUNT(*) AS VARCHAR) + ' rows.' AS Result
FROM dbo.Units;
GO
