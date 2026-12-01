/* ==================================================================
   POS  --  opening a sale / the POS list  --  performance fix
   Written 2026-12-01.  Safe to re-run.  Every screen shows the same
   numbers as before; only the way the database gets them changes.
   Rollback: db/rollback_pos_open.sql

   RUN IT OUTSIDE STORE HOURS. Production is SQL Server Web Edition,
   which cannot build an index online: while each index below is
   being built (a few seconds each), saves to that table wait.
   ------------------------------------------------------------------
   SYMPTOM
     On production, opening a sale in POS (inv_pos_dtl) is slow, and
     sometimes the page never opens at all.

   MEASURED ON PRODUCTION (read-only, 2026-12-01)
     Opening one sale ran 7 queries. Three of them read the WHOLE
     Payments table (172,307 rows, 4,329 pages) to find at most a few
     rows:
       Inv_Issuance_Get   join Payments on iss_id   -> 4,329 pages
       Sys_Notif2_Get     cheque-deposit bell       -> 4,329 pages
       Sys_Notif3_Get     cheque-deposit bell count -> 4,329 pages
     Payments had no index except its primary key. The cheque check
     reads all 172,307 rows to find payments with a cheque date, and
     there are none (0 of 172,307).

     The POS list (inv_pos_list), where the cashier lands after every
     sale, is worse. Its box procedure Inv_POSBox_Get first REWRITES
     the stock balance of every item, recomputed from every sale line
     ever made:
       UPDATE Inventories  -- all 275 rows
       UPDATE ItemDTL      -- all 3,382 rows, from 282,430 DR_Items
                           -- joined to 171,717 Issuances
     The ItemDTL rewrite alone took 1.5 - 2.5 s (13,886 pages read),
     on every list view. It changed 0 rows: the balances were already
     right (Inv_POSPay_Save keeps them current after each payment).

   WHY "SOMETIMES IT DOES NOT OPEN"
     1. The ItemDTL / Inventories UPDATE holds write locks on every
        stock row for those 1.5 - 2.5 s, even on rows it leaves
        unchanged. Opening a sale reads ItemDTL and Inventories (the
        notification bell on every page), so it waits for that lock.
        Several cashiers going back to the list after each sale
        produces those waits over and over. Full scans of Payments
        also wait behind any payment that is still being saved.
        The read-committed-snapshot option, which would let readers
        skip such waits, is OFF on this database.
     2. This server runs almost every statement in parallel (max
        degree of parallelism 12, cost threshold 5). See
        optimize_rep_net_sales.sql: a parallel plan on this server
        was caught stalled for 600 s in CXSYNC_PORT. The 282k-row
        stock re-sync is exactly the kind of statement that gets a
        parallel plan.
     The app's query timeout is 10,800 s (3 hours), so a blocked or
     stalled query does not fail. The page just never finishes
     loading.

   FIX
     1. Indexes, so each of those lookups reads a few pages:
          Payments (iss_id, created_date)   one sale's payments
          Payments (check_date)             cheque-deposit bell
          DR_Items (itemdtl_id)             stock re-sync, narrow
          Issuances (status)                stock re-sync + list
                                            page count, narrow
     2. Inv_POSBox_Get:
          - the two re-sync UPDATEs now skip rows whose value would
            not change. The end state is identical (a row is written
            exactly when its value differs, compared NULL-safely), but
            unchanged rows are no longer write-locked or logged;
          - the sold-quantity totals are aggregated once into a temp
            table and then joined to ItemDTL, so ItemDTL is only
            touched by the short final UPDATE;
          - every statement is pinned to MAXDOP 1, so it cannot stall
            in a parallel exchange;
          - "sales today" filters si_date by a date range instead of
            DATEDIFF(DAY, si_date, ...) = 0, so it can use the
            existing IX_Issuances_si_date index. Same rows.

     Every filter, join and aggregate is preserved exactly.
   ================================================================== */


/* ---------- 1. Indexes -------------------------------------------- */

/* One sale's payments. Covers the lookups by sale in Inv_Issuance_Get,
   Inv_POSPay_Validate (SUM paid_amount), Inv_POSReceipt_Print
   (MAX created_date), Inv_POSBox_Get (pay_type) and the "latest
   payment ref_no" in the POS list (Inv_Issuance_List). */
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_Payments_iss_id'
                 AND object_id = OBJECT_ID('dbo.Payments'))
    CREATE NONCLUSTERED INDEX IX_Payments_iss_id
        ON dbo.Payments (iss_id, created_date)
        INCLUDE (paid_amount, pay_type, ref_no);
GO

/* The cheque-deposit check in the notification bell (Sys_Notif2_Get /
   Sys_Notif3_Get, run on EVERY page of the app) filters on
   check_date IS NOT NULL AND deposited_date IS NULL. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_Payments_check_date'
                 AND object_id = OBJECT_ID('dbo.Payments'))
    CREATE NONCLUSTERED INDEX IX_Payments_check_date
        ON dbo.Payments (check_date)
        INCLUDE (deposited_date, iss_id);
GO

/* Narrow copy of the DR_Items columns the stock re-sync aggregates, so
   it reads about a quarter of the pages the full table needs. warehouse
   and rm_code are nvarchar(500); they are INCLUDEd rather than keyed
   so the key stays under the 1,700-byte index key limit. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_DR_Items_itemdtl_id'
                 AND object_id = OBJECT_ID('dbo.DR_Items'))
    CREATE NONCLUSTERED INDEX IX_DR_Items_itemdtl_id
        ON dbo.DR_Items (itemdtl_id)
        INCLUDE (warehouse, rm_code, iss_id, qty, net_cost);
GO

/* Narrow Issuances index: status for the stock re-sync
   (status = 'DELIVERED'), company / so_no for the POS list page count
   (Inv_IssuancePageCount_Get). id comes along as the clustering key. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_Issuances_status'
                 AND object_id = OBJECT_ID('dbo.Issuances'))
    CREATE NONCLUSTERED INDEX IX_Issuances_status
        ON dbo.Issuances (status)
        INCLUDE (company, so_no);
GO


/* ---------- 2. Procedure ------------------------------------------ */

ALTER PROCEDURE [dbo].[Inv_POSBox_Get]
@Session_username nvarchar(max) = ''

AS

begin

SET NOCOUNT ON;

/* "Today" in Philippine time, as a half-open range on si_date.
   si_date >= @today AND si_date < @tomorrow selects exactly the rows
   DATEDIFF(DAY, si_date, dateadd(hour,(8),getutcdate())) = 0 did,
   and can use IX_Issuances_si_date. */
DECLARE @today    smalldatetime = CAST(CAST(DATEADD(hour, 8, GETUTCDATE()) AS date) AS smalldatetime);
DECLARE @tomorrow smalldatetime = DATEADD(day, 1, @today);

/* Stock re-sync, step 1: Inventories.soh = total ItemDTL balance.
   "EXISTS (SELECT a EXCEPT SELECT b)" is true exactly when a and b
   differ, treating NULL = NULL as equal -- so only rows that the old
   unconditional UPDATE would actually have changed are written. */
UPDATE i
SET i.soh = d.total_soh
FROM Inventories i
JOIN (
    SELECT company, warehouse, code, pr_status, SUM(balance) AS total_soh
    FROM ItemDTL
    GROUP BY company, warehouse, code, pr_status
) d ON i.company = d.company and i.code = d.code AND i.warehouse = d.warehouse and d.pr_status = 'RECEIVED'
WHERE EXISTS (SELECT i.soh EXCEPT SELECT d.total_soh)
OPTION (MAXDOP 1);

/* Stock re-sync, step 2: ItemDTL.balance = received - sold.

   The sold totals are computed first, into #sales, and only then
   joined to ItemDTL. Inside a single UPDATE the optimiser chose a
   nested loop that probed Issuances once per sale line (680,000 page
   reads, measured); on its own the aggregate is a hash join over the
   two narrow indexes above (about 3,700 page reads). It also means
   ItemDTL is touched only for the short final UPDATE, not for the
   whole aggregation. Same grouping, filters and join as before. */
SELECT
    dri.itemdtl_id,
    dri.warehouse,
    dri.rm_code,
    SUM(dri.qty) AS total_sold_qty
INTO #sales
FROM DR_Items dri
INNER JOIN Issuances iss ON dri.iss_id = iss.id
WHERE
    iss.status = 'DELIVERED' -- Filter for 'DELIVERED' status in Issuances
    AND dri.net_cost > 0 -- Re-introduced: Only deduct sales with a positive net cost
GROUP BY dri.itemdtl_id, dri.warehouse, dri.rm_code -- Group by itemdtl_id, warehouse, AND rm_code
OPTION (MAXDOP 1, HASH JOIN);

/* Same "only if it changes" rule as step 1. */
UPDATE idtl
SET idtl.balance = (idtl.actual_qty + idtl.free_qty) - ISNULL(sales.total_sold_qty, 0)
FROM ItemDTL idtl
LEFT JOIN #sales AS sales ON idtl.id = sales.itemdtl_id
            AND idtl.warehouse = sales.warehouse
            AND idtl.code = sales.rm_code -- Match on ID, warehouse, AND item code
WHERE EXISTS (SELECT idtl.balance
              EXCEPT
              SELECT (idtl.actual_qty + idtl.free_qty) - ISNULL(sales.total_sold_qty, 0))
OPTION (MAXDOP 1);

DROP TABLE #sales;


	-- declare @Session_username nvarchar(max) = 'itadmin'
	SELECT
		isnull(format(SUM(CASE WHEN DATEDIFF(DAY, ISU.si_date, dateadd(hour,(8),getutcdate())) = 0 THEN DI.net_cost - ISU.less ELSE 0 END),'N2'),0) AS sales_today,
		isnull(format(SUM(CASE WHEN P.pay_type = 'CASH' AND DATEDIFF(DAY, ISU.si_date, dateadd(hour,(8),getutcdate())) = 0 THEN DI.net_cost - ISU.less ELSE 0 END),'N2'),0) AS cash,
		(select isnull(format(sum(E.cost),'N2'),0) from Expenses E where E.requested_date = convert(varchar,dateadd(hour,(8),getutcdate()),101)) AS expenses
	FROM
		DR_Items DI
	LEFT OUTER JOIN
		Issuances ISU ON DI.iss_id = ISU.id
	LEFT OUTER JOIN
		Payments P ON ISU.id = P.iss_id
	--LEFT OUTER JOIN
	--	Expenses E ON ISU.company = E.company
	LEFT OUTER JOIN
		sys_company_access S on S.company = ISU.company and S.list_mode = 1
	WHERE
		ISU.si_date >= @today
		and ISU.si_date < @tomorrow
		and ISU.so_no is not null
		and ISU.status = 'DELIVERED'
		and S.sys_user = @Session_username
	-- RECOMPILE: plan with the actual @today, so the optimiser expects
	-- one day of sales and seeks IX_Issuances_si_date. Without it, it
	-- guesses 9% of all issuances for an unknown range and scans the
	-- whole table.
	OPTION (RECOMPILE, MAXDOP 1);
end
GO
