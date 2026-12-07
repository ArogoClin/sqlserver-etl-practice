--Create dbo.usp_GetCellHistory that takes a serial number and returns every test for that cell, oldest first.

CREATE OR ALTER PROCEDURE dbo.usp_GetCellHistory
    @SerNum NVARCHAR(30)
AS 
BEGIN

    SELECT c.SerialNo, tr.CapacityAh, tr.DcirMOhm, tr.SohPct, tr.TestDate
    FROM dbo.Cells AS c
    JOIN dbo.TestResults AS tr ON c.CellId = tr.CellId
    WHERE c.SerialNo = @SerNum
    ORDER BY tr.TestDate;
END;

GO


EXEC dbo.usp_GetCellHistory @SerNum = N'C-1002';

GO

-- Create dbo.usp_GradeCell @SerNum, @Grade CHAR(1) OUTPUT that grades a cell from its latest SoH: 
-- A at 95% or more, B at 85–95%, C below 85%. THROW an error if the serial doesn't exist.

CREATE OR ALTER PROCEDURE dbo.usp_GradeCell
    @SerNum NVARCHAR(30),
    @Grade  CHAR(1) OUTPUT
AS
BEGIN
    -- Step 1: if the cell doesn't exist, THROW
    IF NOT EXISTS (SELECT 1 FROM dbo.Cells WHERE SerialNo = @SerNum)
    BEGIN
        ;THROW 50001, 'Cell not found.', 1;
    END;

    -- Step 2: get this cell's latest SoH
    DECLARE @LatestSoh DECIMAL(5,2);
    SELECT TOP 1 @LatestSoh = tr.SohPct
    FROM dbo.Cells AS c
    JOIN dbo.TestResults AS tr ON c.CellId = tr.CellId
    WHERE c.SerialNo = @SerNum
    ORDER BY tr.TestDate DESC;

     -- Step 2b: no SoH means we can't grade the cell
    IF @LatestSoh IS NULL
    BEGIN
        ;THROW 50002, 'No SoH recorded for this cell.', 1;
    END;

    -- Step 3: set the grade
    SET @Grade = CASE
        WHEN @LatestSoh >= 95 THEN 'A'
        WHEN @LatestSoh >= 85 THEN 'B'
        ELSE 'C'
    END;
END;

GO

DECLARE @Result CHAR(1);

EXEC dbo.usp_GradeCell @SerNum = N'C-1001', @Grade = @Result OUTPUT;
SELECT N'C-1001' AS Cell, @Result AS Grade;

EXEC dbo.usp_GradeCell @SerNum = N'C-1002', @Grade = @Result OUTPUT;
SELECT N'C-1002' AS Cell, @Result AS Grade;

EXEC dbo.usp_GradeCell @SerNum = N'C-9999', @Grade = @Result OUTPUT;

GO

DECLARE @Result CHAR(1);

EXEC dbo.usp_GradeCell @SerNum = N'C-1006', @Grade = @Result OUTPUT;
SELECT N'C-1006' AS Cell, @Result AS Grade;

GO

DECLARE @Result CHAR(1);
EXEC dbo.usp_GradeCell @SerNum = N'C-1008', @Grade = @Result OUTPUT;
SELECT N'C-1008' AS Cell, @Result AS Grade;

GO