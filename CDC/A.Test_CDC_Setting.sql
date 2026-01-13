------------------------------------------------
-- 1. Create table 
------------------------------------------------
USE [TNTL_TestCDC]
--DROP TABLE [dbo].[Test_Source]

--CREATE TABLE [dbo].[Test_Source]
--(
--	EmpId		int NOT NULL PRIMARY KEY,
--	EmpName		nvarchar(100),
--	Salary		decimal(18,2),
--	DeptId		int
--)

--DROP TABLE [dbo].[Test_Target]

--CREATE TABLE [dbo].[Test_Target]
--(
--	EmpId		int NOT NULL PRIMARY KEY,
--	EmpName		nvarchar(100),
--	Salary		decimal(18,2),
--	DeptId		int,
--	UPDATEDATE	datetime
--)


------------------------------------------------
-- 2. Using CDC 
------------------------------------------------

--EXEC sys.sp_cdc_enable_db;


--EXEC sys.sp_cdc_enable_table
--    @source_schema = 'dbo',
--    @source_name   = 'Test_Source',
--    @role_name     = NULL,
--    @supports_net_changes = 1;
--GO

--EXEC sys.sp_cdc_disable_table
--    @source_schema = 'dbo',
--    @source_name   = 'Test_Source',
--    @capture_instance = 'dbo_Test_Source';
--GO


------------------------------------------------
-- 3. Edit data
------------------------------------------------

--INSERT INTO Test_Source (EmpId, EmpName, Salary, DeptId)
--VALUES
--(1, 'Joanne', 12500.00, 1),
--(2, 'Howard', 15000.00, 1),
--(3, 'Eric', 25600.00, 2)
--(4, 'Rajesh Gupta', 10000.00, 2)
--(5, 'Kartik', 13000.00, 3)
--(6, 'Gitu', 54000.00, 3)
----(8, 'Jaideep', 45000.00, 4),
----(9, 'Manish Singh', 54000.00, 4),
----(10, 'Abhilesh', 52000.00, 4),
----(11, 'Neha', 45200.00, 3);
----(12, 'NEW', 45200.00, 3);


--DELETE FROM Test_Source WHERE EmpId IN (5)

--UPDATE Test_Source
--SET Salary = 100
--WHERE EmpId = 1



------------------------------------------------
-- 4. Validate table log
------------------------------------------------

DECLARE @from_lsn BINARY(10), @to_lsn BINARY(10);

SET @from_lsn = sys.fn_cdc_get_min_lsn('dbo_Test_Source');
SET @to_lsn   = sys.fn_cdc_get_max_lsn();

SELECT *
FROM cdc.fn_cdc_get_net_changes_dbo_Test_Source
(
    @from_lsn,
    @to_lsn,
    'all'
)
;


-- SELECT * FROM [cdc].[dbo_Test_Source_CT] -- WHERE __$operation = 4

-- EXEC sys.sp_cdc_help_jobs;
--job_id	job_type	job_name	maxtrans	maxscans	continuous	pollinginterval	retention	threshold
--D9958BEF-F208-427D-9A77-F360E475D28B	capture	cdc.TNTL_TestCDC_capture	500	10	1	5	0	0
--D8CB9E59-2FF1-42D4-B75B-09C8AE5495AD	cleanup	cdc.TNTL_TestCDC_cleanup	0	0	0	0	4320	5000


SELECT * FROM [cdc].[dbo_Test_Source_CT]