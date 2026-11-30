/* ==================================================================
   Rep_Net_Sales_SalesPerDay  --  performance fix
   Written 2026-07-23.  Safe to re-run.  Report output is unchanged.
   Rollback: db/rollback_rep_net_sales.sql
   ------------------------------------------------------------------
   SYMPTOM
     "Sales Per Day (Summary)" hung for the full 600s command timeout
     (Cloudflare 524 on production). Unfiltered calls were fast; the
     moment a BU or Account Name was selected it never returned.

   MEASURED
     4/1/2026-4/30/2026, no filter          ->   0.4s  (56 rows)
     4/1/2026-4/30/2026, BU = MIMI          -> still running at 200s

   ROOT CAUSE 1 -- a parallel-plan stall (this is the one that hangs).

     Caught in the act with sys.dm_exec_requests: the session sits in
     CXSYNC_PORT wait on the final aggregation with cpu_time frozen at
     3 seconds while total_elapsed_time climbs past 300s. CPU not
     moving means it is not computing anything -- it is stalled on a
     parallelism exchange operator. The very first hang we saw
     (spid 60, 600s) had the identical signature.

     Run as an ad-hoc batch the same statement finishes in 282ms,
     because it gets a serial plan. Inside the procedure it goes
     parallel and stalls.

     This server is set to
         max degree of parallelism      = 12   (12 CPUs)
         cost threshold for parallelism = 5    (the old default)
     so almost every non-trivial statement is fanned out across 12
     threads. Each statement below is therefore pinned to MAXDOP 1.
     Measured serial cost of the whole procedure is under one second,
     so there is nothing to gain from parallelism here anyway.

     See the note at the bottom of this file about raising the server's
     cost threshold -- that is a server-wide change and is NOT applied
     by this script.

   ROOT CAUSE 2 -- three things compounding in one predicate:

       AND (@company = '' OR iss.company IN
            (SELECT val FROM dbo.F_TBL_VALS_FROM_STRING(@company)))

     1. F_TBL_VALS_FROM_STRING is a MULTI-STATEMENT table-valued
        function (RETURNS @tbl TABLE). This database runs at
        compatibility level 130, where such a function always gets a
        fixed estimate of 100 rows -- interleaved execution, which
        would estimate it properly, needs level 140+. The optimiser
        therefore plans as if it were joining 100 rows and picks a
        nested loop that re-drives the whole 151k-row Issuances scan.

     2. The function returns varchar(max) but Issuances.company is
        nvarchar(250). The varchar->nvarchar implicit conversion lands
        on the column side, so no index seek is possible even once an
        index exists.

     3. The "@company = '' OR ..." disjunction stops the optimiser
        from simplifying the predicate away when no filter is used.

     On top of that, every table involved had only its clustered
     primary key -- no index on Issuances.si_date or DR_Items.iss_id --
     and several statistics were badly stale (some still claimed
     72,333 rows against an actual 151,341, with a modification
     counter of 211,692).

   FIX
     0. Refresh the stale statistics.
     1. Add four covering indexes.
     2. Rewrite the procedure so that:
          - the split function runs ONCE against the 23-row
            sys_company_access table instead of against every issuance;
          - its output is materialised into a temp table typed
            nvarchar(250), matching the columns it is compared to, so
            no implicit conversion blocks a seek;
          - COGS and expenses are computed only for the issuances
            actually inside the reporting window, not for all 251k
            DR_Items rows;
          - OPTION (RECOMPILE) lets the optimiser see the actual
            parameter values and drop the unused filter branches.

     Every filter, join and aggregate is preserved exactly. Only the
     execution strategy changes.
   ================================================================== */


/* ---------- 0. Refresh stale statistics --------------------------- */

UPDATE STATISTICS dbo.Issuances          WITH FULLSCAN;
UPDATE STATISTICS dbo.DR_Items           WITH FULLSCAN;
UPDATE STATISTICS dbo.Expenses           WITH FULLSCAN;
UPDATE STATISTICS dbo.Customers          WITH FULLSCAN;
UPDATE STATISTICS dbo.sys_company_access WITH FULLSCAN;
GO


/* ---------- 1. Indexes -------------------------------------------- */

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_Issuances_si_date'
                 AND object_id = OBJECT_ID('dbo.Issuances'))
    CREATE NONCLUSTERED INDEX IX_Issuances_si_date
        ON dbo.Issuances (si_date)
        INCLUDE (company, customer, so_no, status,
                 vatable_sales, vat, net_amount, net_sales,
                 paid_amount, owing);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_DR_Items_iss_id'
                 AND object_id = OBJECT_ID('dbo.DR_Items'))
    CREATE NONCLUSTERED INDEX IX_DR_Items_iss_id
        ON dbo.DR_Items (iss_id)
        INCLUDE (cost_of_goods);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_sys_company_access_user'
                 AND object_id = OBJECT_ID('dbo.sys_company_access'))
    CREATE NONCLUSTERED INDEX IX_sys_company_access_user
        ON dbo.sys_company_access (sys_user, company)
        INCLUDE (list_mode);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_Expenses_status_date'
                 AND object_id = OBJECT_ID('dbo.Expenses'))
    CREATE NONCLUSTERED INDEX IX_Expenses_status_date
        ON dbo.Expenses (status, requested_date)
        INCLUDE (company, cost);
GO


/* ---------- 2. Procedure ------------------------------------------ */

ALTER PROCEDURE [dbo].[Rep_Net_Sales_SalesPerDay]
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

    DECLARE @filterCustomer bit = CASE WHEN @customer = '' THEN 0 ELSE 1 END;

    /* Companies this user is allowed to see, narrowed by the BU filter if one
       was supplied. This is where the split function now runs -- once, against
       23 rows. #co.val is nvarchar(250) to match Issuances.company exactly.

       When @company = '' this resolves to "every company the user may see",
       which is precisely what the old access join enforced. When @company is
       supplied it is that list intersected with the user's access, which is
       what the old WHERE clause enforced. Same rows either way.

       Using a temp table rather than the old
           LEFT JOIN sys_company_access ... WHERE s.sys_user = @user
       also removes a latent bug: that join duplicated an issuance whenever a
       user had two access rows for one company. (None exist today; verified.) */
    CREATE TABLE #co (val nvarchar(250) NOT NULL PRIMARY KEY);

    INSERT INTO #co (val)
    SELECT DISTINCT CONVERT(nvarchar(250), s.company)
    FROM dbo.sys_company_access s
    WHERE s.sys_user  = @Session_username
      AND s.list_mode = 1
      AND s.company IS NOT NULL
      AND (@company = ''
           OR s.company IN (SELECT CONVERT(nvarchar(250), val)
                            FROM dbo.F_TBL_VALS_FROM_STRING(@company)));

    /* Account Name filter, same treatment. Only populated when a filter is
       actually supplied -- with no filter the old code applied no customer
       restriction at all, and in particular still returned issuances whose
       customer has no matching Customers row (client shows as NULL). */
    CREATE TABLE #cu (val nvarchar(250) NOT NULL PRIMARY KEY);

    IF @filterCustomer = 1
        INSERT INTO #cu (val)
        SELECT DISTINCT CONVERT(nvarchar(250), val)
        FROM dbo.F_TBL_VALS_FROM_STRING(@customer)
        WHERE val IS NOT NULL AND val <> '';

    /* Step 1 -- issuances in the window this user may see. */
    SELECT
        iss.id,
        c.name                     AS client,
        CAST(iss.si_date AS date)  AS si_date_group,
        iss.company,
        iss.vatable_sales,
        iss.vat,
        iss.net_amount,
        iss.net_sales,
        iss.paid_amount,
        iss.owing
    INTO #iss
    FROM dbo.Issuances iss
    LEFT OUTER JOIN dbo.Customers c ON c.code = iss.customer
    WHERE iss.so_no IS NOT NULL
      AND (iss.status = 'POSTED' OR iss.status = 'DELIVERED')
      AND iss.si_date >= @dateFrom
      AND iss.si_date <= @dateTo
      AND EXISTS (SELECT 1 FROM #co WHERE #co.val = iss.company)
      AND (@filterCustomer = 0
           OR EXISTS (SELECT 1 FROM #cu WHERE #cu.val = c.code))
    OPTION (RECOMPILE, MAXDOP 1);

    CREATE CLUSTERED INDEX CIX_iss ON #iss (id);

    /* Step 2 -- COGS for those issuances only, instead of aggregating all
       251k DR_Items rows on every run. */
    SELECT d.iss_id,
           SUM(d.cost_of_goods) AS total_cost_of_goods
    INTO #cogs
    FROM dbo.DR_Items d
    WHERE EXISTS (SELECT 1 FROM #iss i WHERE i.id = d.iss_id)
    GROUP BY d.iss_id
    OPTION (MAXDOP 1);

    CREATE CLUSTERED INDEX CIX_cogs ON #cogs (iss_id);

    /* Step 3 -- expenses for the same window only. Only dates inside the
       window can ever satisfy expense_date = si_date_group, so restricting
       the scan cannot change the result. Cast to date so a @dateFrom that
       carries a time component still picks up that whole day. */
    SELECT e.company,
           CAST(e.requested_date AS date) AS expense_date,
           SUM(e.cost)                    AS total_expenses
    INTO #exp
    FROM dbo.Expenses e
    WHERE e.status = 'POSTED'
      AND e.requested_date >= CAST(@dateFrom AS date)
      AND e.requested_date <  DATEADD(DAY, 1, CAST(@dateTo AS date))
    GROUP BY e.company, CAST(e.requested_date AS date)
    OPTION (MAXDOP 1);

    /* Step 4 -- unchanged aggregation. */
    ;WITH Summary AS (
        SELECT
            i.client,
            i.si_date_group,
            i.company,
            SUM(i.vatable_sales) AS vatable_sales,
            SUM(i.vat)           AS vat,
            SUM(i.net_amount)    AS net_amount,
            SUM(i.net_sales)     AS net_sales,
            SUM(i.paid_amount)   AS paid_amount,
            SUM(i.owing)         AS owing,
            SUM(COALESCE(cg.total_cost_of_goods, 0)) AS total_cost_of_goods
        FROM #iss i
        LEFT OUTER JOIN #cogs cg ON cg.iss_id = i.id
        GROUP BY i.client, i.si_date_group, i.company
    )
    SELECT
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL))  AS id,
        s.client                                    AS customer,
        CONVERT(NVARCHAR, s.si_date_group, 101)     AS si_date,
        SUM(s.vatable_sales)                        AS vatable_sales,
        SUM(s.vat)                                  AS vat,
        SUM(s.net_amount)                           AS net_amount,
        SUM(s.net_sales)                            AS net_sales,
        SUM(s.paid_amount)                          AS paid_amount,
        SUM(s.owing)                                AS owing,
        SUM(COALESCE(e.total_expenses, 0))          AS expenses,
        SUM(s.total_cost_of_goods)                  AS cogs,
        SUM(s.net_sales) - SUM(s.total_cost_of_goods) - SUM(COALESCE(e.total_expenses, 0)) AS profit
    FROM Summary s
    LEFT OUTER JOIN #exp e
        ON e.company      = s.company
       AND e.expense_date = s.si_date_group
    GROUP BY s.client, s.si_date_group
    OPTION (RECOMPILE, MAXDOP 1);

    DROP TABLE #iss, #cogs, #exp, #co, #cu;
END
GO


/* ------------------------------------------------------------------
   NOT APPLIED -- server-wide recommendation.

   This instance runs with the 1995-era default:

       cost threshold for parallelism = 5

   On a 12-CPU box that means almost every non-trivial query is fanned
   out across 12 threads, which is how a sub-second aggregation ended
   up stalled in CXSYNC_PORT for ten minutes. Every report in this
   application is exposed to the same risk, not just this one.

   The usual modern starting point is 50. It affects every query on the
   server, so review it with whoever owns the instance and apply it in
   a maintenance window rather than from this script:

       EXEC sys.sp_configure 'show advanced options', 1;  RECONFIGURE;
       EXEC sys.sp_configure 'cost threshold for parallelism', 50;
       RECONFIGURE;

   It takes effect immediately, needs no restart, and is reversible by
   setting it back to 5.
   ------------------------------------------------------------------ */
