/* ==================================================================
   POS: deduct stock for items scanned when the system shows none left
   Written 2026-12-15.  Forward-only, safe to re-run.  Changes one
   procedure (Inv_POSDtl_Save); changes and deletes no existing data.
   No app deploy needed, works with the current app code.
   Rollback: db/rollback_pos_deduct_out_of_stock_scans.sql
   ------------------------------------------------------------------
   WHY
     A barcode scan links the sale line to a stock batch (ItemDTL) that
     still has a balance. With none left, the line was saved with
     itemdtl_id = null. Payment deducted Inventories.soh, but the stock
     re-sync that runs whenever the POS list opens (Inv_POSBox_Get)
     counts only linked lines, so the deduction was undone. On
     2026-12-15 this was 42% of the lines sold that day.

   WHAT THIS DOES
     With no batch left, link the line to the newest RECEIVED batch of
     that item in that warehouse. The batch goes below zero, as already
     happens when a batch is sold past its quantity. Selling is never
     blocked. An item never received in that warehouse stays unlinked.

   WHAT THIS DOES NOT DO
     Lines already saved without a link are left as they are. The stock
     figures are still wrong until a physical count is encoded.
   ================================================================== */

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE [dbo].[Inv_POSDtl_Save]
@FormAction nvarchar(10), 
@id int = 0,
@warehouse nvarchar(max) = '', -- This will now be dynamically set
@iss_id int = 0,
@dr_code nvarchar(max) = '',
@rm_code nvarchar(max) = '',
@barcode nvarchar(max) = '',
@qty numeric(12,2) = 0,
@srp numeric(12,2) = 0,
@discount numeric(12,2) = 0,
@sales_person nvarchar(max) = '',	
@Session_fullname nvarchar(max) = '',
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

declare
	@min_row int = 1,
	@max_row int,
	@landed_cost numeric(12,2),	
	@prod_code nvarchar(max),
	@serial nvarchar(max),
	@expiry_date smalldatetime,
	@pr_code nvarchar(max),
	@item_srp numeric(12,2),
	@item_landed_cost numeric(12,2),
	@item_code nvarchar(max),

	@item_serial nvarchar(max),
	@item_expiry smalldatetime,
	@item_pr_code nvarchar(max),
	@item_itemdtl_id int,
	@issuance_company nvarchar(max); -- Declare variable to hold company from Issuances

set @newID = @id

-- Step 1: Get the company from the Issuances table using @iss_id
SELECT @issuance_company = company
FROM Issuances
WHERE id = @iss_id;

-- Step 2: Get the warehouse code from the Warehouse table using the company
-- Assuming a Warehouse table exists with 'company' and 'code' columns
IF @issuance_company IS NOT NULL
BEGIN
    SELECT top 1 
		@warehouse = code
    FROM Warehouse
    WHERE company = @issuance_company
	order by id;
END
-- If no warehouse found for the company, or @iss_id was invalid, @warehouse might remain NULL or original value.
-- The original 'if @warehouse = '' begin set @warehouse = null end' logic handles empty string,
-- but if it's truly meant to be derived, you might want to handle cases where no warehouse is found more explicitly.

-- Original logic: if @warehouse is passed as empty string, set to null.
-- This might be redundant now if @warehouse is always derived, but kept for safety.

if @warehouse = ''
	begin
		set @warehouse = null
	end

if @barcode <> ''
	begin

		select
			@item_srp =  u.srp,
			@item_landed_cost = u.landed_cost,
			@prod_code = u.code
		from Items u
		where
			u.barcode = @barcode

		select top 1
			@item_serial = ud.serial,
			@item_expiry = ud.expiry_date,
			@item_pr_code = ud.pr_code,
			@item_itemdtl_id = ud.id
		from ItemDTL ud
		where 
			ud.code = @prod_code 
			and ud.balance > 0
			and ud.warehouse = @warehouse
		order by id

		-- Every batch is used up according to the system, but the item is at
		-- the counter. Link the sale to the newest batch so it is still
		-- deducted. Left without a link (itemdtl_id null), the sale was
		-- ignored by the stock re-sync in Inv_POSBox_Get.
		if @item_itemdtl_id is null
			begin
				select top 1
					@item_serial = ud.serial,
					@item_expiry = ud.expiry_date,
					@item_pr_code = ud.pr_code,
					@item_itemdtl_id = ud.id
				from ItemDTL ud
				where
					ud.code = @prod_code
					and ud.warehouse = @warehouse
					and ud.pr_status = 'RECEIVED'
				order by ud.id desc
			end
	end
else
	begin

		select	
			@prod_code = ud.code,
			@serial = ud.serial,
			@expiry_date = ud.expiry_date,
			@pr_code = ud.pr_code
		from ItemDTL ud
		where
			ud.id = @rm_code

		select
			@landed_cost = u.landed_cost
		from Items u
		where
			u.code = @prod_code

		select top 1
			@item_serial = ud.serial,
			@item_expiry = ud.expiry_date,
			@item_pr_code = ud.pr_code
			--@item_itemdtl_id = ud.id
		from ItemDTL ud
		where ud.code = @prod_code
		order by id
	end

if @FormAction= 'Add'
	begin

		insert DR_Items
		(
			iss_id,
			warehouse,
			dr_code,
			rm_code,								
			qty,
			cost,
			discount,			
			net_cost,			
			unit_cost,
			cost_of_goods,	
			serial,
			expiry_date,
			pr_code,
			itemdtl_id,
			sales_person,
			created_by,
			created_date
		)
	values
		(
			@iss_id,
			@warehouse,
			@dr_code,
			@prod_code,												
			@qty,	
			case
				when @barcode <> '' then @item_srp
				else @srp
			end,
			@discount,		
			case
				when @barcode <> '' then (@item_srp*@qty)-(@item_srp*@qty*(@discount / 100))
				else (@srp*@qty)-(@srp*@qty*(@discount / 100))
			end,	
			case
				when @barcode <> '' then @item_landed_cost
				else @landed_cost
			end,
			case
				when @barcode <> '' then (@item_landed_cost*@qty)-(@item_landed_cost*@qty*(@discount / 100))
				else (@landed_cost*@qty)-(@landed_cost*@qty*(@discount / 100))
			end,			
			@item_serial,
			@item_expiry,
			@item_pr_code,
			case when @barcode <> '' then @item_itemdtl_id else @rm_code end, -- @rm_code
			@Session_fullname,
			@Session_fullname,
			dateadd(hour,(8),getutcdate())
		)

		--/* Get the values to be updated and assign to #TempTable */
		--	SELECT 
		--		ROW_NUMBER() OVER(ORDER BY name ASC) AS Row, 
		--		u.name,
		--		u.code
		--	INTO #TempTable
		--	from Items u
		--	where
		--		u.client_code = @prod_code

		--	set @max_row = (
		--		select
		--			count(*)
		--		from Items u
		--		where
		--			u.client_code = @prod_code
		--	)

		--	WHILE @min_row <= @max_row
		--		BEGIN
		--			declare
		--				@item_code nvarchar(max)

		--			select
		--				@item_code = #TempTable.code
		--			from #TempTable
		--			where
		--				row = @min_row

		--			insert DR_Items
		--			(
		--				iss_id,
		--				warehouse,
		--				dr_code,
		--				rm_code,								
		--				qty,
		--				cost,
		--				discount,		
		--				net_cost,
		--				created_by,
		--				created_date
		--			)
		--		values
		--			(
		--				@iss_id,
		--				@warehouse,
		--				@dr_code,
		--				@item_code,												
		--				@qty,	
		--				0,
		--				@discount,						
		--				0,
		--				@Session_fullname,
		--				dateadd(hour,(8),getutcdate())
		--			)
		
		--			SET @min_row = @min_row + 1	
					
		--		END
		
		--		drop table #TempTable

		--		set @newID = @@identity	
		
		update Issuances
		set
			total_item = (select count(*) from DR_Items drrm where drrm.iss_id = @iss_id),
			total_qty = (select isnull(sum(drrm.qty),0) from DR_Items drrm where drrm.iss_id = @iss_id),
			total_cost = (select isnull(sum(drrm.cost_of_goods),0) from DR_Items drrm where drrm.iss_id = @iss_id),
			net_amount = (select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id),
			vatable_sales = (select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) / 1.12,
			vat = ((select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) / 1.12) * 0.12,
			net_sales = (select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) - ((select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) * discount / 100),
			owing = (select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) - ((select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) * discount / 100)
		where
			id = @iss_id

	end 

else if @FormAction= 'Edit'
	begin 	
		update DR_Items
		set	
			iss_id = @iss_id,
			warehouse = @warehouse,
			dr_code = @dr_code,
			rm_code = @prod_code,						
			qty = @qty,			
			cost = @srp,
			discount = @discount,			
			net_cost = (@srp*@qty)-(@srp*@qty*(@discount / 100)) ,			
			unit_cost = @landed_cost,
			cost_of_goods = (@landed_cost*@qty)-(@landed_cost*@qty*(@discount / 100)) ,			
			serial = @serial, -- serial
			expiry_date = convert(varchar, @expiry_date, 101),
			pr_code = @pr_code,
			sales_person = @Session_fullname,
			modified_by = @Session_fullname,
			modified_date = dateadd(hour,(8),getutcdate())
		where id = @id

		update Issuances
		set
			total_item = (select count(*) from DR_Items drrm where drrm.iss_id = @iss_id),
			total_qty = (select isnull(sum(drrm.qty),0) from DR_Items drrm where drrm.iss_id = @iss_id),
			total_cost = (select isnull(sum(drrm.cost_of_goods),0) from DR_Items drrm where drrm.iss_id = @iss_id),
			net_amount = isnull((select sum(drrm.net_cost) from DR_Items drrm where drrm.iss_id = @iss_id),0),
			vatable_sales = isnull((select sum(drrm.net_cost) from DR_Items drrm where drrm.iss_id = @iss_id) / 1.12,0),
			vat = isnull(((select sum(drrm.net_cost) from DR_Items drrm where drrm.iss_id = @iss_id) / 1.12) * 0.12,0),
			net_sales = isnull((select sum(drrm.net_cost) from DR_Items drrm where drrm.iss_id = @iss_id) - ((select sum(drrm.net_cost) from DR_Items drrm where drrm.iss_id = @iss_id) * discount / 100),0),
			owing = isnull((select sum(drrm.net_cost) from DR_Items drrm where drrm.iss_id = @iss_id) - ((select sum(drrm.net_cost) from DR_Items drrm where drrm.iss_id = @iss_id) * discount / 100),0)
		where
			id = @iss_id
	end 

else if @FormAction= 'Delete'
	begin 
		delete from DR_Items
		where id = @id

		update Issuances
		set
			total_item = (select count(*) from DR_Items drrm where drrm.iss_id = @iss_id),
			total_qty = (select isnull(sum(drrm.qty),0) from DR_Items drrm where drrm.iss_id = @iss_id),
			total_cost = (select isnull(sum(drrm.cost_of_goods),0) from DR_Items drrm where drrm.iss_id = @iss_id),
			net_amount = (select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id),
			vatable_sales = (select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) / 1.12,
			vat = ((select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) / 1.12) * 0.12,
			net_sales = (select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) - ((select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) * discount / 100),
			owing = (select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) - ((select isnull(sum(drrm.net_cost),0) from DR_Items drrm where drrm.iss_id = @iss_id) * discount / 100)
		where
			id = @iss_id
	end
GO
