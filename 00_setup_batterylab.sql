CREATE DATABASE BatteryLab;
GO
USE BatteryLab;

CREATE TABLE dbo.Cells (
    CellId INT PRIMARY KEY IDENTITY(1,1),
    SerialNo NVARCHAR(30) NOT NULL,
    Manufacturer NVARCHAR(50) NOT NULL,
    Chemistry NVARCHAR(20) NOT NULL,
    ReceivedDate DATE NOT NULL
)
CREATE TABLE dbo.TestResults (
  TestId INT IDENTITY(1,1) PRIMARY KEY,
  CellId INT NOT NULL REFERENCES dbo.cells(CellId),
  TestDate DATETIME2 NOT NULL,
  CapacityAh DECIMAL(6,3) NULL,
  DcirMOhm DECIMAL(6,2) NULL,
  SohPct DECIMAL(5,2) NULL
);
CREATE TABLE dbo.Packs (
  PackId INT IDENTITY(1,1) PRIMARY KEY,
  PackCode NVARCHAR(20) NOT NULL UNIQUE,
  Status NVARCHAR(20) NOT NULL,
  DeployedTo NVARCHAR(100) NULL
);
CREATE TABLE dbo.PackCells (
  PackId INT NOT NULL REFERENCES dbo.Packs(PackId),
  CellId INT NOT NULL REFERENCES dbo.Cells(CellId),
  PRIMARY KEY (PackId, CellId)
);
GO
INSERT INTO dbo.Cells (SerialNo, Manufacturer, Chemistry, ReceivedDate) VALUES
 (N'C-1001', N'EVE', N'LFP', '2026-06-10'), (N'C-1002', N'EVE', N'LFP', '2026-06-10'),
 (N'C-1003', N'CATL', N'LFP', '2026-07-02'), (N'C-1004', N'CATL', N'NMC', '2026-07-02'),
 (N'C-1005', N'Samsung', N'NMC', '2026-08-15'), (N'C-1006', N'Samsung', N'NMC', '2026-08-15'),
 (N'C-1007', N'EVE', N'LFP', '2026-09-01'), (N'C-1008', N'CATL', N'LFP', '2026-10-20');
INSERT INTO dbo.TestResults (CellId, TestDate, CapacityAh, DcirMOhm, SohPct) VALUES
 (1, '2026-06-12', 100.200, 0.85, 99.10), (1, '2026-09-12', 97.800, 0.92, 96.70),
 (2, '2026-06-12', 99.500, 0.88, 98.40), (2, '2026-09-12', 91.300, 1.20, 90.30),
 (3, '2026-07-05', 280.100, 0.30, 99.60), (3, '2026-10-05', 276.400, 0.33, 98.30),
 (4, '2026-07-05', 50.200, 1.10, 97.20), (5, '2026-08-18', 3.050, 22.50, 98.00),
 (5, '2026-11-18', 2.810, 26.10, 90.30), (6, '2026-08-18', NULL, 23.00, NULL),
 (7, '2026-09-03', 99.900, 0.86, 98.80);
-- Cell 8 has no tests on purpose.
INSERT INTO dbo.Packs (PackCode, Status, DeployedTo) VALUES
 (N'P-01', N'Deployed', N'Kitengela clinic'), (N'P-02', N'Assembly', NULL), (N'P-03', N'Service', N'Naivasha farm');
INSERT INTO dbo.PackCells (PackId, CellId) VALUES (1,1),(1,2),(2,3),(2,7),(3,5),(3,6);