/* ==================================================================
   Sales Report -- remaining five modes
   Written 2026-07-23. Safe to re-run.
   Companion to db/optimize_rep_net_sales.sql (which fixed Sales Per Day
   and added the shared statistics + first four indexes).
   Rollback: db/rollback_rep_net_sales_part2.sql
   ------------------------------------------------------------------
   COVERS
       Rep_Net_Sales_Product_Detail     "Product (Detail)"
       Rep_Net_Sales_Product_Summary    "Product (Summary)"
       Rep_Net_Sales_Brand_Detail       "Brand (Detail)"
       Rep_Net_Sales_Brand_Summary      "Brand (Summary)"
       Rep_Net_Sales_SalesPerson        "Sales Person"

   SYMPTOM
     All five timed out, and not because of data volume -- a SINGLE DAY
     (4/1/2026, ~170 invoices) also failed to return inside 60 seconds.

   ROOT CAUSE -- the same parallel-plan stall as Sales Per Day.
     Caught with sys.dm_exec_requests while Product_Detail ran:

         wait_type = CXSYNC_PORT
         dop       = 12
         cpu_time  = 0s        <-- never moves
         elapsed   = 6s, 12s, 18s, 24s ...

     Zero CPU consumed while elapsed climbs: the query performs no work
     at all, it deadlocks on the parallelism exchange the moment it
     starts. Server is max degree of parallelism = 12 with cost
     threshold = 5, so these plans always go parallel.

   WHAT EACH PROCEDURE NOW DOES
     - MAXDOP 1 on every statement. Serial cost is milliseconds.
     - The split function runs once against the 23-row access table,
       into a temp table typed nvarchar(250) to match the columns it is
       compared against (it returns varchar(max), which otherwise puts
       an implicit conversion on the column side and blocks seeks).
     - The date/access-filtered issuances are materialised into #iss
       first, so DR_Items is joined against a few hundred rows instead
       of driving a 251k-row scan.
     - The IF/ELSE branch duplication collapses into one statement per
       procedure; OPTION (RECOMPILE) lets the optimiser eliminate the
       unused filter branches at compile time.
     - The unused "LEFT JOIN Customers c" is dropped from the four
       procedures that never reference c (it joins on the unique
       PK_Customer, so it could not affect row counts).

   BEHAVIOUR IS PRESERVED EXACTLY, including these existing quirks:
     - Brand (Detail), Brand (Summary) and Sales Person ignore the BU
       dropdown -- they never filtered on @company and still do not.
       See the note at the end of this file.
     - Brand (Summary) alone has no "net_cost > 0" filter, so its
       DR_Items join stays a LEFT join and invoices with no items still
       contribute a NULL-brand row. The other four keep the filter,
       which makes their joins effectively inner.
   ================================================================== */


/* ---------- 1. Indexes -------------------------------------------- */

/* Widen the DR_Items index from part 1: these reports read rm_code,
   qty and net_cost, which were key lookups before. */
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name='IX_DR_Items_iss_id' AND object_id=OBJECT_ID('dbo.DR_Items'))
    DROP INDEX IX_DR_Items_iss_id ON dbo.DR_Items;
GO
CREATE NONCLUSTERED INDEX IX_DR_Items_iss_id
    ON dbo.DR_Items (iss_id)
    INCLUDE (rm_code, qty, net_cost, cost_of_goods);
GO

/* Sales Person joins Issuances on dr_code, not iss_id, and there was
   no index on either side of that join. */
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name='IX_DR_Items_dr_code' AND object_id=OBJECT_ID('dbo.DR_Items'))
    DROP INDEX IX_DR_Items_dr_code ON dbo.DR_Items;
GO
CREATE NONCLUSTERED INDEX IX_DR_Items_dr_code
    ON dbo.DR_Items (dr_code)
    INCLUDE (rm_code, qty, net_cost, cost_of_goods, sales_person);
GO

/* Items is only 252 rows but its sole index is the clustered PK on id,
   so every "Items u ON u.code = dri.rm_code" join had no seek path. */
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name='IX_Items_code' AND object_id=OBJECT_ID('dbo.Items'))
    DROP INDEX IX_Items_code ON dbo.Items;
GO
CREATE NONCLUSTERED INDEX IX_Items_code
    ON dbo.Items (code)
    INCLUDE (name, uom, brand);
GO

/* Widen the Issuances date index to also cover invoice_no and dr_code,
   which these five reports select. */
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name='IX_Issuances_si_date' AND object_id=OBJECT_ID('dbo.Issuances'))
    DROP INDEX IX_Issuances_si_date ON dbo.Issuances;
GO
CREATE NONCLUSTERED INDEX IX_Issuances_si_date
    ON dbo.Issuances (si_date)
    INCLUDE (company, customer, so_no, status, invoice_no, dr_code,
             vatable_sales, vat, net_amount, net_sales, paid_amount, owing);
GO

UPDATE STATISTICS dbo.Items WITH FULLSCAN;
GO


/* ---------- 2. Product (Detail) ----------------------------------- */

ALTER PROCEDURE [dbo].[Rep_Net_Sales_Product_Detail]
    @company nvarchar(max) = '',
    @customer nvarchar(max) = '',
    @sales_person nvarchar(max) = '',
    @item nvarchar(max) = '',
    @brand nvarchar(max) = '',
    @dateFrom smalldatetime,
    @dateTo smalldatetime,
    @Session_username nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @filterItem bit = CASE WHEN @item = '' THEN 0 ELSE 1 END;

    /* Companies the user may see, narrowed by the BU filter. */
    CREATE TABLE #co (val nvarchar(250) NOT NULL PRIMARY KEY);
    INSERT INTO #co (val)
    SELECT DISTINCT CONVERT(nvarchar(250), s.company)
    FROM dbo.sys_company_access s
    WHERE s.sys_user = @Session_username AND s.list_mode = 1 AND s.company IS NOT NULL
      AND (@company = '' OR s.company IN (SELECT CONVERT(nvarchar(250), val)
                                          FROM dbo.F_TBL_VALS_FROM_STRING(@company)));

    CREATE TABLE #it (val nvarchar(250) NOT NULL PRIMARY KEY);
    IF @filterItem = 1
        INSERT INTO #it (val)
        SELECT DISTINCT CONVERT(nvarchar(250), val)
        FROM dbo.F_TBL_VALS_FROM_STRING(@item)
        WHERE val IS NOT NULL AND val <> '';

    SELECT iss.id, iss.si_date, iss.so_no
    INTO #iss
    FROM dbo.Issuances iss
    WHERE iss.so_no IS NOT NULL
      AND (iss.status = 'POSTED' OR iss.status = 'DELIVERED')
      AND iss.si_date >= @dateFrom
      AND iss.si_date <= @dateTo
      AND EXISTS (SELECT 1 FROM #co WHERE #co.val = iss.company)
    OPTION (RECOMPILE, MAXDOP 1);

    CREATE CLUSTERED INDEX CIX_iss ON #iss (id);

    SELECT
        ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,
        u.name + ' | ' + u.code + ' | ' + u.uom as client,
        '<a href="inv_dritems_list?&id=' + convert(varchar, iss.id) + '" target="_blank">' + iss.so_no + '</a>' as invoice_no,
        iss.si_date,
        dri.qty as qty,
        dri.net_cost as net_sales
    FROM #iss iss
    INNER JOIN dbo.DR_Items dri ON dri.iss_id = iss.id
    LEFT OUTER JOIN dbo.Items u ON u.code = dri.rm_code
    WHERE dri.net_cost > 0
      AND (@filterItem = 0 OR EXISTS (SELECT 1 FROM #it WHERE #it.val = u.code))
    ORDER BY dri.net_cost DESC
    OPTION (RECOMPILE, MAXDOP 1);

    DROP TABLE #iss, #co, #it;
END
GO


/* ---------- 3. Product (Summary) ---------------------------------- */

ALTER PROCEDURE [dbo].[Rep_Net_Sales_Product_Summary]
    @company nvarchar(max) = '',
    @customer nvarchar(max) = '',
    @sales_person nvarchar(max) = '',
    @item nvarchar(max) = '',
    @brand nvarchar(max) = '',
    @dateFrom smalldatetime,
    @dateTo smalldatetime,
    @Session_username nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @filterItem bit = CASE WHEN @item = '' THEN 0 ELSE 1 END;

    CREATE TABLE #co (val nvarchar(250) NOT NULL PRIMARY KEY);
    INSERT INTO #co (val)
    SELECT DISTINCT CONVERT(nvarchar(250), s.company)
    FROM dbo.sys_company_access s
    WHERE s.sys_user = @Session_username AND s.list_mode = 1 AND s.company IS NOT NULL
      AND (@company = '' OR s.company IN (SELECT CONVERT(nvarchar(250), val)
                                          FROM dbo.F_TBL_VALS_FROM_STRING(@company)));

    CREATE TABLE #it (val nvarchar(250) NOT NULL PRIMARY KEY);
    IF @filterItem = 1
        INSERT INTO #it (val)
        SELECT DISTINCT CONVERT(nvarchar(250), val)
        FROM dbo.F_TBL_VALS_FROM_STRING(@item)
        WHERE val IS NOT NULL AND val <> '';

    SELECT iss.id
    INTO #iss
    FROM dbo.Issuances iss
    WHERE iss.so_no IS NOT NULL
      AND (iss.status = 'POSTED' OR iss.status = 'DELIVERED')
      AND iss.si_date >= @dateFrom
      AND iss.si_date <= @dateTo
      AND EXISTS (SELECT 1 FROM #co WHERE #co.val = iss.company)
    OPTION (RECOMPILE, MAXDOP 1);

    CREATE CLUSTERED INDEX CIX_iss ON #iss (id);

    SELECT
        ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,
        u.name + ' | ' + u.code + ' | ' + u.uom as client,
        sum(dri.qty) as qty,
        sum(dri.net_cost) as net_sales,
        sum(dri.cost_of_goods) as cogs,
        sum(dri.net_cost) - sum(dri.cost_of_goods) as profit
    FROM #iss iss
    INNER JOIN dbo.DR_Items dri ON dri.iss_id = iss.id
    LEFT OUTER JOIN dbo.Items u ON u.code = dri.rm_code
    WHERE dri.net_cost > 0
      AND (@filterItem = 0 OR EXISTS (SELECT 1 FROM #it WHERE #it.val = u.code))
    GROUP BY u.name, u.code, u.uom
    ORDER BY sum(dri.net_cost) DESC
    OPTION (RECOMPILE, MAXDOP 1);

    DROP TABLE #iss, #co, #it;
END
GO


/* ---------- 4. Brand (Detail) ------------------------------------- */

ALTER PROCEDURE [dbo].[Rep_Net_Sales_Brand_Detail]
    @company nvarchar(max) = '',
    @customer nvarchar(max) = '',
    @sales_person nvarchar(max) = '',
    @item nvarchar(max) = '',
    @brand nvarchar(max) = '',
    @dateFrom smalldatetime,
    @dateTo smalldatetime,
    @Session_username nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @filterBrand bit = CASE WHEN @brand = '' THEN 0 ELSE 1 END;

    /* NOTE: no @company filter here -- this report never had one.
       Preserved deliberately. See the note at the end of this file. */
    CREATE TABLE #co (val nvarchar(250) NOT NULL PRIMARY KEY);
    INSERT INTO #co (val)
    SELECT DISTINCT CONVERT(nvarchar(250), s.company)
    FROM dbo.sys_company_access s
    WHERE s.sys_user = @Session_username AND s.list_mode = 1 AND s.company IS NOT NULL;

    CREATE TABLE #br (val nvarchar(250) NOT NULL PRIMARY KEY);
    IF @filterBrand = 1
        INSERT INTO #br (val)
        SELECT DISTINCT CONVERT(nvarchar(250), val)
        FROM dbo.F_TBL_VALS_FROM_STRING(@brand)
        WHERE val IS NOT NULL AND val <> '';

    SELECT iss.id, iss.si_date, iss.invoice_no
    INTO #iss
    FROM dbo.Issuances iss
    WHERE iss.so_no IS NOT NULL
      AND (iss.status = 'POSTED' OR iss.status = 'DELIVERED')
      AND iss.si_date >= @dateFrom
      AND iss.si_date <= @dateTo
      AND EXISTS (SELECT 1 FROM #co WHERE #co.val = iss.company)
    OPTION (RECOMPILE, MAXDOP 1);

    CREATE CLUSTERED INDEX CIX_iss ON #iss (id);

    SELECT
        ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,
        u.brand as client,
        '<a href="inv_dritems_list?&id=' + convert(varchar, iss.id) + '" target="_blank">' + iss.invoice_no + '</a>' as invoice_no,
        iss.si_date,
        dri.qty as qty,
        dri.net_cost as net_sales
    FROM #iss iss
    INNER JOIN dbo.DR_Items dri ON dri.iss_id = iss.id
    LEFT OUTER JOIN dbo.Items u ON u.code = dri.rm_code
    WHERE dri.net_cost > 0
      AND (@filterBrand = 0 OR EXISTS (SELECT 1 FROM #br WHERE #br.val = u.brand))
    ORDER BY dri.net_cost DESC
    OPTION (RECOMPILE, MAXDOP 1);

    DROP TABLE #iss, #co, #br;
END
GO


/* ---------- 5. Brand (Summary) ------------------------------------ */

ALTER PROCEDURE [dbo].[Rep_Net_Sales_Brand_Summary]
    @company nvarchar(max) = '',
    @customer nvarchar(max) = '',
    @sales_person nvarchar(max) = '',
    @item nvarchar(max) = '',
    @brand nvarchar(max) = '',
    @dateFrom smalldatetime,
    @dateTo smalldatetime,
    @Session_username nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @filterBrand bit = CASE WHEN @brand = '' THEN 0 ELSE 1 END;

    CREATE TABLE #co (val nvarchar(250) NOT NULL PRIMARY KEY);
    INSERT INTO #co (val)
    SELECT DISTINCT CONVERT(nvarchar(250), s.company)
    FROM dbo.sys_company_access s
    WHERE s.sys_user = @Session_username AND s.list_mode = 1 AND s.company IS NOT NULL;

    CREATE TABLE #br (val nvarchar(250) NOT NULL PRIMARY KEY);
    IF @filterBrand = 1
        INSERT INTO #br (val)
        SELECT DISTINCT CONVERT(nvarchar(250), val)
        FROM dbo.F_TBL_VALS_FROM_STRING(@brand)
        WHERE val IS NOT NULL AND val <> '';

    SELECT iss.id
    INTO #iss
    FROM dbo.Issuances iss
    WHERE iss.so_no IS NOT NULL
      AND (iss.status = 'POSTED' OR iss.status = 'DELIVERED')
      AND iss.si_date >= @dateFrom
      AND iss.si_date <= @dateTo
      AND EXISTS (SELECT 1 FROM #co WHERE #co.val = iss.company)
    OPTION (RECOMPILE, MAXDOP 1);

    CREATE CLUSTERED INDEX CIX_iss ON #iss (id);

    /* This one keeps LEFT joins: unlike the other four it has no
       "net_cost > 0" filter, so invoices with no DR_Items still
       contribute a row under a NULL brand. */
    SELECT
        ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,
        u.brand as client,
        sum(dri.qty) as qty,
        sum(dri.net_cost) as net_sales,
        sum(dri.cost_of_goods) as cogs,
        sum(dri.net_cost) - sum(dri.cost_of_goods) as profit
    FROM #iss iss
    LEFT OUTER JOIN dbo.DR_Items dri ON dri.iss_id = iss.id
    LEFT OUTER JOIN dbo.Items u ON u.code = dri.rm_code
    WHERE (@filterBrand = 0 OR EXISTS (SELECT 1 FROM #br WHERE #br.val = u.brand))
    GROUP BY u.brand
    ORDER BY sum(dri.net_cost) DESC
    OPTION (RECOMPILE, MAXDOP 1);

    DROP TABLE #iss, #co, #br;
END
GO


/* ---------- 6. Sales Person --------------------------------------- */

ALTER PROCEDURE [dbo].[Rep_Net_Sales_SalesPerson]
    @company nvarchar(max) = '',
    @customer nvarchar(max) = '',
    @sales_person nvarchar(max) = '',
    @item nvarchar(max) = '',
    @brand nvarchar(max) = '',
    @dateFrom smalldatetime,
    @dateTo smalldatetime,
    @Session_username nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @filterCustomer bit = CASE WHEN @customer     = '' THEN 0 ELSE 1 END;
    DECLARE @filterSP       bit = CASE WHEN @sales_person = '' THEN 0 ELSE 1 END;

    /* The original emitted rownum = 1 in the unfiltered branch and
       rownum = 2 in all three filtered branches. Preserved. */
    DECLARE @rownum int = CASE WHEN @filterCustomer = 1 OR @filterSP = 1 THEN 2 ELSE 1 END;

    /* No @company filter here either -- this report never had one. */
    CREATE TABLE #co (val nvarchar(250) NOT NULL PRIMARY KEY);
    INSERT INTO #co (val)
    SELECT DISTINCT CONVERT(nvarchar(250), s.company)
    FROM dbo.sys_company_access s
    WHERE s.sys_user = @Session_username AND s.list_mode = 1 AND s.company IS NOT NULL;

    CREATE TABLE #cu (val nvarchar(250) NOT NULL PRIMARY KEY);
    IF @filterCustomer = 1
        INSERT INTO #cu (val)
        SELECT DISTINCT CONVERT(nvarchar(250), val)
        FROM dbo.F_TBL_VALS_FROM_STRING(@customer)
        WHERE val IS NOT NULL AND val <> '';

    CREATE TABLE #sp (val nvarchar(250) NOT NULL PRIMARY KEY);
    IF @filterSP = 1
        INSERT INTO #sp (val)
        SELECT DISTINCT CONVERT(nvarchar(250), val)
        FROM dbo.F_TBL_VALS_FROM_STRING(@sales_person)
        WHERE val IS NOT NULL AND val <> '';

    /* This report joins Issuances to DR_Items on dr_code rather than
       iss_id. Issuances.dr_code is unique (151,341 distinct of 151,341
       rows, no NULLs), so driving from the filtered issuances produces
       exactly the same pairs the old DR_Items-first join did. */
    SELECT iss.id, iss.si_date, iss.dr_code, iss.customer
    INTO #iss
    FROM dbo.Issuances iss
    WHERE iss.so_no IS NOT NULL
      AND (iss.status = 'POSTED' OR iss.status = 'DELIVERED')
      AND iss.si_date >= @dateFrom
      AND iss.si_date <= @dateTo
      AND EXISTS (SELECT 1 FROM #co WHERE #co.val = iss.company)
    OPTION (RECOMPILE, MAXDOP 1);

    CREATE CLUSTERED INDEX CIX_iss ON #iss (dr_code);

    SELECT
        @rownum as rownum,
        c.name as customer,
        convert(varchar, ROW_NUMBER() OVER(ORDER BY c.name)) as id,
        dri.sales_person,
        '<a href="inv_dritems_list?&id=' + convert(varchar, iss.id) + '" target="_blank">' + c.name + '</a>' as client,
        convert(varchar,isnull(format(cast(dri.net_cost as numeric(12,2)),'N2'),0)) as net_sales,
        u.name as item,
        convert(varchar,iss.si_date,101) as si_date,
        null hlight
    FROM #iss iss
    INNER JOIN dbo.DR_Items dri ON dri.dr_code = iss.dr_code
    LEFT OUTER JOIN dbo.Customers c ON c.code = iss.customer
    LEFT OUTER JOIN dbo.Items u ON u.code = dri.rm_code
    WHERE dri.net_cost > 0
      AND (@filterCustomer = 0 OR EXISTS (SELECT 1 FROM #cu WHERE #cu.val = c.code))
      AND (@filterSP       = 0 OR EXISTS (SELECT 1 FROM #sp WHERE #sp.val = dri.sales_person))
    ORDER BY c.name, rownum
    OPTION (RECOMPILE, MAXDOP 1);

    DROP TABLE #iss, #co, #cu, #sp;
END
GO


/* ------------------------------------------------------------------
   NOT FIXED -- deliberate, needs a decision.

   Five of the eleven Sales Report modes accept the BU dropdown and
   then ignore it. They have never filtered on @company:

       Business Name (Detail)     Rep_Net_Sales_BusinessName_Detail
       Business Name (Summary)    Rep_Net_Sales_BusinessName_Summary
       Brand (Detail)             Rep_Net_Sales_Brand_Detail
       Brand (Summary)            Rep_Net_Sales_Brand_Summary
       Sales Person               Rep_Net_Sales_SalesPerson

   Confirmed by measurement: Business Name (Detail) returns 5,068 rows
   for April 2026 both with and without BU = MIMI, while every mode
   that does honour the filter drops to 4,609.

   This script preserves that behaviour rather than silently correcting
   it, because switching the filter on will CHANGE THE FIGURES these
   five reports produce for anyone who selects a BU. That is a business
   decision, not a performance one.

   To turn the filter on for one of them, add to its #co INSERT:

       AND (@company = '' OR s.company IN (SELECT CONVERT(nvarchar(250), val)
                                           FROM dbo.F_TBL_VALS_FROM_STRING(@company)))

   which is exactly what Product (Detail) and Product (Summary) above
   already do.
   ------------------------------------------------------------------ */
