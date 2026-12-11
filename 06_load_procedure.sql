CREATE OR ALTER PROCEDURE dbo.usp_LoadTestResults
AS
BEGIN
    SET NOCOUNT ON;
        DROP TABLE IF EXISTS #Validated;

        WITH Cleaned AS (
            SELECT stg.StgId, stg.SourceFile, TRIM(stg.SerialNo) AS Cleanserial, c.CellId, 
                TRY_CAST(NULLIF(TRIM(stg.TestDate), '') AS DATE) AS CleanDate,
                TRY_CAST(TRIM(stg.CapacityAh) AS DECIMAL(6, 3)) AS CleanCapacity, 
                TRY_CAST(stg.DcirMOhm AS DECIMAL(6, 2)) AS CleanDcir,
                TRY_CAST(stg.SohPct AS DECIMAL(5, 2)) AS CleanSoh
            FROM dbo.StgTestResults AS stg
            LEFT JOIN dbo.Cells AS c ON TRIM(stg.SerialNo) = c.SerialNo

        ),
        Validated AS (
            SELECT *,
                CASE 
                    WHEN CellId IS NULL THEN 'Unknown serial'
                    WHEN CleanCapacity IS NULL OR CleanDcir IS NULL OR CleanSoh IS NULL THEN 'Invalid number'
                    WHEN CleanSoh NOT BETWEEN 0 AND 100 THEN 'SoH out of range'
                    WHEN CleanDate IS NULL THEN 'Invalid test date'
                END AS RejectReason
            FROM Cleaned
        )


        SELECT *
        INTO #Validated
        FROM Validated;

        DECLARE @MergeActions TABLE(ActionTaken NVARCHAR(10));
        DECLARE @StartedAt    DATETIME2 = SYSDATETIME();
        DECLARE @RowsRead     INT = (SELECT COUNT(*) FROM #Validated);  
        DECLARE @RowsRejected INT = (SELECT COUNT(*) FROM #Validated WHERE RejectReason IS NOT NULL);
        DECLARE @RowsInserted INT, @RowsUpdated INT;

        BEGIN TRY
            ;BEGIN TRANSACTION;
                INSERT INTO dbo.EtlRejects (StgId, SerialNo, SourceFile, RejectReason)
                SELECT StgId,CleanSerial, SourceFile, RejectReason
                FROM #Validated
                WHERE RejectReason IS NOT NULL;

                MERGE dbo.TestResults AS target                    -- the table we're changing (your phone)
                USING (
                    SELECT CellId, CleanDate, CleanCapacity, CleanDcir, CleanSoh
                    FROM #Validated
                    WHERE RejectReason IS NULL                     -- only the good rows (the friend's list)
                ) AS source
                ON  target.CellId   = source.CellId                -- how we recognise "the same test":
                AND target.TestDate = source.CleanDate             -- same cell AND same date
                WHEN MATCHED THEN                                  -- already in TestResults -> update it
                    UPDATE SET target.CapacityAh = source.CleanCapacity,
                            target.DcirMOhm   = source.CleanDcir,
                            target.SohPct     = source.CleanSoh
                WHEN NOT MATCHED BY TARGET THEN                    -- not in TestResults -> add it
                    INSERT (CellId, TestDate, CapacityAh, DcirMOhm, SohPct)
            
                    VALUES (source.CellId, source.CleanDate, source.CleanCapacity, source.CleanDcir, source.CleanSoh)
                OUTPUT $action INTO @MergeActions;

                TRUNCATE TABLE dbo.StgTestResults; 

            COMMIT TRANSACTION;

            SELECT @RowsInserted = ISNULL(SUM(CASE WHEN ActionTaken = 'INSERT' THEN 1 ELSE 0 END), 0),
                @RowsUpdated  = ISNULL(SUM(CASE WHEN ActionTaken = 'UPDATE' THEN 1 ELSE 0 END), 0)
            FROM @MergeActions;

            INSERT INTO dbo.EtlRunLog (StartedAt, EndedAt, RowsRead, RowsRejected, RowsInserted, RowsUpdated, Status)
            VALUES(@StartedAt, SYSDATETIME(), @RowsRead, @RowsRejected, @RowsInserted, @RowsUpdated, 'Succeeded')
        END TRY
        BEGIN CATCH 
            IF @@TRANCOUNT > 0
                ROLLBACK TRANSACTION;
            INSERT INTO dbo.EtlRunLog (StartedAt, EndedAt, RowsRead, RowsRejected, RowsInserted, RowsUpdated, Status, ErrorMessage)
            VALUES(@StartedAt, SYSDATETIME(), @RowsRead, @RowsRejected, @RowsInserted, @RowsUpdated, 'Failed', ERROR_MESSAGE())
            ;THROW;
        END CATCH;
END;
GO

EXEC dbo.usp_LoadTestResults;
EXEC dbo.usp_LoadTestResults;

SELECT * FROM dbo.EtlRunLog ORDER BY RunId DESC;
SELECT COUNT(*) AS Rejects FROM dbo.EtlRejects;
SELECT COUNT(*) FROM dbo.TestResults;

SELECT TOP 2 * FROM dbo.EtlRunLog ORDER BY RunId DESC;