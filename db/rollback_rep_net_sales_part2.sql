/* Rollback for db/optimize_rep_net_sales_part2.sql
   Restores the five procedures to their definitions as captured
   2026-07-23, before the optimisation was applied.
   NOTE: these versions stall on CXSYNC_PORT at DOP 12 and do not
   complete -- this file exists only as a safety net. */


ALTER PROCEDURE [dbo].[Rep_Net_Sales_Product_Detail]
@company nvarchar(max) = '',
@customer nvarchar(max) = '',
@sales_person nvarchar(max) = '',
@item nvarchar(max) = '',
@brand nvarchar(max) = '',
@dateFrom smalldatetime,
@dateTo smalldatetime,
@Session_username nvarchar(max)

as
begin	
    SELECT 
        ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,		
        u.name + ' | ' + u.code + ' | ' + u.uom as client,
        '<a href="inv_dritems_list?&id=' + convert(varchar, iss.id) + '" target="_blank">' + iss.so_no + '</a>' as invoice_no,
        iss.si_date,
        dri.qty as qty,
        dri.net_cost as net_sales
    FROM Issuances iss
    LEFT OUTER JOIN DR_Items dri ON dri.iss_id = iss.id
    LEFT OUTER JOIN Items u ON u.code = dri.rm_code
    LEFT OUTER JOIN Customers c ON c.code = iss.customer
    LEFT OUTER JOIN sys_company_access S ON S.company = iss.company AND S.list_mode = 1
    WHERE
        iss.so_no IS NOT NULL
        AND (iss.status = 'POSTED' OR iss.status = 'DELIVERED')
        AND iss.si_date >= @dateFrom
        AND iss.si_date <= @dateTo		
        AND dri.net_cost > 0
        AND S.sys_user = @Session_username
        AND (@company = '' OR iss.company IN (SELECT val FROM dbo.F_TBL_VALS_FROM_STRING(@company)))
        AND (@item = '' OR u.code IN (SELECT val FROM dbo.F_TBL_VALS_FROM_STRING(@item)))
    ORDER BY
        dri.net_cost DESC;
end

GO



ALTER PROCEDURE [dbo].[Rep_Net_Sales_Product_Summary]
@company nvarchar(max) = '',
@customer nvarchar(max) = '',
@sales_person nvarchar(max) = '',
@item nvarchar(max) = '',
@brand nvarchar(max) = '',
@dateFrom smalldatetime,
@dateTo smalldatetime,
@Session_username nvarchar(max)

as

/*
	exec Rep_Categories	
	'BAKING NEEDS'

*/
begin	

if @item <> '' and @company <> ''
	begin
		select 
			ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,		
			u.name + ' | ' + u.code + ' | ' + u.uom as client,		
			sum(dri.qty) as qty,
			sum(dri.net_cost) as net_sales,
			sum(dri.cost_of_goods) as cogs,
			sum(dri.net_cost) - sum(dri.cost_of_goods) as profit
		from Issuances iss
			left outer join DR_Items dri on dri.iss_id = iss.id
			left outer join Items u on u.code = dri.rm_code
			left outer join Customers c on c.code = iss.customer
			left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
		where
			iss.so_no is not null
			and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
			and iss.si_date >= @dateFrom
			and iss.si_date <= @dateTo	
			and dri.net_cost > 0
			and S.sys_user = @Session_username
			and u.code in (select val from dbo.F_TBL_VALS_FROM_STRING(@item))
			and iss.company in (select val from dbo.F_TBL_VALS_FROM_STRING(@company))
		group by
			u.name,
			u.code,
			u.uom
		order by
			sum(dri.net_cost) desc
	end

else if @item <> ''
	begin
		select 
			ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,		
			u.name + ' | ' + u.code + ' | ' + u.uom as client,		
			sum(dri.qty) as qty,
			sum(dri.net_cost) as net_sales,
			sum(dri.cost_of_goods) as cogs,
			sum(dri.net_cost) - sum(dri.cost_of_goods) as profit
		from Issuances iss
			left outer join DR_Items dri on dri.iss_id = iss.id
			left outer join Items u on u.code = dri.rm_code
			left outer join Customers c on c.code = iss.customer
			left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
		where
			iss.so_no is not null
			and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
			and iss.si_date >= @dateFrom
			and iss.si_date <= @dateTo	
			and dri.net_cost > 0
			and S.sys_user = @Session_username
			and u.code in (select val from dbo.F_TBL_VALS_FROM_STRING(@item))		
		group by
			u.name,
			u.code,
			u.uom
		order by
			sum(dri.net_cost) desc

	end

else if @company <> ''
	begin
		select 
			ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,		
			u.name + ' | ' + u.code + ' | ' + u.uom as client,		
			sum(dri.qty) as qty,
			sum(dri.net_cost) as net_sales,
			sum(dri.cost_of_goods) as cogs,
			sum(dri.net_cost) - sum(dri.cost_of_goods) as profit
		from Issuances iss
			left outer join DR_Items dri on dri.iss_id = iss.id
			left outer join Items u on u.code = dri.rm_code
			left outer join Customers c on c.code = iss.customer
			left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
		where
			iss.so_no is not null
			and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
			and iss.si_date >= @dateFrom
			and iss.si_date <= @dateTo	
			and dri.net_cost > 0
			and S.sys_user = @Session_username
			and iss.company in (select val from dbo.F_TBL_VALS_FROM_STRING(@company))		
		group by
			u.name,
			u.code,
			u.uom
		order by
			sum(dri.net_cost) desc

	end
else
	begin
		select 
			ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,			
			u.name + ' | ' + u.code + ' | ' + u.uom as client,			
			sum(dri.qty) as qty,
			sum(dri.net_cost) as net_sales,
			sum(dri.cost_of_goods) as cogs,
			sum(dri.net_cost) - sum(dri.cost_of_goods) as profit
		from Issuances iss
			left outer join DR_Items dri on dri.iss_id = iss.id
			left outer join Items u on u.code = dri.rm_code
			left outer join Customers c on c.code = iss.customer	
			left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
		where
			iss.so_no is not null
			and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
			and iss.si_date >= @dateFrom
			and iss.si_date <= @dateTo	
			and dri.net_cost > 0
			and S.sys_user = @Session_username
		group by
			u.name,
			u.code,
			u.uom
		order by
			sum(dri.net_cost) desc
		
	end
end

GO



ALTER PROCEDURE [dbo].[Rep_Net_Sales_Brand_Detail]
@company nvarchar(max) = '',
@customer nvarchar(max) = '',
@sales_person nvarchar(max) = '',
@item nvarchar(max) = '',
@brand nvarchar(max) = '',
@dateFrom smalldatetime,
@dateTo smalldatetime,
@Session_username nvarchar(max)

as

/*
	exec Rep_Categories	
	'BAKING NEEDS'

*/
begin	

if @brand <> ''
	begin
		select 
		ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,		
		u.brand as client,
		'<a href="inv_dritems_list?&id=' + convert(varchar, iss.id) + '" target="_blank">' + iss.invoice_no + '</a>' as invoice_no,
		iss.si_date,
		dri.qty as qty,
		dri.net_cost as net_sales
	from Issuances iss
		left outer join DR_Items dri on dri.iss_id = iss.id
		left outer join Items u on u.code = dri.rm_code
		left outer join Customers c on c.code = iss.customer
		left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
	where
		iss.so_no is not null
		and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
		and iss.si_date >= @dateFrom
		and iss.si_date <= @dateTo	
		and dri.net_cost > 0
		and S.sys_user = @Session_username
		and u.brand in (select val from dbo.F_TBL_VALS_FROM_STRING(@brand))		
	
	order by
		dri.net_cost desc

	end
else
	begin
		select 
			ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,			
			u.brand as client,
			'<a href="inv_dritems_list?&id=' + convert(varchar, iss.id) + '" target="_blank">' + iss.invoice_no + '</a>' as invoice_no,
			iss.si_date,
			dri.qty as qty,
			dri.net_cost as net_sales
		from Issuances iss
			left outer join DR_Items dri on dri.iss_id = iss.id
			left outer join Items u on u.code = dri.rm_code
			left outer join Customers c on c.code = iss.customer	
			left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
		where
			iss.so_no is not null
			and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
			and iss.si_date >= @dateFrom
			and iss.si_date <= @dateTo	
			and dri.net_cost > 0
			and S.sys_user = @Session_username
		
		order by
			dri.net_cost desc
		
	end
end

GO


ALTER PROCEDURE [dbo].[Rep_Net_Sales_Brand_Summary]
@company nvarchar(max) = '',
@customer nvarchar(max) = '',
@sales_person nvarchar(max) = '',
@item nvarchar(max) = '',
@brand nvarchar(max) = '',
@dateFrom smalldatetime,
@dateTo smalldatetime,
@Session_username nvarchar(max)

as

/*
	exec Rep_Categories	
	'BAKING NEEDS'

*/
begin	

if @brand <> ''
	begin
		select 
		ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,		
		u.brand as client,		
		sum(dri.qty) as qty,
		sum(dri.net_cost) as net_sales,
		sum(dri.cost_of_goods) as cogs,
		sum(dri.net_cost) - sum(dri.cost_of_goods) as profit
	from Issuances iss
		left outer join DR_Items dri on dri.iss_id = iss.id
		left outer join Items u on u.code = dri.rm_code
		left outer join Customers c on c.code = iss.customer
		left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
	where
		iss.so_no is not null
		and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
		and iss.si_date >= @dateFrom
		and iss.si_date <= @dateTo	
		and S.sys_user = @Session_username
		and u.brand in (select val from dbo.F_TBL_VALS_FROM_STRING(@brand))		
	group by
		u.brand
	order by
		sum(dri.net_cost) desc

	end
else
	begin
		select 
			ROW_NUMBER() OVER(ORDER BY (SELECT NULL)) as id,			
			u.brand as client,			
			sum(dri.qty) as qty,
			sum(dri.net_cost) as net_sales,
			sum(dri.cost_of_goods) as cogs,
			sum(dri.net_cost) - sum(dri.cost_of_goods) as profit
		from Issuances iss
			left outer join DR_Items dri on dri.iss_id = iss.id
			left outer join Items u on u.code = dri.rm_code
			left outer join Customers c on c.code = iss.customer		
			left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
		where
			iss.so_no is not null
			and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
			and iss.si_date >= @dateFrom
			and iss.si_date <= @dateTo	
			and S.sys_user = @Session_username
		group by
			u.brand
		order by
			sum(dri.net_cost) desc
		
	end
end

GO



ALTER PROCEDURE [dbo].[Rep_Net_Sales_SalesPerson]
@company nvarchar(max) = '',
@customer nvarchar(max) = '',
@sales_person nvarchar(max) = '',
@item nvarchar(max) = '',
@brand nvarchar(max) = '',
@dateFrom smalldatetime,
@dateTo smalldatetime,
@Session_username nvarchar(max)

as

/*
	exec Rep_Categories	
	'BAKING NEEDS'

*/
begin	

if @customer <> '' and @sales_person <> ''
	begin
		-- Header
		select 
			2 as rownum,			
			c.name as customer,
			convert(varchar, ROW_NUMBER() OVER(ORDER BY c.name)) as id,
			dri.sales_person,
			'<a href="inv_dritems_list?&id=' + convert(varchar, iss.id) + '" target="_blank">' + c.name + '</a>' as client,
			convert(varchar,isnull(format(cast(dri.net_cost as numeric(12,2)),'N2'),0)) as net_sales,
			u.name as item,
			convert(varchar,iss.si_date,101) as si_date,				
			null hlight
		from DR_Items dri
			left outer join Issuances iss on iss.dr_code = dri.dr_code
			left outer join Customers c on c.code = iss.customer
			left outer join Items u on u.code = dri.rm_code
			left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
		where
			iss.so_no is not null
			and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
			and iss.si_date >= @dateFrom
			and iss.si_date <= @dateTo	
			and dri.net_cost > 0
			and S.sys_user = @Session_username
			and c.code in (select val from dbo.F_TBL_VALS_FROM_STRING(@customer))
			and dri.sales_person in (select val from dbo.F_TBL_VALS_FROM_STRING(@sales_person))

		order by
			c.name,
			rownum

	end

else if @customer <> ''
	begin
		-- Header
		select 
			2 as rownum,			
			c.name as customer,
			convert(varchar, ROW_NUMBER() OVER(ORDER BY c.name)) as id,
			dri.sales_person,
			'<a href="inv_dritems_list?&id=' + convert(varchar, iss.id) + '" target="_blank">' + c.name + '</a>' as client,
			convert(varchar,isnull(format(cast(dri.net_cost as numeric(12,2)),'N2'),0)) as net_sales,
			u.name as item,
			convert(varchar,iss.si_date,101) as si_date,				
			null hlight
		from DR_Items dri
			left outer join Issuances iss on iss.dr_code = dri.dr_code
			left outer join Customers c on c.code = iss.customer
			left outer join Items u on u.code = dri.rm_code
			left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
		where
			iss.so_no is not null
			and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
			and iss.si_date >= @dateFrom
			and iss.si_date <= @dateTo	
			and dri.net_cost > 0
			and S.sys_user = @Session_username
			and c.code in (select val from dbo.F_TBL_VALS_FROM_STRING(@customer))			

		order by
			c.name,
			rownum
	end

else if @sales_person <> ''
	begin
		-- Header
		select 
			2 as rownum,			
			c.name as customer,
			convert(varchar, ROW_NUMBER() OVER(ORDER BY c.name)) as id,
			dri.sales_person,
			'<a href="inv_dritems_list?&id=' + convert(varchar, iss.id) + '" target="_blank">' + c.name + '</a>' as client,
			convert(varchar,isnull(format(cast(dri.net_cost as numeric(12,2)),'N2'),0)) as net_sales,
			u.name as item,
			convert(varchar,iss.si_date,101) as si_date,				
			null hlight
		from DR_Items dri
			left outer join Issuances iss on iss.dr_code = dri.dr_code
			left outer join Customers c on c.code = iss.customer
			left outer join Items u on u.code = dri.rm_code
			left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
		where
			iss.so_no is not null
			and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
			and iss.si_date >= @dateFrom
			and iss.si_date <= @dateTo	
			and dri.net_cost > 0
			and S.sys_user = @Session_username			
			and dri.sales_person in (select val from dbo.F_TBL_VALS_FROM_STRING(@sales_person))

		order by
			c.name,
			rownum
	end
else
	begin
		-- Header
		select 
			1 as rownum,			
			c.name as customer,
			convert(varchar, ROW_NUMBER() OVER(ORDER BY c.name)) as id,
			dri.sales_person,
			'<a href="inv_dritems_list?&id=' + convert(varchar, iss.id) + '" target="_blank">' + c.name + '</a>' as client,
			convert(varchar,isnull(format(cast(dri.net_cost as numeric(12,2)),'N2'),0)) as net_sales,
			u.name as item,
			convert(varchar,iss.si_date,101) as si_date,			
			null hlight
		from DR_Items dri
			left outer join Issuances iss on iss.dr_code = dri.dr_code
			left outer join Customers c on c.code = iss.customer
			left outer join Items u on u.code = dri.rm_code
			left outer join sys_company_access S on S.company = iss.company and S.list_mode = 1
		where
			iss.so_no is not null
			and (iss.status = 'POSTED' or iss.status = 'DELIVERED')
			and iss.si_date >= @dateFrom
			and iss.si_date <= @dateTo	
			and dri.net_cost > 0	
			and S.sys_user = @Session_username
			
		order by
			c.name,
			rownum
		
	end
end

GO

/* Optional -- also revert the indexes this script added/widened:
DROP INDEX IX_DR_Items_dr_code ON dbo.DR_Items;
DROP INDEX IX_Items_code ON dbo.Items;
*/

