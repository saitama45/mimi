/* ==================================================================
   POS  --  "New" sale (F2)  --  speed, and no more empty duplicates
   Written 2026-12-30.  Safe to re-run.  Every sale gets the same SO #
   and DR code it would have got before; only the way the database
   finds them changes.
   Rollback: db/rollback_pos_new_sale.sql

   RUN IT OUTSIDE STORE HOURS, and BEFORE pushing the app change that
   comes with it. Production is SQL Server Web Edition, which cannot
   build an index online: while each index below is being built (a few
   seconds each, Issuances has 189,000 rows), saving a sale waits.
   ------------------------------------------------------------------
   SYMPTOMS
     1. Pressing New (F2) in POS takes about a second before the new
        sale opens, and any header change (customer, SI #, discount)
        is just as slow.
     2. Every second sale is an empty "ON PROCESS" sale. A cashier who
        presses New again while the first press is still loading gets
        two sales: the first one stays empty for good.
     3. Two tills pressing New at the same moment get the same SO #.

   MEASURED ON PRODUCTION (read-only, 2026-12-30)
     Inv_Issuance_Save works out the next SO # and DR code with five
     full scans of Issuances (188,915 rows), for EVERY action, even
     'Edit', 'Update' and 'Delete', which do not use the SO #:
       last SO #       2 scans   ORDER BY so_no DESC, no index on so_no
       last DR code    3 scans   YEAR(dr_date) = ... AND MONTH(dr_date)
                                 = ..., which no index can serve
     Timed: 0.2 - 0.3 s for the SO #, 0.5 - 1.0 s for the DR code.
     From 2026-12-13 to 2026-12-30 there were 5,433 empty ON PROCESS
     sales; 4,922 were created in the same minute as the next sale,
     none has a payment and none was ever edited.
     60 SO numbers are on two sales each, all DELIVERED, mostly rung up
     by two different cashiers in the same minute (2025-01-06 to
     2026-04-04): both read the same "last SO #" before either saved.

   FIX
     1. Two narrow indexes on Issuances: so_no, and dr_date with the
        three columns the DR code needs.
     2. Inv_Issuance_Save: each number is computed only for the action
        that uses it, with one seek for the SO # and one read of the
        month's rows for the DR code; for 'Add', numbering and insert
        run under a lock (sp_getapplock), so two tills can no longer
        get the same SO #; @newID now uses SCOPE_IDENTITY().
        Everything else in the procedure is unchanged.
     3. New procedure Inv_POSBlankSale_Get, used by the POS pages to
        open the sale their last New created when it is still blank,
        instead of creating another one.

   The app (inv_pos_dtl, inv_pos_list) also stops opening "the newest
   sale in the database" after New: it opens the sale it created. With
   two tills saving at the same moment, a cashier could land on the
   other till's sale.
   ================================================================== */


/* ---------- 1. Indexes -------------------------------------------- */

/* The last SO #. All 188,897 so_no values are 'SO' + 7 digits, so text
   order is number order and TOP 1 ... ORDER BY so_no DESC is one seek. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_Issuances_so_no'
                 AND object_id = OBJECT_ID('dbo.Issuances'))
    CREATE NONCLUSTERED INDEX IX_Issuances_so_no
        ON dbo.Issuances (so_no);
GO

/* This month's DR codes: dr_date as a range, plus the columns the DR
   code filter and MAX read. dr_code and dest_st are nvarchar(500), so
   they are INCLUDEd rather than keyed. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_Issuances_dr_date'
                 AND object_id = OBJECT_ID('dbo.Issuances'))
    CREATE NONCLUSTERED INDEX IX_Issuances_dr_date
        ON dbo.Issuances (dr_date)
        INCLUDE (dr_code, so_no, dest_st);
GO


/* ---------- 2. Inv_Issuance_Save ------------------------------------ */

ALTER PROCEDURE [dbo].[Inv_Issuance_Save]
@FormAction nvarchar(max), 
@id int = 0,
@delivery_date smalldatetime = '1/1/1999',
@delivery_cost numeric(12,2) = 0,
@invoice_no nvarchar(max) = null,
@si_date smalldatetime = '1/1/1999',
@customer nvarchar(max) = null,
@discount numeric(12,2) = 0,
@terms tinyint = 0,
@isVatExclusive bit = 0,
@isNonVat bit = 0,
@note nvarchar(max),
@trans_type nvarchar(max) = '',
@trans_no nvarchar(max) = '',
@Session_fullname nvarchar(max),
@newID int OUTPUT

AS

/*
	declare @p10 int
	set @p10=10117
	exec Ref_UOM_Save 
		@FormAction=N'Edit',
		@id=N'10117',
		@name=N'AP-178',
		@Session_fullname=N'generm',
		@newID=@p10 output
	select @p10
*/

set @newID = @id 

if @delivery_date = '1/1/1999'
	begin
		set @delivery_date = null
	end

if @si_date = '1/1/1999'
	begin
		set @si_date = dateadd(hour,(8),getutcdate())
	end

declare	
	@code nvarchar(max),
	@so_no nvarchar(max),
	@company nvarchar(max),
	@order_no nvarchar(max),
	@sys_user nvarchar(max)

select
	@sys_user = su.uid
from sys_user su
where
	su.fullname = @Session_fullname

select
	@order_no = iss.order_no
from Issuances iss
where
	iss.id = @id

if @customer = '' or @customer is null
	begin
		select
			@company = sca.company
		from sys_company_access sca
		where	
			sca.sys_user = @sys_user
			and sca.is_default = 1
	end
else
	begin
		if @customer = 'Walk_in'
			begin
				select
					@company = sca.company
				from sys_company_access sca
				where	
					sca.sys_user = @sys_user
					and sca.is_default = 1
			end
		else
			begin
				select top 1
					@company = c.company
				from Customers c
				where
					c.code = @customer
			end		
	end

/* Numbering. Rewritten 2026-12-30 (db/pos_new_sale.sql); the numbers
   come out exactly as before, they are only found faster:
   - each number is computed only for the action that uses it: the
     SO # only for 'Add', the DR code only for 'Add' and 'Edit'
     (it used to be computed for every action, including 'Update'
     and 'Delete', and then thrown away);
   - the last SO # is one seek on IX_Issuances_so_no instead of
     two full scans of Issuances;
   - the month filter is a date range instead of
     YEAR(dr_date) = ... AND MONTH(dr_date) = ..., so it reads only
     this month's rows from IX_Issuances_dr_date, and it runs once
     instead of three times. The old
     "IF month <> ... and year <> ... reset to 1001" branch could
     never be true (the rows are already filtered to that month), so
     it is gone. */
if @FormAction = 'Add'
	begin
		/* One new sale at a time, from here to the insert. Two tills
		   pressing New at the same moment both read the same last SO #
		   and both saved it: 60 SO numbers on production belong to two
		   sales each (2025-01-06 to 2026-04-04). The lock is held for a
		   few ms; the COMMIT after the insert releases it, and so does
		   the rollback XACT_ABORT makes on any error (so a failed Add
		   now saves nothing, where it could leave half a sale before).
		   If the lock cannot be had within 10 s, the sale is still
		   saved, numbered as before. */
		SET XACT_ABORT ON
		begin transaction
		exec sp_getapplock
			@Resource = 'Inv_Issuance_Save numbering',
			@LockMode = 'Exclusive',
			@LockOwner = 'Transaction',
			@LockTimeout = 10000

		declare @last_so int

		SELECT TOP 1
			@last_so = CAST(RIGHT(so_no, 7) AS INT)
		FROM dbo.Issuances
		where
			so_no is not null
		ORDER BY so_no DESC

		if @last_so is null
			begin
				set @so_no = 'SO' + convert(varchar,((SELECT ISNULL(max(id),1000000) from Issuances where so_no is not null) + 1))
			end
		else
			begin
				set @so_no = 'SO' + RIGHT('1000000' + CAST(@last_so + 1 AS VARCHAR(7)), 7)
			end
	end

if @FormAction in ('Add', 'Edit')
	begin
		declare
			@month_start smalldatetime = DATEADD(month, DATEDIFF(month, 0, @si_date), 0),
			@month_rows int,
			@last_no int
		declare
			@next_month smalldatetime = DATEADD(month, 1, @month_start)

		SELECT
			@month_rows = COUNT(*),
			@last_no = MAX(TRY_CAST(SUBSTRING(dr_code, CHARINDEX('-', dr_code) + 1, LEN(dr_code)) AS INT))
		FROM dbo.Issuances
		WHERE
			(so_no IS NOT NULL OR dest_st IS NOT NULL)
			AND dr_date >= @month_start
			AND dr_date < @next_month

		IF @month_rows = 0 OR @last_no IS NULL
			BEGIN
				-- First of the month, start from 1001
				set @code = FORMAT(@si_date, 'MMyyyy') + '-1001'
			END
		ELSE
			BEGIN
				-- Increment the number for the month
				SET @code = FORMAT(@si_date, 'MMyyyy') + '-' + CAST(@last_no + 1 AS VARCHAR)
			END
	end


if @FormAction= 'Add'
	begin

		if @customer = 'Walk_in' and not exists (			
			select
				cus.code
			from Customers cus
			where
				cus.code = 'Walk-in (' + @company +')'
				and cus.company = @company
		)
			begin				
				
				insert Customers
				(
					status,
					company,
					name,
					code,
					client_code,
					branch,
					tin_no,
					contact,
					contact_no,
					email,
					address,
					delivery_address,
					city,
					region,
					industry,
					customer_group,
					terms,
					discount,
					client_since,
					pricing,
					created_by,
					created_date
				)
				values
				(
					'ACTIVE',
					@company,
					'Walk-in (' + @company +')',
					'Walk-in (' + @company +')',
					null,
					null,
					null,
					null,
					null,
					null,
					null,
					null,
					null,
					null,
					null,
					null,
					0,
					0,
					null,
					'SRP',
					@Session_fullname,
					dateadd(hour,(8),getutcdate())
				)				
				
				set @customer = 'Walk-in (' + @company +')'
			end	
		else
			begin
				if @customer = 'Walk_in'
					begin
						set @customer = 'Walk-in (' + @company +')'
					end
				else
					begin
						set @customer = @customer
					end				
			end

		insert Issuances
			(
				status,
				company,
				so_no,
				so_date,
				invoice_no,
				si_date,
				dr_code,		
				dr_date,
				customer,
				discount,
				terms,	
				isVatExclusive,
				isNonVat,
				note,
				trans_type,
				trans_no,
				created_by,
				created_date				
			)
		values
			(
				'ON PROCESS',
				@company,
				@so_no,
				convert(varchar, dateadd(hour,(8),getutcdate()),101),
				@invoice_no,
				convert(varchar, @si_date, 101),
				@code,							
				convert(varchar, @si_date, 101),
				@customer,
				@discount,
				@terms,	
				@isVatExclusive,
				@isNonVat,
				@note,
				@trans_type,
				@trans_no,
				@Session_fullname,
				dateadd(hour,(8),getutcdate())
			)
		-- SCOPE_IDENTITY: the id of THIS insert. @@identity would return
		-- the id of any row a trigger inserted (none today).
		set @newID = SCOPE_IDENTITY()

		-- releases the numbering lock taken above
		commit transaction
	end 

else if @FormAction= 'Edit'
	begin 			
		update Issuances
		set 		
			company = @company,
			so_date = convert(varchar, dateadd(hour,(8),getutcdate()),101),
			invoice_no = @invoice_no,
			si_date = convert(varchar, @si_date, 101),
			dr_code = case 
							when month(@si_date) = month(si_date) and year(@si_date) = year(si_date) then dr_code
							else @code
						end,
			dr_date = convert(varchar, @si_date, 101),
			customer = @customer,	
			discount = @discount,			
			terms = @terms,
			note = @note,
			net_sales = case
							when @isVatExclusive = 0 then net_amount - (net_amount * (@discount / 100))							
							else (net_amount - (net_amount * (@discount / 100))) * 0.12 + net_amount - (net_amount * (@discount / 100))
						end,
			vatable_sales = (
							case
								when @isVatExclusive = 0 then net_amount - (net_amount * (@discount / 100))
								when @isNonVat = 0 then 0
								else (net_amount - (net_amount * (@discount / 100))) * 0.12 + net_amount - (net_amount * (@discount / 100))
							end
							) / 1.12,
			vat = ((
					case
						when @isVatExclusive = 0 then net_amount - (net_amount * (@discount / 100))
						when @isNonVat = 0 then 0
						else (net_amount - (net_amount * (@discount / 100))) * 0.12 + net_amount - (net_amount * (@discount / 100))
					end			
			) / 1.12) * 0.12,
			isVatExclusive = @isVatExclusive,
			isNonVat = @isNonVat,
			trans_type = @trans_type,
			trans_no = @trans_no,
			modified_by = @Session_fullname,
			modified_date = dateadd(hour,(8),getutcdate())
		where id = @id
	end 

else if @FormAction= 'Delete'
	begin 
		delete from Issuances
		where id = @id
	end

else if @FormAction = 'Update'
	begin
		update Issuances
		set
			delivery_date = convert(varchar, @delivery_date, 101),
			delivery_cost = @delivery_cost,
			status = 'DELIVERED'
		where
			id = @id

		update ItemsShipping
		set
			status = 'DELIVERED',
			delivered_date = @delivery_date
		where order_no = @order_no
	end
GO


/* ---------- 3. Inv_POSBlankSale_Get -------------------------------- */

/* Called by POS "New" (F2) in inv_pos_dtl and "New Record" in
   inv_pos_list, through This_Class.POS_BlankNewSale.

   The app remembers, per browser session, the sale its last New
   created. A second New from the same browser runs only after the
   first has finished (ASP.NET runs one session's requests one at a
   time), so it always sees that sale. Before creating another sale it
   asks this procedure whether that one is still blank, and if so
   opens it again.

   Returns the id when the sale is blank, no row otherwise. Blank means
   all of:
     - still ON PROCESS, created by this user, dated today (PH time);
     - header never saved (any header save -- customer, SI #, date,
       discount, note -- sets modified_date);
     - no lines, no payment, no void, no receipt print. */
CREATE OR ALTER PROCEDURE [dbo].[Inv_POSBlankSale_Get]
@id int,
@Session_fullname nvarchar(max)

AS

SET NOCOUNT ON;

DECLARE @today    smalldatetime = CAST(CAST(DATEADD(hour, 8, GETUTCDATE()) AS date) AS smalldatetime);
DECLARE @tomorrow smalldatetime = DATEADD(day, 1, @today);

SELECT iss.id
FROM dbo.Issuances iss
WHERE
	iss.id = @id
	AND iss.status = 'ON PROCESS'
	AND iss.created_by = @Session_fullname
	AND iss.modified_date IS NULL
	AND iss.si_date >= @today
	AND iss.si_date < @tomorrow
	AND NOT EXISTS (SELECT 1 FROM dbo.DR_Items d WHERE d.iss_id = iss.id)
	AND NOT EXISTS (SELECT 1 FROM dbo.Payments p WHERE p.iss_id = iss.id)
	AND NOT EXISTS (SELECT 1 FROM dbo.Issuance_Voids v WHERE v.iss_id = iss.id)
	AND NOT EXISTS (SELECT 1 FROM dbo.POS_ReceiptPrints r WHERE r.iss_id = iss.id);
GO
