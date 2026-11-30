SELECT COUNT(*) AS CellCount FROM dbo.Cells;
GO
SELECT COUNT(*) AS TestResultCount FROM dbo.TestResults;
GO
SELECT COUNT(*) AS PackCount FROM dbo.Packs;
GO
SELECT COUNT(*) AS PackCellCount FROM dbo.PackCells;

GO

SELECT
   (SELECT COUNT(*) FROM dbo.Cells)       AS CellCount,
   (SELECT COUNT(*) FROM dbo.TestResults) AS TestResultCount,
   (SELECT COUNT(*) FROM dbo.Packs)       AS PackCount,
   (SELECT COUNT(*) FROM dbo.PackCells)   AS PackCellCount;