
-- Cells recived in August or later
SELECT * 
FROM dbo.Cells
WHERE ReceivedDate >= '2026-08-01';


-- Show the 3 tests with the highest capacity, using TOP.
SELECT TOP 3 *
FROM dbo.TestResults
ORDER BY CapacityAh DESC;


-- Count the number of cells per manufacturer, and order the results by the count in descending order.
SELECT Manufacturer, COUNT(*) AS CellCount
FROM dbo.Cells
GROUP BY Manufacturer
ORDER BY COUNT(*) DESC;

-- Find all cells that have no test results, and show their details.
SELECT c.CellId, c.SerialNo, c.Manufacturer, c.Chemistry, c.ReceivedDate
FROM dbo.Cells AS c
LEFT JOIN dbo.TestResults AS tr ON c.CellId = tr.CellId
WHERE tr.TestDate IS NULL;

-- Find the average state of health (SohPct) for each chemistry type, but only show those chemistries with an average SohPct above 95%.
SELECT C.Chemistry, AVG(tr.SohPct) AS AvgSohPct
FROM dbo.Cells AS c
JOIN dbo.TestResults AS tr ON c.CellId = tr.CellId
GROUP BY c.Chemistry
HAVING AVG(tr.SohPct) > 95;

-- Show the test dates for each cell, take latest date for each cell.
SELECT c.CellId, MAX(tr.TestDate) AS LatestTestDate
FROM dbo.Cells AS c
JOIN dbo.TestResults AS tr ON c.CellId = tr.CellId
GROUP BY c.CellId;

-- Tests in the last 120 days, using DATEADD and GETDATE().
SELECT *
FROM dbo.TestResults
WHERE TestDate >= DATEADD(DAY, -120, GETDATE());


SELECT TestId,
    CASE
        WHEN CapacityAh IS NULL THEN 'Missing'
        ELSE CAST(CapacityAh AS VARCHAR(50))
    END AS CapacityStatus
FROM dbo.TestResults;