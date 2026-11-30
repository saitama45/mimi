
Imports System.data
Imports System.Data.SqlClient
Imports Microsoft.VisualBasic
Imports System.Web.SessionState
Public Class trx_po_receiving_jezhan
    Inherits System.Web.UI.Page

#Region " Web Form Designer Generated Code "

    'This call is required by the Web Form Designer.
    <System.Diagnostics.DebuggerStepThrough()> Private Sub InitializeComponent()

    End Sub
    Protected WithEvents lblPageRecordCount As System.Web.UI.WebControls.Label
    Protected WithEvents btnSearch As System.Web.UI.WebControls.Button
    Protected WithEvents txtFormAction As System.Web.UI.WebControls.TextBox
    Protected WithEvents txtSearch As System.Web.UI.WebControls.TextBox
    Protected WithEvents ddlRecordsPerPage As System.Web.UI.WebControls.DropDownList
    Protected WithEvents btnLast As System.Web.UI.WebControls.Button
    Protected WithEvents BtnNext As System.Web.UI.WebControls.Button
    Protected WithEvents btnPrevious As System.Web.UI.WebControls.Button
    Protected WithEvents BtnFirst As System.Web.UI.WebControls.Button
    Protected WithEvents txtPageNo As System.Web.UI.WebControls.TextBox
    Protected WithEvents txtMorePage As System.Web.UI.WebControls.TextBox
    Protected WithEvents btnApprove As System.Web.UI.WebControls.Button
    Protected WithEvents btnCancel As System.Web.UI.WebControls.Button
    Protected WithEvents dgList As System.Web.UI.WebControls.DataGrid
    Protected WithEvents btnPost As System.Web.UI.WebControls.Button
    Protected WithEvents btnForAcctgCancel As System.Web.UI.WebControls.Button
    Protected WithEvents btnForReplacement As System.Web.UI.WebControls.Button
    Protected WithEvents btnReturn As System.Web.UI.WebControls.Button
    Protected WithEvents btnARPost As System.Web.UI.WebControls.Button
    Protected WithEvents lblNotedBy As System.Web.UI.WebControls.Label
    Protected WithEvents btnUnpostCancel As System.Web.UI.WebControls.Button
    Protected WithEvents lblMessage As System.Web.UI.WebControls.Label
    Protected WithEvents ddlCancelledReason As System.Web.UI.WebControls.DropDownList
    Protected WithEvents lblCancelledReason As System.Web.UI.WebControls.Label
    Protected WithEvents lblDetailedReason As System.Web.UI.WebControls.Label
    Protected WithEvents txtDetailedReason As System.Web.UI.WebControls.TextBox
    Protected WithEvents RequiredFieldValidator1 As System.Web.UI.WebControls.RequiredFieldValidator
    Protected WithEvents btnBackToApprovalList As System.Web.UI.WebControls.Button
    Protected WithEvents divCreatedByESignDrag As System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents divApprovedByESignDrag As System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents divCompanyLogo As System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents lblPRCode As System.Web.UI.WebControls.Label
    Protected WithEvents lblPRDate As System.Web.UI.WebControls.Label
    Protected WithEvents lblReceivedDate As System.Web.UI.WebControls.Label
    Protected WithEvents lblVendorName As System.Web.UI.WebControls.Label
    Protected WithEvents lblVendorCode As System.Web.UI.WebControls.Label
    Protected WithEvents lblEmail As System.Web.UI.WebControls.Label
    Protected WithEvents lblVendorAddress As System.Web.UI.WebControls.Label
    Protected WithEvents lblVendorContact As System.Web.UI.WebControls.Label
    Protected WithEvents lblVendorContactNo As System.Web.UI.WebControls.Label
    Protected WithEvents lblNote As System.Web.UI.WebControls.Label
    Protected WithEvents lblTerms As System.Web.UI.WebControls.Label
    Protected WithEvents lblDiscount As System.Web.UI.WebControls.Label
    Protected WithEvents lblRequestedBy As System.Web.UI.WebControls.Label
    Protected WithEvents lblDept As System.Web.UI.WebControls.Label
    Protected WithEvents lblContactNo As System.Web.UI.WebControls.Label
    Protected WithEvents lblGTotalCost As System.Web.UI.WebControls.Label
    Protected WithEvents tblRMName As System.Web.UI.WebControls.Table
    Protected WithEvents tblUOM As System.Web.UI.WebControls.Table
    Protected WithEvents tblQty As System.Web.UI.WebControls.Table
    Protected WithEvents tblCost As System.Web.UI.WebControls.Table
    Protected WithEvents tblTotalCost As System.Web.UI.WebControls.Table
    Protected WithEvents lblCreatedBy As System.Web.UI.WebControls.Label
    Protected WithEvents lblDiscountedAmount As System.Web.UI.WebControls.Label
    Protected WithEvents lblNetPOAmount As System.Web.UI.WebControls.Label
    Protected WithEvents lblNetPayable As System.Web.UI.WebControls.Label
    Protected WithEvents lblPrintedOn As System.Web.UI.WebControls.Label
    Protected WithEvents lblApprovedBy As System.Web.UI.WebControls.Label


    'NOTE: The following placeholder declaration is required by the Web Form Designer.
    'Do not delete or move it.
    Private designerPlaceholderDeclaration As System.Object

    Private Sub Page_Init(ByVal sender As System.Object, ByVal e As System.EventArgs) Handles MyBase.Init
        'CODEGEN: This method call is required by the Web Form Designer
        'Do not modify it using the code editor.
        InitializeComponent()
    End Sub

#End Region

    Public strStoredProc As String = "Inv_PrintPreview_ReceivingPO"
    Public aEnableFields_List As New ArrayList
    Public aEnableFields_Format As New ArrayList
    Public aEnableFields_Footer As New ArrayList
    Public strDefaultSortKey As String = "rm_name"
    Public strKeyField As String = "rm_name"

    Private Sub Page_Load(ByVal sender As System.Object, ByVal e As System.EventArgs) Handles MyBase.Load

        If Not Page.IsPostBack Then
            'is this module in the list of accessable menus?
            'If Session("Sys_AccessList").indexof(strStoredProc.ToLower & "_access") < 0 Then
            '    'go somewhere
            '    Response.Redirect("sys_errorpage")
            'End If         
            btnApprove.Attributes("onclick") = "return confirm('Approve this Invoice?');"
            btnPost.Attributes("onclick") = "return confirm('Post this Invoice?');"
            btnCancel.Attributes("onclick") = "return confirm('Cancel this Invoice?');"
            btnForReplacement.Attributes("onclick") = "return confirm('Are you sure?');"
            btnForAcctgCancel.Attributes("onclick") = "return confirm('Do you want to Cancel this Invoice?');"
            btnARPost.Attributes("onclick") = "return confirm('Do you want to Post this Invoice for AR?');"
            btnUnpostCancel.Attributes("onclick") = "return confirm('Do you want to UnPost Cancellation of this Invoice?');"

            Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))
            Dim objCommand As New SqlCommand("Inv_PRequests_Get", objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")
            objCommand.Parameters.Add("@id", Request("id"))
            objCommand.Parameters.Add("@code", Request("code"))
            objCommand.Parameters.Add("@Session_username", Session("username"))

            objConnection.Open()

            Dim objReader As SqlDataReader = objCommand.ExecuteReader
            objReader.Read()

            lblPrintedOn.Text = Date.UtcNow.AddHours(8)
            lblPRCode.Text = objReader("pr_code")
            lblPRDate.Text = objReader("pr_date")
            lblReceivedDate.Text = objReader("pr_date")
            lblVendorName.Text = objReader("vendor_name")
            lblVendorCode.Text = objReader("vendor_dr_no")
            lblTerms.Text = objReader("terms")
            lblDiscount.Text = objReader("discount_show")
            lblNetPOAmount.Text = objReader("net_amount_show")
            lblNetPayable.Text = objReader("net_payable")
            lblCreatedBy.Text = objReader("created_by")
            lblApprovedBy.Text = objReader("approved_by")

            If Convert.IsDBNull(objReader("address")) Then
                lblVendorAddress.Text = ""
            Else
                lblVendorAddress.Text = objReader("address")
            End If

            If Convert.IsDBNull(objReader("vendor_si_no")) Then
                lblEmail.Text = ""
            Else
                lblEmail.Text = objReader("vendor_si_no")
            End If

            If Convert.IsDBNull(objReader("contact")) Then
                lblVendorContact.Text = ""
            Else
                lblVendorContact.Text = objReader("contact")
            End If

            If Convert.IsDBNull(objReader("note")) Then
                lblVendorContactNo.Text = ""
            Else
                lblVendorContactNo.Text = objReader("note")
            End If

            lblRequestedBy.Text = objReader("requested_by")
            'lblDept.Text = objReader("department")

            Dim htmlImgCreatedBy As String = String.Empty
            Dim htmlImgApprovedBy As String = String.Empty

            htmlImgCreatedBy = "<img id='imgCreatedByESignResize' src=" & Trim(objReader("e_sign_path")) & ">"
            divCreatedByESignDrag.InnerHtml = htmlImgCreatedBy

            htmlImgApprovedBy = "<img id='imgApprovedByESignResize' src=" & Trim(objReader("approver_esign")) & ">"
            divApprovedByESignDrag.InnerHtml = htmlImgApprovedBy

            objReader.Close()

            objCommand = New SqlCommand("Sys_Company_LogoImagePath", objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.Parameters.Add("@Session_username", Session("username"))
            objReader = objCommand.ExecuteReader

            objReader.Read()

            Dim htmlImgCompanyLogo As String = String.Empty

            htmlImgCompanyLogo = "<img class='company_logo' src=" & Trim(objReader("logo_path")) & ">"
            divCompanyLogo.InnerHtml = htmlImgCompanyLogo

            'objCommand = New SqlCommand("Inv_PRItems_Get", objConnection)
            'objCommand.CommandType = CommandType.StoredProcedure
            'objCommand.Parameters.Add("@pr_code", Request("code"))
            'objReader = objCommand.ExecuteReader

            'Try
            '    While objReader.Read
            '        Dim tblRow As New TableRow
            '        Dim tblCell As New TableCell
            '        Dim tblRow2 As New TableRow
            '        Dim tblCell2 As New TableCell
            '        Dim tblRow3 As New TableRow
            '        Dim tblCell3 As New TableCell
            '        Dim tblRow4 As New TableRow
            '        Dim tblCell4 As New TableCell
            '        Dim tblRow5 As New TableRow
            '        Dim tblCell5 As New TableCell

            '        tblCell.Text = objReader("rm_name")
            '        tblCell2.Text = objReader("uom")
            '        tblCell3.Text = objReader("qty")
            '        tblCell4.Text = objReader("cost")
            '        tblCell5.Text = objReader("total_cost")

            '        tblRow.Cells.Add(tblCell)
            '        tblRMName.Rows.Add(tblRow)

            '        tblRow2.Cells.Add(tblCell2)
            '        tblUOM.Rows.Add(tblRow2)

            '        tblRow3.Cells.Add(tblCell3)
            '        tblQty.Rows.Add(tblRow3)

            '        tblRow4.Cells.Add(tblCell4)
            '        tblCost.Rows.Add(tblRow4)

            '        tblRow5.Cells.Add(tblCell5)
            '        tblTotalCost.Rows.Add(tblRow5)

            '    End While
            'Catch ex As Exception

            '    ex.ToString()

            'End Try
            objReader.Close()

            objConnection.Close()
            GridBind()
            dgList.Visible = True

        End If

    End Sub
    Sub GridBind()
        If strStoredProc <> Session("Current_Module") Then
            Session("Current_Module") = strStoredProc
            Session("SortKey") = strDefaultSortKey
        End If

        Sys_Class.BindGrid_SetDisplay(dgList, _
                                            strStoredProc, _
                                            Session("SortKey"), _
                                            strKeyField, _
                                            BtnFirst, _
                                            btnPrevious, _
                                            BtnNext, _
                                            btnLast, _
                                            txtPageNo, _
                                            txtMorePage, _
                                            ddlRecordsPerPage, _
                                            txtSearch, _
                                            lblPageRecordCount, _
                                            Request("id"))
    End Sub
    Private Sub dgList_ItemCreated(ByVal sender As System.Object, ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs) _
Handles dgList.ItemCreated
        'handles for each item(ROW) created
        'the columns (ONLY) to display, each items must exist from the resultset
        Dim aColumns() As String = {"", _
                                    "", _
                                    "id", _
                                    "brand", _
                                    "item", _
                                    "serial", _
                                    "expiry_date", _
                                    "uom", _
                                    "actual_qty", _
                                    "free_qty", _
                                    "total_payable"}

        Dim aHeaders() As String = {"", _
                                    "", _
                                    "#", _
                                    "BRAND", _
                                    "ITEM DESC", _
                                    "LOT# / SERIAL", _
                                    "EXPIRY DATE", _
                                    "UOM", _
                                    "RECEIVED QTY", _
                                    "FREE QTY", _
                                    "TOTAL PAYABLE"}

        Dim aFooters() As String = {"_COUNT_RECORD_", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    ""}

        Dim aFormats() As String = {"", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    ""}

        'the sort key expression to associate. pass "" to disable sorting
        Dim aSortKeys() As String = {"", _
                                     "", _
                                     "", _
                                     "", _
                                     "", _
                                     "", _
                                     "", _
                                     "", _
                                     "", _
                                     "", _
                                     ""}

        'sortkeys are control at the stored proc, not here
        Session("SortKey") = aSortKeys(0)

        Sys_Class.DataGrid_ItemCreated_v3(e, _
                                            aColumns, _
                                            aHeaders, _
                                            aFormats, _
                                            aSortKeys, _
                                            aFooters, _
                                            aEnableFields_List, _
                                            aEnableFields_Format, _
                                            aEnableFields_Footer, _
                                            Session("SortKey"), _
                                            strStoredProc, _
                                            Session("Sys_AccessList"), _
                                            "", _
                                            dgList)
    End Sub


    Private Sub dgList_ItemDataBound(ByVal sender As System.Object, ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs) _
    Handles dgList.ItemDataBound
        Sys_Class.DataGrid_ItemDataBound_v2(e, aEnableFields_List, aEnableFields_Format)
    End Sub

    Private Sub SetEndPopup(ByVal strLink)
        Dim s As String = "<SCRIPT language='javascript'>window.open('" & strLink & "')</SCRIPT>"
        RegisterStartupScript("startup", s)
    End Sub


End Class
