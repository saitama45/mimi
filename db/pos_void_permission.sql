/* ==================================================================
   POS: a permission of its own for the Void button
   Written 2026-12-01.  Forward-only, safe to re-run.  Deletes nothing.
   Needs db/pos_voids_and_receipt_print.sql (2026-11-30) applied first.
   Run this BEFORE deploying the app code that passes @Session_username
   and @Sys_Menu to Inv_Void_Save (the old procedure rejects them).
   Rollback (procedure only, keeps the special access rows):
       db/rollback_pos_void_permission.sql  (roll the app back first)
   ------------------------------------------------------------------
   WHY
     1. Void was tied to the Add right of POS DTL, so a role could not
        be given one without the other.
     2. The rule lived only on the screen: Inv_Void_Save never checked
        who was voiding, or that the sale was DELIVERED.

   THE NEW RIGHT
     Group Special Access "void" on menu POS DTL (code inv_pos_dtl).
     Grant or remove it per role in Settings > Group Special Access:
     Group = the role, Menu = Sales | POS DTL, Special Access = void.

   WHAT THIS DOES
     1. Inv_Void_Save takes two new optional parameters. When @Sys_Menu
        is given (the POS page sends 'inv_pos_dtl') it refuses the void
        unless the user's group has the "void" special access on that
        menu and the sale is DELIVERED. Called without them (DR items,
        advance orders, releasing) it behaves exactly as before.
     2. One time only: every group that has Add on POS DTL today gets
        the "void" special access, so the same people can still void
        after the upgrade. Skipped when any POS DTL "void" row already
        exists, so a re-run never gives back a right someone removed.
   ================================================================== */

SET NOCOUNT ON;
GO

-- The wrapper below calls Inv_Void_Save_Core; without it every void
-- would fail, so stop here (NOEXEC works the same in SSMS and sqlcmd).
IF OBJECT_ID('dbo.Inv_Void_Save_Core', 'P') IS NULL
BEGIN
	RAISERROR('Inv_Void_Save_Core is missing: run db/pos_voids_and_receipt_print.sql first. Nothing was changed.', 16, 1);
	SET NOEXEC ON;
END
GO

/* ---------- 1. Inv_Void_Save checks the right and the status ---------- */

ALTER PROCEDURE [dbo].[Inv_Void_Save]
@FormAction nvarchar(max),
@id int = 0,
@Session_fullname nvarchar(max),
@Session_username nvarchar(100) = '',	-- sys_user.uid of the person voiding
@Sys_Menu nvarchar(50) = ''				-- menu code; given = check its "void" special access

AS

/*
	Wrapper added 2026-11-30 (db/pos_voids_and_receipt_print.sql).
	The original body is unchanged in Inv_Void_Save_Core.

	- refuses to void a sale that is already voided/cancelled: running the
	  original twice added the sold quantities back to stock twice;
	- records who voided and when (date AND time) in Issuance_Voids;
	- runs the log and the original body in one transaction.

	2026-12-01 (db/pos_void_permission.sql): with @Sys_Menu (the POS page
	sends 'inv_pos_dtl') it also refuses unless the user's group has the
	"void" special access on that menu and the sale is DELIVERED. The role
	is read from the database, never taken from the browser.
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;

if @FormAction <> 'Void'
	begin
		exec dbo.Inv_Void_Save_Core @FormAction = @FormAction, @id = @id, @Session_fullname = @Session_fullname
		return
	end

declare
	@check_right bit = case when isnull(@Sys_Menu, '') <> '' then 1 else 0 end,
	@found bit = 0,
	@status nvarchar(50),
	@net_sales numeric(12,2),
	@paid_amount numeric(12,2)

if @check_right = 1
	begin
		if isnull(@Session_username, '') = ''
			begin
				raiserror('Your session has expired. Please log in again.', 16, 1)
				return
			end

		if not exists (
			select 1
			from sys_user su
				inner join sys_special_access ssa on ssa.sys_group = su.sys_group
				inner join sys_menu sm on sm.id = ssa.sys_menu
			where
				su.uid = @Session_username
				and sm.code = @Sys_Menu
				and ltrim(rtrim(ssa.special_access)) = 'void'
		)
			begin
				raiserror('You are not allowed to void transactions. Ask your administrator for the Void permission.', 16, 1)
				return
			end
	end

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

	if @check_right = 1 and (@found = 0 or @status <> 'DELIVERED')
		begin
			rollback tran
			raiserror('Only a DELIVERED transaction can be voided.', 16, 1)
			return
		end

	if @found = 1
		insert Issuance_Voids (iss_id, voided_by, voided_date, net_sales, paid_amount, is_backfilled)
		values (@id, @Session_fullname, dateadd(hour, 8, getutcdate()), @net_sales, @paid_amount, 0)

	exec dbo.Inv_Void_Save_Core @FormAction = @FormAction, @id = @id, @Session_fullname = @Session_fullname

commit tran
GO

/* ---------- 2. one-time grant: Add on POS DTL today -> "void" ---------- */

IF NOT EXISTS (
	SELECT 1
	FROM dbo.Sys_Special_Access ssa
		INNER JOIN dbo.Sys_Menu sm ON sm.id = ssa.sys_menu
	WHERE sm.code = 'inv_pos_dtl'
		AND LTRIM(RTRIM(ssa.special_access)) = 'void'
)
	INSERT dbo.Sys_Special_Access (sys_group, sys_menu, special_access, created_by, modified_by)
	SELECT DISTINCT sa.sys_group, sm.id, 'void', 'system', 'system'
	FROM dbo.Sys_Access sa
		INNER JOIN dbo.Sys_Menu sm ON sm.id = sa.sys_menu
	WHERE sm.code = 'inv_pos_dtl'
		AND sa.add_mode = 1;
GO

/* ---------- 3. who can void now ---------- */

SELECT sg.code AS [group], sg.description, ssa.special_access
FROM dbo.Sys_Special_Access ssa
	INNER JOIN dbo.Sys_Menu sm ON sm.id = ssa.sys_menu
	INNER JOIN dbo.Sys_Group sg ON sg.id = ssa.sys_group
WHERE sm.code = 'inv_pos_dtl'
	AND LTRIM(RTRIM(ssa.special_access)) = 'void'
ORDER BY sg.code;
GO

SET NOEXEC OFF;
GO
