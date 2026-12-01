/* ==================================================================
   Rollback of db/pos_void_permission.sql (2026-12-01)
   Roll the app back FIRST: the new inv_pos_dtl code passes
   @Session_username and @Sys_Menu, which this older Inv_Void_Save
   does not accept, so a void would fail until the app is rolled back.

   Puts Inv_Void_Save back to its 2026-11-30 wrapper (no right check,
   no DELIVERED check). Deletes nothing: the "void" special access rows
   stay and are harmless; remove them in Settings > Group Special Access
   if they are no longer wanted.
   ================================================================== */

SET NOCOUNT ON;
GO

IF OBJECT_ID('dbo.Inv_Void_Save_Core', 'P') IS NULL
BEGIN
	RAISERROR('Inv_Void_Save_Core is missing; nothing was changed.', 16, 1);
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

SET NOEXEC OFF;
GO
