<img src="picture/SQL-image.png" width="100">

<br>

# 1. View + Store Procedure

1. **View**

    <details>
    <summary> Create view </summary>
    <div style="margin-left:1em">

    > `CREATE VIEW view_name AS`

    ```sql
    Create View ชื่อView
    AS
    คำสั่ง SQL
    ```
    </div>
    </details>

2. **PROC**

    <details>
    <summary> Create Procedure </summary>
    <div style="margin-left:1em">


    > Store procedure เป็นชุดคำสั่ง SQL ที่เขียนไว้ล่วงหน้า เพื่อทำ process บางอย่าง ⇒ โดยสามารถสั่งรัน store ให้ทำงานชุดคำสั่งตามที่เขียน  
    > เปรียบดัง Function ใน Programming language  
    > `CREATE PROCEDURE store_name AS` / `EXEC store_name`

    ```sql
    CREATE PROCEDURE NEW_TEST
    AS
    BEGIN
        DECLARE @TABLE TABLE (INX_ID INT, INX_NAME DATE)

        INSERT @TABLE (INX_ID,INX_NAME)
        VALUES (1, '2024-01-04'),(1, '2024-01-06'),(1, '2024-01-08')

        SELECT *
        FROM @TABLE
    END

    EXEC NEW_TEST
    ```

    <img src="picture/Other/image.png" width="360">

    </div>
    </details>

    <details>
    <summary> Procedure indicate variable </summary>
    <div style="margin-left:1em">

    > `CREATE PROC store_name @var1 char(10) [, ...] AS`

    ```sql
    CREATE Procedure MyProcedure
    @var1 char(10),
    @var2 char(10)
    AS
    SELECT * FROM ProcedureData WHERE PresubID IN (@var1, @var2)
    ```

    ```sql
    EXECUTE MyProcedure 'P007', 'P012'  -- ใส่พารามิเตอร์ ตามที่เราได้กำหนดเอาไว้ด้วย
    EXEC MyProcedure 'P007', 'P012'     -- ใส่พารามิเตอร์ ตามที่เราได้กำหนดเอาไว้ด้วย
    ```
    </div>
    </details>

    <details>
    <summary> Apply PROC as a variable </summary>
    <div style="margin-left:1em">
    
    > การนำ Proc เป็นค่าของตัวแปร : `EXEC variable_name = store_name`

    ```sql
    CREATE PROC SP_Customer_Master 
    @var1 int
    AS
    SELECT SUM(CustomerID) FROM Customer_Master WHERE ProvinceCode = @var1
    go
    DECLARE @nm int

    EXEC @nm = SP_Customer_Master 1
    go
    DROP PROC SP_Customer_Master
    GO
    ```
    </div>
    </details>

3. **Other**

    <details>
    <summary> Encryption </summary>
    <div style="margin-left:1em">

    เป็นการสร้าง View พร้อมกำหนดรหัสป้องกันที่จะแปลงข้อมูล เป็นรหัสที่ป้องกันไว้ ไม่ให้ผู้อื่นสามารถดูได้

    ```sql
    Create View MyView
    With Encryption
    AS
    Select * From MyTable
    ```
    </div>
    </details>

    <details>
    <summary> Schema Binding </summary>
    <div style="margin-left:1em">

    เป็นการสร้าง View พร้อมกำหนดให้ View นี้ผูกกับข้อมูลในตาราง  
    เมื่อปรับปรุงหรือลบตาราง จะไม่สามารถปรับปรุงหรือลบได้

    ```sql
    Create Table Tmp(F char(10));
    go
    insert Tmp Values('awe')
    insert Tmp Values('yde')
    insert Tmp Values('gbw')
    go

    Create View MyView
    with SCHEMABINDING   -- เพิ่มบรรทัดนี้
    AS
    Select F FROM dbo.Tmp

    Alter Table Tmp
    Alter Colmuns F char(5)
    go
    ```
    </div>
    </details>

---

<br>

# 2. Back-end System

1. **Job schedule**

    <details>
    <summary> ดูรายละเอียดการสร้าง Job schedule </summary>
    <div style="margin-left:1em">

    > Table : `msdb.dbo.sysjobs`

    ```sql
    SELECT j.*,j.name AS JobName,l.name AS JobOwner --job_id, name, enabled
    FROM msdb.dbo.sysjobs	j
    JOIN sys.syslogins l ON j.owner_sid = l.sid  
    ORDER BY JobName
    ```
    </div>
    </details>

2. **SSIS LOG**

    <details>
    <summary> ทุกครั้งที่เรามีการกด Execute ใน SSIS หรือ Agent จะเก็บ Log เอาไว้ เราสามารถดู Log ได้ดังนี้ </summary>
    <div style="margin-left:1em">

    ```sql
    --SSIS Log

    SELECT
    folder_name+'/'+project_name+'/'+exe.package_name AS PACKAGE
    , convert(datetime, message_time) AS DATE
    , [message] AS MESSAGE
    , [event_name] AS EVENT_NAME
    
    FROM SSISDB.catalog.executions exe 
    LEFT JOIN SSISDB.catalog.event_messages evn
    ON exe.execution_id=evn.operation_id
    WHERE 
    exe.project_name = 'TNTL_AIO' /*AND exe.package_name='30 TNT Archive.dtsx'*/
    and convert(datetime, evn.message_time) >= convert(datetime, dateadd(day, -1, getdate()))
    --and evn.event_name='OnError'
    ```

    ```sql
    --SSIS Log

    SELECT
    folder_name+'/'+project_name+'/'+exe.package_name AS PACKAGE
    , convert(datetime, message_time) AS DATE
    , [message] AS MESSAGE
    
    FROM SSISDB.catalog.executions exe 
    LEFT JOIN SSISDB.catalog.event_messages evn
    ON exe.execution_id=evn.operation_id
    --WHERE 
    --  exe.project_name = 'TNT_SWIRE_REPORT' /*AND exe.package_name='30 TNT Archive.dtsx'*/
    --and convert(datetime, evn.message_time) >= convert(datetime, dateadd(MINUTE, -30, getdate()))
    --and evn.event_name='OnError'
    ```

    ```sql
    -- Time for deployed

    SELECT 
        name AS project_name,
        created_time AS deploy_time,
        last_deployed_time
    FROM SSISDB.catalog.projects
    WHERE name = 'TNTL_TM1'
    ORDER BY last_deployed_time DESC;

    SELECT  
        f.name AS FolderName,
        p.name AS ProjectName,
        pk.name AS PackageName,
        pk.project_id,
        p.created_time AS deploy_time,
        p.last_deployed_time
    FROM catalog.packages AS pk
    INNER JOIN catalog.projects AS p 
        ON pk.project_id = p.project_id
    INNER JOIN catalog.folders AS f 
        ON p.folder_id = f.folder_id
    WHERE f.name = 'TNT_Distribution'
    ```
    </div>
    </details>

- Check Table/View เป็น Source ของ View ไหนบ้าง : เช่น View A (Source) → View B (Target) ดังนั้นเชค View A
    - Table A (source) → **View C (Target)**
    - View B (source) → **View C (Target)**

    <details>
    <summary> วิธีที่ 1 : ค้นหาคำใน source อยู่ใน Target ใดบ้าง </summary>
    <div style="margin-left:1em">

    > ❓ข้อเสีย : มันจะเอามาทั้งหมด แม้แต่ Target View C จะเอาเป็นเพียง comment ก็ตาม

    ```sql
    SELECT 
        name AS ViewName,
        OBJECT_DEFINITION(object_id) AS ViewDefinition
    FROM sys.views
    WHERE OBJECT_DEFINITION(object_id) LIKE '%VW_STG_MS_FORM_AGILE%'

    -- '%VW_STG_MS_FORM_AGILE%' -> คือ View ที่ต้องการค้นหา
    ```

    <img src="picture/Other/image-1.png" width="360">

    ถูกใช้ใน 2 View (อาจใช้จริง หรือเป็น comment ก็ได้)
    </div>
    </details>

    <details>
    <summary> 📌 วิธีที่ 2 : A/B เป็น source ของ View C </summary>
    <div style="margin-left:1em">

    ```sql
    SELECT 
        VIEW_NAME, TABLE_NAME
    FROM INFORMATION_SCHEMA.VIEW_TABLE_USAGE
    -- INFORMATION_SCHEMA.VIEW_TABLE_USAGE
    WHERE TABLE_NAME = 'VW_STG_MS_FORM_AGILE';
    ```

    <img src="picture/Other/image-2.png" width="360">

    View [VW_STG_MS_FORM_AGILE] เป็น source ของ View [VW_FORM_01_UNION]
    </div>
    </details>

---

<br>

# 3. TRANSACTION [Open/commit/ Rollback]

1. Example

    <details>
    <summary> CREATE TABLE </summary>
    <div style="margin-left:1em">

    ```sql
    CREATE TABLE dbo.Employee (
        EmpId   INT PRIMARY KEY,
        EmpName NVARCHAR(100),
        Salary  INT
    );
    ```
    </div>
    </details>

    <details>
    <summary> INSERT Data </summary>
    <div style="margin-left:1em">

    ```sql
    INSERT INTO dbo.Employee (EmpId, EmpName, Salary)
    VALUES
    (1, N'John', 30000),
    (2, N'Mary', 35000);
    ```
    </div>
    </details>

    <details>
    <summary> Start Transaction (BEGIN) - Open Transaction : "BEGIN TRANSACTION; …" </summary>
    <div style="margin-left:1em">

    ```sql
    BEGIN TRANSACTION;

    UPDATE dbo.Employee
    SET Salary = 40000
    WHERE EmpId = 1;
    ```

    ⚠️ ตอนนี้:

    - Salary ใน session นี้ = 40000
    - แต่ **ยังไม่ Commit**
    - Transaction = **Open**

        ```sql
        SELECT * FROM dbo.Employee WHERE EmpId = 1; # ขึ้น 40000
        ```

    - แต่หากเปิดอีก Query หรือ คนอื่นเปิดจะ Execute ไม่ขึ้น ⇒ SELECT * FROM dbo.Employee WITH(NOLOCK)
    - **จะเห็นว่าเรายังไม่ Commit (สถานะค้าง)**

    ผลเสีย:

    - Transaction ค้าง
    - log โต
    - CDC อ่านไม่ไป
    - คนอื่น UPDATE ตารางนี้อาจติด lock
    </div>
    </details>

    <details>
    <summary> Rollback Transaction (ยกเลิก) : "ROLLBACK TRANSACTION;" </summary>
    <div style="margin-left:1em">

    สมมติแก้ผิด!!

    ```sql
    BEGIN TRANSACTION;

    UPDATE dbo.Employee
    SET Salary = 100000
    WHERE EmpId = 1;

    ROLLBACK TRANSACTION;
    ```

    ผลลัพธ์:

    - Salary กลับไปค่าเดิม (40000)
    - เหมือนไม่เคย UPDATE
    </div>
    </details>

    <details>
    <summary> ตัวอย่างการใช้งาน </summary>
    <div style="margin-left:1em">

    ```sql
    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Employee (EmpId, EmpName, Salary)
        VALUES (3, N'Alex', 28000);

        INSERT INTO dbo.Employee (EmpId, EmpName, Salary)
        VALUES (1, N'Error', 99999);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
    END CATCH;
    ```

    - หากทำสำเร็จ ให้ทำเสร็จแล้ว Commit
    - หากมีส่วนไหนไม่สำเร็จ เกิด Error (ใน Transaction) ⇒ ให้ยกเลิก Rollback ทั้งหมด
    </div>
    </details>

2. Knowledge

    <details>
    <summary> Meaning Transaction </summary>
    <div style="margin-left:1em">

    > อารมณ์แบบเราทำงานแล้ว แต่ยังไม่ได้ save
    ถ้า OK ยืนยัน (save) ⇒ COMMIT TRAN  
    > ถ้า ย้อนกลับไม่เอาแก้ไข ⇒ ROLLBACK TRAN

    - Transaction = ชุดคำสั่งที่ต้องทำสำเร็จทั้งหมด / หรือไม่ก็ไม่ทำเลยสักอย่าง
        - เพื่อไม่ให้ข้อมูลค้าง / ครึ่งๆกลางๆ
    - BEGIN Transaction : `BEGIN TRANSACTION;`
        - ต่อจากนี้ขอทำงานเป็นชุดนะ **ยังไม่ต้องบันทึกจริง** (ยังไม่ถูกบันทึกถาวร)
        - สามารถ **Rollback** กลับได้
        - คำสั่งสถานะต่างๆเป็น open Transaction
            - หาก Open Transaction ค้างนาน ⇒ log โต / CDC อ่าน LSN ไม่ไป
    - COMMIT Transaction : `COMMIT TRANSACTION;`
        - เมื่อทำงานสำเร็จ จะ บันทึกข้อมูลถาวร
        - ทุกคนเห็นข้อมูลใหม่
        - ปิด Transaction
    - Rollback : `ROLLBACK TRANSACTION;`
        - ยกเลิกทุกอย่างใน Transaction
    </div>
    </details>

    <details>
    <summary> Code with Python </summary>
    <div style="margin-left:1em">

    ```sql
    conn.autocommit = False   # = Begin Transaction

    cursor.execute("INSERT INTO Test_Target ...")
    cursor.execute("UPDATE Test_Target ...")

    conn.commit()             # = Commit
    # หรือ
    conn.rollback()           # = Rollback
    ```
    </div>
    </details>

---

<br>

# 4. CDC (Change Data capture)

1. Process SQL

    <details>
    <summary> Create database that use for CDC </summary>
    <div style="margin-left:1em"> 
        
    ```sql
    CREATE DATABASE TNTL_TestCDC;
    GO

    USE TNTL_TestCDC;
    GO
    ```
    </div>
    </details>

    <details>
    <summary> Validate status after running </summary>
    <div style="margin-left:1em">

    ```sql
    SELECT name, is_cdc_enabled 
    FROM sys.databases 
    WHERE name = 'TNTL_TestCDC';
    ```
    </div>
    </details>

    <details>
    <summary> Create table that use for CDC </summary>
    <div style="margin-left:1em">

    ```sql
    CREATE TABLE [dbo].[Test_Source]
    (
        EmpId		int NOT NULL PRIMARY KEY,
        EmpName		nvarchar(100),
        Salary		decimal(18,2),
        DeptId		int
    )
    ```

    ```sql
    CREATE TABLE [dbo].[Test_Target]
    (
        EmpId		int NOT NULL PRIMARY KEY,
        EmpName		nvarchar(100),
        Salary		decimal(18,2),
        DeptId		int,
        UPDATEDATE	datetime
    )
    ```
    </div>
    </details>

    <details>
    <summary> "EXEC sys.sp_cdc_enable_db;" Once times </summary>
    <div style="margin-left:1em">

    ```sql
    EXEC sys.sp_cdc_enable_db;
    GO
    ```

    อธิบาย

    - คำสั่งนี้ ใช้เพื่อ เรียกใช้งาน stored procedure ชื่อ `sp_cdc_enable_db` ที่อยู่ใน schema `sys` เพื่อ **เปิดใช้งาน Change Data Capture (CDC)** ในฐานข้อมูลปัจจุบัน (database ที่คุณกำลังเชื่อมต่ออยู่)

    - ตรวจสอบว่า database นี้ใช้ cdc

        ```sql
        SELECT name, is_cdc_enabled 
        FROM sys.databases 
        WHERE name = 'TNTL_TestCDC';
        ```
    </div>
    </details>

    <details>
    <summary> "EXEC sys.sp_cdc_enable_table" </summary>
    <div style="margin-left:1em">

    ```sql
    EXEC sys.sp_cdc_enable_table
        @source_schema = 'dbo',
        @source_name   = 'Test_Source',
        @role_name     = NULL,
        @supports_net_changes = 1;
    GO
    ```

    ลบ CDC ทิ้ง  
    ```sql
    EXEC sys.sp_cdc_disable_table
        @source_schema   = 'dbo',
        @source_name     = 'Test_Source',
        @capture_instance = 'dbo_Test_Source';
    ```

    - คำสั่งนี้ใช้เพื่อ **เปิดใช้งาน Change Data Capture (CDC) เฉพาะบนตาราง Test_Source** ในฐานข้อมูลปัจจุบัน
    - `@source_schema = N'dbo'` : ระบุว่า ตารางที่ต้องการเปิดใช้งาน CDC อยู่ใน schema **dbo**
    - `@source_name = N'Test_Source’`  : ชื่อของตารางที่ต้องการให้ CDC ติดตามการเปลี่ยนแปลง
    - `@role_name = NULL` : ระบุ role ที่อนุญาตให้ **อ่านข้อมูล CDC**
        
        ถ้าเป็น `NULL` หมายถึง:
        
        - ทุกคนที่มีสิทธิ์ SELECT ในตาราง CDC สามารถอ่านได้
        - ไม่มีการกำหนด role เพิ่มเติม
    - **ผลลัพธ์ที่เกิดขึ้น**
        1. SQL Server จะสร้าง Change Table : `cdc.dbp_Employees_CT`
            
            โดยจะมีคอลัมน์พิเศษ เช่น
            
            - `__$operation` → ประเภทการเปลี่ยนแปลง
                - 1 = delete
                - 2 = insert
                - 3 = update (ก่อนเปลี่ยน)
                - 4 = update (หลังเปลี่ยน)
            - `__$start_lsn`
            - `__$seqval`
        2. สร้าง capture instance metadata ใน `cdc.change_tables`
        3. SQL Server Agent Job จะเริ่มจับ LSN ใน Transaction Log
            
            Job ที่เกี่ยวข้อง เช่น:
            
            - `cdc.<dbname>_capture`
            - `cdc.<dbname>_cleanup`
    </div>
    </details>

    <details>
    <summary> Example INSERT / UPDATE / DELETE </summary>
    <div style="margin-left:1em">

    ```sql
    INSERT INTO Test_Source (EmpId, EmpName, Salary, DeptId)
    VALUES
    (1, 'Joanne', 12500.00, 1),
    (2, 'Howard', 15000.00, 1),
    (3, 'Eric', 25600.00, 2),
    (4, 'Rajesh Gupta', 10000.00, 2),
    (5, 'Kartik', 13000.00, 3),
    (6, 'Gitu', 54000.00, 3),
    (8, 'Jaideep', 45000.00, 4),
    (9, 'Manish Singh', 54000.00, 4),
    (10, 'Abhilesh', 52000.00, 4),
    (11, 'Neha', 45200.00, 3);
    ```
    </div>
    </details>

    <details>
    <summary> Validate table log </summary>
    <div style="margin-left:1em">

    1. > fn_cdc_get_all_changes_dbo_Test_Source
        ```sql
        DECLARE @from_lsn BINARY(10), @to_lsn BINARY(10);

        SET @from_lsn = sys.fn_cdc_get_min_lsn('dbo_Test_Source');
        SET @to_lsn   = sys.fn_cdc_get_max_lsn();

        SELECT *
        FROM cdc.fn_cdc_get_all_changes_dbo_Test_Source
        (
            @from_lsn,
            @to_lsn,
            'all'
        );
        ```

        <img src="picture/Other/image-3.png" width="500">

        - จุดเด่นของ ฟังก์ชันนี้
            
            **✔️ 1. ดึงข้อมูลเฉพาะช่วง LSN ที่ต้องการ**
            
            ทำให้ใช้สำหรับ Incremental Load ได้
            
            **✔️ 2. จัดการ record update ให้สมบูรณ์**
            
            UPDATE จะมี 2 แถว (Before + After)
            
            ฟังก์ชันนี้ทำให้ผลลัพธ์ถูกต้องตาม type ที่เลือก เช่น `'all'`
            
            **✔️ 3. Return เป็นชุดข้อมูล “ต่อเนื่องตามลำดับเวลา”**
            
            ไม่เหมือนการ select จาก CT table ซึ่งข้อมูลกระจายกัน
            
            **✔️ 4. สามารถเลือกโหมดผลลัพธ์ได้**
            
            - `'all'` → แสดงทุกแถว (รวม before/after ของ update)
            - `'all update old'` → แสดงเฉพาะ before ของ update
            - `'all update new'` → เฉพาะ after ของ update
            
            **✔️ 5. ใช้ใน ETL ได้จริง**
            
            เหมาะสำหรับ Data Warehouse, SSIS, Python, CDC to SQL, Incremental load
            
            👉 **เหมาะสำหรับ: โหลดข้อมูล incremental / ใช้งาน production**

    2. > cdc.dbo_Test_Source_CT

        ``` sql
        SELECT * FROM cdc.dbo_Test_Source_CT
        ```

        <img src="picture/Other/image-4.png" width="500">

        - จุดเด่นของ CT table
        
            จุดสำคัญของ CT table
            
            - ข้อมูลดิบมาก
            - ไม่มี filter
            - ไม่มีจัดการช่วงเวลา
            - ไม่มี logic สำหรับจัดรูปแบบ UPDATE
            - อาจมี duplicate records ถ้า update หลายรอบ
            - ใช้เพื่อดูข้อมูลจริงที่เก็บไว้เท่านั้น
            
            👉 **เหมาะสำหรับ: Debug / ตรวจสอบข้อมูลว่า CDC เก็บอะไรบ้าง**

    ```sql
    SELECT 
    *
    FROM cdc.change_tables
    WHERE capture_instance = 'dbo_Test_Source';

    SELECT 
        sys.fn_cdc_get_min_lsn('dbo_Test_Source') AS min_lsn,
        sys.fn_cdc_get_max_lsn() AS max_lsn;

    SELECT 
        p.parameter_id,
        p.name
    FROM sys.parameters p
    WHERE object_id = OBJECT_ID('cdc.fn_cdc_get_all_changes_dbo_Test_Source');
    ```
    </div>
    </details>

2. Process SSIS  
    > You can view at this file : <a href="CDC/Change Data Capture.pdf"> Link </a>

3. Query SQL

    <details>
    <summary> Clean : "change_table_CT / cdc.fn_cdc_get_all_changes_change_table" </summary>
    <div style="margin-left:1em">

    ```sql
    DECLARE @max_lsn BINARY(10);

    SET @max_lsn = sys.fn_cdc_get_max_lsn();

    EXEC sys.sp_cdc_cleanup_change_table
        @capture_instance = 'dbo_Test_Source',
        @low_water_mark   = @max_lsn;
        
    -- SELECT * FROM [cdc].[dbo_Test_Source_CT] -- 0 record
    -- cdc.fn_cdc_get_all_changes_dbo_Test_Source -- 0 record
    ```
    </div>
    </details>

    <details>
    <summary> OTHER </summary>
    <div style="margin-left:1em">

    ``` sql
    SELECT *
    FROM cdc.change_tables
    WHERE capture_instance = 'dbo_Test_Source';

    SELECT 
        p.parameter_id,
        p.name
    FROM sys.parameters p
    WHERE object_id = OBJECT_ID('cdc.fn_cdc_get_all_changes_dbo_Test_Source');


    SELECT 
        sys.fn_cdc_get_min_lsn('dbo_Test_Source2') AS min_lsn,
        sys.fn_cdc_get_max_lsn() AS max_lsn;


    -- EXEC sys.sp_cdc_help_change_data_capture;

    -- EXEC sys.sp_cdc_help_jobs;


    --EXEC msdb.dbo.sp_help_job
    --    @job_name = 'cdc.TNTL_TestCDC_capture';


    --EXEC msdb.dbo.sp_start_job
    --    @job_name = 'cdc.TNTL_TestCDC_capture';
    ```
    </div>
    </details>

4. Knowledge

    <details>
    <summary> LSN (Log Sequence Number) </summary>
    <div style="margin-left:1em">

    - มันคือ **เลขลำดับ** ที่ SQL Server ใช้กำกับ **ทุกเหตุการณ์** ที่เกิดขึ้นใน Transaction Log
        - เช่น INSERT, UPDATE, DELETE แต่ละอย่างจะได้ “หมายเลข LSN” ไม่ซ้ำกัน
    - ทำไม CDC ต้องใช้ LSN
        - CDC ต้องรู้ว่า จุดเริ่มต้นที่ต้องอ่าน คือ LSN ไหน / จุดสิ้นสุดคือ LSN ไหน ?
        - CDC อ่านข้อมูลจาก Transaction Log ไม่ได้อ่านจาก Table ตรง ๆ
    </div>
    </details>

    <details>
    <summary> Table : dbo.cdc_states </summary>
    <div style="margin-left:1em">

    cdc_states เป็น สมุดจดความคืบหน้า ของ SSIS CDC Control Task ⇒ SSIS ทำ CDC ไปถึงไหนแล้ว

    ``` sql
    SELECT * FROM [dbo].[cdc_states]
    ```

    |name|	state|
    |---|---|
    |CDC_State|	TFEND/CS/**0x0000002D000004170003**/TS/2025-12-15T09:12:15.4125456/|

    > หากเรามีการ INSERT (2) / UPDATE (4)  ⇒ จะได้ LSN (__$start_lsn) ใหม่ดังนี้

    ```sql
    DECLARE @from_lsn BINARY(10), @to_lsn BINARY(10);

    SET @from_lsn = sys.fn_cdc_get_min_lsn('dbo_Test_Source');
    SET @to_lsn   = sys.fn_cdc_get_max_lsn();

    SELECT *
    FROM cdc.fn_cdc_get_all_changes_dbo_Test_Source
    (
        @from_lsn,
        @to_lsn,
        'all'
    );
    ```

    |__$start_lsn|	__$seqval|	__$operation|
    |---|---|---|
    |**0x0000002D000004170003**|	0x0000002D000004170002|	4|
    |0x0000002D000004750003|	0x0000002D000004750002|	4|
    |***0x0000002D000004790003***|	0x0000002D000004790002|	2|

    > หลังจาก Run SSIS ใหม่ state ของ table : cdc_states จะทำ LSN ที่ใหม่กว่า 0x0000002D000004170003 ทั้งหมด  ⇒ 0x0000002D000004750003 / ***0x0000002D000004790003*** ⇒ จากนั้นจะเก็บ LSN ล่าสุด นั่นคือ ***0x0000002D000004790003***

    ```sql
    SELECT * FROM [dbo].[cdc_states]
    ```

    |name|	state|
    |---|---|
    |CDC_State|	TFEND/CS/***0x0000002D000004790003***/TS/2025-12-15T09:23:38.1915027/|

    </div>
    </details>

    > CDC concept is more suitable for “Master Data” → Because it has Primary Key for tracking to changing (Insert / Update / Delete)