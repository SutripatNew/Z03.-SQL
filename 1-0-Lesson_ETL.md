<img src="picture/SQL-Image.png" width="100">

<br>

# 1. การสร้าง [ table , index ]

1. การสร้างตาราง [ CREATE TABLE ]

    <details>
    <summary> Create New table </summary>
    <div style="margin-left:1em">

    > SQL Create table statement ข้อมูลที่ต้องระบุคือ table name, column name, data type  
    > SQL statement block ต่อไปนี้คือ ตัวอย่างการสร้าง table CUSTOMERS ที่ใช้ ID เป็น primary key ซึ่งต้องมีค่าไม่ซ้ำกัน และไม่มีค่าว่าง (NOT NULL)


    ``` sql
    CREATE TABLE CUSTOMERS(
    ID   INT              NOT NULL,
    NAME VARCHAR (20)     NOT NULL,
    AGE  INT              NOT NULL,
    ADDRESS  CHAR (25) ,
    SALARY   DECIMAL (18, 2),       
    PRIMARY KEY (ID)
    );
    ```

    ที่มา : <a href="https://saixiii.com/database-sql-create-table/">Link</a>

    เราสามารถตรวจสอบตาราง หรือ table ที่สร้างเสร็จสมบูรณ์ โดยดูจากข้อความที่แสดงกลับมาจากฝั่ง SQL server หรือมิเช่นนั้น เราสามารถใช้คำสั่ง DESC ในการดูข้อมูลของ table ที่เราสร้างได้

    SQL> DESC CUSTOMERS; <br>
    | Field   | Type          | Null | Key | Default | Extra |
    |--------|---------------|------|-----|---------|-------|
    | ID     | int(11)       | NO   | PRI |         |       |
    | NAME   | varchar(20)   | NO   |     |         |       |
    | AGE    | int(11)       | NO   |     |         |       |
    | ADDRESS| char(25)      | YES  |     | NULL    |       |
    | SALARY | decimal(18,2) | YES  |     | NULL    |       |

    </div>
    </details>


    <details>
    <summary> Create from exist table </summary>
    <div style="margin-left:1em">

    ``` sql
    CREATE TABLE new_table_name AS
        SELECT column1, column2,...
        FROM existing_table_name
        WHERE ....;
    ```

    ที่มา : <a href="https://w3hmong.com/sql/sql_create_table.htm">Link</a>
    </div>
    </details>

2. การสร้าง index [ CREATE INDEX]

    <details>
    <summary> Create index </summary>
    <div style="margin-left:1em">

    ``` sql
    CREATE INDEX index_name ON 
    table_name (column_name);
    ```

    **คำอธิบาย ต่างๆ**  
    - *ndex_name*     =  ชื่อฟิลด์ใหม่ (ชื่อ index) สำหรับการสร้างคอลัมน์ index
    - *table_name*      = ชื่อตารางที่เราจะเพิ่มฟิลด์ดังกล่าวลงไป
    - *column_name  =* ชื่อฟิลด์ (ชื่อคอลัมน์)

    </div>
    </details>

3. การสร้างตารางวันที่ วันลูป [Create Date Run]

    <details>
    <summary> Create Date Run </summary>
    <div style="margin-left:1em">

    ``` sql
    -- สร้างตาราง DateTable ✔️
    CREATE TABLE D_DateMaster (
        DateID INT PRIMARY KEY,
        Date DATE,
        DD INT,
        MMM NVARCHAR(10),
        YYYY INT,
        DDay NVARCHAR(3),
        DD_MMM NVARCHAR(10),
        Sort_Date	int
    );
    select * FROM D_DateMaster



    -- เพิ่มข้อมูลลงในตาราง DateTable
    DECLARE @startDate DATE = '2020-01-01';
    DECLARE @endDate DATE = '2035-01-01';
    DECLARE @currentDate DATE = @startDate;
    DECLARE @dateID INT = 1;
    DECLARE @i INT = 0;
    DECLARE @YEAR_ORG INT = 0;

    WHILE @currentDate < @endDate
    BEGIN
        IF (@YEAR_ORG = YEAR(@currentDate))
        BEGIN
            SET @i = @i+1;
        END
        ELSE
        BEGIN
            SET @i = 1;
            SET @YEAR_ORG = YEAR(@currentDate);
        END

        INSERT INTO D_DateMaster (DateID,Date,DD,MMM,YYYY,DDay,DD_MMM,Sort_Date )
        VALUES (
            @dateID,
            @currentDate,
            DAY(@currentDate),
            FORMAT(@currentDate,'MMM'),
            YEAR(@currentDate),
            FORMAT(@currentDate, 'ddd'),	
            CONCAT(RIGHT(CONCAT('00',DAY(@currentDate)),2),'-',FORMAT(@currentDate,'MMM')),
            @i

        );
    
        SET @dateID = @dateID + 1;
        SET @currentDate = DATEADD(DAY, 1, @currentDate);
    END;
    ```

    </div>
    </details>

<br>

# 2. การดึงข้อมูล

1. การดึงหัว Columns

    <details>
    <summary> INFORMATION_SCHEMA.COLUMNS </summary>
    <div style="margin-left:1em">

    ``` sql
    SELECT COLUMN_NAME AS ColumnsName
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'DIM_CustomerMaster' -- AND TABLE_SCHEMA = 'dbo';  -- ชื่อตาราง
    ORDER BY 1
    ```

    ``` sql
    SELECT 
        COLUMN_NAME AS ColumnsName,
        DATA_TYPE + 
        CASE 
            WHEN DATA_TYPE IN ('varchar', 'nvarchar', 'char', 'nchar') 
                THEN '(' + CAST(CHARACTER_MAXIMUM_LENGTH AS VARCHAR) + ')'
            WHEN DATA_TYPE = 'decimal' 
                THEN '(' + CAST(NUMERIC_PRECISION AS VARCHAR) + ',' + CAST(NUMERIC_SCALE AS VARCHAR) + ')'
            ELSE '' 
        END AS DataTypes
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'DIM_CustomerMaster' -- AND TABLE_SCHEMA = 'dbo';  -- ชื่อตาราง
    ```

    </div>
    </details>


    <details>
    <summary> Detail </summary>
    <div style="margin-left:1em">

    ``` sql
    SELECT	DB_NAME()		AS	[DB_NAME],
            tab.name		AS	[TABLE_NAME],
            col.column_id	AS	[FIELD_ID],
            col.name		AS	[FIELD_NAME],
            t.name			AS  [FILED_DATA_TYPE],
            col.max_length	AS	[MAX_LENGHTH],
            col.precision	AS	[PRECISION],
            COL.scale		AS  [SCALE],
            col.is_nullable	AS	[IS_NULL],
            IDX.IndexName,
            IDX.IndexType		
    FROM sys.tables AS tab
        INNER JOIN sys.columns	AS col   on tab.object_id = col.object_id
        LEFT  JOIN sys.types		AS t    on col.user_type_id = t.user_type_id
        LEFT  JOIN  (
                        SELECT	distinct IDX.name as IndexName, 
                                IDX.type_desc AS IndexType,
                                COL.Name as ColumnName,
                                COL.object_id
                        FROM sys.tables AS TBL 
                            INNER JOIN sys.schemas AS SCH ON TBL.schema_id = SCH.schema_id 
                            INNER JOIN sys.indexes AS IDX ON TBL.object_id = IDX.object_id 
                            INNER JOIN sys.index_columns IC ON  IDX.object_id = IC.object_id and IDX.index_id = IC.index_id 
                            INNER JOIN sys.columns COL ON ic.object_id = COL.object_id and IC.column_id = COL.column_id					
                    ) IDX ON IDX.object_id	=	TAB.object_id AND IDX.ColumnName = COL.name
    WHERE	TAB.name = 'AKSO_T_Sales_Shop1'
    ORDER BY  tab.name, column_id
    ```

    </div>
    </details>

2. Combination Data

    <details>
    <summary> UNION ALL </summary>
    <div style="margin-left:1em">

    ``` sql
    SELECT *
    FROM [Tabel1]
    UNION ALL
    SELECT *
    FROM [Tabel2]
    ```
    </div>
    </details>

---

## 2.1 Single-Row Functions

1. **String Function**

    > *Manipulation* : We abbreviate *ColName/Character* to *ColName*

    <details>
    <summary> CONCAT </summary>
    <div style="margin-left:1em">

    > CONCAT : Combines multiple strings into one  
    > Formula : `CONCAT(ColName1, ColName2, ...)`
    ``` sql
    SELECT top 20
        [YEAR],
        [FUNCTION_NAME],
        CONCAT([YEAR],'_',[FUNCTION_NAME]) AS Y_FUNCTION
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]

    ```

    <img src="picture/ETL/image.png" width="300">

    </div>
    </details>

    <details>
    <summary> UPPER </summary>
    <div style="margin-left:1em">

    > UPPER : Converts all character to uppercase  
    > Formula : `UPPER(ColName)`

    ``` sql 
    SELECT top 20
        [FUNCTION_NAME],
        UPPER([FUNCTION_NAME]) AS UP_FUNCTION_NAME
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-2.png" width="300">
    </div>
    </details>

    <details>
    <summary> LOWER </summary>
    <div style="margin-left:1em">

    > LOWER : Converts all character to lowercase  
    > Formula : `LOWER(ColName)`

    ``` sql 
    SELECT top 20
        [FUNCTION_NAME],
        LOWER([FUNCTION_NAME]) AS Low_FUNCTION_NAME
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-3.png" width="300">
    </div>
    </details>

    <details>
    <summary> TRIM </summary>
    <div style="margin-left:1em">

    > TRIM : Remove Leading and Trailing spaces   
    > Formula : `TRIM(ColName)`

    ``` sql 
    SELECT	'      Sutripat New ' AS Names,
            TRIM('      Sutripat New ') AS Trim_Names
    ```

    <img src="picture/ETL/image-4.png" width="300">
    </div>
    </details>

    <details>
    <summary> REPLACE </summary>
    <div style="margin-left:1em">

    > REPLACE : Replace specific character with a new character  
    > Formular : `REPLACE(ColName, Old_value, New_value)`

    ``` sql
    SELECT	'Sutripat New' AS Names,
            REPLACE('Sutripat New', ' ', '-') AS Replace_Names
    ```

    <img src="picture/ETL/image-5.png" width="300">
    </div>
    </details>

    <details>
    <summary> STUFF </summary>
    <div style="margin-left:1em">

    > ใช้ในการแทนที่ส่วนหนึ่งของสตริงด้วยอีกสตริง  

    ``` sql
    SELECT STUFF('Hello World', 6, 5, 'SQL') AS Result;
    ```

    <img src="picture/ETL/image-6.png" width="200">
    </div>
    </details>


    > *Calculation* : We abbreviate *ColName/Character* to *ColName*

    <details>
    <summary> LEN </summary>
    <div style="margin-left:1em">

    > LEN : count how many character  
    > Formular : `LEN(ColName)`

    ``` sql
    SELECT top 10 
        [QUESTION],
        LEN([QUESTION]) AS len_QUESTION
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-7.png" width="300">
    </div>
    </details>

    > *String Extraction* : We abbreviate *ColName/Character* to *ColName*

    <details>
    <summary> LEFT </summary>
    <div style="margin-left:1em">

    > LEFT : Extract specific number of Character from the start  
    > Formular : `LEFT(ColName, Number_of_Character)`

    ``` sql
    SELECT top 15
        [FUNCTION_NAME],
        LEFT([FUNCTION_NAME], 4) AS Abbreviate_Function
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-8.png" width="300">
    </div>
    </details>

    <details>
    <summary> RIGHT </summary>
    <div style="margin-left:1em">

    > RIGHT : Extract specific number of Character from the end  
    > Formular : `RIGHT(ColName, Number_of_Character)`

    ``` sql
    SELECT top 15
        [FUNCTION_NAME],
        RIGHT([FUNCTION_NAME], 3) AS ending_Function
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-9.png" width="300">
    </div>
    </details>


    <details>
    <summary> Substring </summary>
    <div style="margin-left:1em">

    > substring : Extracts a part of string at a specified position  
    > Formular :  `SUBSTRING(ColName, Start, Length)`

    ``` sql
    SELECT top 15
        [FUNCTION_NAME],
        SUBSTRING([FUNCTION_NAME], 3,2) AS ending_Function
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-10.png" width="300">
    </div>
    </details>


    <details>
    <summary> CHARINDEX </summary>
    <div style="margin-left:1em">

    > CHARINDEX : Find the first position as you required  
    > Formular : `CHARINDEX(pattern, ColName)`

    ``` sql
    -- CHARINDAX คือ หาตำแหน่ง ของสิ่งที่ต้องการ เช่น จากโค้ดคือ หาตำแหน่งของช่องว่างครั้งแรก
    SELECT	CusName			AS FullName,
            CASE	WHEN	CHARINDEX(' ',CusName) > 0
                    THEN	SUBSTRING(CusName,1,CHARINDEX(' ',CusName)-1)
                    ELSE	CusName
                    END		AS SurName,
            CASE	WHEN	CHARINDEX(' ',CusName) > 0
                    THEN	SUBSTRING(CusName,CHARINDEX(' ',CusName)+1, 
                                        Len(CusName)-CHARINDEX(' ',CusName))
                    ELSE	''
                    END		AS LastName
    FROM Customer;
    ```

    <img src="picture/ETL/image-11.png" width="300">
    </div>
    </details>


    <details>
    <summary> STRING_SPLIT </summary>
    <div style="margin-left:1em">

    ``` sql
    SELECT SalesName
    FROM [AKSORN_MASTER].[dbo].[SALESMAN_MASTER]
    order by [SalesName]

    SELECT value as SalesName
    from [AKSORN_MASTER].[dbo].[SALESMAN_MASTER] cross apply STRING_SPLIT(SalesName,' ')
    ```

    <img src="picture/ETL/image-12.png" width="280">
    </div>
    </details>


    <details>
    <summary> Coalesce </summary>
    <div style="margin-left:1em">

    > Coalesce : Return the first data that not null  
    > Formular : `COALESCE(string1, string2, […])`

    ``` sql
    -- COALESCE SQL คือคำสั่ง return หรือแสดงค่าข้อมูลแรกหลังพบข้อมูล NULL
    SELECT COALESCE( NULL, NULL, 'ABC', 'DEF' ) AS value

    +-------+
    | value |
    +-------+
    | ABC   |
    +-------+
    ```
    </div>
    </details>

2. **Numeric Function**

    <details>
    <summary> ROUND </summary>
    <div style="margin-left:1em">

    > ROUND is a extract data decimal point as a requested   
    > **(but show number of position = number of position of origin data)**  
    > Formular : `ROUND(ColName, decimal point)`

    ``` sql
    SELECT	3.516 AS digit,
            ROUND(3.516, 2) AS round_2,
            ROUND(3.516, 1) AS round_1,
            ROUND(3.516, 0) AS round_0
    ```

    <img src="picture/ETL/image-13.png" width="280">
    </div>
    </details>

    <details>
    <summary> ABS </summary>
    <div style="margin-left:1em">

    > ABS : transform data to positive real number  
    > Formular : `ABS(ColName)`

    ``` sql
    SELECT	-3.516 AS digit,
            ABS(3.516) AS absolute_digit
    ```

    <img src="picture/ETL/image-14.png" width="200">
    </div>
    </details>

3. **Date & Time**

    <details>
    <summary> GETDATE </summary>
    <div style="margin-left:1em">

    > Returns the **current date and time** at the moment when the query is executed.  
    > Formular : `GETDATE()`

    ``` sql
    SELECT	TOP 10
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            GETDATE() AS EXECUTED_DATE
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-15.png" width="300">
    </div>
    </details>

    > Part Extraction : We abbreviate ColName/date to ColName

    <details>
    <summary> DAY </summary>
    <div style="margin-left:1em">

    > Day : Return the day from a date  
    > Formular : `DAY(ColName)`

    ``` sql
    SELECT	TOP 10
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            DAY(UPDATE_DATE) AS DAY_UPDATE
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-16.png" width="300">
    </div>
    </details>

    <details>
    <summary> MONTH </summary>
    <div style="margin-left:1em">

    > Day : Return the month from a date  
    > Formular : `MONTH(ColName)`

    ``` sql
    SELECT	TOP 10
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            MONTH(UPDATE_DATE) AS MONTH_UPDATE
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-17.png" width="300">
    </div>
    </details>

    <details>
    <summary> YEAR </summary>
    <div style="margin-left:1em">

    > Day : Return the year from a date  
    > Formular : `YEAR(ColName)`

    ``` sql
    SELECT	TOP 10
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            YEAR(UPDATE_DATE) AS YEAR_UPDATE
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-18.png" width="300">
    </div>
    </details>

    <details>
    <summary> DAREPART </summary>
    <div style="margin-left:1em">

    > DAREPART : Return a specific part of a date as a number (Hour/Week/Quarter/etc.) of this year  
    > Formular : `DATEPART(part, ColName)`

    - Abbreviation of part
        - Q = QUARTER
        - MM = MONTH

    ``` sql
    SELECT	TOP 10
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            DATEPART(WEEK, UPDATE_DATE) AS WEEK_UPDATE,
            DATEPART(MM, UPDATE_DATE) AS MONTH_UPDATE,
            DATEPART(QUARTER, UPDATE_DATE) AS QUARTER_UPDATE
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-19.png" width="400">
    </div>
    </details>

    <details>
    <summary> DATENAME </summary>
    <div style="margin-left:1em">

    > DATENAME : Return the name of a specific part of a date : use with MONTH/WEEKDAY  
    > Formular : `DATENAME(part, ColName)`

    ``` sql
    SELECT	TOP 10
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            DATENAME(WEEKDAY,UPDATE_DATE) AS WEEK_NAME,
            DATENAME(MONTH,UPDATE_DATE) AS MONTH_NAME
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-20.png" width="400">
    </div>
    </details>


    <details>
    <summary> DATETRUNC </summary>
    <div style="margin-left:1em">

    > DATETRUNC : Reset element that smaller selected & keep elements that bigger selected  
    > Formular : `DATETRUNC(part, ColName)`

    > 🔕 Function `DATETRUNC` is added Year 2022 onward, so older version can’t run it. 

    <img src="picture/ETL/image-21.png" width="360">

    ``` sql
    SELECT	TOP 10
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            DATETRUNC(minute,UPDATE_DATE) AS WEEK_NAME
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    | id | UPDATE_DATE               | UPDATE_DATE_2           |
    |----|---------------------------|-------------------------|
    | 1  | 2022-06-15 16:09:44.570   | 2022-06-15 16:09:00.000 |
    | 2  | 2022-06-15 16:09:44.570   | 2022-06-15 16:09:00.000 |
    | 3  | 2022-06-15 16:09:44.570   | 2022-06-15 16:09:00.000 |
    | 4  | 2022-06-15 16:09:44.570   | 2022-06-15 16:09:00.000 |
    | 5  | 2022-06-15 16:09:44.570   | 2022-06-15 16:09:00.000 |
    | 6  | 2022-06-15 16:09:44.570   | 2022-06-15 16:09:00.000 |
    | 7  | 2022-06-15 16:09:44.570   | 2022-06-15 16:09:00.000 |
    | 8  | 2022-06-15 16:09:44.570   | 2022-06-15 16:09:00.000 |
    | 9  | 2022-06-15 16:09:44.570   | 2022-06-15 16:09:00.000 |
    | 10 | 2022-06-15 16:09:44.570  | 2022-06-15 16:09:00.000 |

    </div>
    </details>

    <details>
    <summary> EOMONTH </summary>
    <div style="margin-left:1em">

    > EOMONTH : Return the last day of a month (End of month)  
    > Formular : `EOMONTH(ColName)`

    ``` sql
    SELECT	TOP 10
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            EOMONTH(UPDATE_DATE) AS last_day
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-22.png" width="360">
    </div>
    </details>

    > Format

    <details>
    <summary> FORMAT </summary>
    <div style="margin-left:1em">

    *AnyType → Only String*

    > Formular : `FORMAT(ColName, format_pattern)`


    > Format as `dd/MM/yyyy`

    ``` sql
    SELECT	TOP 5
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            FORMAT(UPDATE_DATE, 'dd/MMMM/yyyy hh:mm:ss tt') AS NewFormat_DATE
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-23.png" width="360">

    ``` sql
    DECLARE @digit Int = 1;
    DECLARE @DDate date = Getdate()

    WHILE @digit < 10
    BEGIN
        Print(CONCAT(Format(@DDate, 'ddd'),' - ',Format(@DDate, 'MMM'), '-', Format(@DDate, 'yyyy-MM-dd')))
        SET @digit += 1;
        SET @DDate = DATEADD(MONTH, 1, @DDate);	-- เพิ่มเดือนไปอีก 1 เดือน
    END
    ```

    <img src="picture/ETL/image-24.png" width="360">

    <br>

    > Format as Day `dd` , `ddd`

    ``` sql
    SELECT	TOP 5
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            FORMAT(UPDATE_DATE, 'dd') AS NewFormat_Month1,
            FORMAT(UPDATE_DATE, 'ddd') AS NewFormat_Month2
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-25.png" width="450">

    <br>

    > Format as month `MM` , `MMM` , `MMMM`

    ``` sql
    SELECT	TOP 5
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            FORMAT(UPDATE_DATE, 'MM') AS NewFormat_Month1,
            FORMAT(UPDATE_DATE, 'MMM') AS NewFormat_Month2,
            FORMAT(UPDATE_DATE, 'MMMM') AS NewFormat_Month3
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-26.png" width="450">

    <br>

    <img src="picture/ETL/image-27.png" width="500">

    </div>
    </details>

    <details>
    <summary> CONVERT </summary>
    <div style="margin-left:1em">

    *AnyType → AnyType*

    > CONVERT : Converts a date or time value to a different data type & Formats the value  
    > Formular : `CONVERT(data_type, ColName [,style])`

    ``` sql
    SELECT	TOP 5
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            CONVERT(DATE, UPDATE_DATE) AS NewCONVERT_DATE
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-28.png" width="360">
    </div>
    </details>

    <details>
    <summary> CAST </summary>
    <div style="margin-left:1em">

    *AnyType → AnyType*

    > CAST : Convert a value to a specified data  
    > Formular : `CAST(ColName AS data_type)`

    ``` sql
    SELECT	TOP 5
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            CAST(UPDATE_DATE AS DATE) AS DATE_Notime
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-29.png" width="360">
    </div>
    </details>

    > Calculation

    <details>
    <summary> DATADD </summary>
    <div style="margin-left:1em">

    > DATADD : Adds or subtracts a specific time interval to/from a date  
    > Formular : `DATEADD(part, interval, ColName)`

    ``` sql
    SELECT	TOP 5
            ROW_NUMBER() OVER (ORDER BY UPDATE_DATE) AS id,
            UPDATE_DATE,
            DATEADD(YEAR, 3, UPDATE_DATE) AS UPDATE_DATE_Plus3Y
    FROM [TNTL_PUR].[dbo].[STG_QUESTION]
    ```

    <img src="picture/ETL/image-30.png" width="360">
    </div>
    </details>

---

## 2.2 Muti-Row Function

1. **Aggregate Function (Basics)**

    <details>
    <summary> Cumulate sum  </summary>
    <div style="margin-left:1em">

    ``` sql
    SELECT A.Date, A.values, SUM(B.values) AS SUM
    FROM table A
    INNER JOIN table B ON A.Date >= B.Date
    GROUP BY A.Date, A.values
    ORDER BY A.Date
    ```

    > Example

    ``` sql
    SELECT T1.ConfirmDate, T1.QtyBook, SUM(T2.QtyBook) As SUM
    FROM [DWH_MART].[dbo].[AL_M_AO_Confirmed]			T1
    INNER JOIN [DWH_MART].[dbo].[AL_M_AO_Confirmed]		T2	ON T1.ConfirmDate >= T2.ConfirmDate
    GROUP BY T1.ConfirmDate, T1.QtyBook
    ORDER BY T1.ConfirmDate

    SELECT T1.ConfirmDate, T1.sumQty, SUM(T2.sumQty) As summm
    FROM (SELECT ConfirmDate, sum(QtyBook) AS sumQty FROM [DWH_MART].[dbo].[AL_M_AO_Confirmed] GROUP BY ConfirmDate) T1
    INNER JOIN (SELECT ConfirmDate, sum(QtyBook) AS sumQty FROM [DWH_MART].[dbo].[AL_M_AO_Confirmed] GROUP BY ConfirmDate) T2 ON T1.ConfirmDate >= T2.ConfirmDate
    GROUP BY T1.ConfirmDate, T1.sumQty
    ORDER BY T1.ConfirmDate
    ```

    ``` sql
    -- หรือ
    DECLARE @t TABLE(ConfirmDate DATE,sumQty decimal(18,2))
    
    INSERT INTO @t
    SELECT ConfirmDate, sum(QtyBook) AS sumQty FROM [DWH_MART].[dbo].[AL_M_AO_Confirmed] GROUP BY ConfirmDate

    SELECT T1.ConfirmDate, T1.sumQty, SUM(T2.sumQty) As summm
    FROM @t T1
    INNER JOIN @t T2 ON T1.ConfirmDate >= T2.ConfirmDate
    GROUP BY T1.ConfirmDate, T1.sumQty
    ORDER BY T1.ConfirmDate
    ```
    </div>
    </details>

    <details>
    <summary> String_agg </summary>
    <div style="margin-left:1em">

    > STRING_AGG เป็นฟังก์ชันที่ใช้ใน SQL สำหรับรวมค่าข้อความจากหลายๆ แถวในตารางเดียวกันเข้าด้วยกันในรูปของข้อความเดียว โดยสามารถระบุตัวคั่นระหว่างค่าข้อความที่รวมเข้าด้วยกันได้  
    > Formular : `STRING_AGG(ColName, pattern)`

    ``` sql
    SELECT string_agg(NameProvince,',') AS ConCateData
    FROm [DWH_FAC_DIM]..[D_SYD_PROVINCE]
    WHERE CodeProvince <= 30
    ```

    <img src="picture/ETL/image-31.png" width="600">
    </div>
    </details>

    > OVER()

    <details>
    <summary> Row_Number </summary>
    <div style="margin-left:1em">

    > Formular : `ROW_NUMBER() OVER ([PARTITION BY ColName ORDER BY ColName])`

    ``` sql
    SELECT ROW_NUMBER() over (order by Seq) AS Row , *
    FROM [AksornOrder].[dbo].AKSO_C_StatusSo
    ```

    <img src="picture/ETL/image-32.png" width="360">

    ``` sql
    -- Row_Number
    SELECT	*, 
            ROW_NUMBER() OVER(ORDER BY CustomerId) AS RowsNumber_1,
            ROW_NUMBER() OVER(PARTITION BY CustomerId ORDER BY ProvinceName) AS RowsNumber_2	
    FROM [TEST].[DIM_CustomerMaster]
    ORDER BY RowsNumber_1
    ```

    <img src="picture/ETL/image-33.png" width="360">

    - PARTITION BY CustomerId คือ จัดกลุ่ม CustomerId เป็นกลุ่มๆที่ค่าเหมือนกัน
    - หาก CustomerId เดียวกัน จะรัน Row_Number ตาม ProvinceName
    - หาก CustomerId ต่างกัน จะเริ่มนับ 1 ใหม่
    </div>
    </details>

    <details>
    <summary> RANK </summary>
    <div style="margin-left:1em">

    > Formular : `RANK() OVER ([PARTITION BY ColName ORDER BY ColName])`

    ```sql
    -- RANK
    SELECT	*, 
            RANK() OVER(ORDER BY CustomerId) AS Rank_1,
            RANK() OVER(PARTITION BY CustomerId ORDER BY ProvinceName) AS Rank_2
    FROM [TEST].[DIM_CustomerMaster]
    ORDER BY Rank_1
    ```

    <img src="picture/ETL/image-34.png" width="360">

    - PARTITION BY CustomerId คือ จัดกลุ่ม CustomerId เป็นกลุ่มๆที่ค่าเหมือนกัน
    - หาก CustomerId เดียวกัน จะรัน RANK ตาม ProvinceName
    - หาก CustomerId ต่างกัน จะเริ่มคำนวณ RANK ใหม่
    </div>
    </details>
    
    <details>
    <summary> DENSE_RANK </summary>
    <div style="margin-left:1em">

    > Formular : `DENSE_RANK() OVER ([PARTITION BY ColName ORDER BY ColName])`
        
    ```sql
    -- DENSE_RANK
    -- เหมือน RANK แต่ไม่ข้ามลำดับ
    SELECT	*, 
            DENSE_RANK() OVER(ORDER BY CustomerId) AS DENSE_RANK_1,
            DENSE_RANK() OVER(PARTITION BY CustomerId ORDER BY ProvinceName) AS DENSE_RANK_2	
    FROM [TEST].[DIM_CustomerMaster]
    ORDER BY DENSE_RANK_1
    ```

    <img src="picture/ETL/image-35.png" width="400">  

    - PARTITION BY CustomerId คือ จัดกลุ่ม CustomerId เป็นกลุ่มๆที่ค่าเหมือนกัน
    - หาก CustomerId เดียวกัน จะรัน DENSE_EANK ตาม ProvinceName
    - หาก CustomerId ต่างกัน จะเริ่มคำนวณ DENSE_EANK ใหม่
    </div>
    </details>

    <details>
    <summary> Count </summary>
    <div style="margin-left:1em">

    > Formular : `COUNT(*) OVER ([PARTITION BY ColName ORDER BY ColName])`
        
    ```sql
    -- COUNT
    SELECT	*, 
            COUNT(*) OVER(ORDER BY CustomerId) AS Count_1,
            COUNT(*) OVER(PARTITION BY CustomerId) AS Count_2,
            COUNT(*) OVER(PARTITION BY CustomerId, ProvinceName) AS Count_3
            -- แบ่งเป็นกลุ่ม CustomerId 
            -- หาก customerId เดียวกัน จะนับ COUNT
            -- หาก customerId ต่างกัน จะเริ่มนับ ใหม่
    FROM [TEST].[DIM_CustomerMaster]
    ORDER BY Count_1
    ```
        
    <img src="picture/ETL/image-36.png" width="360">

    - PARTITION BY CustomerId คือ จัดกลุ่ม CustomerId เป็นกลุ่มๆที่ค่าเหมือนกัน
    - หาก CustomerId เดียวกัน จะนับ Count 
    - หาก CustomerId ต่างกัน จะเริ่มนับ ใหม่
    </div>
    </details>

    <details>
    <summary> Sum </summary>
    <div style="margin-left:1em">

    > Formular :  `SUM(ColName) OVER ([PARTITION BY ColName ORDER BY ColName])`
        
        
    ```sql
    SELECT *, SUM(KPI_Value) OVER(PARTITION BY years,months ORDER BY customerId) AS Accummulative
    FROM [PP_GO100].[AIO_KPI]
    WHERE KPI_Order = 0
    ORDER BY years, months, customerId
    ```

    <img src="picture/ETL/image-37.png" width="400">

    พอขึ้น years , months ใหม่ จะเริ่ม sum ใหม่

    ```sql
    SELECT KPI_ID, KPI_Name, KPI_Value, 
        SUM(KPI_Value) OVER (ORDER BY KPI_ID ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS Accumulate
    FROM [PP_GO100].[AIO_KPI]
    WHERE customerId = '0604000561'
    ORDER BY KPI_ID;
    ```

    <img src="picture/ETL/image-38.png" width="300">
    </div>
    </details>

    <details>
    <summary> LEAD  </summary>
    <div style="margin-left:1em">

    > LEAD : ใช้เพื่อเข้าถึงค่าของแถวถัดไป , LAG ⇒ ใช้เพื่อเข้าถึงค่าของแถวก่อนหน้า  
    > Formular : `LEAD(ColName) OVER ([PARTITION BY ColName ORDER BY ColName])`
    
    ```sql
    SELECT *, LEAD(KPI_Value) OVER(PARTITION BY years,months ORDER BY customerId) AS Postpone
    FROM [PP_GO100].[AIO_KPI]
    WHERE KPI_Order = 0
    ORDER BY years, months, customerId
    ```
        
    <img src="picture/ETL/image-39.png" width="400">
    </div>
    </details>

    <details>
    <summary> FIRST_VALUE </summary>
    <div style="margin-left:1em">

    > FIRST_VALUE: ดึงค่าของแถวแรกในกลุ่มที่กำหนด , LAST_VALUE ⇒ ดึงค่าของแถวสุดท้ายในกลุ่มที่กำหนด  
    > Formular : `FIRST_VALUE(ColName) OVER ([PARTITION BY ColName ORDER BY ColName])`

    ``` sql
    SELECT *, FIRST_VALUE(KPI_Value) OVER(PARTITION BY years,months ORDER BY customerId) AS FirstValue
    FROM [PP_GO100].[AIO_KPI]
    WHERE customerId = '0604000561'
    ```

    <img src="picture/ETL/image-40.png" width="400">
    </div>
    </details>

--- 

## 2.3 While Loop

1. **While Loop**

    <details>
    <summary> While Loop </summary>
    <div style="margin-left:1em">

    ``` sql
    WHILE
    BEGIN  
        { sql_statement | statement_block }
            SET   
    END
    ```

    > **ตัวอย่างที่ 1**  
    ``` sql
    -- แสดงลูกค้า ACT2101205000 จำนวน 5 ครั้ง
    DECLARE @Iteration Integer = 0;			-- กำหนดค่าเริ่มต้น
    WHILE @Iteration < 5					-- เงื่อนไขการวนลูป While
    BEGIN									-- เปิดเงื่อนไข
        SELECT CompCard, CardName
        FROM [DWH_MART].[dbo].[M_BP]
        WHERE CompCard = 'ACT2101205000'
        SET @Iteration += 1						-- กำหนดค่าต่อไป
    END										-- ปิดเงื่อนไข
    ```

    <img src="picture/ETL/image-41.png" width="400">

    > **ตัวอย่างที่ 2 : ผสมกับ if else**  
    ``` sql
    DECLARE @digit Int = 1;

    WHILE @digit < 10
    BEGIN
        IF @digit < 5
        BEGIN
            PRINT(Concat(N'ครั้งที่',@digit,N'สวัสดี'))
        END

        ELSE
        BEGIN
            PRINT(Concat(N'ครั้งที่',@digit,N'ไปนะครับ'))
        END

        SET @digit += 1;
    END
    ```

    <img src="picture/ETL/image-42.png" width="320">
    </div>
    </details>

---

## 2.4 Another

1. **Another**

    <details>
    <summary> Temp Table </summary>
    <div style="margin-left:1em">
    
    ```sql
    IF OBJECT_ID('tempdb..##TempDate') IS NOT NULL
        DROP TABLE ##TempDate
    CREATE TABLE ##TempDate
    (
        INX_ID		int,
        INX_NAME	date
    )
    INSERT INTO ##TempDate (INX_ID,INX_NAME) VALUES (1, GETDATE()-6)
    INSERT INTO ##TempDate (INX_ID,INX_NAME) VALUES (2, GETDATE()-5)
    INSERT INTO ##TempDate (INX_ID,INX_NAME) VALUES (3, GETDATE()-4)
    INSERT INTO ##TempDate (INX_ID,INX_NAME) VALUES (4, GETDATE()-3)
    INSERT INTO ##TempDate (INX_ID,INX_NAME) VALUES (5, GETDATE()-2)
    INSERT INTO ##TempDate (INX_ID,INX_NAME) VALUES (6, GETDATE()-1)
    INSERT INTO ##TempDate (INX_ID,INX_NAME) VALUES (7, GETDATE())

    SELECT * FROM ##TempDate
    ```
    </div>
    </details>

    <details>
    <summary> PIVOT </summary>
    <div style="margin-left:1em">

    ```sql
    SELECT *
    FROM (
        SELECT months, KPI_Name, KPI_Value
        FROM [PP_GO100].[AIO_KPI]
        -- WHERE KPI_Name = 'Score'
    ) AS SourceTable
    PIVOT (
        SUM(KPI_Value)
        FOR KPI_Name IN ([Cola_Facing],[Range],[Cooler_Purity],[Score])	-- คอลัมน์ที่ต้องการแสดง ดังนั้น months ไม่ได้ใช้ จะเป็น PIVOT by months
    ) AS PivotTable
    ```

    <img src="picture/ETL/image-43.png" width="320">
    </div>
    </details>

<br>

# 3. การ Update [ INSERT INTO ]

1. **การเพิ่ม Record [ INSERT ]**

    <details>
    <summary> Insert into </summary>
    <div style="margin-left:1em">

    > เพิ่มข้อมูล ด้วยการสร้างขึ้นมาเอง (Manual)  
    > Formular : `INSERT INTO table_name VALUES (value_name)`

    ```sql
    INSERT INTO TABLE_NAME (column1, column2, column3,...columnN)  
    VALUES (value1, value2, value3,...valueN);
    ```

    ```sql
    INSERT INTO TABLE_NAME VALUES (value1,value2,value3,...valueN);
    ```
    > ตัวอย่าง

    ```sql
    INSERT INTO Tourist64_v2 (Park,Qty)  -- หากจำนวน columns เท่ากันกับที่เพิ่ม ไม่จำเป็นต้องระบุ columns
    VALUES	('xxx', 100000),
            ('yyy', 200000)

    SELECT * FROM Tourist64_v2
    ```

    - ผล RUN

        <img src="picture/ETL/image-44.png" width="280">
    </div>
    </details>

    <details>
    <summary> Insert into select </summary>
    <div style="margin-left:1em">

    > เพิ่มข้อมูล ด้วยอาศัยข้อมูลจาก Table ที่มีก่อน  
    > Formular : `INSERT INTO table_name SELECT * FROM table`

    ``` sql
    INSERT INTO first_table_name [(column1, column2, ... columnN)] 
    SELECT column1, column2, ...columnN 
    FROM second_table_name
    [WHERE condition];
    ```

    > ตัวอย่าง
    ``` sql
    INSERT INTO Tourist64_v2
    SELECT อุทยาน	 AS Park, จำนวน AS QTY
    FROM [TestData]..[Tourist64]
    ```
    </div>
    </details>

2.  **การเพิ่ม BULK INSERT**

    <details>
    <summary> Bulk </summary>
    <div style="margin-left:1em">

    > เพิ่มข้อมูลจากไฟล์โดยใช้ Bulk insert  
    > Formular : `BULK INSERT table_name FROM org_path WITH (…)`

    ```sql
    BULK INSERT [TEST_DATALOAD]
    FROM '\\10.1.1.124\Project\PROCUREMENT\file_test1.csv'
    WITH (
        FIELDTERMINATOR = ',',   -- ตัวคั่นคอลัมน์ เช่น ',' หรือ '\t'
        ROWTERMINATOR = '\n',    -- ตัวคั่นแถว เช่น '\n' หรือ '\r\n'
        FIRSTROW = 2             -- ข้าม header row ถ้ามี
    );
    ```
    </div>
    </details>

<br>

# 4. การลบ [ Table , Data ]

1. **การลบทั้ง Table**

    <details>
    <summary> การลบตารางทั้งหมด [ Drop table ] </summary>
    <div style="margin-left:1em">

    ```sql
    DROP TABLE table_name
    ```
    </div>
    </details>

    <details>
    <summary> การลบตาราง หากมีแต่แรกแล้ว [DROP TABLE IF EXISTS] </summary>
    <div style="margin-left:1em">

    ```sql
    -- SQL Server
    DROP TABLE IF EXISTS Tourist64_v2

    SELECT อุทยาน	 AS Park, จำนวน  AS QTY
    INTO Tourist64_v2
    FROM [TestData]..[Tourist64]

    SELECT * FROM Tourist64_v2
    ```

    ```sql
    -- Progess SQL
    DROP TABLE IF EXISTS	TEMP_CALENDAR;

            CREATE TEMP TABLE		TEMP_CALENDAR ON COMMIT PRESERVE ROWS AS
            (
            SELECT		*		
            FROM		behavior_mart.mast_cldr
            WHERE		processed_date	BETWEEN	'2023-09-01'--CURRENT_DATE - 3	-- #1 Change "CURRENT_DATE - 3" to the desired start date, in format of 'YYYY-MM-DD'::DATE, i.e., '2023-07-01'::DATE.
                                            AND	'2023-09-25'--CURRENT_DATE - 1	-- #2 Change "CURRENT_DATE - 1" to the desired end date, in format of 'YYYY-MM-DD'::DATE, i.e., '2023-07-04'::DATE.
            )
            ;
    ```

    - ผลรัน

        <img src="picture/ETL/image-45.png" width="300">
    </div>
    </details>

    <details>
    <summary> IF OBJECT_ID… IS NOT NULL </summary>
    <div style="margin-left:1em">

    ```sql
    IF OBJECT_ID('TESTData..Tourist64_v2') IS NOT NULL
        DROP TABLE TESTData..Tourist64_v2

    SELECT อุทยาน	 AS Park, จำนวน  AS QTY
    INTO Tourist64_v2
    FROM [TestData]..[Tourist64]

    SELECT * FROM Tourist64_v2
    ```

    - ผล RUN  

        <img src="picture/ETL/image-46.png" width="360">
    </div>
    </details>

2. **การลบข้อมูล**

    <details>
    <summary> ลบข้อมูลทั้งหมด (เหลือโครง) [TRUNCATE] </summary>
    <div style="margin-left:1em">

    ```sql
    TRUNCATE TABLE table_name
    ```
    </div>
    </details>

    <details>
    <summary> ลบข้อมูล (สามารถ filter ได้) [DELETE] </summary>
    <div style="margin-left:1em">

    ```sql
    DELETE FROM table_name
    ```
    </div>
    </details>

