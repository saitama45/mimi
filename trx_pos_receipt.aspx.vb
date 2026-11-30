
Imports System.data
Imports System.Data.SqlClient
Imports Microsoft.VisualBasic
Imports System.Web.SessionState
Public Class trx_pos_receipt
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
    Protected WithEvents lblVendorName As System.Web.UI.WebControls.Label
    Protected WithEvents lblVendorCode As System.Web.UI.WebControls.Label
    Protected WithEvents lblEmail As System.Web.UI.WebControls.Label
    Protected WithEvents lblVendorAddress As System.Web.UI.WebControls.Label
    Protected WithEvents lblVendorContact As System.Web.UI.WebControls.Label
    Protected WithEvents lblVendorContactNo As System.Web.UI.WebControls.Label
    Protected WithEvents lblNote As System.Web.UI.WebControls.Label
    Protected WithEvents lblTerms As System.Web.UI.WebControls.Label
    Protected WithEvents lblRequestedBy As System.Web.UI.WebControls.Label
    Protected WithEvents lblDept As System.Web.UI.WebControls.Label    
    Protected WithEvents lblGTotalCost As System.Web.UI.WebControls.Label
    Protected WithEvents tblRMName As System.Web.UI.WebControls.Table
    Protected WithEvents tblUOM As System.Web.UI.WebControls.Table
    Protected WithEvents tblQty As System.Web.UI.WebControls.Table
    Protected WithEvents tblCost As System.Web.UI.WebControls.Table
    Protected WithEvents tblTotalCost As System.Web.UI.WebControls.Table
    Protected WithEvents lblCreatedBy As System.Web.UI.WebControls.Label
    Protected WithEvents lblVatableSales As System.Web.UI.WebControls.Label
    Protected WithEvents lblVAT As System.Web.UI.WebControls.Label
    Protected WithEvents lblNetAmount As System.Web.UI.WebControls.Label
    Protected WithEvents lblDiscount As System.Web.UI.WebControls.Label
    Protected WithEvents lblDiscountedAmount As System.Web.UI.WebControls.Label
    Protected WithEvents lblNetSales As System.Web.UI.WebControls.Label
    Protected WithEvents lblInvoiceNo As System.Web.UI.WebControls.Label
    Protected WithEvents lblPrintedOn As System.Web.UI.WebControls.Label
    Protected WithEvents lblApprovedBy As System.Web.UI.WebControls.Label
    Protected WithEvents lblCustomerName As System.Web.UI.WebControls.Label
    Protected WithEvents lblContactNo As System.Web.UI.WebControls.Label
    Protected WithEvents lblSINo As System.Web.UI.WebControls.Label
    Protected WithEvents lblCash As System.Web.UI.WebControls.Label
    Protected WithEvents lblGCash As System.Web.UI.WebControls.Label
    Protected WithEvents lblChange As System.Web.UI.WebControls.Label
    Protected WithEvents lblCashier As System.Web.UI.WebControls.Label
    Protected WithEvents lblPayType As System.Web.UI.WebControls.Label
    Protected WithEvents lblRefNo As System.Web.UI.WebControls.Label
    Protected WithEvents lblNotes As System.Web.UI.WebControls.Label

    Protected WithEvents litCompanyName As New Literal
    Protected WithEvents panelReceipt As System.Web.UI.WebControls.Panel
    Protected WithEvents panelDenied As System.Web.UI.WebControls.Panel
    Protected WithEvents lblDenied As System.Web.UI.WebControls.Label
    Protected WithEvents lblReprint As System.Web.UI.WebControls.Label
    Protected WithEvents litAfterPrint As System.Web.UI.WebControls.Literal

    'NOTE: The following placeholder declaration is required by the Web Form Designer.
    'Do not delete or move it.
    Private designerPlaceholderDeclaration As System.Object

    Private Sub Page_Init(ByVal sender As System.Object, ByVal e As System.EventArgs) Handles MyBase.Init
        'CODEGEN: This method call is required by the Web Form Designer
        'Do not modify it using the code editor.
        InitializeComponent()
    End Sub

#End Region

    Public strStoredProc As String = "Inv_PrintPreview_SOForm"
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
            'btnApprove.Attributes("onclick") = "return confirm('Approve this Invoice?');"
            'btnPost.Attributes("onclick") = "return confirm('Post this Invoice?');"
            'btnCancel.Attributes("onclick") = "return confirm('Cancel this Invoice?');"
            'btnForReplacement.Attributes("onclick") = "return confirm('Are you sure?');"
            'btnForAcctgCancel.Attributes("onclick") = "return confirm('Do you want to Cancel this Invoice?');"
            'btnARPost.Attributes("onclick") = "return confirm('Do you want to Post this Invoice for AR?');"
            'btnUnpostCancel.Attributes("onclick") = "return confirm('Do you want to UnPost Cancellation of this Invoice?');"

            'Every receipt print is recorded here, before anything is shown.
            'Inv_POSReceipt_Print holds the rule: fully paid sales only, one
            'print, reprints only for OWNER / GENADMIN. Checking on this page
            '(not only on the POS screen's button) also covers opening this URL
            'directly and pressing F5 on it.
            If Not RecordReceiptPrint() Then
                Exit Sub
            End If

            Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))
            Dim objCommand As New SqlCommand("Inv_Issuance_Get", objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")
            objCommand.Parameters.Add("@id", Request("id"))
            objCommand.Parameters.Add("@code", Request("code"))

            objConnection.Open()

            Dim objReader As SqlDataReader = objCommand.ExecuteReader
            objReader.Read()

            Dim companyCode As String = Trim(objReader("company"))
            LoadCompanyName(companyCode)

            lblPrintedOn.Text = Trim(objReader("created_date"))
            lblCustomerName.Text = Trim(objReader("client"))
            lblContactNo.Text = Trim(objReader("contact_no"))
            lblSINo.Text = Trim(objReader("so_no"))

            lblDiscountedAmount.Text = Trim(objReader("less"))
            lblNetAmount.Text = Trim(objReader("net_sales"))

            lblCash.Text = Trim(objReader("paid_amount"))
            lblChange.Text = Trim(objReader("change_amount"))
            lblCashier.Text = Trim(objReader("su_firstname"))
            lblPayType.Text = Trim(objReader("pos_type"))
            lblRefNo.Text = Trim(objReader("pos_refno"))
            lblNotes.Text = Trim(objReader("pos_notes"))

            objReader.Close()

            objCommand = New SqlCommand("Inv_PrintPreview_POSCompanyLogo", objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.Parameters.Add("@id", Request("id"))
            objCommand.Parameters.Add("@Session_username", Session("username"))
            objReader = objCommand.ExecuteReader

            objReader.Read()

            Dim htmlImgCompanyLogo As String = String.Empty

            htmlImgCompanyLogo = "<img src=" & Trim(objReader("logo_path")) & ">"
            divCompanyLogo.InnerHtml = htmlImgCompanyLogo

            objReader.Close()

            objConnection.Close()

            GridBind()            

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
        Dim aColumns() As String = {"brand", _
                                    "rm_name", _
                                    "", _
                                    "", _
                                    "", _
                                    "qty", _
                                    "cost", _
                                    "", _
                                    "", _
                                    "net_cost"}

        Dim aHeaders() As String = {"BRAND", _
                                    "ITEM", _
                                    "LOT/SERIAL#", _
                                    "EXPIRY", _
                                    "UOM", _
                                    "QTY", _
                                    "SRP", _
                                    "DISC %", _
                                    "IS FREE?", _
                                    "AMOUNT"}

        Dim aFooters() As String = {"_COUNT_RECORD_", _
                                    "", _
                                    "", _
                                    "", _
                                    "", _
                                    "_SUM_", _
                                    "_SUM_", _
                                    "", _
                                    "", _
                                    "_SUM_"}

        Dim aFormats() As String = {"", _
                                    "", _
                                    "", _
                                    "DS", _
                                    "C", _
                                    "N2", _
                                    "N2", _
                                    "R", _
                                    "", _
                                    "N2"}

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

    'Records this print through Inv_POSReceipt_Print (@commit = 1).
    'Returns False, with the receipt hidden and the reason shown, when the
    'print is refused. On a reprint, marks the receipt REPRINT.
    Private Function RecordReceiptPrint() As Boolean
        Dim intIssID As Integer
        Dim strResult As String = "Transaction not found."
        Dim bolIsReprint As Boolean = False
        Dim bolCanReprint As Boolean = False
        Dim strPrintedOn As String = ""

        If Integer.TryParse(Trim(Request("id")), intIssID) Then
            Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))
            Dim objCommand As New SqlCommand("Inv_POSReceipt_Print", objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")
            objCommand.Parameters.AddWithValue("@iss_id", intIssID)
            objCommand.Parameters.AddWithValue("@Session_username", If(Session("username"), ""))
            objCommand.Parameters.AddWithValue("@Session_fullname", If(Session("Fullname"), ""))
            objCommand.Parameters.AddWithValue("@commit", True)

            Try
                objConnection.Open()
                Dim objReader As SqlDataReader = objCommand.ExecuteReader
                objReader.Read()

                strResult = objReader("result")
                bolIsReprint = objReader("is_reprint") = 1
                bolCanReprint = objReader("can_reprint")
                strPrintedOn = objReader("printed_on")

                objReader.Close()
            Finally
                objConnection.Close()
            End Try
        End If

        If strResult <> "ok" Then
            panelReceipt.Visible = False
            panelDenied.Visible = True
            lblDenied.Text = Server.HtmlEncode(strResult)
            Return False
        End If

        If bolIsReprint Then
            lblReprint.Visible = True
            lblReprint.Text = "*** REPRINT ***" & _
                              "<small>" & Server.HtmlEncode(strPrintedOn) & " by " & _
                              Server.HtmlEncode(If(Session("Fullname"), "")) & "</small>"
        End If

        'One print means one copy: once a user who cannot reprint has printed
        '(or closed the print dialog), clear and close this window so Ctrl+P
        'cannot produce a second copy from it. window.open() opened it, so the
        'browser lets the page close itself.
        If Not bolCanReprint Then
            litAfterPrint.Text = "<script>" & _
                "window.onafterprint = function () {" & _
                " document.body.innerHTML = '<p style=""text-align:center"">Receipt printed. You can close this window.</p>';" & _
                " window.close();" & _
                "};" & _
                "</script>"
        End If

        Return True
    End Function

    Private Sub LoadCompanyName(ByVal companyCode As String)

        Dim myItems As String = String.Empty

        If companyCode = "MIMI" Then
            myItems &= ("<span>MIMI YUAN SU</span>" & _
                                    "<br>" & _
                                        "<span>SHOPPING CENTER</span>" & _
                                    "<br>")
        Else
            myItems &= ("<span>BETTERBUY HOUSEHOLD</span>" & _
                                                "<br>" & _
                                                    "<span>APPLICANCES TRADING</span>" & _
                                                "<br>")
        End If


        litCompanyName.Text = myItems


    End Sub

End Class
