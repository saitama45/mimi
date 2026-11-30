/* ==================================================================
   ROLLBACK for db/pos_voids_and_receipt_print.sql
   Restores the procedures to how they were before 2026-11-30.
   Deletes nothing: the tables Issuance_Voids, POS_ReceiptPrints and
   POS_ReceiptPrintSetup, their rows, and the procedures
   Inv_Void_Save_Core, Inv_IssuanceVoid_Get and Inv_POSReceipt_Print are
   left in place (unused once the app is rolled back too).
   Roll the app back as well: the new app code calls Inv_POSReceipt_Print.
   ================================================================== */

SET NOCOUNT ON;
GO

/* Inv_Void_Save: back to the original behaviour (no void log, no
   double-void guard). The original body still lives, unchanged, in
   Inv_Void_Save_Core, so this simply hands every call to it. */
ALTER PROCEDURE [dbo].[Inv_Void_Save]
@FormAction nvarchar(max),
@id int = 0,
@Session_fullname nvarchar(max)

AS

exec dbo.Inv_Void_Save_Core @FormAction = @FormAction, @id = @id, @Session_fullname = @Session_fullname
GO

ALTER PROCEDURE [dbo].[Inv_Issuance_List]

@page_rows_max int = 0,
@page_num int = 0,
@dateFrom datetime = '',
@dateEnd datetime = '',
@pSearchKey nvarchar(max) = '',
@Session_username nvarchar(max)

AS

if @page_rows_max = 0
	begin
		set @page_rows_max = 50
	end

if @pSearchKey = ''
	BEGIN
		SELECT
            table_results.id,
            table_results.status [Status],
            table_results.company [BU],
            table_results.so_no [SO #],
            table_results.so_date [SO Date],
            table_results.invoice_no [SI #],
            table_results.si_date [SI Date],
            table_results.dr_code [DR #],
            table_results.trans_no [Trans #],
            table_results.customer [Customer],
            table_results.terms [Terms],
            table_results.vatable_sales [Vatable Sales],
            table_results.vat [Vat],
            table_results.net_amount [Amount],
            table_results.discount [Less],
            table_results.net_sales [Net Sales],
            table_results.approved_by [Approved By],
            table_results.approved_date [Approved Date],
            table_results.ref_no [REF#]
        FROM (
            SELECT
                ROW_NUMBER() OVER (ORDER BY iss.id DESC) AS row_number,
                iss.id,
                CASE
                    WHEN iss.status = 'ON PROCESS' THEN '<label style="color: orange">ON PROCESS</label>'
                    WHEN iss.status = 'IN TRANSIT' THEN '<label style="color: green">FOR DELIVERY</label>'
                    WHEN iss.status = 'POSTED' THEN '<label style="color: blue">POSTED</label>'
                    WHEN iss.status = 'CANCELLED' THEN '<label style="color: red">CANCELLED</label>'
                    ELSE iss.status
                END AS status,
                iss.company,
                iss.so_no,
                CONVERT(VARCHAR, iss.so_date, 101) AS so_date,
                iss.invoice_no,
                CONVERT(VARCHAR, iss.si_date, 101) AS si_date,
                iss.dr_code,
                isnull(iss.trans_no,'') as trans_no,
				isnull(iss.trans_type,'') as trans_type,
                client.name AS customer,
                iss.terms,
                iss.note,
                FORMAT(iss.vatable_sales, 'N2') AS vatable_sales,
                FORMAT(iss.vat, 'N2') AS vat,
                FORMAT(iss.net_amount, 'N2') AS net_amount,
                FORMAT(iss.less, 'N2') AS discount,
                FORMAT(iss.net_sales, 'N2') AS net_sales,
                iss.approved_by,
                CONVERT(VARCHAR, iss.approved_date, 101) AS approved_date,
                latest_pay.ref_no
            FROM Issuances iss
                LEFT OUTER JOIN Customers client ON client.code = iss.customer
                LEFT OUTER JOIN (
                    SELECT iss_id, ref_no
                    FROM (
                        SELECT iss_id, ref_no,
                               ROW_NUMBER() OVER (PARTITION BY iss_id ORDER BY created_date DESC, id DESC) AS rn
                        FROM Payments
                    ) AS ranked_payments
                    WHERE rn = 1
                ) AS latest_pay ON latest_pay.iss_id = iss.id
                LEFT OUTER JOIN sys_company_access S ON S.company = iss.company AND S.list_mode = 1
            WHERE
                iss.so_no IS NOT NULL
                AND S.sys_user = @Session_username
        ) AS table_results
        WHERE
            row_number > (@page_num - 1) * @page_rows_max
        ORDER BY
            table_results.id DESC
        OFFSET 0 ROWS
        FETCH NEXT @page_rows_max ROWS ONLY;

	END
else
	begin
		SELECT top 100
			iss.id,
			case
				when iss.status = 'ON PROCESS' then '<label style="color: orange">ON PROCESS</label>'
				when iss.status = 'IN TRANSIT' then '<label style="color: green">FOR DELIVERY</label>'
				when iss.status = 'POSTED' then '<label style="color: blue">POSTED</label>'
				when iss.status = 'CANCELLED' then '<label style="color: red">CANCELLED</label>'
				else iss.status
			end [Status],
			iss.company [BU],
			iss.so_no [SO #],
			convert(varchar,iss.so_date,101) [SO Date],
			iss.invoice_no [SI #],
			convert(varchar,iss.si_date,101) [SI Date],
            iss.dr_code [DR #],
            isnull(iss.trans_no,'') as [Trans #],
			client.name [Customer],
			iss.terms [Terms],
			format(iss.vatable_sales,'N2') [Vatable Sales],
			format(iss.vat,'N2') [Vat],
			format(iss.net_amount,'N2') [Amount],
			format(iss.less,'N2') [Less],
			format(iss.net_sales,'N2') [Net Sales],
			iss.approved_by [Approved By],
			convert(varchar,iss.approved_date,101) [Approved Date],
			pay.ref_no [REF#]
		from Issuances iss
			left outer join Customers client on client.code = iss.customer
			left outer join Payments pay on pay.iss_id = iss.id
			left outer join sys_company_access  S on S.company = iss.company and s.list_mode = 1
		where
			iss.so_no is not null
			and S.sys_user = @Session_username
			and
			(
				@pSearchKey = ''
				or  (
						@pSearchKey <> ''
						and iss.status like '%' + @pSearchKey + '%'
						or iss.invoice_no like '%' + @pSearchKey + '%'
						or iss.dr_code like '%' + @pSearchKey + '%'
						or iss.so_no like '%' + @pSearchKey + '%'
						or iss.so_date like '%' + @pSearchKey + '%'
						or client.name like '%' + @pSearchKey + '%'
						or iss.note like '%' + @pSearchKey + '%'
						or pay.ref_no like '%' + @pSearchKey + '%'
                        or iss.po_no like '%' + @pSearchKey + '%'
					)
			)
		order by
			iss.id desc
	end


GO


ALTER PROCEDURE [dbo].[Inv_IssuancePageCount_Get]
@page_rows_max int = 0,
@dateFrom datetime = '',
@dateEnd datetime = '',
@Session_username nvarchar(max)

AS

if @page_rows_max = 0
	begin
		set @page_rows_max = 50
	end


begin
	-- declare @page_rows_max int = 2
	select
		case when CEILING(CAST(count(*) AS float) / @page_rows_max) = 0 then 1 else CEILING(CAST(count(*) AS float) / @page_rows_max) end as page_total
	from (
		select
			iss.*
		from Issuances iss
			left outer join sys_company_access  S on S.company = iss.company and s.list_mode = 1
		where
			iss.so_no is not null
			and S.sys_user = @Session_username
	) as total

end

GO
