/* ==================================================================
   POS: void visibility + one-time receipt printing
   Written 2026-11-30.  Forward-only, safe to re-run.  Deletes nothing.
   Rollback (procedures only, keeps the new tables and their rows):
       db/rollback_pos_voids_and_receipt_print.sql
   ------------------------------------------------------------------
   WHY
     1. A void set the sale to CANCELLED, the same status an approval
        cancellation uses, so voids could not be told apart and nobody
        could see who voided what, or when.
     2. Any user could print (and re-print) a receipt any number of
        times, even for an unpaid or voided sale. The gate guard does
        not read the date on a busy day, so a reprinted receipt could
        walk goods out a second time.

   WHAT THIS ADDS
     Issuance_Voids          one row per voided sale: who, date+time,
                             amount and payment at the moment of void.
     POS_ReceiptPrints       one row per receipt print (1st, 2nd, ...).
     POS_ReceiptPrintSetup   when print tracking started. Sales fully
                             paid before then count as already printed,
                             otherwise every old sale would get one
                             fresh "first" print.

     Inv_Void_Save           now a wrapper: refuses to void a sale twice
                             (a second void returned the stock twice),
                             logs the void, then runs the original body,
                             all in one transaction.
     Inv_Void_Save_Core      the original Inv_Void_Save body, copied
                             verbatim from THIS server's definition.
     Inv_IssuanceVoid_Get    void details for one sale.
     Inv_POSReceipt_Print    the single print rule (check or record).
     Inv_Issuance_List       shows VOID instead of CANCELLED for voids,
                             'void' is searchable, @pFilter='VOID' lists
                             voids only.
     Inv_IssuancePageCount_Get   honours @pFilter.

   PRINT RULE (Inv_POSReceipt_Print)
     - the sale must be DELIVERED with no balance left (fully paid),
       and must not be voided/cancelled;
     - the first print is allowed to any user who can open the sale;
     - every later print (a reprint) only for sys_group OWNER, GENADMIN.
     Status is still CANCELLED for a void, so every existing report
     that excludes CANCELLED keeps excluding voids exactly as before.
   ================================================================== */

SET NOCOUNT ON;
GO

/* ---------- 1. tables ---------- */

IF OBJECT_ID('dbo.Issuance_Voids', 'U') IS NULL
BEGIN
	CREATE TABLE dbo.Issuance_Voids (
		id            int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Issuance_Voids PRIMARY KEY,
		iss_id        int            NOT NULL,
		voided_by     nvarchar(255)  NULL,
		voided_date   datetime       NOT NULL,   -- Philippine time, like the rest of the app
		net_sales     numeric(12,2)  NULL,       -- sale amount when voided
		paid_amount   numeric(12,2)  NULL,       -- amount paid before the void zeroed it
		is_backfilled bit            NOT NULL CONSTRAINT DF_Issuance_Voids_is_backfilled DEFAULT (0)
	);
	CREATE UNIQUE INDEX UX_Issuance_Voids_iss_id ON dbo.Issuance_Voids (iss_id);
END
GO

IF OBJECT_ID('dbo.POS_ReceiptPrints', 'U') IS NULL
BEGIN
	CREATE TABLE dbo.POS_ReceiptPrints (
		id                  int IDENTITY(1,1) NOT NULL CONSTRAINT PK_POS_ReceiptPrints PRIMARY KEY,
		iss_id              int            NOT NULL,
		print_no            int            NOT NULL,   -- 1 = original, 2+ = reprint
		printed_by          nvarchar(255)  NULL,
		printed_by_username nvarchar(100)  NULL,
		printed_by_group    nvarchar(50)   NULL,
		printed_date        datetime       NOT NULL    -- Philippine time
	);
	-- also the race guard: two simultaneous "first" prints cannot both get print_no 1
	CREATE UNIQUE INDEX UX_POS_ReceiptPrints_iss_print ON dbo.POS_ReceiptPrints (iss_id, print_no);
END
GO

IF OBJECT_ID('dbo.POS_ReceiptPrintSetup', 'U') IS NULL
BEGIN
	CREATE TABLE dbo.POS_ReceiptPrintSetup (
		id             int      NOT NULL CONSTRAINT PK_POS_ReceiptPrintSetup PRIMARY KEY,
		tracking_start datetime NOT NULL
	);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.POS_ReceiptPrintSetup WHERE id = 1)
	INSERT dbo.POS_ReceiptPrintSetup (id, tracking_start)
	VALUES (1, DATEADD(hour, 8, GETUTCDATE()));
GO

/* ---------- 2. backfill past voids ----------
   Only Inv_Void_Save zeroes total_item (approval cancellations leave it),
   and no DELIVERED sale with items has total_item = 0, so
   CANCELLED + total_item = 0 + has items identifies a past void.
   The old code stored only the date, so these show date without time. */

INSERT dbo.Issuance_Voids (iss_id, voided_by, voided_date, net_sales, paid_amount, is_backfilled)
SELECT
	iss.id,
	iss.cancelled_by,
	COALESCE(iss.cancelled_date, iss.modified_date, iss.created_date),
	iss.net_sales,
	NULL,
	1
FROM dbo.Issuances iss
WHERE
	iss.status = 'CANCELLED'
	AND iss.total_item = 0
	AND EXISTS (SELECT 1 FROM dbo.DR_Items d WHERE d.iss_id = iss.id)
	AND NOT EXISTS (SELECT 1 FROM dbo.Issuance_Voids v WHERE v.iss_id = iss.id);
GO

/* ---------- 3. keep the original void body as Inv_Void_Save_Core ----------
   Copied from this server's own definition, so a production copy that
   differs from the dev copy is preserved as it is. */

IF OBJECT_ID('dbo.Inv_Void_Save_Core', 'P') IS NULL
BEGIN
	DECLARE @def nvarchar(max) = OBJECT_DEFINITION(OBJECT_ID('dbo.Inv_Void_Save'));
	DECLARE @pos int = CHARINDEX('Inv_Void_Save', @def);

	IF @def IS NULL OR @pos = 0 OR CHARINDEX('PROC', UPPER(LEFT(@def, @pos))) = 0
		RAISERROR('Inv_Void_Save definition not found or not in the expected form; nothing changed.', 16, 1);
	ELSE IF CHARINDEX('Inv_Void_Save_Core', @def) > 0
		RAISERROR('Inv_Void_Save already looks like the wrapper but Inv_Void_Save_Core is missing; nothing changed.', 16, 1);
	ELSE
	BEGIN
		SET @def = STUFF(@def, @pos, LEN('Inv_Void_Save'), 'Inv_Void_Save_Core');
		EXEC (@def);
	END
END
GO

/* ---------- 4. Inv_Void_Save becomes the wrapper ---------- */

-- Without the core the wrapper would break every void, so stop the rest
-- of the script (NOEXEC works the same in SSMS and sqlcmd).
IF OBJECT_ID('dbo.Inv_Void_Save_Core', 'P') IS NULL
BEGIN
	RAISERROR('Inv_Void_Save_Core is missing; the rest of this script was NOT applied. Check step 3.', 16, 1);
	SET NOEXEC ON;
END
GO

ALTER PROCEDURE [dbo].[Inv_Void_Save]
@FormAction nvarchar(max),
@id int = 0,
@Session_fullname nvarchar(max)

AS

/*
	Wrapper added 2026-11-30 (db/pos_voids_and_receipt_print.sql).
	The original body is unchanged in Inv_Void_Save_Core.

	- refuses to void a sale that is already voided/cancelled: running the
	  original twice added the sold quantities back to stock twice;
	- records who voided and when (date AND time) in Issuance_Voids;
	- runs the log and the original body in one transaction.
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;

if @FormAction <> 'Void'
	begin
		exec dbo.Inv_Void_Save_Core @FormAction = @FormAction, @id = @id, @Session_fullname = @Session_fullname
		return
	end

declare
	@found bit = 0,
	@status nvarchar(50),
	@net_sales numeric(12,2),
	@paid_amount numeric(12,2)

begin tran

	select
		@found = 1,
		@status = iss.status,
		@net_sales = iss.net_sales,
		@paid_amount = isnull(iss.paid_amount, 0)
	from Issuances iss with (updlock, holdlock)
	where iss.id = @id

	if @found = 1 and (@status = 'CANCELLED' or exists (select 1 from Issuance_Voids where iss_id = @id))
		begin
			rollback tran
			raiserror('This transaction is already voided or cancelled.', 16, 1)
			return
		end

	if @found = 1
		insert Issuance_Voids (iss_id, voided_by, voided_date, net_sales, paid_amount, is_backfilled)
		values (@id, @Session_fullname, dateadd(hour, 8, getutcdate()), @net_sales, @paid_amount, 0)

	exec dbo.Inv_Void_Save_Core @FormAction = @FormAction, @id = @id, @Session_fullname = @Session_fullname

commit tran
GO

/* ---------- 5. Inv_IssuanceVoid_Get ---------- */

IF OBJECT_ID('dbo.Inv_IssuanceVoid_Get', 'P') IS NULL
	EXEC ('CREATE PROCEDURE dbo.Inv_IssuanceVoid_Get AS RETURN 0');
GO

ALTER PROCEDURE [dbo].[Inv_IssuanceVoid_Get]
@iss_id int

AS

SET NOCOUNT ON;

select
	v.iss_id,
	isnull(v.voided_by, '') as voided_by,
	case
		when v.is_backfilled = 1 then convert(varchar, v.voided_date, 101)
		else format(v.voided_date, 'MM/dd/yyyy hh:mm tt')
	end as voided_on,
	v.is_backfilled
from Issuance_Voids v
where v.iss_id = @iss_id
GO

/* ---------- 6. Inv_POSReceipt_Print ----------
   @commit = 0  only answers "may this user print now?"
   @commit = 1  same check, and records the print when allowed.
   Always returns one row; result = 'ok' or the reason it is refused. */

IF OBJECT_ID('dbo.Inv_POSReceipt_Print', 'P') IS NULL
	EXEC ('CREATE PROCEDURE dbo.Inv_POSReceipt_Print AS RETURN 0');
GO

ALTER PROCEDURE [dbo].[Inv_POSReceipt_Print]
@iss_id int,
@Session_username nvarchar(100),
@Session_fullname nvarchar(255) = '',
@commit bit = 0

AS

SET NOCOUNT ON;
SET XACT_ABORT ON;

declare
	@group nvarchar(50) = '',
	@can_reprint bit = 0,
	@found bit = 0,
	@status nvarchar(50),
	@owing numeric(12,2),
	@is_void bit = 0,
	@prints int = 0,
	@legacy bit = 0,
	@last_by nvarchar(255),
	@last_date datetime,
	@last_paid datetime,
	@tracking_start datetime,
	@now datetime = dateadd(hour, 8, getutcdate()),
	@print_no int = 0,
	@result nvarchar(500) = 'ok'

-- the role comes from the database, not from anything the browser sends
select @group = upper(ltrim(rtrim(isnull(sg.code, ''))))
from sys_user su
	left outer join sys_group sg on sg.id = su.sys_group
where su.uid = @Session_username

-- the only roles allowed to print a receipt more than once
if @group in ('OWNER', 'GENADMIN')
	set @can_reprint = 1

select @tracking_start = tracking_start from POS_ReceiptPrintSetup where id = 1

begin tran

	-- row lock: two clicks at the same moment are handled one after the other
	select
		@found = 1,
		@status = iss.status,
		@owing = isnull(iss.owing, 0)
	from Issuances iss with (updlock, holdlock)
	where iss.id = @iss_id

	if exists (select 1 from Issuance_Voids where iss_id = @iss_id)
		set @is_void = 1

	select @prints = count(*) from POS_ReceiptPrints where iss_id = @iss_id

	select top 1
		@last_by = printed_by,
		@last_date = printed_date
	from POS_ReceiptPrints
	where iss_id = @iss_id
	order by print_no desc

	-- fully paid before tracking started: its receipt was printed back then
	select @last_paid = max(created_date) from Payments where iss_id = @iss_id
	if @prints = 0 and @last_paid < @tracking_start
		set @legacy = 1

	if isnull(@Session_username, '') = ''
		set @result = 'Your session has expired. Please log in again.'
	else if @found = 0
		set @result = 'Transaction not found.'
	else if @is_void = 1 or @status = 'CANCELLED'
		set @result = 'This transaction is voided/cancelled. A receipt cannot be printed.'
	else if @status <> 'DELIVERED' or @owing > 0
		set @result = 'A receipt can only be printed once the transaction is fully paid.'
	else if @can_reprint = 0 and @prints > 0
		set @result = 'The receipt was already printed on ' + format(@last_date, 'MM/dd/yyyy hh:mm tt')
			+ ' by ' + isnull(@last_by, '') + '. Only the Owner or General Admin can reprint it.'
	else if @can_reprint = 0 and @legacy = 1
		set @result = 'This sale was completed before receipt printing was tracked, so its receipt counts as already printed. Only the Owner or General Admin can reprint it.'

	if @result = 'ok' and @commit = 1
		begin
			set @print_no = @prints + 1

			insert POS_ReceiptPrints (iss_id, print_no, printed_by, printed_by_username, printed_by_group, printed_date)
			values (@iss_id, @print_no, @Session_fullname, @Session_username, @group, @now)
		end

commit tran

select
	@result as result,
	case when @print_no > 0 then @print_no else @prints + 1 end as print_no,
	case when @prints > 0 or @legacy = 1 then 1 else 0 end as is_reprint,
	@can_reprint as can_reprint,
	@prints as prints_before,
	isnull(@last_by, '') as last_printed_by,
	isnull(format(@last_date, 'MM/dd/yyyy hh:mm tt'), '') as last_printed_on,
	format(@now, 'MM/dd/yyyy hh:mm tt') as printed_on
GO

/* ---------- 7. Inv_Issuance_List ---------- */

ALTER PROCEDURE [dbo].[Inv_Issuance_List]

@page_rows_max int = 0,
@page_num int = 0,
@dateFrom datetime = '',
@dateEnd datetime = '',
@pSearchKey nvarchar(max) = '',
@Session_username nvarchar(max),
@pFilter nvarchar(20) = ''		-- 'VOID' = voided sales only

AS

if @page_rows_max = 0
	begin
		set @page_rows_max = 50
	end

-- Voided sales only, newest void first
if @pFilter = 'VOID'
	begin
		if @pSearchKey <> ''
			begin
				set @page_num = 1
				set @page_rows_max = 100
			end

		SELECT
			t.id,
			t.status [Status],
			t.company [BU],
			t.so_no [SO #],
			t.so_date [SO Date],
			t.customer [Customer],
			t.net_sales [Net Sales],
			t.paid_amount [Paid Before Void],
			t.created_by [Cashier],
			t.voided_by [Voided By],
			t.voided_on [Voided On],
			t.receipt_prints [Receipts Printed]
		FROM (
			SELECT
				ROW_NUMBER() OVER (ORDER BY v.voided_date DESC, iss.id DESC) AS row_number,
				iss.id,
				'<label style="color: white; background-color: #b71c1c; padding: 0 6px;"><b>VOID</b></label>' AS status,
				iss.company,
				iss.so_no,
				CONVERT(VARCHAR, iss.so_date, 101) AS so_date,
				client.name AS customer,
				FORMAT(iss.net_sales, 'N2') AS net_sales,
				ISNULL(FORMAT(v.paid_amount, 'N2'), '') AS paid_amount,
				iss.created_by,
				ISNULL(v.voided_by, '') AS voided_by,
				CASE
					WHEN v.is_backfilled = 1 THEN CONVERT(VARCHAR, v.voided_date, 101)
					ELSE FORMAT(v.voided_date, 'MM/dd/yyyy hh:mm tt')
				END AS voided_on,
				(SELECT COUNT(*) FROM POS_ReceiptPrints rp WHERE rp.iss_id = iss.id) AS receipt_prints
			FROM Issuance_Voids v
				INNER JOIN Issuances iss ON iss.id = v.iss_id
				LEFT OUTER JOIN Customers client ON client.code = iss.customer
				LEFT OUTER JOIN sys_company_access S ON S.company = iss.company AND S.list_mode = 1
			WHERE
				iss.so_no IS NOT NULL
				AND S.sys_user = @Session_username
				AND (
					@pSearchKey = ''
					OR iss.so_no LIKE '%' + @pSearchKey + '%'
					OR iss.invoice_no LIKE '%' + @pSearchKey + '%'
					OR client.name LIKE '%' + @pSearchKey + '%'
					OR iss.created_by LIKE '%' + @pSearchKey + '%'
					OR v.voided_by LIKE '%' + @pSearchKey + '%'
				)
		) AS t
		WHERE
			t.row_number > (@page_num - 1) * @page_rows_max
		ORDER BY
			t.row_number
		OFFSET 0 ROWS
		FETCH NEXT @page_rows_max ROWS ONLY;

		RETURN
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
                    WHEN v.iss_id IS NOT NULL THEN '<label style="color: white; background-color: #b71c1c; padding: 0 6px;"><b>VOID</b></label>'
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
                LEFT OUTER JOIN Issuance_Voids v ON v.iss_id = iss.id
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
				when v.iss_id is not null then '<label style="color: white; background-color: #b71c1c; padding: 0 6px;"><b>VOID</b></label>'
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
			left outer join Issuance_Voids v on v.iss_id = iss.id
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
						or (v.iss_id is not null and 'VOID' like '%' + @pSearchKey + '%')
					)
			)
		order by
			iss.id desc
	end
GO

/* ---------- 8. Inv_IssuancePageCount_Get ---------- */

ALTER PROCEDURE [dbo].[Inv_IssuancePageCount_Get]
@page_rows_max int = 0,
@dateFrom datetime = '',
@dateEnd datetime = '',
@Session_username nvarchar(max),
@pFilter nvarchar(20) = ''		-- 'VOID' = voided sales only

AS

if @page_rows_max = 0
	begin
		set @page_rows_max = 50
	end


begin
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
			and (@pFilter <> 'VOID' or exists (select 1 from Issuance_Voids v where v.iss_id = iss.id))
	) as total

end
GO

SET NOEXEC OFF;
GO
