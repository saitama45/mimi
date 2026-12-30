/* ==================================================================
   Rollback for db/pos_new_sale.sql
   Restores Inv_Issuance_Save exactly as it was on production on
   2026-12-30, and removes the two indexes and the procedure that
   script added. Run outside store hours, like the forward script.

   The POS pages keep working without Inv_POSBlankSale_Get: they just
   create a new sale on every press of New again, as before.
   ================================================================== */

DROP PROCEDURE IF EXISTS [dbo].[Inv_POSBlankSale_Get];
GO

IF EXISTS (SELECT 1 FROM sys.indexes
           WHERE name = 'IX_Issuances_dr_date'
             AND object_id = OBJECT_ID('dbo.Issuances'))
    DROP INDEX IX_Issuances_dr_date ON dbo.Issuances;
GO

IF EXISTS (SELECT 1 FROM sys.indexes
           WHERE name = 'IX_Issuances_so_no'
             AND object_id = OBJECT_ID('dbo.Issuances'))
    DROP INDEX IX_Issuances_so_no ON dbo.Issuances;
GO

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

if not exists (
	SELECT 
		'SO' + RIGHT('1000000' + CAST(t.so_no + 1 AS VARCHAR(7)), 7)
	FROM (
		SELECT TOP 1 
			so_no = CAST(RIGHT(so_no, 7) AS INT)
		FROM dbo.Issuances
		where
			so_no is not null
			--and customer is not null
			--and company = @company
		ORDER BY so_no DESC
	) t
)
	begin

		set @so_no = 'SO' + convert(varchar,((SELECT ISNULL(max(id),1000000) from Issuances where so_no is not null) + 1))

	end
else
	begin
		set @so_no = (
						SELECT 
							'SO' + RIGHT('1000000' + CAST(t.so_no + 1 AS VARCHAR(7)), 7)
						FROM (
							SELECT TOP 1 
								so_no = CAST(RIGHT(so_no, 7) AS INT)
							FROM dbo.Issuances
							where
								so_no is not null
								--and customer is not null
								--and company = @company
							ORDER BY so_no DESC
						) t
					)
	end

if not exists (
	SELECT 
		FORMAT(@si_date, 'MMyyyy') + '-' + RIGHT('100' + CAST(t.dr_code + 1 AS VARCHAR(5)), 5)
	FROM (
		SELECT TOP 1 
			dr_code = CAST(RIGHT(dr_code, 4) AS INT)
		FROM dbo.Issuances
		where
			(so_no is not null or dest_st is not null)
			and YEAR(dr_date) = YEAR(@si_date)
			and MONTH(dr_date) = MONTH(@si_date)
		ORDER BY CAST(RIGHT(dr_code, 4) AS INT) DESC
	) t
)
	begin

		set @code = FORMAT(@si_date, 'MMyyyy') + '-1001'

	end
else
	begin
		DECLARE 
			@last_date smalldatetime

		SELECT TOP 1 
			@last_date = dr_date
		FROM dbo.Issuances
		WHERE 
			(so_no is not null or dest_st is not null)
			and YEAR(dr_date) = YEAR(@si_date)
			and MONTH(dr_date) = MONTH(@si_date)
		ORDER BY CAST(SUBSTRING(dr_code, CHARINDEX('-', dr_code) + 1, LEN(dr_code)) AS INT) DESC

		IF DATEPART(MONTH, @last_date) <> MONTH(@si_date) and DATEPART(YEAR, @last_date) <> YEAR(@si_date)
			BEGIN
				-- Reset the series to 1001
				set @code = FORMAT(@si_date, 'MMyyyy') + '-1001'
			END
		ELSE
			BEGIN
				-- Increment the series for existing month
				DECLARE @last_no INT
				SELECT TOP 1 
					@last_no = CAST(SUBSTRING(dr_code, CHARINDEX('-', dr_code) + 1, LEN(dr_code)) AS INT)
				FROM dbo.Issuances
				WHERE
					(so_no IS NOT NULL OR dest_st IS NOT NULL)
					AND YEAR(dr_date) = YEAR(@si_date)
					AND MONTH(dr_date) = MONTH(@si_date)
				ORDER BY CAST(SUBSTRING(dr_code, CHARINDEX('-', dr_code) + 1, LEN(dr_code)) AS INT) DESC

				IF @last_no IS NULL
				BEGIN
					-- First of current month, start from 1001
					set @code = FORMAT(@si_date, 'MMyyyy') + '-1001'
				END
				ELSE
				BEGIN
					-- Increment the number for current month
					SET @code = FORMAT(@si_date, 'MMyyyy') + '-' + CAST(@last_no + 1 AS VARCHAR)
				END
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
		set @newID = @@identity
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
