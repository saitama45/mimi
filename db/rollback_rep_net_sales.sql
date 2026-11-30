/* Rollback: restores dbo.Rep_Net_Sales_SalesPerDay to the definition
   captured on 2026-07-23 before db/optimize_rep_net_sales.sql was applied.
   Indexes created by that script are listed at the bottom if you want
   to drop those too. */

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
    -- CTE for issuance-level data without duplication
WITH IssuanceSummary AS (
    SELECT
        iss.id,
        c.name AS client,
        CAST(iss.si_date AS date) AS si_date_group,
        iss.company,
        iss.vatable_sales,
        iss.vat,
        iss.net_amount,
        iss.net_sales,
        iss.paid_amount,
        iss.owing
    FROM Issuances iss
    LEFT OUTER JOIN Customers c ON c.code = iss.customer
    LEFT OUTER JOIN sys_company_access s ON s.company = iss.company AND s.list_mode = 1
    WHERE
        iss.so_no IS NOT NULL
        AND (iss.status = 'POSTED' OR iss.status = 'DELIVERED')
        AND iss.si_date >= @dateFrom
        AND iss.si_date <= @dateTo
        AND s.sys_user = @Session_username
        AND (@company = '' OR iss.company IN (SELECT val FROM dbo.F_TBL_VALS_FROM_STRING(@company)))
        AND (@customer = '' OR c.code IN (SELECT val FROM dbo.F_TBL_VALS_FROM_STRING(@customer)))
),
-- CTE for cost of goods sold per issuance
COGSSummary AS (
    SELECT
        iss_id,
        SUM(cost_of_goods) AS total_cost_of_goods
    FROM DR_Items
    GROUP BY iss_id
),
-- Aggregate issuance data with COGS
Summary AS (
    SELECT
        iss.client,
        iss.si_date_group,
        iss.company,
        SUM(iss.vatable_sales) AS vatable_sales,
        SUM(iss.vat) AS vat,
        SUM(iss.net_amount) AS net_amount,
        SUM(iss.net_sales) AS net_sales,
        SUM(iss.paid_amount) AS paid_amount,
        SUM(iss.owing) AS owing,
        SUM(COALESCE(cogs.total_cost_of_goods, 0)) AS total_cost_of_goods
    FROM IssuanceSummary iss
    LEFT OUTER JOIN COGSSummary cogs ON cogs.iss_id = iss.id
    GROUP BY
        iss.client,
        iss.si_date_group,
        iss.company
),
-- CTE for expenses per company and date
Expenses_Sum AS (
    SELECT
        company,
        CAST(requested_date AS date) AS expense_date,
        SUM(cost) AS total_expenses
    FROM Expenses
    WHERE status = 'POSTED'
    GROUP BY
        company,
        CAST(requested_date AS date)
)
-- Final report
SELECT
    ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS id,
    s.client AS customer,
    CONVERT(NVARCHAR, s.si_date_group, 101) AS si_date,
    SUM(s.vatable_sales) AS vatable_sales,
    SUM(s.vat) AS vat,
    SUM(s.net_amount) AS net_amount,
    SUM(s.net_sales) AS net_sales,
    SUM(s.paid_amount) AS paid_amount,
    SUM(s.owing) AS owing,
    SUM(COALESCE(e.total_expenses, 0)) AS expenses,
    SUM(s.total_cost_of_goods) AS cogs,
    SUM(s.net_sales) - SUM(s.total_cost_of_goods) - SUM(COALESCE(e.total_expenses, 0)) AS profit
FROM Summary s
LEFT OUTER JOIN Expenses_Sum e
    ON e.company = s.company
    AND e.expense_date = s.si_date_group
GROUP BY
    s.client,
    s.si_date_group
END

GO

/* Optional -- drop the indexes as well:
DROP INDEX IX_Issuances_si_date ON dbo.Issuances;
DROP INDEX IX_DR_Items_iss_id ON dbo.DR_Items;
DROP INDEX IX_sys_company_access_user ON dbo.sys_company_access;
DROP INDEX IX_Expenses_status_date ON dbo.Expenses;
*/

