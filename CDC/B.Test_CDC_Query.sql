SELECT * FROM [dbo].[Test_Source]
SELECT * FROM [dbo].[Test_Target]


------------------------------------------------
-- 1. FULL LOAD
------------------------------------------------

--DELETE FROM [dbo].[Test_Target]
--INSERT INTO [dbo].[Test_Target] (EmpId, EmpName, Salary, DeptId) 
--SELECT * FROM [dbo].[Test_Source]

--DROP TABLE [dbo].[cdc_states]

--SELECT * FROM [dbo].[cdc_states]

