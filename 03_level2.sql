-- Using ROW_NUMBER(), return only the latest test for each cell.
WITH NumberedTests AS (
    SELECT c.CellId, c.SerialNo,tr.CapacityAh, tr.DcirMOhm, tr.SohPct, tr.TestDate,
    ROW_NUMBER() OVER(
        PARTITION BY c.SerialNo
        ORDER BY tr.TestDAte DESC
    ) As RowNum
    FROM dbo.Cells AS c
    LEFT JOIN dbo.TestResults AS tr ON c.CellId = tr.CellId
)

SELECT * 
FROM NumberedTests
WHERE RowNum = 1;

-- Rank cells by their latest SoH within each manufacturer, using RANK()
WITH NumberedTests AS (
    SELECT c.CellId, c.SerialNo, c.Manufacturer, tr.SohPct, tr.TestDate,
        ROW_NUMBER() OVER (
            PARTITION BY c.CellId          -- one group per cell (per student)
            ORDER BY tr.TestDate DESC      -- newest test first
        ) AS RowNum
    FROM dbo.Cells AS c
    JOIN dbo.TestResults AS tr ON c.CellId = tr.CellId
),
LatestTests AS (
    SELECT * FROM NumberedTests WHERE RowNum = 1   -- keep only each cell's newest test
)
SELECT Manufacturer, SerialNo, SohPct,
    RANK() OVER (
        PARTITION BY Manufacturer      -- one ranking per manufacturer (per class)
        ORDER BY SohPct DESC           -- best health = rank 1
    ) AS SohRank
FROM LatestTests;


-- For each chemistry (LFP, NMC), rank cells by their latest capacity (CapacityAh), highest first, using DENSE_RANK()

WITH NumberedTests AS (
    SELECT c.CellId, c.SerialNo, c.Chemistry, tr.CapacityAh, tr.TestDate,
    ROW_NUMBER() OVER (
        PARTITION BY c.CellId
        ORDER BY tr.TestDate DESC
    ) AS RowNum

    FROM dbo.Cells AS c
    JOIN dbo.TestResults AS tr ON c.CellId = tr.CellId
),
LatestTests AS (
    SELECT *
    FROM NumberedTests
    WHERE RowNum = 1
)
SELECT CellId, SerialNo, Chemistry, CapacityAh, TestDate,
    DENSE_RANK() OVER (
        PARTITION BY Chemistry
        ORDER BY CapacityAh DESC
    ) AS CapacityRank
FROM LatestTests


-- Using LAG(), show each test with the capacity drop since that cell's previous test.
SELECT c.CellId, c.SerialNo, tr.TestDate, tr.CapacityAh, LAG(tr.CapacityAh)
 OVER(
    PARTITION BY c.CellId
    ORDER BY tr.TestDate
) AS PrevCapacity,
tr.CapacityAh - LAG(tr.CapacityAh) OVER(PARTITION BY c.CellId ORDER BY tr.TestDate) AS CapacityChange
FROM dbo.Cells AS c
JOIN dbo.TestResults AS tr ON c.CellId = tr.CellId





