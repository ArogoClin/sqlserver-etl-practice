
DROP TABLE IF EXISTS dbo.StgTestResults;
DROP TABLE IF EXISTS dbo.EtlRejects;

CREATE TABLE dbo.StgTestResults (
    StgId INT IDENTITY(1, 1) PRIMARY KEY,
    SerialNo NVARCHAR(50),
    TestDate NVARCHAR(50),
    CapacityAh NVARCHAR(50),
    DcirMOhm NVARCHAR(50),
    SohPct NVARCHAR(50),
    SourceFile NVARCHAR(100),
    LoadedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.EtlRejects (
    RejectId     INT IDENTITY(1,1) PRIMARY KEY,
    StgId        INT,
    SerialNo     NVARCHAR(50),
    SourceFile   NVARCHAR(100),
    RejectReason NVARCHAR(100),
    RejectedAt   DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

IF OBJECT_ID('dbo.EtlRunLog') IS NULL

CREATE TABLE dbo.EtlRunLog (
    RunId        INT IDENTITY(1,1) PRIMARY KEY,
    StartedAt    DATETIME2 NOT NULL,
    EndedAt      DATETIME2 NULL,
    RowsRead     INT NULL,
    RowsInserted INT NULL,
    RowsUpdated  INT NULL,
    RowsRejected INT NULL,
    Status       NVARCHAR(20) NOT NULL,
    ErrorMessage NVARCHAR(4000) NULL
);
 
INSERT INTO dbo.StgTestResults (SerialNo, TestDate, CapacityAh, DcirMOhm, SohPct, SourceFile) VALUES
 (N'C-1004',   N'2026-11-20', N'49.800',  N'1.15',  N'96.40',  N'neware_20261120.xlsx'),
 (N'C-1007',   N'2026-11-20', N'99.100',  N'0.88',  N'98.00',  N'neware_20261120.xlsx'),
 (N'C-1008',   N'2026-11-21', N'281.000', N'0.31',  N'99.80',  N'neware_20261121.xlsx'),
 (N'C-1003',   N'2026-10-05', N'276.400', N'0.33',  N'98.30',  N'neware_20261121.xlsx'),
 (N'C-1001',   N'2026-09-12', N'97.900',  N'0.92',  N'96.80',  N'neware_20261121.xlsx'),
 (N'C-2001',   N'2026-11-20', N'100.000', N'0.80',  N'99.00',  N'neware_20261121.xlsx'),
 (N'C-1002',   N'2026-11-20', N'abc',     N'1.25',  N'89.10',  N'neware_20261122.xlsx'),
 (N'C-1005',   N'',           N'2.700',   N'27.00', N'88.50',  N'neware_20261122.xlsx'),
 (N'  C-1006 ',N'2026-11-22', N' 3.020 ', N'22.80', N'97.50',  N'neware_20261122.xlsx'),
 (N'C-1004',   N'2026-11-25', N'49.500',  N'1.16',  N'150.00', N'neware_20261122.xlsx');

-- SELECT * FROM dbo.StgTestResults;

GO

--SELECT StgId, TRIM(SerialNo) AS SerialNo, TRY_CAST(NULLIF(TRIM(TestDate), '') AS DATE) AS TestDate, TRY_CAST(TRIM(CapacityAh) AS DECIMAL(6, 3)) AS CapacityAh, TRY_CAST(SohPct AS DECIMAL(5, 2)) AS SohPct
--FROM dbo.StgTestResults;


  

SELECT * FROM dbo.EtlRunLog;



