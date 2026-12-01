/* ==================================================================
   Rollback for db/optimize_pos_open.sql
   Restores Inv_POSBox_Get exactly as it was on production on
   2026-12-01 and removes the four indexes that script added.
   Run outside store hours, like the forward script.
   ================================================================== */

ALTER PROCEDURE [dbo].[Inv_POSBox_Get]
@Session_username nvarchar(max) = ''

AS

begin

UPDATE i
SET i.soh = d.total_soh
FROM Inventories i
JOIN (
    SELECT company, warehouse, code, pr_status, SUM(balance) AS total_soh
    FROM ItemDTL
    GROUP BY company, warehouse, code, pr_status
) d ON i.company = d.company and i.code = d.code AND i.warehouse = d.warehouse and d.pr_status = 'RECEIVED';

UPDATE idtl
SET idtl.balance = (idtl.actual_qty + idtl.free_qty) - ISNULL(sales.total_sold_qty, 0)
FROM ItemDTL idtl
LEFT JOIN (
    -- Subquery to calculate total sold quantity for each ItemDTL entry, per warehouse and item code
    SELECT
        dri.itemdtl_id,
        dri.warehouse,
        dri.rm_code,
        SUM(dri.qty) AS total_sold_qty
    FROM DR_Items dri
    INNER JOIN Issuances iss ON dri.iss_id = iss.id
    WHERE
        iss.status = 'DELIVERED' -- Filter for 'DELIVERED' status in Issuances
        AND dri.net_cost > 0 -- Re-introduced: Only deduct sales with a positive net cost
    GROUP BY dri.itemdtl_id, dri.warehouse, dri.rm_code -- Group by itemdtl_id, warehouse, AND rm_code
) AS sales ON idtl.id = sales.itemdtl_id
            AND idtl.warehouse = sales.warehouse
            AND idtl.code = sales.rm_code; -- Match on ID, warehouse, AND item code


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
		DATEDIFF(DAY, ISU.si_date, dateadd(hour,(8),getutcdate())) = 0
		and ISU.so_no is not null
		and ISU.status = 'DELIVERED'
		and S.sys_user = @Session_username
end


GO

IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Payments_iss_id' AND object_id = OBJECT_ID('dbo.Payments'))
    DROP INDEX IX_Payments_iss_id ON dbo.Payments;
GO
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Payments_check_date' AND object_id = OBJECT_ID('dbo.Payments'))
    DROP INDEX IX_Payments_check_date ON dbo.Payments;
GO
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_DR_Items_itemdtl_id' AND object_id = OBJECT_ID('dbo.DR_Items'))
    DROP INDEX IX_DR_Items_itemdtl_id ON dbo.DR_Items;
GO
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Issuances_status' AND object_id = OBJECT_ID('dbo.Issuances'))
    DROP INDEX IX_Issuances_status ON dbo.Issuances;
GO
