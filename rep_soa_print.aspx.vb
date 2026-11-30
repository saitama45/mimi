
Imports System.data
Imports System.Data.SqlClient
Imports Microsoft.VisualBasic
Imports System.Web.SessionState
Public Class rep_soa_print
    Inherits System.Web.UI.Page

#Region " Web Form Designer Generated Code "

    'This call is required by the Web Form Designer.
    <System.Diagnostics.DebuggerStepThrough()> Private Sub InitializeComponent()

    End Sub
    Protected WithEvents lblPageRecordCount As System.Web.UI.WebControls.Label
    Protected WithEvents btnSearch As System.Web.UI.WebControls.Button
    Protected WithEvents txtSearch As System.Web.UI.WebControls.TextBox
    Protected WithEvents ddlRecordsPerPage As System.Web.UI.WebControls.DropDownList
    Protected WithEvents btnLast As System.Web.UI.WebControls.Button
    Protected WithEvents BtnNext As System.Web.UI.WebControls.Button
    Protected WithEvents btnPrevious As System.Web.UI.WebControls.Button
    Protected WithEvents BtnFirst As System.Web.UI.WebControls.Button
    Protected WithEvents txtPageNo As System.Web.UI.WebControls.TextBox
    Protected WithEvents txtMorePage As System.Web.UI.WebControls.TextBox
    Protected WithEvents dgList As System.Web.UI.WebControls.DataGrid
    Protected WithEvents divCreatedByESignDrag As System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents divApprovedByESignDrag As System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents divCompanyLogo As System.Web.UI.HtmlControls.HtmlGenericControl
    Protected WithEvents lblPrintedOn As System.Web.UI.WebControls.Label
    Protected WithEvents lblRefNo As System.Web.UI.WebControls.Label        
    Protected WithEvents lblCreatedBy As System.Web.UI.WebControls.Label
    Protected WithEvents lblApprovedBy As System.Web.UI.WebControls.Label
    Protected WithEvents lblTitle As System.Web.UI.WebControls.Label
    Protected WithEvents lblClient As System.Web.UI.WebControls.Label
    Protected WithEvents lblBusinessName As System.Web.UI.WebControls.Label
    Protected WithEvents lblAddress As System.Web.UI.WebControls.Label
    Protected WithEvents lblTinNo As System.Web.UI.WebControls.Label
    Protected WithEvents panelBusinessName As System.Web.UI.WebControls.Panel
    Protected WithEvents panelClientName As System.Web.UI.WebControls.Panel

    'NOTE: The following placeholder declaration is required by the Web Form Designer.
    'Do not delete or move it.
    Private designerPlaceholderDeclaration As System.Object

    Private Sub Page_Init(ByVal sender As System.Object, ByVal e As System.EventArgs) Handles MyBase.Init
        'CODEGEN: This method call is required by the Web Form Designer
        'Do not modify it using the code editor.
        InitializeComponent()
    End Sub

#End Region

    Public strStoredProc As String = "rep_soa"

    Public strSPParam_DateFr As String = "@dateFrom"
    Public strSPParam_DateTo As String = "@dateTo"

    Public strSPParam_Value1 As String = "@customer"
    Public strSPParam_Value2 As String = "@business_name"

    Public strFileNameExcel As String = "StatementOfAccount.xls"
    Public strFileNamePDF As String = "StatementOfAccount.pdf"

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

            Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))
            Dim objCommand As New SqlCommand("Ref_ClientsSOA_Get", objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")

            lblPrintedOn.Text = Date.UtcNow.AddHours(8)
            lblTitle.Text = Request("title")

            If Request("business_name") <> "0" Then

                objCommand.Parameters.Add("@businessname", Request("business_name"))
                objCommand.Parameters.Add("@client", "")
                objCommand.Parameters.Add("@Session_username", Session("username"))

                'lblBusinessName.Text = Request("business_name")
                panelBusinessName.Visible = True
                panelClientName.Visible = False

            ElseIf Request("customer") <> "0" Then

                objCommand.Parameters.Add("@businessname", "")
                objCommand.Parameters.Add("@client", Request("customer"))
                objCommand.Parameters.Add("@Session_username", Session("username"))

                'lblClient.Text = Request("customer")
                panelClientName.Visible = True
                panelBusinessName.Visible = False

            Else
                panelClientName.Visible = False
                panelBusinessName.Visible = False
            End If


            objConnection.Open()

            Dim objReader As SqlDataReader = objCommand.ExecuteReader
            objReader.Read()


            lblBusinessName.Text = objReader("branch")
            lblClient.Text = objReader("name")
            lblAddress.Text = objReader("address")
            lblTinNo.Text = objReader("tin_no")

            objReader.Close()

            objCommand = New SqlCommand(strStoredProc, objConnection)
            objCommand.CommandType = CommandType.StoredProcedure

            objCommand.Parameters.Add(strSPParam_Value1, Request("customer"))
            objCommand.Parameters.Add(strSPParam_Value2, Request("business_name"))
            objCommand.Parameters.Add(strSPParam_DateFr, Request("date_from"))
            objCommand.Parameters.Add(strSPParam_DateTo, Request("date_to"))
            objCommand.Parameters.Add("@Session_username", Session("username"))

            objReader = objCommand.ExecuteReader
            dgList.DataSource = objReader
            dgList.DataBind()

            objReader.Close()

            objCommand = New SqlCommand("Sys_Company_LogoImagePath", objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.Parameters.Add("@Session_username", Session("username"))
            objReader = objCommand.ExecuteReader

            objReader.Read()

            Dim htmlImgCompanyLogo As String = String.Empty

            htmlImgCompanyLogo = "<img class='company_logo' src=" & Trim(objReader("logo_path")) & ">"
            divCompanyLogo.InnerHtml = htmlImgCompanyLogo

            objReader.Close()
            objConnection.Close()

            dgList.Visible = True

            'lblMessage.Text = "Record/s found :" & dgList.Items.Count
            'Dim htmlImgCreatedBy As String = String.Empty
            'Dim htmlImgApprovedBy As String = String.Empty

            'htmlImgCreatedBy = "<img id='imgCreatedByESignResize' src=" & Trim(objReader("e_sign_path")) & ">"
            'divCreatedByESignDrag.InnerHtml = htmlImgCreatedBy

            'htmlImgApprovedBy = "<img id='imgApprovedByESignResize' src=" & Trim(objReader("approver_esign")) & ">"
            'divApprovedByESignDrag.InnerHtml = htmlImgApprovedBy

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
                                            Request("code"))
    End Sub
    Private Sub dgList_ItemCreated(ByVal sender As System.Object, ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs) _
Handles dgList.ItemCreated
        'handles for each item(ROW) created
        'the columns (ONLY) to display, each items must exist from the resultset
        Dim aColumns() As String = {"",
                                    "customer",
                                    "so_no",
                                    "invoice_no",
                                    "si_date",
                                    "delivery_date",
                                    "po_no",
                                    "Particulars",
                                    "net_sales",
                                    "paid_amount",
                                    "owing",
                                    "hlight"}


        'the headers to diplay, instead of the default fieldname

        Dim aHeaders() As String = {"Business Name",
                                    "Account Name",
                                    "SO #",
                                    "SI #",
                                    "SI Date",
                                    "DEL Date",
                                    "PO #",
                                    "Particulars",
                                    "Amount",
                                    "Payment",
                                    "Balance",
                                    ""}


        Dim aFooters() As String = {"",
                                    "",
                                    "",
                                    "",
                                    "",
                                    "",
                                    "",
                                    "",
                                    "",
                                    "",
                                    "_SUM_",
                                    ""}

        Dim aFormats() As String = {"",
                                    "",
                                    "",
                                    "",
                                    "",
                                    "",
                                    "",
                                    "",
                                    "N2",
                                    "N2",
                                    "N2",
                                    "X8"}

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
