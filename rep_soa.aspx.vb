Imports System.Data
Imports System.Data.SqlClient
Imports Microsoft.VisualBasic
Imports System.Web.SessionState

Public Class rep_soa
    Inherits System.Web.UI.Page
    Dim ds As DataSet = New DataSet

#Region " Web Form Designer Generated Code "

    'This call is required by the Web Form Designer.
    <System.Diagnostics.DebuggerStepThrough()> Private Sub InitializeComponent()

    End Sub
    Protected WithEvents calFrom As eWorld.UI.CalendarPopup
    Protected WithEvents calTo As eWorld.UI.CalendarPopup
    Protected WithEvents lblMessage As System.Web.UI.WebControls.Label
    Protected WithEvents lblRecords As System.Web.UI.WebControls.Label
    Protected WithEvents dgList As System.Web.UI.WebControls.DataGrid
    Protected WithEvents btnGenerate As System.Web.UI.WebControls.Button
    Protected WithEvents btnDownload As System.Web.UI.WebControls.Button
    Protected WithEvents ddlClient As System.Web.UI.WebControls.DropDownList
    Protected WithEvents lstOutletGroup As System.Web.UI.WebControls.ListBox
    Protected WithEvents lstOutlet As System.Web.UI.WebControls.ListBox
    Protected WithEvents lstChannel As System.Web.UI.WebControls.ListBox
    Protected WithEvents lstBrand As System.Web.UI.WebControls.ListBox
    Protected WithEvents lstCategory As System.Web.UI.WebControls.ListBox
    Protected WithEvents lstClass As System.Web.UI.WebControls.ListBox
    Protected WithEvents lstSKU As System.Web.UI.WebControls.ListBox
    Protected WithEvents panelForm As System.Web.UI.WebControls.Panel
    Protected WithEvents panelSuccess As System.Web.UI.WebControls.Panel
    Protected WithEvents panelInfo As System.Web.UI.WebControls.Panel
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
    Protected WithEvents lstCategories As System.Web.UI.WebControls.ListBox
    Protected WithEvents lstClient As System.Web.UI.WebControls.ListBox
    Protected WithEvents calBSDateFrom As eWorld.UI.CalendarPopup
    Protected WithEvents calBSDateTo As eWorld.UI.CalendarPopup
    Protected WithEvents btnFullView As System.Web.UI.WebControls.Button
    Protected WithEvents lstMainClient As System.Web.UI.WebControls.ListBox
    Protected WithEvents lstLSC As System.Web.UI.WebControls.ListBox
    Protected WithEvents lblTitle As System.Web.UI.WebControls.Label
    Protected WithEvents calReportingDateFrom As eWorld.UI.CalendarPopup
    Protected WithEvents calReportingDateTo As eWorld.UI.CalendarPopup
    Protected WithEvents rdoAccount As System.Web.UI.WebControls.RadioButtonList
    Protected WithEvents panReportingDate As System.Web.UI.WebControls.Panel
    Protected WithEvents calDateFrom As eWorld.UI.CalendarPopup
    Protected WithEvents calDateTo As eWorld.UI.CalendarPopup
    Protected WithEvents panelAccountName As System.Web.UI.WebControls.Panel
    Protected WithEvents panelBusinessName As System.Web.UI.WebControls.Panel
    Protected WithEvents lstBusinessName As System.Web.UI.WebControls.ListBox
    Protected WithEvents lstCustomer As System.Web.UI.WebControls.ListBox
    Protected WithEvents btnSummary As System.Web.UI.WebControls.Button
    Protected WithEvents btnPrint As System.Web.UI.WebControls.Button
    Protected WithEvents btnBackImg As System.Web.UI.WebControls.ImageButton
    Protected WithEvents hdnDateFrom As System.Web.UI.WebControls.HiddenField
    Protected WithEvents hdnDateTo As System.Web.UI.WebControls.HiddenField

    'NOTE: The following placeholder declaration is required by the Web Form Designer.
    'Do not delete or move it.
    Private designerPlaceholderDeclaration As System.Object

    Private Sub Page_Init(ByVal sender As System.Object, ByVal e As System.EventArgs) Handles MyBase.Init
        'CODEGEN: This method call is required by the Web Form Designer
        'Do not modify it using the code editor.
        InitializeComponent()
    End Sub

#End Region

    'the stored proc to call
    Public strSubMenuName As String = "rep_soa"
    Public strStoredProc As String = "rep_soa"
    Public strSubMenuFullView As String = "rep_soa_print"

    Public strSPParam_BSDateFr As String = "@bs_date_from"
    Public strSPParam_BSDateTo As String = "@bs_date_to"
    Public strSPParam_User As String = "@Session_username"

    Public strFileNameExcel As String = "SOAReport.xls"
    Public strFileNamePDF As String = "SOAReport.pdf"

    Public aEnableFields_List As New ArrayList
    Public aEnableFields_Format As New ArrayList
    Public aEnableFields_Footer As New ArrayList


    Private Sub Page_Load(ByVal sender As System.Object, ByVal e As System.EventArgs) _
    Handles MyBase.Load

        ' Prevent the NullReferenceException by only calling the method if the controls exist
        ' The redesigned HTML does not have these controls, so this call is no longer needed.
        ' However, to avoid an error, we can check for the existence of one of the controls.
        If lblUser IsNot Nothing Then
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
        End If

        'is this module in the list of accessable menus?
        If Session("Sys_AccessList").indexof(strSubMenuName.ToLower & "_access") < 0 Then
            'go somewhere
            Response.Redirect("sys_errorpage")
        End If

        If Not Page.IsPostBack Then
            calDateFrom.SelectedDate = "1/1/2022"
            calDateTo.SelectedDate = Date.UtcNow.AddHours(8).ToShortDateString()

            hdnDateFrom.Value = calDateFrom.SelectedDate.ToString("MM/dd/yyyy")
            hdnDateTo.Value = calDateTo.SelectedDate.ToString("MM/dd/yyyy")

            panelBusinessName.Visible = False
            panelAccountName.Visible = True

            'connection
            Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))
            objConnection.Open()

            'The lstCategories control does not exist in the new HTML, this code is now non-functional.
            'If you need to load a categories listbox, you'll need to add it to your HTML.
            ' Dim objCommand As New SqlCommand("ref_category_get_droplist", objConnection)
            ' objCommand.CommandType = CommandType.StoredProcedure
            ' objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")
            ' objCommand.Parameters.Add("@id", 0)
            ' Dim objReader As SqlDataReader = objCommand.ExecuteReader
            ' lstCategories.DataSource = objReader
            ' lstCategories.DataValueField = "name"
            ' lstCategories.DataTextField = "name"
            ' lstCategories.DataBind()
            ' objReader.Close()

            'get the list of BusinessName
            Dim objCommand As New SqlCommand("Ref_BusinessName_Get_droplist", objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.Parameters.Add("@Session_username", Session("username"))
            Dim objReader As SqlDataReader = objCommand.ExecuteReader
            lstBusinessName.DataSource = objReader
            lstBusinessName.DataValueField = "code"
            lstBusinessName.DataTextField = "name"
            lstBusinessName.DataBind()
            lstBusinessName.Enabled = True
            objReader.Close()

            'get the list of Customers
            objCommand = New SqlCommand("Ref_Clients_Get_droplist", objConnection)
            objCommand.CommandType = CommandType.StoredProcedure
            objCommand.Parameters.Add("@Session_username", Session("username"))
            objReader = objCommand.ExecuteReader
            lstCustomer.DataSource = objReader
            lstCustomer.DataValueField = "code"
            lstCustomer.DataTextField = "name"
            lstCustomer.DataBind()
            lstCustomer.Enabled = True
            objReader.Close()

            objConnection.Close()
        End If
    End Sub

    Private Sub btnGenerate_Click(ByVal sender As System.Object, ByVal e As System.EventArgs) Handles btnGenerate.Click


        Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))

        Dim objCommand As New SqlCommand(strStoredProc, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")

        If panelAccountName.Visible = True Then
            objCommand.Parameters.Add("@customer", lstCustomer.SelectedValue)
        Else
            objCommand.Parameters.Add("@customer", 0)
        End If

        If panelBusinessName.Visible = True Then
            objCommand.Parameters.Add("@business_name", lstBusinessName.SelectedValue)
        Else
            objCommand.Parameters.Add("@business_name", 0)
        End If

        objCommand.Parameters.Add("@dateFrom", hdnDateFrom.Value)
        objCommand.Parameters.Add("@dateTo", hdnDateTo.Value)
        objCommand.Parameters.Add("@Session_username", Session("username"))

        objConnection.Open()

        Dim objReader As SqlDataReader = objCommand.ExecuteReader
        dgList.DataSource = objReader
        dgList.DataBind()

        objReader.Close()
        objConnection.Close()

        dgList.Visible = True

        lblMessage.Text = "Record/s found :" & dgList.Items.Count

    End Sub
    Private Sub btnPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnPrint.Click

        If panelBusinessName.Visible = True Then

            SetEndPopup(strSubMenuFullView &
                        "?&business_name=" & lstBusinessName.SelectedValue &
                        "&customer=" & "0" &
                        "&date_from=" & calDateFrom.SelectedDate &
                        "&date_to=" & calDateTo.SelectedDate &
                        "&title=" & lblTitle.Text)

        ElseIf panelAccountName.Visible = True Then

            SetEndPopup(strSubMenuFullView &
                        "?&business_name=" & "0" &
                        "&customer=" & lstCustomer.SelectedValue &
                        "&date_from=" & hdnDateFrom.Value &
                        "&date_to=" & hdnDateTo.Value &
                        "&title=" & lblTitle.Text)

        End If

    End Sub
    Private Sub btnDownload_Click(ByVal sender As System.Object, ByVal e As System.EventArgs) Handles btnDownload.Click

        ' The lstCategories listbox is not present in the new HTML,
        ' so the loop below would cause a NullReferenceException.
        ' It is commented out to prevent this.
        ' Dim selected As Integer

        ' Dim Itemvalue As String
        ' Itemvalue = "0"
        ' For Each item As ListItem In lstCategories.Items
        '     If item.Selected Then
        '         Itemvalue = Itemvalue + IIf(Itemvalue <> "", ",", "") + item.Value
        '         selected = selected + 1
        '     End If
        ' Next

        ' Dim Catvalue As String
        ' Catvalue = "0"
        ' For Each item As ListItem In lstBusinessName.Items
        '     If item.Selected Then
        '         Catvalue = Catvalue + IIf(Catvalue <> "", ",", "") + item.Value
        '         selected = selected + 1
        '     End If
        ' Next

        dgList.SelectedIndex = -1

        Dim objConnection As New SqlConnection(ConfigurationSettings.AppSettings("appConn"))
        Dim objCommand As New SqlCommand(strStoredProc, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")

        If panelAccountName.Visible = True Then
            objCommand.Parameters.Add("@customer", lstCustomer.SelectedValue)
        Else
            objCommand.Parameters.Add("@customer", 0)
        End If

        If panelBusinessName.Visible = True Then
            objCommand.Parameters.Add("@business_name", lstBusinessName.SelectedValue)
        Else
            objCommand.Parameters.Add("@business_name", 0)
        End If

        objCommand.Parameters.Add("@dateFrom", hdnDateFrom.Value)
        objCommand.Parameters.Add("@dateTo", hdnDateTo.Value)
        objCommand.Parameters.Add("@Session_username", Session("username"))

        objConnection.Open()

        Dim objReader As SqlDataReader = objCommand.ExecuteReader
        dgList.DataSource = objReader
        dgList.DataBind()

        dgList.Visible = True

        Try
            Response.Clear()
            Response.Buffer = True
            Response.AddHeader("content-disposition", "attachment;filename=" & strFileNameExcel)
            Response.Charset = ""
            Response.ContentType = "application/vnd.ms-excel"

            Dim sw As New System.IO.StringWriter
            Dim hw As New System.Web.UI.HtmlTextWriter(sw)
            dgList.RenderControl(hw)

            Dim style As String = "<style> .textmode { } </style>"
            Response.Write(style)
            Response.Output.Write(sw.ToString())
            Response.Flush()
            Response.End()

        Catch ex As Exception
            lblMessage.Text = "Error export Excel : " & ex.Message
        End Try

        objReader.Close()
        objConnection.Close()

    End Sub
    Private Sub dgList_ItemCreated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs) Handles dgList.ItemCreated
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
                                     "TOTAL AMOUNT DUE:",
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
                                          strStoredProc,
                                          Session("Sys_AccessList"),
                                          "",
                                          dgList)


    End Sub

    Private Sub dgList_ItemDataBound1(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs) Handles dgList.ItemDataBound
        Sys_Class.DataGrid_ItemDataBound_v2(e, aEnableFields_List, aEnableFields_Format)
    End Sub
    Private Sub SetEndPopup(ByVal strLink)
        Dim s As String = "<SCRIPT language='javascript'>window.open('" & strLink & "','_blank')</SCRIPT>"
        RegisterStartupScript("startup", s)

    End Sub

    Private Sub rdoAccount_SelectedIndexChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdoAccount.SelectedIndexChanged
        ' This is corrected to handle the new UI's behavior
        ' The HTML now uses a RadioButtonList with values "1" and "2"
        Select Case rdoAccount.SelectedValue
            Case "1"
                panelAccountName.Visible = True
                panelBusinessName.Visible = False
            Case "2"
                panelAccountName.Visible = False
                panelBusinessName.Visible = True
        End Select
    End Sub
    Private Sub btnBackImg_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles btnBackImg.Click
        Response.Redirect("sys_reports")
    End Sub
End Class
