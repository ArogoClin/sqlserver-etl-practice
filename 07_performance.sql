SET STATISTICS IO ON;

DROP TABLE IF EXISTS dbo.BigTests;

CREATE TABLE dbo.BigTests (
    TestId     INT IDENTITY(1,1) PRIMARY KEY,
    CellId     INT          NOT NULL,
    TestDate   DATETIME2    NOT NULL,
    CapacityAh DECIMAL(6,3) NOT NULL,
    SohPct     DECIMAL(5,2) NOT NULL
);

INSERT INTO dbo.BigTests (CellId, TestDate, CapacityAh, SohPct)
SELECT
    value % 5000 + 1,                                  -- 5,000 different cells
    DATEADD(MINUTE, value, '2025-01-01'),              -- one test per minute from Jan 2025
    90 + (value % 200) / 10.0,                         -- capacity between 90 and 110
    80 + (value % 200) / 10.0                          -- SoH between 80 and 100
FROM GENERATE_SERIES(1, 500000);

CREATE NONCLUSTERED INDEX IX_BigTests_CellId_TestDate
ON dbo.BigTests (CellId, TestDate DESC);

SELECT COUNT(*) FROM dbo.BigTests;                     -- expect 500000

SELECT TestId, TestDate, SohPct
FROM dbo.BigTests
WHERE CellId = 42
ORDER BY TestDate DESC;