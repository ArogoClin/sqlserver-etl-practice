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
ON dbo.BigTests (CellId, TestDate DESC)
INCLUDE (SohPct)
WITH (DROP_EXISTING = ON);

SELECT COUNT(*) FROM dbo.BigTests;                     -- expect 500000
SELECT TestId, TestDate, SohPct
FROM dbo.BigTests
WHERE CellId = 42
ORDER BY TestDate DESC;

WITH NumberedCells AS(
    SELECT SerialNo, CellId,
    ROW_NUMBER() OVER (
            PARTITION BY SerialNo          -- one group per serial
            ORDER BY CellId
            
        ) AS RowNum
FROM dbo.Cells
)

SELECT * FROM NumberedCells WHERE RowNum > 1;


SELECT SerialNo, COUNT(SerialNo) AS CellCount
FROM dbo.Cells
GROUP BY SerialNo
HAVING COUNT(SerialNo) > 1;


CREATE NONCLUSTERED INDEX IX_BigTests_TestDate
ON dbo.BigTests (TestDate);

SELECT COUNT(*)
FROM dbo.BigTests
WHERE YEAR(TestDate) = 2025 AND MONTH(TestDate) = 3;

SELECT COUNT(*)
FROM dbo.BigTests
WHERE TestDate >= '2025-03-01' AND TestDate < '2025-04-01';