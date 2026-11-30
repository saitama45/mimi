Imports System.Data
Imports System.Data.SqlClient
Imports Microsoft.VisualBasic
Imports System.Web.SessionState
Imports System.TimeZone
Imports System.Web.UI.WebControls ' Added for LinkButton type casting

Public Class inv_issuance_approval
    Inherits System.Web.UI.Page

#Region " Web Form Designer Generated Code "

    'This call is required by the Web Form Designer.
    <System.Diagnostics.DebuggerStepThrough()> Private Sub InitializeComponent()

    End Sub
    Protected WithEvents btnPrev As System.Web.UI.WebControls.Button
    Protected WithEvents btnNext As System.Web.UI.WebControls.Button
    Protected WithEvents txtCurrentPage As System.Web.UI.WebControls.TextBox
    Protected WithEvents lblPageTotal As System.Web.UI.WebControls.Label
    Protected WithEvents lblTotalRecords As System.Web.UI.WebControls.Label
    Protected WithEvents panelPaginations As System.Web.UI.WebControls.Panel

    Protected WithEvents BtnFirst As System.Web.UI.WebControls.Button
    Protected WithEvents btnPrevious As System.Web.UI.WebControls.Button
    Protected WithEvents btnLast As System.Web.UI.WebControls.Button
    Protected WithEvents txtMorePage As System.Web.UI.WebControls.TextBox
    Protected WithEvents txtPageNo As System.Web.UI.WebControls.TextBox
    Protected WithEvents lblPageRecordCount As System.Web.UI.WebControls.Label

    Protected WithEvents btnSearch As System.Web.UI.WebControls.Button
    Protected WithEvents txtSearch As System.Web.UI.WebControls.TextBox
    Protected WithEvents btnAddRecord As System.Web.UI.WebControls.LinkButton
    Protected WithEvents btnSave As System.Web.UI.WebControls.Button
    Protected WithEvents btnCancel As System.Web.UI.WebControls.Button
    Protected WithEvents txtFormAction As System.Web.UI.WebControls.TextBox
    Protected WithEvents lblMessage As System.Web.UI.WebControls.Label
    Protected WithEvents lblMode As System.Web.UI.WebControls.Label
    Protected WithEvents ddlRecordsPerPage As System.Web.UI.WebControls.DropDownList
    Protected WithEvents DataGrid As System.Web.UI.WebControls.DataGrid
    Protected WithEvents DataGrid2 As System.Web.UI.WebControls.DataGrid
    Protected WithEvents btnBack As System.Web.UI.WebControls.Button
    Protected WithEvents lblID As System.Web.UI.WebControls.Label
    Protected WithEvents hlViewFullHistory As System.Web.UI.WebControls.HyperLink
    Protected WithEvents hlViewFullTrail As System.Web.UI.WebControls.HyperLink
    Protected WithEvents ValidationSummary1 As System.Web.UI.WebControls.ValidationSummary
    Protected WithEvents panelForm As System.Web.UI.WebControls.Panel
    Protected WithEvents panelSuccess As System.Web.UI.WebControls.Panel
    Protected WithEvents panelInfo As System.Web.UI.WebControls.Panel
    Protected WithEvents lblValidate As System.Web.UI.WebControls.Label
    Protected WithEvents lblUser As System.Web.UI.WebControls.Label
    Protected WithEvents lblUserTab As System.Web.UI.WebControls.Label
    Protected WithEvents lblCompanyName As System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents lblDashboard As System.Web.UI.WebControls.Label
    Protected WithEvents panelDashboard As System.Web.UI.WebControls.Panel
    Protected WithEvents tblDashboard As System.Web.UI.WebControls.Table
    Protected WithEvents lblAR As System.Web.UI.WebControls.Label
    Protected WithEvents panelAR As System.Web.UI.WebControls.Panel
    Protected WithEvents tblAR As System.Web.UI.WebControls.Table
    Protected WithEvents lblDR As System.Web.UI.WebControls.Label
    Protected WithEvents panelDR As System.Web.UI.WebControls.Panel
    Protected WithEvents tblDR As System.Web.UI.WebControls.Table
    Protected WithEvents lblPO As System.Web.UI.WebControls.Label
    Protected WithEvents panelPO As System.Web.UI.WebControls.Panel
    Protected WithEvents tblPO As System.Web.UI.WebControls.Table
    Protected WithEvents lblMyAccount As System.Web.UI.WebControls.Label
    Protected WithEvents panelMyAccount As System.Web.UI.WebControls.Panel
    Protected WithEvents tblMyAccount As System.Web.UI.WebControls.Table
    Protected WithEvents lblInvoice As System.Web.UI.WebControls.Label
    Protected WithEvents panelInvoice As System.Web.UI.WebControls.Panel
    Protected WithEvents tblInvoice As System.Web.UI.WebControls.Table
    Protected WithEvents lblReference As System.Web.UI.WebControls.Label
    Protected WithEvents panelReference As System.Web.UI.WebControls.Panel
    Protected WithEvents tblReference As System.Web.UI.WebControls.Table
    Protected WithEvents lblReports As System.Web.UI.WebControls.Label
    Protected WithEvents panelReports As System.Web.UI.WebControls.Panel
    Protected WithEvents tblReports As System.Web.UI.WebControls.Table
    Protected WithEvents lblSetting As System.Web.UI.WebControls.Label
    Protected WithEvents panelSetting As System.Web.UI.WebControls.Panel
    Protected WithEvents tblSetting As System.Web.UI.WebControls.Table
    Protected WithEvents lblMenu1 As System.Web.UI.WebControls.Label
    Protected WithEvents panelMenu1 As System.Web.UI.WebControls.Panel
    Protected WithEvents tblMenu1 As System.Web.UI.WebControls.Table
    Protected WithEvents lblMenu2 As System.Web.UI.WebControls.Label
    Protected WithEvents panelMenu2 As System.Web.UI.WebControls.Panel
    Protected WithEvents tblMenu2 As System.Web.UI.WebControls.Table
    Protected WithEvents lblMenu3 As System.Web.UI.WebControls.Label
    Protected WithEvents panelMenu3 As System.Web.UI.WebControls.Panel
    Protected WithEvents tblMenu3 As System.Web.UI.WebControls.Table
    Protected WithEvents lblMenu4 As System.Web.UI.WebControls.Label
    Protected WithEvents panelMenu4 As System.Web.UI.WebControls.Panel
    Protected WithEvents tblMenu4 As System.Web.UI.WebControls.Table
    Protected WithEvents lblMenu5 As System.Web.UI.WebControls.Label
    Protected WithEvents panelMenu5 As System.Web.UI.WebControls.Panel
    Protected WithEvents tblMenu5 As System.Web.UI.WebControls.Table
    Protected WithEvents lblCountNotif As System.Web.UI.WebControls.Label
    Protected WithEvents tblNotif As System.Web.UI.WebControls.Table
    Protected WithEvents txtName As System.Web.UI.WebControls.TextBox
    Protected WithEvents btnBackToList As System.Web.UI.WebControls.Button
    Protected WithEvents ddlVendor As System.Web.UI.WebControls.DropDownList
    Protected WithEvents txtRequestedBy As System.Web.UI.WebControls.TextBox
    Protected WithEvents txtDept As System.Web.UI.WebControls.TextBox
    Protected WithEvents txtContactNo As System.Web.UI.WebControls.TextBox
    Protected WithEvents lblApprovedBy As System.Web.UI.WebControls.Label
    Protected WithEvents lblDRNum As System.Web.UI.WebControls.Label
    Protected WithEvents lblDRNetAmount As System.Web.UI.WebControls.Label
    Protected WithEvents lblSINum As System.Web.UI.WebControls.Label
    Protected WithEvents lblDateDelivered As System.Web.UI.WebControls.Label
    Protected WithEvents calDeliveryDate As eWorld.UI.CalendarPopup
    Protected WithEvents chbNoExpiryDate As System.Web.UI.WebControls.CheckBox
    Protected WithEvents lblOnlineStoreCustomerEmail As System.Web.UI.WebControls.Label
    Protected WithEvents lblOrderNo As System.Web.UI.WebControls.Label
    Protected WithEvents lblFirstname As System.Web.UI.WebControls.Label
    Protected WithEvents lblLastname As System.Web.UI.WebControls.Label
    Protected WithEvents lblFullname As System.Web.UI.WebControls.Label
    Protected WithEvents lblPayType As System.Web.UI.WebControls.Label
    Protected WithEvents lblCartTotalShow As System.Web.UI.WebControls.Label
    Protected WithEvents lblShippingFeeShow As System.Web.UI.WebControls.Label
    Protected WithEvents lblOrderTotalShow As System.Web.UI.WebControls.Label

    'NOTE: The following placeholder declaration is required by the Web Form Designer.
    'Do not delete or move it.
    Private designerPlaceholderDeclaration As System.Object

    Private Sub Page_Init(ByVal sender As System.Object, ByVal e As System.EventArgs) _
    Handles MyBase.Init
        'CODEGEN: This method call is required by the Web Form Designer
        'Do not modify it using the code editor.
        InitializeComponent()
    End Sub

#End Region

    'holds an array of invisible fields
    Public aDisableFields As New ArrayList
    Public aEnableFields_List As New ArrayList
    Public aEnableFields_Format As New ArrayList
    Public aEnableFields_Footer As New ArrayList

    'START MODS HERE OOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOO

    'the stored proc to call
    Public strSubMenuName As String = "inv_issuance_approval" ' Changed to match the module name for permissions
    Public strStoredProc As String = "inv_issuance_approval"
    Public strStoredProc2 As String = "Inv_DRItems_List"
    Public strStoredProc3 As String = "Inv_PrintPreview_SIForm_COSMOMED"
    Public strStoredProcPageCount As String = "Inv_IssuanceApprovalPageCount_Get"

    'the default sortkey and key field
    'values must match with any of those DataGrid_ItemCreated.aSortKeys() items
    Public strDefaultSortKey As String = "dr_code"
    Public strKeyField As String = "id"
    Private Sub Page_Load(ByVal sender As System.Object, ByVal e As System.EventArgs) _
        Handles MyBase.Load

        Sys_Class.DisplaySideBarMenu(lblUser,
                                     lblUserTab,
                                     lblCompanyName,
                                     Session("group"),
                                     lblDashboard,
                                     panelDashboard,
                                     tblDashboard,
                                     lblPO,
                                     panelPO,
                                     tblPO,
                                     lblMyAccount,
                                     panelMyAccount,
                                     tblMyAccount,
                                     lblAR,
                                     panelAR,
                                     tblAR,
                                     lblDR,
                                     panelDR,
                                     tblDR,
                                     lblInvoice,
                                     panelInvoice,
                                     tblInvoice,
                                     lblReference,
                                     panelReference,
                                     tblReference,
                                     lblReports,
                                     panelReports,
                                     tblReports,
                                     lblSetting,
                                     panelSetting,
                                     tblSetting,
                                     lblMenu1,
                                     panelMenu1,
                                     tblMenu1,
                                     lblMenu2,
                                     panelMenu2,
                                     tblMenu2,
                                     lblMenu3,
                                     panelMenu3,
                                     tblMenu3,
                                     lblMenu4,
                                     panelMenu4,
                                     tblMenu4,
                                     lblMenu5,
                                     panelMenu5,
                                     tblMenu5,
                                     lblCountNotif,
                                     tblNotif)


        If Not Page.IsPostBack Then
            GridBind()
            Refresh_PageTotal()
            Refresh_PagingButton()

            txtFormAction.Visible = False 'always hide this
            hlViewFullTrail.Visible = False
            hlViewFullTrail.NavigateUrl = "trx_fullhistory?sys_table=" & strSubMenuName & "&mode=2&ID=0"
            btnCancel.Visible = False ' This btnCancel is for the form, not the DataGrid column
            btnAddRecord.Visible = False

            'is this module in the list of accessable menus?
            If Session("Sys_AccessList").IndexOf(strSubMenuName.ToLower & "_access") < 0 Then
                'go somewhere
                Response.Redirect("sys_errorpage")
            End If

            'is the user allowed to add record?
            If Session("Sys_AccessList").IndexOf(strSubMenuName.ToLower & "_add") < 0 Then
                'disable the add button
                btnAddRecord.Visible = False
            End If

        End If

    End Sub
    Sub GridBind()
        'connection
        Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))

        'the stored procedure and parameters
        Dim objCommand As New SqlCommand(strStoredProc, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@page_rows_max", 0)
        objCommand.Parameters.Add("@page_num", txtCurrentPage.Text)
        objCommand.Parameters.Add("@pSearchKey", txtSearch.Text)
        objCommand.Parameters.Add("@Session_username", Session("username"))

        'open the connection and execute the reader
        objConnection.Open()

        Dim objReader As SqlDataReader = objCommand.ExecuteReader
        DataGrid.DataSource = objReader
        'the key field
        DataGrid.DataKeyField = strKeyField
        DataGrid.DataBind()

        objReader.Close()
        objConnection.Close()

        lblTotalRecords.Text = "Total Record/s: " & DataGrid.Items.Count

    End Sub
    Private Sub Refresh_PageTotal()
        'connection
        Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))

        'the stored procedure and parameters
        Dim objCommand As New SqlCommand(strStoredProcPageCount, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@page_rows_max", 0)
        objCommand.Parameters.Add("@Session_username", Session("username"))

        'open the connection and execute the reader
        objConnection.Open()

        Dim objReader As SqlDataReader = objCommand.ExecuteReader
        objReader.Read()

        lblPageTotal.Text = Trim(objReader("page_total"))

        objReader.Close()
        objConnection.Close()

        lblTotalRecords.Text = "Total Record/s: " & DataGrid.Items.Count
    End Sub
    Private Sub Refresh_PagingButton()
        Dim currentPage As Integer = Integer.Parse(txtCurrentPage.Text)
        Dim totalPages As Integer = Integer.Parse(lblPageTotal.Text)

        btnNext.Enabled = currentPage < totalPages
        btnPrev.Enabled = currentPage > 1

        If currentPage = totalPages Then
            btnNext.Enabled = False
        End If

        If currentPage = 1 Then
            btnPrev.Enabled = False
        End If
    End Sub
    Private Sub btnNext_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnNext.Click
        Refresh_NextPage()
        Refresh_PageTotal()
        Refresh_PagingButton()
    End Sub
    Private Sub Refresh_NextPage()
        'connection
        Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))

        'the stored procedure and parameters
        Dim objCommand As New SqlCommand(strStoredProc, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@page_rows_max", 0)
        objCommand.Parameters.Add("@page_num", txtCurrentPage.Text + 1)
        objCommand.Parameters.Add("@pSearchKey", txtSearch.Text)
        objCommand.Parameters.Add("@Session_username", Session("username"))

        'open the connection and execute the reader
        objConnection.Open()

        Dim objReader As SqlDataReader = objCommand.ExecuteReader
        DataGrid.DataSource = objReader
        'the key field
        DataGrid.DataKeyField = strKeyField
        DataGrid.DataBind()

        objReader.Close()
        objConnection.Close()

        txtCurrentPage.Text = txtCurrentPage.Text + 1

        lblTotalRecords.Text = "Total Record/s: " & DataGrid.Items.Count
    End Sub
    Private Sub btnPrev_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnPrev.Click
        Refresh_PrevPage()
        Refresh_PageTotal()
        Refresh_PagingButton()
    End Sub
    Private Sub Refresh_PrevPage()
        'connection
        Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))

        'the stored procedure and parameters
        Dim objCommand As New SqlCommand(strStoredProc, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@page_rows_max", 0)
        objCommand.Parameters.Add("@page_num", txtCurrentPage.Text - 1)
        objCommand.Parameters.Add("@pSearchKey", txtSearch.Text)
        objCommand.Parameters.Add("@Session_username", Session("username"))

        'open the connection and execute the reader
        objConnection.Open()

        Dim objReader As SqlDataReader = objCommand.ExecuteReader
        DataGrid.DataSource = objReader
        'the key field
        DataGrid.DataKeyField = strKeyField
        DataGrid.DataBind()

        objReader.Close()
        objConnection.Close()

        txtCurrentPage.Text = txtCurrentPage.Text - 1

        lblTotalRecords.Text = "Total Record/s: " & DataGrid.Items.Count
    End Sub
    Private Sub txtCurrentPage_TextChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles txtCurrentPage.TextChanged
        'connection
        Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))

        'the stored procedure and parameters
        Dim objCommand As New SqlCommand(strStoredProc, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@page_rows_max", 0)
        objCommand.Parameters.Add("@page_num", txtCurrentPage.Text)
        objCommand.Parameters.Add("@pSearchKey", txtSearch.Text)
        objCommand.Parameters.Add("@Session_username", Session("username"))

        'open the connection and execute the reader
        objConnection.Open()

        Dim objReader As SqlDataReader = objCommand.ExecuteReader
        DataGrid.DataSource = objReader
        'the key field
        DataGrid.DataKeyField = strKeyField
        DataGrid.DataBind()

        objReader.Close()
        objConnection.Close()

        txtCurrentPage.Text = txtCurrentPage.Text
        Refresh_PagingButton()
        Refresh_PageTotal()

        lblTotalRecords.Text = "Total Record/s: " & DataGrid.Items.Count
    End Sub
    Private Sub btnSearch_Click(ByVal sender As System.Object, ByVal e As System.EventArgs) _
    Handles btnSearch.Click
        If txtSearch.Text = "" Then
            GridBind()
            Refresh_PageTotal()
            Refresh_PagingButton()
            panelPaginations.Visible = True
        Else
            'connection
            Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))

            'the stored procedure and parameters
            Dim objCommand As New SqlCommand(strStoredProc, objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.Parameters.Add("@page_rows_max", 0)
            objCommand.Parameters.Add("@page_num", txtCurrentPage.Text)
            objCommand.Parameters.Add("@pSearchKey", txtSearch.Text)
            objCommand.Parameters.Add("@Session_username", Session("username"))

            'open the connection and execute the reader
            objConnection.Open()

            Dim objReader As SqlDataReader = objCommand.ExecuteReader
            DataGrid.DataSource = objReader
            'the key field
            DataGrid.DataKeyField = strKeyField
            DataGrid.DataBind()

            objReader.Close()
            objConnection.Close()

            panelPaginations.Visible = False

            lblTotalRecords.Text = "Total Record/s: " & DataGrid.Items.Count
        End If

    End Sub
    Private Function SaveInput()

        'used to save the inputs when user adds or edits a record
        'called by btnSave.Click handler
        'returns a string status
        SaveInput = "ok"

        'the connection
        Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))

        'the stored procedure and parameters
        Dim objCommand As New SqlCommand("Inv_IssuanceApproval_Save", objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@FormAction", txtFormAction.Text)
        objCommand.Parameters.Add("@id", lblID.Text)

        If chbNoExpiryDate.Checked = True Then
            objCommand.Parameters.Add("@delivery_date", calDeliveryDate.SelectedDate)
        Else
            objCommand.Parameters.Add("@delivery_date", "1/1/1999")
        End If

        objCommand.Parameters.Add("@dr_code", lblDRNum.Text)
        objCommand.Parameters.Add("@Session_fullname", Session("Fullname"))

        Try
            'open the connection and execute the query
            objConnection.Open()
            objCommand.ExecuteNonQuery()

            If txtFormAction.Text = "Approve" Then
                'save to audit trail
                Sys_Class.SaveToAuditTrail(Session("username"),
                                           txtFormAction.Text,
                                           strSubMenuName,
                                           "Ref# " + lblID.Text + " > ApprovedBy: " + lblApprovedBy.Text + " > ApprovedDate: " + Date.UtcNow,
                                           lblID.Text,
                                           0)

            ElseIf txtFormAction.Text = "Cancel" Then
                'save to audit trail
                Sys_Class.SaveToAuditTrail(Session("username"),
                                           txtFormAction.Text,
                                           strSubMenuName,
                                           "Ref# " + lblID.Text + " > CancelledBy: " + lblApprovedBy.Text + " > CancelledDate: " + Date.UtcNow,
                                           lblID.Text,
                                           0)
            End If



        Catch ex As Exception
            'in case of error
            SaveInput = "There was an error while saving record(s).<br>Please report the ff.:<br> " & ex.ToString
        Finally

            objConnection.Close()
        End Try

    End Function


    Private Function ValidateInput()
        'used to validate when user adds or edits a record
        'called by btnSave.Click handler
        'returns a string status
        ValidateInput = "ok"

        'the connection
        Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))

        'the stored procedure and parameters
        Dim objCommand As New SqlCommand("Inv_Issuance_Validate", objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@FormAction", txtFormAction.Text)
        objCommand.Parameters.Add("@dr_code", "")
        objCommand.Parameters.Add("@id", lblID.Text)

        'open the connection and execute the reader
        objConnection.Open()

        Dim objReader As SqlDataReader = objCommand.ExecuteReader

        If objReader.HasRows Then
            While objReader.Read
                ValidateInput = objReader("Error_Message")
            End While
        End If

        'close immediately the reader and connection object
        objReader.Close()
        objConnection.Close()
    End Function

    Private Sub DataGrid2_ItemDataBound(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs) Handles DataGrid2.ItemDataBound
        Sys_Class.DataGrid_ItemDataBound_v2(e, aEnableFields_List, aEnableFields_Format)
    End Sub

    ' New DataGrid_ItemDataBound handler for the main DataGrid
    Private Sub DataGrid_ItemDataBound(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs) Handles DataGrid.ItemDataBound
        ' Ensure we are dealing with a data row (not header or footer)
        If e.Item.ItemType = ListItemType.Item OrElse e.Item.ItemType = ListItemType.AlternatingItem Then
            ' Iterate through the controls in the first two cells (where Approve and Cancel buttons are)
            ' Cell 0 is for "Approve", Cell 1 is for "Cancel"

            ' Handle Approve button (Cell 0)
            If e.Item.Cells(0).HasControls Then
                Dim approveBtn As LinkButton = TryCast(e.Item.Cells(0).Controls(0), LinkButton)
                If approveBtn IsNot Nothing AndAlso approveBtn.CommandName = "Approve" Then
                    Dim hasApprovePermission As Boolean = False
                    If Session("Sys_AccessList") IsNot Nothing Then
                        ' Check for the full module-prefixed permission (e.g., "inv_issuance_approval_approve")
                        If Session("Sys_AccessList").IndexOf(strSubMenuName.ToLower & "_approve") >= 0 Then
                            hasApprovePermission = True
                            ' Fallback check for just the action name "approve" if the module prefix isn't used in session
                        ElseIf Session("Sys_AccessList").IndexOf("approve") >= 0 Then
                            hasApprovePermission = True
                        End If
                    End If

                    If Not hasApprovePermission Then
                        approveBtn.Visible = False
                    End If
                End If
            End If

            ' Handle Cancel button (Cell 1)
            If e.Item.Cells(1).HasControls Then
                Dim cancelBtn As LinkButton = TryCast(e.Item.Cells(1).Controls(0), LinkButton)
                If cancelBtn IsNot Nothing AndAlso cancelBtn.CommandName = "Cancel" Then
                    Dim hasCancelPermission As Boolean = False
                    If Session("Sys_AccessList") IsNot Nothing Then
                        ' Check for the full module-prefixed permission (e.g., "inv_issuance_approval_cancel")
                        If Session("Sys_AccessList").IndexOf(strSubMenuName.ToLower & "_cancel") >= 0 Then
                            hasCancelPermission = True
                            ' Fallback check for just the action name "cancel"
                        ElseIf Session("Sys_AccessList").IndexOf("cancel") >= 0 Then
                            hasCancelPermission = True
                        End If
                    End If

                    If Not hasCancelPermission Then
                        cancelBtn.Visible = False
                    End If
                End If
            End If
        End If
    End Sub

    Private Sub Cleanup_and_Rebind()
        panelForm.Visible = False
        panelSuccess.Visible = False
        panelInfo.Visible = False

        'reset the selected index in case of edit modes and rebind
        DataGrid.SelectedIndex = -1
        GridBind()
    End Sub


    Private Sub btnSave_Click(ByVal sender As System.Object, ByVal e As System.EventArgs) _
    Handles btnSave.Click

        'validate the inputs vs. table records
        Dim strValidateInput As String = ValidateInput()

        'is the validation
        If strValidateInput = "ok" Then
            'then save the inputs
            Dim strSaveInput As String = SaveInput()

            'is the saving successfull?
            If strSaveInput = "ok" Then
                'notify and clear input boxes

                If txtFormAction.Text = "Approve" Then

                    panelSuccess.Visible = True
                    panelInfo.Visible = False
                    panelForm.Visible = False
                    lblValidate.Visible = False

                    DataGrid.SelectedIndex = -1
                    GridBind()


                ElseIf txtFormAction.Text = "Cancel" Then

                    panelSuccess.Visible = True
                    panelInfo.Visible = False
                    panelForm.Visible = False
                    lblValidate.Visible = False

                    'reset and rebind
                    DataGrid.SelectedIndex = -1
                    GridBind()

                End If

            Else
                'notify unsucessful and the reason
                panelInfo.Visible = True
                lblValidate.Visible = True
                lblValidate.Text = strSaveInput
            End If

        Else
            'notify user and reason of invalidation
            panelSuccess.Visible = False
            panelInfo.Visible = True
            lblValidate.Visible = True
            lblValidate.Text = strValidateInput
        End If

    End Sub

    '****DO NOT TOUCH THIS ****
    Private Sub SetFocus(ByVal ctrl As System.Web.UI.Control)
        Dim s As String = "<SCRIPT language='javascript'>document.getElementById('" & ctrl.ID & "').focus() </SCRIPT>"
        RegisterStartupScript("focus", s)
    End Sub

    Private Sub SetEndPopup(ByVal strLink)
        Dim s As String = "<SCRIPT language='javascript'>window.open('" & strLink & "')</SCRIPT>"
        RegisterStartupScript("startup", s)
    End Sub

    Private Sub DataGrid_ItemCommand(ByVal source As Object, ByVal e As System.Web.UI.WebControls.DataGridCommandEventArgs) Handles DataGrid.ItemCommand
        'mark the selected item
        DataGrid.SelectedIndex = e.Item.ItemIndex
        Dim strKeyFieldValue As String = DataGrid.DataKeys(DataGrid.SelectedIndex)


        If e.CommandName = "Approve" Then

            'connection
            Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))

            'the stored procedure and parameters
            Dim objCommand As New SqlCommand("Inv_Issuance_Get", objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.Parameters.Add("@id", strKeyFieldValue)

            'open the connection and execute the reader
            objConnection.Open()
            Dim objReader As SqlDataReader = objCommand.ExecuteReader

            'read and fill the boxes
            objReader.Read()

            lblOnlineStoreCustomerEmail.Text = Trim(objReader("onlinestore_customeremail"))
            lblOrderNo.Text = Trim(objReader("order_no"))
            lblFirstname.Text = Trim(objReader("firstname"))
            lblLastname.Text = Trim(objReader("lastname"))
            lblFullname.Text = Trim(objReader("Fullname"))
            lblPayType.Text = Trim(objReader("pay_type"))
            lblCartTotalShow.Text = Trim(objReader("cart_total"))
            lblShippingFeeShow.Text = Trim(objReader("shipping_fee"))
            lblOrderTotalShow.Text = Trim(objReader("grand_total"))

            lblID.Text = Trim(objReader("id"))
            lblDRNum.Text = Trim(objReader("dr_code"))
            lblDRNum.Visible = True

            lblSINum.Text = Trim(objReader("invoice_no"))
            lblSINum.Visible = True

            lblDRNetAmount.Text = Trim(objReader("net_amount"))
            lblDRNetAmount.Visible = True

            chbNoExpiryDate.Checked = False
            lblDateDelivered.Visible = False
            calDeliveryDate.Visible = False

            If objReader("delivery_date") = "1/1/1900" Then
                calDeliveryDate.SelectedDate = Date.UtcNow.AddHours(8).ToShortDateString()
            Else
                calDeliveryDate.SelectedDate = objReader("delivery_date")
            End If

            txtFormAction.Text = "Approve"
            lblMode.ForeColor = Color.Green
            lblApprovedBy.Text = Session("Fullname")

            'show the Form panel
            Sys_Class.ReadyForm(panelForm,
                                    panelSuccess,
                                    panelInfo,
                                    lblMessage,
                                    ValidationSummary1,
                                    lblMode,
                                    txtFormAction)

            'this condition must only run once. initialize session(module) variables
            If strStoredProc <> Session("Current_Module") Then
                Session("Current_Module") = strStoredProc
                Session("SortKey") = strDefaultSortKey
            End If

            If Session("company_code") = "COSMOMED" Then
                Sys_Class.BindGrid_SetDisplay(DataGrid2,
                                              strStoredProc3,
                                              Session("SortKey"),
                                              strKeyField,
                                              BtnFirst,
                                              btnPrevious,
                                              btnNext,
                                              btnLast,
                                              txtPageNo,
                                              txtMorePage,
                                              ddlRecordsPerPage,
                                              txtSearch,
                                              lblPageRecordCount,
                                              Trim(objReader("id")))
            Else
                Sys_Class.BindGrid_SetDisplay(DataGrid2,
                                              strStoredProc2,
                                              Session("SortKey"),
                                              strKeyField,
                                              BtnFirst,
                                              btnPrevious,
                                              btnNext,
                                              btnLast,
                                              txtPageNo,
                                              txtMorePage,
                                              ddlRecordsPerPage,
                                              txtSearch,
                                              lblPageRecordCount,
                                              Trim(objReader("id")))
            End If


            btnSave.Text = "Approve"

            objReader.Close()

        ElseIf e.CommandName = "Cancel" Then

            'connection
            Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))

            'the stored procedure and parameters
            Dim objCommand As New SqlCommand("Inv_Issuance_Get", objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.Parameters.Add("@id", strKeyFieldValue)

            'open the connection and execute the reader
            objConnection.Open()
            Dim objReader As SqlDataReader = objCommand.ExecuteReader

            'read and fill the boxes
            objReader.Read()

            lblOnlineStoreCustomerEmail.Text = Trim(objReader("onlinestore_customeremail"))
            lblOrderNo.Text = Trim(objReader("order_no"))
            lblFirstname.Text = Trim(objReader("firstname"))
            lblLastname.Text = Trim(objReader("lastname"))
            lblFullname.Text = Trim(objReader("Fullname"))
            lblPayType.Text = Trim(objReader("pay_type"))
            lblCartTotalShow.Text = Trim(objReader("cart_total"))
            lblShippingFeeShow.Text = Trim(objReader("shipping_fee"))
            lblOrderTotalShow.Text = Trim(objReader("grand_total"))

            lblID.Text = Trim(objReader("id"))
            lblDRNum.Text = Trim(objReader("dr_code"))
            lblDRNum.Visible = True

            lblSINum.Text = Trim(objReader("invoice_no"))
            lblSINum.Visible = True

            lblDRNetAmount.Text = Trim(objReader("net_amount"))
            lblDRNetAmount.Visible = True

            If objReader("delivery_date") = "1/1/1900" Then
                calDeliveryDate.SelectedDate = Date.UtcNow.AddHours(8).ToShortDateString()
            Else
                calDeliveryDate.SelectedDate = objReader("delivery_date")
            End If

            txtFormAction.Text = "Cancel"
            lblMode.ForeColor = Color.Red
            lblApprovedBy.Text = Session("Fullname")

            'show the Form panel
            Sys_Class.ReadyForm(panelForm,
                                    panelSuccess,
                                    panelInfo,
                                    lblMessage,
                                    ValidationSummary1,
                                    lblMode,
                                    txtFormAction)

            'this condition must only run once. initialize session(module) variables
            If strStoredProc <> Session("Current_Module") Then
                Session("Current_Module") = strStoredProc
                Session("SortKey") = strDefaultSortKey
            End If

            If Session("company_code") = "COSMOMED" Then
                Sys_Class.BindGrid_SetDisplay(DataGrid2,
                                              strStoredProc3,
                                              Session("SortKey"),
                                              strKeyField,
                                              BtnFirst,
                                              btnPrevious,
                                              btnNext,
                                              btnLast,
                                              txtPageNo,
                                              txtMorePage,
                                              ddlRecordsPerPage,
                                              txtSearch,
                                              lblPageRecordCount,
                                              Trim(objReader("id")))
            Else
                Sys_Class.BindGrid_SetDisplay(DataGrid2,
                                              strStoredProc2,
                                              Session("SortKey"),
                                              strKeyField,
                                              BtnFirst,
                                              btnPrevious,
                                              btnNext,
                                              btnLast,
                                              txtPageNo,
                                              txtMorePage,
                                              ddlRecordsPerPage,
                                              txtSearch,
                                              lblPageRecordCount,
                                              Trim(objReader("id")))
            End If

            btnSave.Text = "Cancel"

            objReader.Close()
        End If
    End Sub

    Private Sub DataGrid2_ItemCreated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs) Handles DataGrid2.ItemCreated
        'handles for each item(ROW) created

        If Session("company_code") = "COSMOMED" Then
            Dim aColumns() As String = {"sku_code",
                                        "item_desc",
                                        "qty",
                                        "unit_cost",
                                        "total_cost",
                                        "hlight"}

            Dim aHeaders() As String = {"Part Number",
                                        "DESCRIPTION",
                                        "Qty",
                                        "Unit Price",
                                        "Total Price",
                                        ""}

            Dim aFooters() As String = {"_COUNT_RECORD_",
                                        "",
                                        "",
                                        "",
                                        "",
                                        ""}

            Dim aFormats() As String = {"",
                                        "",
                                        "",
                                        "",
                                        "",
                                        "X8"}

            'the sort key expression to associate. pass "" to disable sorting
            Dim aSortKeys() As String = {"",
                                         "",
                                         "",
                                         "",
                                         "",
                                         ""}

            Sys_Class.DataGrid_ItemCreated_v2(e,
                                              aColumns,
                                              aHeaders,
                                              aFormats,
                                              aSortKeys,
                                              aFooters,
                                              aEnableFields_List,
                                              aEnableFields_Format,
                                              aEnableFields_Footer,
                                              Session("SortKey"),
                                              strStoredProc3,
                                              Session("Sys_AccessList"),
                                              "",
                                              DataGrid2)
        Else
            'the columns (ONLY) to display, each items must exist from the resultset
            Dim aColumns() As String = {"",
                                        "warehouse",
                                        "",
                                        "barcode",
                                        "item_code",
                                        "rm_name",
                                        "rm_code",
                                        "expiry_date",
                                        "uom",
                                        "qty",
                                        "cost",
                                        "discount",
                                        "isfree",
                                        "total_srp",
                                        "net_cost",
                                        "note",
                                        "sales_person",
                                        "created_by",
                                        "created_date",
                                        "modified_by",
                                        "modified_date"}


            'the headers to diplay, instead of the default fieldname
            Dim aHeaders() As String = {"Ref#",
                                        "Warehouse",
                                        "DR #",
                                        "Barcode",
                                        "Item Code",
                                        "Item",
                                        "Lot#/Serial#",
                                        "Expiry Date",
                                        "UOM",
                                        "Qty",
                                        "SRP",
                                        "Discount",
                                        "Is Free?",
                                        "Total Amount",
                                        "Net Amt",
                                        "Note",
                                        "Sales Person",
                                        "Created By",
                                        "Created Date",
                                        "Modified By",
                                        "Modified Date"}

            'display what you want below - displays if footer is specified in the datagrid
            Dim aFooters() As String = {"",
                                        "_COUNT_RECORD_",
                                        "",
                                        "",
                                        "",
                                        "",
                                        "",
                                        "",
                                        "",
                                        "_SUM_",
                                        "_SUM_",
                                        "",
                                        "",
                                        "_SUM_",
                                        "_SUM_",
                                        "",
                                        "",
                                        "",
                                        "",
                                        "",
                                        ""}

            Dim aFormats() As String = {"_COUNT_RECORD_",
                                        "",
                                        "",
                                        "",
                                        "",
                                        "",
                                        "",
                                        "DS",
                                        "",
                                        "N2",
                                        "N2",
                                        "",
                                        "",
                                        "N2",
                                        "N2",
                                        "",
                                        "",
                                        "",
                                        "D",
                                        "",
                                        "D"}


            'the sort key expression to associate. pass "" to disable sorting
            Dim aSortKeys() As String = {"",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         "",
                                         ""}

            Sys_Class.DataGrid_ItemCreated_v2(e,
                                              aColumns,
                                              aHeaders,
                                              aFormats,
                                              aSortKeys,
                                              aFooters,
                                              aEnableFields_List,
                                              aEnableFields_Format,
                                              aEnableFields_Footer,
                                              Session("SortKey"),
                                              strStoredProc2,
                                              Session("Sys_AccessList"),
                                              "",
                                              DataGrid2)
        End If


    End Sub

    Private Sub chbNoExpiryDate_CheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles chbNoExpiryDate.CheckedChanged
        If chbNoExpiryDate.Checked = True Then
            lblDateDelivered.Visible = True
            calDeliveryDate.Visible = True
            calDeliveryDate.Enabled = True
        Else
            lblDateDelivered.Visible = False
            calDeliveryDate.Visible = False
            calDeliveryDate.Enabled = False
        End If
    End Sub
End Class
