# SQL Server ETL Practice: Battery Test Data Pipeline

## What this is
A practice project where I learned SQL Server and T-SQL, starting from creating tables and writing basic queries, through window functions and stored procedures, to building a small ETL pipeline. The data models battery cell test results, based on my work on AceleCore, a battery lifecycle system at AceleAfrica.

## How the pipeline works
**staging → clean & validate → reject bad rows → MERGE good rows → log the run**

1. Raw test results land in a **staging table** exactly as they arrive, with every column stored as text, so one bad value can't stop the load.
2. The data is **cleaned and validated**: spaces are trimmed, text is converted to dates and numbers with `TRY_CAST`, and each row is checked against business rules.
3. Rows that fail are written to a **rejects table** with the reason, so the source can be fixed.
4. Valid rows are **merged** into the test results table: new tests are inserted, existing ones are updated.
5. Every run is **logged** with rows read, inserted, updated and rejected, plus its status and any error.

The whole load runs inside a **transaction**: if anything fails, all changes are rolled back and the failure is logged. Staging is cleared only after a successful load, so each batch is processed once.

## What it handles
- Untrimmed text (extra spaces around values)
- Invalid numbers (e.g. `abc` in a numeric field)
- Empty dates (which SQL Server would otherwise turn into 1900-01-01)
- Unknown cells (serial numbers not in the database)
- Out-of-range values (e.g. a state of health above 100%)
- Re-runs without duplicates (the load is idempotent)
- Rollback on failure, with the error recorded in the run log

## Files
| File | What it does |
|---|---|
| `00_setup_batterylab.sql` | Creates the BatteryLab database and loads sample cells, packs and test results |
| `01_counts.sql` | Row counts per table, including a single-row summary with subqueries |
| `02_level1.sql` | Core SQL: filtering, sorting, `TOP`, `GROUP BY` / `HAVING`, joins, `CASE` |
| `03_level2.sql` | Window functions: `ROW_NUMBER`, `RANK` / `DENSE_RANK`, `LAG`, chained CTEs |
| `04_procedures.sql` | Stored procedures with parameters, `OUTPUT` values, `THROW` and NULL handling |
| `05_mini_etl.sql` | ETL setup: staging, rejects and run-log tables, plus a sample batch of raw data |
| `06_load_procedure.sql` | The pipeline itself: `dbo.usp_LoadTestResults` |

## How to run it
1. Install Docker, then start SQL Server 2022 Developer Edition:
   ```bash
   docker run -d --name sqlserver \
     -e 'ACCEPT_EULA=Y' -e 'MSSQL_SA_PASSWORD=YourStrong!Passw0rd' \
     -e 'MSSQL_PID=Developer' -e 'MSSQL_MEMORY_LIMIT_MB=2048' \
     -p 127.0.0.1:1433:1433 -v mssql-data:/var/opt/mssql \
     mcr.microsoft.com/mssql/server:2022-latest
   ```
2. Connect with VS Code (SQL Server extension) or `sqlcmd`.
3. Run `00_setup_batterylab.sql` to create the database.
4. Files `01`–`04` are practice exercises and can be run in any order.
5. For the pipeline: run `05_mini_etl.sql`, then `06_load_procedure.sql`, then:
   ```sql
   EXEC dbo.usp_LoadTestResults;
   SELECT * FROM dbo.EtlRunLog ORDER BY RunId DESC;
   SELECT * FROM dbo.EtlRejects;
   ```

## What I learned
- How to clean and validate messy data in SQL, and the traps that silently corrupt it (`DECIMAL` without precision, empty strings becoming 1900-01-01, NULL in comparisons)
- Why ETL loads need staging tables, a rejects table and a run log
- How `MERGE` makes a load safe to re-run without creating duplicates
- How transactions with `TRY/CATCH` keep data consistent when something fails
- How to match records reliably, and why a clear matching rule matters