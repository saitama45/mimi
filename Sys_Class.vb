Imports System.Data
Imports System.Data.SqlClient
Imports System.Drawing
Imports System.Text.RegularExpressions


Public Class Sys_Class
    Inherits System.Web.UI.Page

    'Every page opens its connections through here, so that the end of the
    'request (Application_EndRequest in Global.asax) can close any the page
    'left open.
    '
    'Why: pages open a connection, run their commands and call Close() at the
    'end, with no Try/Finally. Whenever something in between throws - every
    'page does when its session is gone, see Sys_ExpiredPage - Close() never
    'runs and the connection stays checked out of the pool until the garbage
    'collector happens to finalize it. After 100 of those (the pool's size)
    'every page waits for a free connection, for up to the connection
    'string's Timeout, which is 10800 s: the POS "loads forever" and
    'Cloudflare shows "A timeout occurred" after 100 s. Reproduced on
    '2026-12-30: 100 crashed requests, then even sys_login hung.
    Private Const RequestConnectionsKey As String = "Sys_Class.RequestConnections"

    Public Shared Function NewConnection(Optional ByVal strConnection As String = Nothing) As SqlConnection
        If strConnection Is Nothing Then
            strConnection = ConfigurationSettings.AppSettings("appConn")
        End If

        Dim objConnection As New SqlConnection(strConnection)

        Dim objContext As HttpContext = HttpContext.Current
        If Not objContext Is Nothing Then
            Dim aConnections As ArrayList = TryCast(objContext.Items(RequestConnectionsKey), ArrayList)
            If aConnections Is Nothing Then
                aConnections = New ArrayList
                objContext.Items(RequestConnectionsKey) = aConnections
            End If
            aConnections.Add(objConnection)
        End If

        Return objConnection
    End Function

    'Returns every connection this request opened to the pool. Closing one that
    'is already closed does nothing, so pages that clean up after themselves
    'are not affected.
    Public Shared Sub CloseRequestConnections()
        Dim objContext As HttpContext = HttpContext.Current
        If objContext Is Nothing Then
            Exit Sub
        End If

        Dim aConnections As ArrayList = TryCast(objContext.Items(RequestConnectionsKey), ArrayList)
        If aConnections Is Nothing Then
            Exit Sub
        End If

        For Each objConnection As SqlConnection In aConnections
            Try
                objConnection.Close()
            Catch
                'closing is best effort; a broken connection is discarded by the pool
            End Try
        Next

        aConnections.Clear()
    End Sub

    Public Shared Sub TopMenu(ByVal lblCompanyName As Label,
                              ByVal TopMenuCategories As HtmlGenericControl,
                              ByVal sessionNoLoginClient_Cookie As String,
                              ByVal lblTotalItemSRP As Label,
                              ByVal lblTotalItemCount As Label)

        Dim objConnection As SqlConnection = Sys_Class.NewConnection()

        Dim objCommand As New SqlCommand("Ref_Categories_Get", objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")

        objCommand.Parameters.Add("@id", 0)

        objConnection.Open()

        Dim objReader As SqlDataReader = objCommand.ExecuteReader

        Dim ItemCategory As String = String.Empty

        While objReader.Read

            ItemCategory &= ("<li><a class='w3-hover-blue' href='item_category?&id=" & Trim(objReader("id")) & "'>" & Trim(objReader("name")) & "</a></li>")

        End While

        TopMenuCategories.InnerHtml = ItemCategory

        objReader.Close()

        objCommand = New SqlCommand("Web_ItemsCount_Get", objConnection)
        objCommand.CommandType = CommandType.StoredProcedure

        objCommand.Parameters.Add("@user_id", sessionNoLoginClient_Cookie)

        objReader = objCommand.ExecuteReader
        objReader.Read()

        lblCompanyName.Text = Trim(objReader("company_name"))
        lblTotalItemCount.Text = Trim(objReader("totalItemCount"))
        lblTotalItemSRP.Text = Trim(objReader("totalSRP"))

        objReader.Close()
        objConnection.Close()
    End Sub

    Public Shared Sub DisplaySideBarMenu(ByVal lblUser As Label,
                                        ByVal lblUserTab As Label,
                                        ByVal lblCompanyName As HtmlGenericControl,
                                        ByVal sessionSysGroup As String,
                                        ByVal lblDashboard As Label,
                                        ByVal panelDashboard As Panel,
                                        ByVal tblDashboard As Table,
                                        ByVal lblPO As Label,
                                        ByVal panelPO As Panel,
                                        ByVal tblPO As Table,
                                        ByVal lblMyAccount As Label,
                                        ByVal panelMyAccount As Panel,
                                        ByVal tblMyAccount As Table,
                                        ByVal lblAR As Label,
                                        ByVal panelAR As Panel,
                                        ByVal tblAR As Table,
                                        ByVal lblDR As Label,
                                        ByVal panelDR As Panel,
                                        ByVal tblDR As Table,
                                        ByVal lblInvoice As Label,
                                        ByVal panelInvoice As Panel,
                                        ByVal tblInvoice As Table,
                                        ByVal lblReference As Label,
                                        ByVal panelReference As Panel,
                                        ByVal tblReference As Table,
                                        ByVal lblReports As Label,
                                        ByVal panelReports As Panel,
                                        ByVal tblReports As Table,
                                        ByVal lblSetting As Label,
                                        ByVal panelSetting As Panel,
                                        ByVal tblSetting As Table,
                                        ByVal lblMenu1 As Label,
                                        ByVal panelMenu1 As Panel,
                                        ByVal tblMenu1 As Table,
                                        ByVal lblMenu2 As Label,
                                        ByVal panelMenu2 As Panel,
                                        ByVal tblMenu2 As Table,
                                        ByVal lblMenu3 As Label,
                                        ByVal panelMenu3 As Panel,
                                        ByVal tblMenu3 As Table,
                                        ByVal lblMenu4 As Label,
                                        ByVal panelMenu4 As Panel,
                                        ByVal tblMenu4 As Table,
                                        ByVal lblMenu5 As Label,
                                        ByVal panelMenu5 As Panel,
                                        ByVal tblMenu5 As Table,
                                        ByVal lblCountNotif As Label,
                                        ByVal tblNotif As Table)
        'Function will display side bar menu and the access permission if the user is allowed

        'request the cookie from the user's pc
        Dim objCookie As HttpCookie = HttpContext.Current.Request.Cookies(ConfigurationSettings.AppSettings("appName"))

        ' load values to textboxes if cookie exist 
        If Not IsNothing(objCookie) Then
            lblUser.Text = objCookie.Values("Fullname")
            lblUserTab.Text = objCookie.Values("Fullname")
            'lblPrompt.Text = "Welcome back " & objCookie.Values("Fullname") & "! Your last visit was on " & objCookie.Values("LastVisit")

            Dim htmlCompanyName As String = String.Empty
            htmlCompanyName = objCookie.Values("CompanyName")
            lblCompanyName.InnerHtml = htmlCompanyName
        End If

        Dim objConnection As SqlConnection = Sys_Class.NewConnection()
        Dim objCommand As New SqlCommand("Sys_Menu_Get", objConnection)
        objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@Sys_Group", sessionSysGroup)
        'objCommand.Parameters.Add("@Session_username", objCookie.Values("UserName"))

        objConnection.Open()
        Dim objReader As SqlDataReader = objCommand.ExecuteReader

        Dim strCurrentMainMenu As String = ""

        Dim aAccessList As New ArrayList

        While objReader.Read

            Dim tblRow As New TableRow
            Dim tblCell As New TableCell

            Dim strLink_Parameter As String = Trim(objReader("link_parameter"))

            If Trim(objReader("main_menu")) = lblDashboard.Text Then
                If Trim(objReader("link_page")) <> "" Then

                    panelDashboard.Visible = True

                    tblCell.Text = "<a class=""w3-bar-item w3-button w3-large w3-center sidebarcolor w3-hover-blue"" href=" & Trim(objReader("link_page")) & strLink_Parameter & "><i class=""fas fa-chart-line""></i>&nbsp;&nbsp;" & Trim(objReader("main_menu")) & "</a>"
                    tblCell.ToolTip = Trim(objReader("main_menu"))

                    tblRow.Cells.Add(tblCell)
                    tblDashboard.Rows.Add(tblRow)

                Else
                    panelDashboard.Visible = False

                End If

            End If

            If Trim(objReader("main_menu")) = lblPO.Text Then
                If Trim(objReader("link_page")) <> "" Then

                    panelPO.Visible = True

                    tblCell.Text = "<a class=""w3-bar-item w3-btn w3-hover-pale-blue"" href=" & Trim(objReader("link_page")) & strLink_Parameter & ">" & Trim(objReader("sub_menu")) & "</a>"
                    tblCell.ToolTip = Trim(objReader("main_menu")) & " | " & Trim(objReader("sub_menu"))

                    tblRow.Cells.Add(tblCell)
                    tblPO.Rows.Add(tblRow)

                Else
                    panelPO.Visible = False

                End If

            End If

            If Trim(objReader("main_menu")) = lblAR.Text Then
                If Trim(objReader("link_page")) <> "" Then

                    panelAR.Visible = True

                    tblCell.Text = "<a class=""w3-bar-item w3-btn w3-hover-pale-blue"" href=" & Trim(objReader("link_page")) & strLink_Parameter & ">" & Trim(objReader("sub_menu")) & "</a>"
                    tblCell.ToolTip = Trim(objReader("main_menu")) & " | " & Trim(objReader("sub_menu"))

                    tblRow.Cells.Add(tblCell)
                    tblAR.Rows.Add(tblRow)

                Else
                    panelAR.Visible = False

                End If

            End If

            If Trim(objReader("main_menu")) = lblDR.Text Then
                If Trim(objReader("link_page")) <> "" Then

                    panelDR.Visible = True

                    tblCell.Text = "<a class=""w3-bar-item w3-btn w3-hover-pale-blue"" href=" & Trim(objReader("link_page")) & strLink_Parameter & ">" & Trim(objReader("sub_menu")) & "</a>"
                    tblCell.ToolTip = Trim(objReader("main_menu")) & " | " & Trim(objReader("sub_menu"))

                    tblRow.Cells.Add(tblCell)
                    tblDR.Rows.Add(tblRow)

                Else
                    panelDR.Visible = False

                End If

            End If

            If Trim(objReader("main_menu")) = lblMyAccount.Text Then
                If Trim(objReader("link_page")) <> "" Then

                    panelMyAccount.Visible = True

                    tblCell.Text = "<a class=""w3-bar-item w3-btn w3-hover-pale-blue"" href=" & Trim(objReader("link_page")) & strLink_Parameter & ">" & Trim(objReader("sub_menu")) & "</a>"
                    tblCell.ToolTip = Trim(objReader("main_menu")) & " | " & Trim(objReader("sub_menu"))

                    tblRow.Cells.Add(tblCell)
                    tblMyAccount.Rows.Add(tblRow)

                Else
                    panelMyAccount.Visible = False

                End If

            End If

            If Trim(objReader("main_menu")) = lblInvoice.Text Then
                If Trim(objReader("link_page")) <> "" Then

                    panelInvoice.Visible = True

                    tblCell.Text = "<a class=""w3-bar-item w3-btn w3-hover-pale-blue"" href=" & Trim(objReader("link_page")) & strLink_Parameter & ">" & Trim(objReader("sub_menu")) & "</a>"
                    tblCell.ToolTip = Trim(objReader("main_menu")) & " | " & Trim(objReader("sub_menu"))

                    tblRow.Cells.Add(tblCell)
                    tblInvoice.Rows.Add(tblRow)

                Else
                    panelInvoice.Visible = False

                End If

            End If

            If Trim(objReader("main_menu")) = lblReference.Text Then
                If Trim(objReader("link_page")) <> "" Then

                    panelReference.Visible = True

                    tblCell.Text = "<a class=""w3-bar-item w3-btn w3-hover-pale-blue"" href=" & Trim(objReader("link_page")) & strLink_Parameter & ">" & Trim(objReader("sub_menu")) & "</a>"
                    tblCell.ToolTip = Trim(objReader("main_menu")) & " | " & Trim(objReader("sub_menu"))

                    tblRow.Cells.Add(tblCell)
                    tblReference.Rows.Add(tblRow)
                Else

                    panelReference.Visible = False

                End If

            End If

            If Trim(objReader("main_menu")) = lblReports.Text Then

                If Trim(objReader("link_page")) <> "" Then

                    panelReports.Visible = True

                    tblCell.Text = "<a class=""w3-bar-item w3-btn w3-hover-pale-blue"" href=" & Trim(objReader("link_page")) & strLink_Parameter & ">" & Trim(objReader("sub_menu")) & "</a>"
                    tblCell.ToolTip = Trim(objReader("main_menu")) & " | " & Trim(objReader("sub_menu"))

                    tblRow.Cells.Add(tblCell)
                    tblReports.Rows.Add(tblRow)
                Else

                    panelReports.Visible = False
                End If

            End If

            If Trim(objReader("main_menu")) = lblMenu1.Text Then
                If Trim(objReader("link_page")) <> "" Then

                    panelMenu1.Visible = True

                    tblCell.Text = "<a class=""w3-bar-item w3-btn w3-hover-pale-blue"" href=" & Trim(objReader("link_page")) & strLink_Parameter & ">" & Trim(objReader("sub_menu")) & "</a>"
                    tblCell.ToolTip = Trim(objReader("main_menu")) & " | " & Trim(objReader("sub_menu"))

                    tblRow.Cells.Add(tblCell)
                    tblMenu1.Rows.Add(tblRow)

                Else

                    panelMenu1.Visible = False

                End If

            End If

            If Trim(objReader("main_menu")) = lblMenu2.Text Then
                If Trim(objReader("link_page")) <> "" Then

                    panelMenu2.Visible = True

                    tblCell.Text = "<a class=""w3-bar-item w3-btn w3-hover-pale-blue"" href=" & Trim(objReader("link_page")) & strLink_Parameter & ">" & Trim(objReader("sub_menu")) & "</a>"
                    tblCell.ToolTip = Trim(objReader("main_menu")) & " | " & Trim(objReader("sub_menu"))

                    tblRow.Cells.Add(tblCell)
                    tblMenu2.Rows.Add(tblRow)

                Else

                    panelMenu2.Visible = False

                End If

            End If

            If Trim(objReader("main_menu")) = lblSetting.Text Then
                If Trim(objReader("link_page")) <> "" Then

                    panelSetting.Visible = True

                    tblCell.Text = "<a class=""w3-bar-item w3-btn w3-hover-pale-blue"" href=" & Trim(objReader("link_page")) & strLink_Parameter & ">" & Trim(objReader("sub_menu")) & "</a>"
                    tblCell.ToolTip = Trim(objReader("main_menu")) & " | " & Trim(objReader("sub_menu"))

                    tblRow.Cells.Add(tblCell)
                    tblSetting.Rows.Add(tblRow)

                Else

                    panelSetting.Visible = False

                End If

            End If

            'user is allowed to view this menu code
            aAccessList.Add(Trim(objReader("code")) & "_access")

            'if user is allowed to perform add
            If objReader("add_mode") Then
                aAccessList.Add(Trim(objReader("code")) & "_add")
            End If

            'if user is allowed to perform edit
            If objReader("edit_mode") Then
                aAccessList.Add(Trim(objReader("code")) & "_edit")
            End If

            'if user is allowed to perform delete
            If objReader("delete_mode") Then
                aAccessList.Add(Trim(objReader("code")) & "_delete")
            End If

        End While

        'close, reopen immediately
        objReader.Close()

        'get the special access at sys_special_access
        objCommand = New SqlCommand("Sys_Special_Access_Get", objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")
        objCommand.Parameters.Add("@Sys_Group", sessionSysGroup)

        objReader = objCommand.ExecuteReader

        While objReader.Read
            aAccessList.Add(Trim(objReader("sys_menu")) & "_" & Trim(objReader("special_access")))
        End While

        HttpContext.Current.Session("Sys_AccessList") = aAccessList

        objReader.Close()

        'get the special access at sys_special_access
        objCommand = New SqlCommand("Sys_Notif2_Get", objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")
        objCommand.Parameters.Add("@id", 0)
        objCommand.Parameters.Add("@Session_username", objCookie.Values("UserName"))

        objReader = objCommand.ExecuteReader

        While objReader.Read

            Dim tblRow2 As New TableRow
            Dim tblCell2 As New TableCell

            'tblCell2.Text = "<a class=""w3-bar-item w3-small w3-button w3-hover-blue"" target=""_blank"" href=""rep_for_service"">" & Trim(objReader("notif")) & "</a>"
            tblCell2.Text = Trim(objReader("notif"))

            tblRow2.Cells.Add(tblCell2)
            tblNotif.Rows.Add(tblRow2)

        End While
        objReader.Close()

        'get the special access at sys_special_access
        objCommand = New SqlCommand("Sys_Notif3_Get", objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")
        objCommand.Parameters.Add("@id", 0)
        objCommand.Parameters.Add("@Session_username", objCookie.Values("UserName"))

        objReader = objCommand.ExecuteReader
        objReader.Read()

        lblCountNotif.Text = Trim(objReader("total_count"))

        objReader.Close()
        objConnection.Close()

    End Sub

    Public Shared Sub ReadyInput(ByVal PanelBrowse As Panel,
                            ByVal PanelRecord As Panel,
                            ByVal lblMessage As Label,
                            ByVal ValidationSummary1 As ValidationSummary,
                            ByVal lblMode As Label,
                            ByVal txtFormAction As TextBox)
        'function shows the panel record for adding|editing|deleting

        'hide the browse panel
        PanelBrowse.Visible = False

        'show the record panel
        PanelRecord.Visible = True
        PanelRecord.Enabled = True
        lblMessage.Visible = False
        ValidationSummary1.Visible = True

        'set the value based on desired action
        lblMode.Text = "<< " & txtFormAction.Text & " record >>"
    End Sub
    Public Shared Sub ReadyForm(ByVal panelForm As Panel,
                            ByVal panelSuccess As Panel,
                            ByVal panelInfo As Panel,
                            ByVal lblNotify As Label,
                            ByVal ValidationSummary1 As ValidationSummary,
                            ByVal lblMode As Label,
                            ByVal txtFormAction As TextBox)
        'function shows the panel record for adding|editing|deleting                

        'show the form panel
        panelForm.Visible = True
        panelSuccess.Visible = False
        panelInfo.Visible = False

        lblNotify.Visible = False
        ValidationSummary1.Visible = True

        'set the value based on desired action
        lblMode.Text = txtFormAction.Text & " Record"
    End Sub
    Public Shared Sub ReadyOutletForm(ByVal panelOutlet As Panel,
                            ByVal panelSuccess As Panel,
                            ByVal panelInfo As Panel,
                            ByVal lblNotify As Label,
                            ByVal ValidationSummary2 As ValidationSummary,
                            ByVal lblModeOutlet As Label,
                            ByVal txtFormActionOutlet As TextBox)
        'function shows the panel record for adding|editing|deleting                

        'show the form panel
        panelOutlet.Visible = True
        panelSuccess.Visible = False
        panelInfo.Visible = False

        lblNotify.Visible = False
        ValidationSummary2.Visible = True

        'set the value based on desired action
        lblModeOutlet.Text = "<< " & txtFormActionOutlet.Text & " Record >>"
    End Sub

    Public Shared Sub BindGrid_SetDisplay(ByVal DataGrid As DataGrid,
                                            ByVal strStoredProc As String,
                                            ByVal session_SortKey As String,
                                            ByVal strKeyField As String,
                                            ByVal btnFirst As Button,
                                            ByVal btnPrevious As Button,
                                            ByVal btnNext As Button,
                                            ByVal btnLast As Button,
                                            ByVal txtPageNo As TextBox,
                                            ByVal txtMorePage As TextBox,
                                            ByVal ddlRecordsPerPage As DropDownList,
                                            ByVal txtSearch As TextBox,
                                            ByVal lblPageRecordCount As Label,
                                            Optional ByVal intHeaderLink As String = Nothing)

        'ian@2004/11/02 originally accepts integer only, intHeaderLink must not accomodate other types
        'Optional ByVal intHeaderLink As integer= 0

        'binds the passed grid and set the buttons, labels and textboxes of the calling page

        'the connection 
        Dim strConnection As String = ConfigurationSettings.AppSettings("appConn")
        Dim objConnection As SqlConnection = Sys_Class.NewConnection(strConnection)

        'the stored proc
        Dim objCommand As New SqlCommand(strStoredProc, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.CommandTimeout = ConfigurationSettings.AppSettings("QueryTimeout")
        objCommand.Parameters.Add("@pPageNo", txtPageNo.Text)
        objCommand.Parameters.Add("@pRowPerPage", ddlRecordsPerPage.SelectedValue)

        'code for passing "*" on the aSortKeys() array
        'if the passed sortkey has the "*" char
        If Left(session_SortKey, 1) = "*" Then

            'trim the "*"
            objCommand.Parameters.Add("@pSortKey", Mid(session_SortKey, 2))
            If Trim(txtSearch.Text) <> "" Then
                'disable the searching when that field is non-searachable
                txtSearch.Text = ""
            End If
        Else

            objCommand.Parameters.Add("@pSortKey", session_SortKey)
        End If

        objCommand.Parameters.Add("@pSearchKey", txtSearch.Text.ToString)

        'if there is a keyfield filter specified
        'ian@2004/11/02 originally accepts integer only, intHeaderLink must not accomodate other types
        'If intHeaderLink <> 0 Then
        '    objCommand.Parameters.Add("@pKeyFieldFilter", intHeaderLink)
        'End If
        If intHeaderLink <> Nothing Then
            objCommand.Parameters.Add("@pKeyFieldFilter", intHeaderLink)
        End If


        'stored proc output parameter: @outMoreRecords
        Dim objOutputParam1 As New SqlParameter("@outMoreRecords", SqlDbType.Int)
        objCommand.Parameters.Add(objOutputParam1)
        objOutputParam1.Direction = ParameterDirection.Output

        'stored proc output parameter: @outPageNo
        Dim objOutputParam2 As New SqlParameter("@outPageNo", SqlDbType.SmallInt)
        objCommand.Parameters.Add(objOutputParam2)
        objOutputParam2.Direction = ParameterDirection.Output

        'open the connection and execute the reader 
        objConnection.Open()
        Dim objReader As SqlDataReader = objCommand.ExecuteReader

        'bind the grid to the reader
        DataGrid.DataSource = objReader

        'the key field
        DataGrid.DataKeyField = strKeyField
        DataGrid.DataBind()

        'close immediately the reader and connection object. The output
        'parameters (@outMoreRecords, @outPageNo) are filled in when the
        'reader closes, so the procedure is not run a second time with
        'ExecuteNonQuery just to read them - that doubled the database
        'work of every grid page.
        objReader.Close()
        objConnection.Close()

        ' get the more MoreRecords (as the last column)
        ' from the first item of the grid
        If DataGrid.Items.Count = 0 Then
            txtMorePage.Text = 0
        Else
            txtMorePage.Text = Math.Ceiling(Val(Val(objOutputParam1.Value) / (ddlRecordsPerPage.SelectedValue)))
        End If

        'when txtPageNo.Text = 0 (intention to display the last page) get the real page 
        'no as returned from the resultset
        If txtPageNo.Text = 0 Then
            txtPageNo.Text = Val(objOutputParam2.Value)
        End If

        'set the nav buttons visibility
        btnFirst.Enabled = (txtPageNo.Text > 1)
        btnPrevious.Enabled = (txtPageNo.Text > 1)
        btnNext.Enabled = (txtMorePage.Text > 0)
        btnLast.Enabled = (txtMorePage.Text > 0)

        'set the "Records in this page" and the Page X of Y
        lblPageRecordCount.Text = "Record(s) in this page: " & DataGrid.Items.Count.ToString & ". " &
                                    "Page " & txtPageNo.Text & " of " & (Val(txtPageNo.Text) + Val(txtMorePage.Text)) & ". "

        'close connection
        objConnection.Close()

    End Sub

    Public Shared Sub BindGrid_SetDisplay_v2(ByVal DataGrid As DataGrid,
                                                ByVal strStoredProc As String,
                                                ByVal session_username As String,
                                                ByVal session_SortKey As String,
                                                ByVal strKeyField As String,
                                                ByVal btnFirst As Button,
                                                ByVal btnPrevious As Button,
                                                ByVal btnNext As Button,
                                                ByVal btnLast As Button,
                                                ByVal txtPageNo As TextBox,
                                                ByVal txtMorePage As TextBox,
                                                ByVal ddlRecordsPerPage As DropDownList,
                                                ByVal txtSearch As TextBox,
                                                ByVal lblPageRecordCount As Label,
                                                Optional ByVal intHeaderLink As String = Nothing)

        'ian@2004/11/02 originally accepts integer only, intHeaderLink must not accomodate other types
        'Optional ByVal intHeaderLink As integer= 0

        'binds the passed grid and set the buttons, labels and textboxes of the calling page

        'the connection 
        Dim strConnection As String = ConfigurationSettings.AppSettings("appConn")
        Dim objConnection As SqlConnection = Sys_Class.NewConnection(strConnection)

        'the stored proc
        Dim objCommand As New SqlCommand(strStoredProc, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@Session_username", session_username)
        objCommand.Parameters.Add("@pPageNo", txtPageNo.Text)
        objCommand.Parameters.Add("@pRowPerPage", ddlRecordsPerPage.SelectedValue)

        'code for passing "*" on the aSortKeys() array
        'if the passed sortkey has the "*" char
        If Left(session_SortKey, 1) = "*" Then

            'trim the "*"
            objCommand.Parameters.Add("@pSortKey", Mid(session_SortKey, 2))
            If Trim(txtSearch.Text) <> "" Then
                'disable the searching when that field is non-searachable
                txtSearch.Text = ""
            End If
        Else

            objCommand.Parameters.Add("@pSortKey", session_SortKey)
        End If

        objCommand.Parameters.Add("@pSearchKey", txtSearch.Text.ToString)

        'if there is a keyfield filter specified
        'ian@2004/11/02 originally accepts integer only, intHeaderLink must not accomodate other types
        'If intHeaderLink <> 0 Then
        '    objCommand.Parameters.Add("@pKeyFieldFilter", intHeaderLink)
        'End If
        If intHeaderLink <> Nothing Then
            objCommand.Parameters.Add("@pKeyFieldFilter", intHeaderLink)
        End If


        'stored proc output parameter: @outMoreRecords
        Dim objOutputParam1 As New SqlParameter("@outMoreRecords", SqlDbType.Int)
        objCommand.Parameters.Add(objOutputParam1)
        objOutputParam1.Direction = ParameterDirection.Output

        'stored proc output parameter: @outPageNo
        Dim objOutputParam2 As New SqlParameter("@outPageNo", SqlDbType.Int)
        objCommand.Parameters.Add(objOutputParam2)
        objOutputParam2.Direction = ParameterDirection.Output

        'open the connection and execute the reader 
        objConnection.Open()
        Dim objReader As SqlDataReader = objCommand.ExecuteReader

        'bind the grid to the reader
        DataGrid.DataSource = objReader

        'the key field
        DataGrid.DataKeyField = strKeyField
        DataGrid.DataBind()

        'close immediately the reader and connection object. The output
        'parameters (@outMoreRecords, @outPageNo) are filled in when the
        'reader closes, so the procedure is not run a second time with
        'ExecuteNonQuery just to read them - that doubled the database
        'work of every grid page.
        objReader.Close()
        objConnection.Close()

        ' get the more MoreRecords (as the last column)
        ' from the first item of the grid
        If DataGrid.Items.Count = 0 Then
            txtMorePage.Text = 0
        Else
            txtMorePage.Text = Math.Ceiling(Val(Val(objOutputParam1.Value) / (ddlRecordsPerPage.SelectedValue)))
        End If

        'when txtPageNo.Text = 0 (intention to display the last page) get the real page 
        'no as returned from the resultset
        If txtPageNo.Text = 0 Then
            txtPageNo.Text = Val(objOutputParam2.Value)
        End If

        'set the nav buttons visibility
        btnFirst.Enabled = (txtPageNo.Text > 1)
        btnPrevious.Enabled = (txtPageNo.Text > 1)
        btnNext.Enabled = (txtMorePage.Text > 0)
        btnLast.Enabled = (txtMorePage.Text > 0)

        'set the "Records in this page" and the Page X of Y
        lblPageRecordCount.Text = "Record(s) in this page: " & DataGrid.Items.Count.ToString & ". " &
                                    "Page " & txtPageNo.Text & " of " & (Val(txtPageNo.Text) + Val(txtMorePage.Text)) & ". "

        'close connection
        objConnection.Close()

    End Sub
    Public Shared Sub BindGrid_SetDisplay_v4(ByVal DataGrid As DataGrid,
                                                ByVal strStoredProc As String,
                                                ByVal session_username As Integer,
                                                ByVal session_SortKey As String,
                                                ByVal strKeyField As String,
                                                ByVal btnFirst As Button,
                                                ByVal btnPrevious As Button,
                                                ByVal btnNext As Button,
                                                ByVal btnLast As Button,
                                                ByVal txtPageNo As TextBox,
                                                ByVal txtMorePage As TextBox,
                                                ByVal ddlRecordsPerPage As DropDownList,
                                                ByVal txtSearch As TextBox,
                                                ByVal lblPageRecordCount As Label,
                                                Optional ByVal intHeaderLink As String = Nothing)

        'ian@2004/11/02 originally accepts integer only, intHeaderLink must not accomodate other types
        'Optional ByVal intHeaderLink As integer= 0

        'binds the passed grid and set the buttons, labels and textboxes of the calling page

        'the connection 
        Dim strConnection As String = ConfigurationSettings.AppSettings("appConn")
        Dim objConnection As SqlConnection = Sys_Class.NewConnection(strConnection)

        'the stored proc
        Dim objCommand As New SqlCommand(strStoredProc, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@Session_username", session_username)
        objCommand.Parameters.Add("@pPageNo", txtPageNo.Text)
        objCommand.Parameters.Add("@pRowPerPage", ddlRecordsPerPage.SelectedValue)

        'code for passing "*" on the aSortKeys() array
        'if the passed sortkey has the "*" char
        If Left(session_SortKey, 1) = "*" Then

            'trim the "*"
            objCommand.Parameters.Add("@pSortKey", Mid(session_SortKey, 2))
            If Trim(txtSearch.Text) <> "" Then
                'disable the searching when that field is non-searachable
                txtSearch.Text = ""
            End If
        Else

            objCommand.Parameters.Add("@pSortKey", session_SortKey)
        End If

        objCommand.Parameters.Add("@pSearchKey", txtSearch.Text.ToString)

        'if there is a keyfield filter specified
        'ian@2004/11/02 originally accepts integer only, intHeaderLink must not accomodate other types
        'If intHeaderLink <> 0 Then
        '    objCommand.Parameters.Add("@pKeyFieldFilter", intHeaderLink)
        'End If
        If intHeaderLink <> Nothing Then
            objCommand.Parameters.Add("@pKeyFieldFilter", intHeaderLink)
        End If


        'stored proc output parameter: @outMoreRecords
        Dim objOutputParam1 As New SqlParameter("@outMoreRecords", SqlDbType.Int)
        objCommand.Parameters.Add(objOutputParam1)
        objOutputParam1.Direction = ParameterDirection.Output

        'stored proc output parameter: @outPageNo
        Dim objOutputParam2 As New SqlParameter("@outPageNo", SqlDbType.Int)
        objCommand.Parameters.Add(objOutputParam2)
        objOutputParam2.Direction = ParameterDirection.Output

        'open the connection and execute the reader 
        objConnection.Open()
        Dim objReader As SqlDataReader = objCommand.ExecuteReader

        'bind the grid to the reader
        DataGrid.DataSource = objReader

        'the key field
        DataGrid.DataKeyField = strKeyField
        DataGrid.DataBind()

        'close immediately the reader and connection object. The output
        'parameters (@outMoreRecords, @outPageNo) are filled in when the
        'reader closes, so the procedure is not run a second time with
        'ExecuteNonQuery just to read them - that doubled the database
        'work of every grid page.
        objReader.Close()
        objConnection.Close()

        ' get the more MoreRecords (as the last column)
        ' from the first item of the grid
        If DataGrid.Items.Count = 0 Then
            txtMorePage.Text = 0
        Else
            txtMorePage.Text = Math.Ceiling(Val(Val(objOutputParam1.Value) / (ddlRecordsPerPage.SelectedValue)))
        End If

        'when txtPageNo.Text = 0 (intention to display the last page) get the real page 
        'no as returned from the resultset
        If txtPageNo.Text = 0 Then
            txtPageNo.Text = Val(objOutputParam2.Value)
        End If

        'set the nav buttons visibility
        btnFirst.Enabled = (txtPageNo.Text > 1)
        btnPrevious.Enabled = (txtPageNo.Text > 1)
        btnNext.Enabled = (txtMorePage.Text > 0)
        btnLast.Enabled = (txtMorePage.Text > 0)

        'set the "Records in this page" and the Page X of Y
        lblPageRecordCount.Text = "Record(s) in this page: " & DataGrid.Items.Count.ToString & ". " &
                                    "Page " & txtPageNo.Text & " of " & (Val(txtPageNo.Text) + Val(txtMorePage.Text)) & ". "

        'close connection
        objConnection.Close()

    End Sub
    Public Shared Sub BindGrid_SetDisplay_v3(ByVal DataGrid As DataGrid,
                                            ByVal strStoredProc As String,
                                            ByVal strClient As String,
                                            ByVal strDue As String,
                                            ByVal session_username As String,
                                            ByVal session_SortKey As String,
                                            ByVal strKeyField As String,
                                            ByVal btnFirst As Button,
                                            ByVal btnPrevious As Button,
                                            ByVal btnNext As Button,
                                            ByVal btnLast As Button,
                                            ByVal txtPageNo As TextBox,
                                            ByVal txtMorePage As TextBox,
                                            ByVal ddlRecordsPerPage As DropDownList,
                                            ByVal txtSearch As TextBox,
                                            ByVal lblPageRecordCount As Label,
                                            Optional ByVal intHeaderLink As String = Nothing)

        'ian@2004/11/02 originally accepts integer only, intHeaderLink must not accomodate other types
        'Optional ByVal intHeaderLink As integer= 0

        'binds the passed grid and set the buttons, labels and textboxes of the calling page

        'the connection 
        Dim strConnection As String = ConfigurationSettings.AppSettings("appConn")
        Dim objConnection As SqlConnection = Sys_Class.NewConnection(strConnection)

        'the stored proc
        Dim objCommand As New SqlCommand(strStoredProc, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@account_no", strClient)
        objCommand.Parameters.Add("@due_mode", strDue)
        objCommand.Parameters.Add("@Session_username", session_username)
        objCommand.Parameters.Add("@pPageNo", txtPageNo.Text)
        objCommand.Parameters.Add("@pRowPerPage", ddlRecordsPerPage.SelectedValue)

        'code for passing "*" on the aSortKeys() array
        'if the passed sortkey has the "*" char
        If Left(session_SortKey, 1) = "*" Then

            'trim the "*"
            objCommand.Parameters.Add("@pSortKey", Mid(session_SortKey, 2))
            If Trim(txtSearch.Text) <> "" Then
                'disable the searching when that field is non-searachable
                txtSearch.Text = ""
            End If
        Else

            objCommand.Parameters.Add("@pSortKey", session_SortKey)
        End If

        objCommand.Parameters.Add("@pSearchKey", txtSearch.Text.ToString)

        'if there is a keyfield filter specified
        'ian@2004/11/02 originally accepts integer only, intHeaderLink must not accomodate other types
        'If intHeaderLink <> 0 Then
        '    objCommand.Parameters.Add("@pKeyFieldFilter", intHeaderLink)
        'End If
        If intHeaderLink <> Nothing Then
            objCommand.Parameters.Add("@pKeyFieldFilter", intHeaderLink)
        End If


        'stored proc output parameter: @outMoreRecords
        Dim objOutputParam1 As New SqlParameter("@outMoreRecords", SqlDbType.Int)
        objCommand.Parameters.Add(objOutputParam1)
        objOutputParam1.Direction = ParameterDirection.Output

        'stored proc output parameter: @outPageNo
        Dim objOutputParam2 As New SqlParameter("@outPageNo", SqlDbType.Int)
        objCommand.Parameters.Add(objOutputParam2)
        objOutputParam2.Direction = ParameterDirection.Output

        'open the connection and execute the reader 
        objConnection.Open()
        Dim objReader As SqlDataReader = objCommand.ExecuteReader

        'bind the grid to the reader
        DataGrid.DataSource = objReader

        'the key field
        DataGrid.DataKeyField = strKeyField
        DataGrid.DataBind()

        'close immediately the reader and connection object. The output
        'parameters (@outMoreRecords, @outPageNo) are filled in when the
        'reader closes, so the procedure is not run a second time with
        'ExecuteNonQuery just to read them - that doubled the database
        'work of every grid page.
        objReader.Close()
        objConnection.Close()

        ' get the more MoreRecords (as the last column)
        ' from the first item of the grid
        If DataGrid.Items.Count = 0 Then
            txtMorePage.Text = 0
        Else
            txtMorePage.Text = Math.Ceiling(Val(Val(objOutputParam1.Value) / (ddlRecordsPerPage.SelectedValue)))
        End If

        'when txtPageNo.Text = 0 (intention to display the last page) get the real page 
        'no as returned from the resultset
        If txtPageNo.Text = 0 Then
            txtPageNo.Text = Val(objOutputParam2.Value)
        End If

        'set the nav buttons visibility
        btnFirst.Enabled = (txtPageNo.Text > 1)
        btnPrevious.Enabled = (txtPageNo.Text > 1)
        btnNext.Enabled = (txtMorePage.Text > 0)
        btnLast.Enabled = (txtMorePage.Text > 0)

        'set the "Records in this page" and the Page X of Y
        lblPageRecordCount.Text = "Record(s) in this page: " & DataGrid.Items.Count.ToString & ". " &
                                    "Page " & txtPageNo.Text & " of " & (Val(txtPageNo.Text) + Val(txtMorePage.Text)) & ". "

        'close connection
        objConnection.Close()

    End Sub
    Public Shared Sub BindGrid_SetDisplay_v8(ByVal DataGrid As DataGrid,
                                                ByVal strStoredProc As String,
                                                ByVal strClient As String,
                                                ByVal intBillingID As Integer,
                                                ByVal session_username As String,
                                                ByVal session_SortKey As String,
                                                ByVal strKeyField As String,
                                                ByVal btnFirst As Button,
                                                ByVal btnPrevious As Button,
                                                ByVal btnNext As Button,
                                                ByVal btnLast As Button,
                                                ByVal txtPageNo As TextBox,
                                                ByVal txtMorePage As TextBox,
                                                ByVal ddlRecordsPerPage As DropDownList,
                                                ByVal txtSearch As TextBox,
                                                ByVal lblPageRecordCount As Label,
                                                Optional ByVal intHeaderLink As String = Nothing)

        'ian@2004/11/02 originally accepts integer only, intHeaderLink must not accomodate other types
        'Optional ByVal intHeaderLink As integer= 0

        'binds the passed grid and set the buttons, labels and textboxes of the calling page

        'the connection 
        Dim strConnection As String = ConfigurationSettings.AppSettings("appConn")
        Dim objConnection As SqlConnection = Sys_Class.NewConnection(strConnection)

        'the stored proc
        Dim objCommand As New SqlCommand(strStoredProc, objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@Session_username", session_username)
        objCommand.Parameters.Add("@pPageNo", txtPageNo.Text)
        objCommand.Parameters.Add("@pRowPerPage", ddlRecordsPerPage.SelectedValue)
        objCommand.Parameters.Add("@account_no", strClient)
        objCommand.Parameters.Add("@old_billing_id", intBillingID)

        'code for passing "*" on the aSortKeys() array
        'if the passed sortkey has the "*" char
        If Left(session_SortKey, 1) = "*" Then

            'trim the "*"
            objCommand.Parameters.Add("@pSortKey", Mid(session_SortKey, 2))
            If Trim(txtSearch.Text) <> "" Then
                'disable the searching when that field is non-searachable
                txtSearch.Text = ""
            End If
        Else

            objCommand.Parameters.Add("@pSortKey", session_SortKey)
        End If

        objCommand.Parameters.Add("@pSearchKey", txtSearch.Text.ToString)

        'if there is a keyfield filter specified
        'ian@2004/11/02 originally accepts integer only, intHeaderLink must not accomodate other types
        'If intHeaderLink <> 0 Then
        '    objCommand.Parameters.Add("@pKeyFieldFilter", intHeaderLink)
        'End If
        If intHeaderLink <> Nothing Then
            objCommand.Parameters.Add("@pKeyFieldFilter", intHeaderLink)
        End If


        'stored proc output parameter: @outMoreRecords
        Dim objOutputParam1 As New SqlParameter("@outMoreRecords", SqlDbType.Int)
        objCommand.Parameters.Add(objOutputParam1)
        objOutputParam1.Direction = ParameterDirection.Output

        'stored proc output parameter: @outPageNo
        Dim objOutputParam2 As New SqlParameter("@outPageNo", SqlDbType.SmallInt)
        objCommand.Parameters.Add(objOutputParam2)
        objOutputParam2.Direction = ParameterDirection.Output

        'open the connection and execute the reader 
        objConnection.Open()
        Dim objReader As SqlDataReader = objCommand.ExecuteReader

        'bind the grid to the reader
        DataGrid.DataSource = objReader

        'the key field
        DataGrid.DataKeyField = strKeyField
        DataGrid.DataBind()

        'close immediately the reader and connection object. The output
        'parameters (@outMoreRecords, @outPageNo) are filled in when the
        'reader closes, so the procedure is not run a second time with
        'ExecuteNonQuery just to read them - that doubled the database
        'work of every grid page.
        objReader.Close()
        objConnection.Close()

        ' get the more MoreRecords (as the last column)
        ' from the first item of the grid
        If DataGrid.Items.Count = 0 Then
            txtMorePage.Text = 0
        Else
            txtMorePage.Text = Math.Ceiling(Val(Val(objOutputParam1.Value) / (ddlRecordsPerPage.SelectedValue)))
        End If

        'when txtPageNo.Text = 0 (intention to display the last page) get the real page 
        'no as returned from the resultset
        If txtPageNo.Text = 0 Then
            txtPageNo.Text = Val(objOutputParam2.Value)
        End If

        'set the nav buttons visibility
        btnFirst.Enabled = (txtPageNo.Text > 1)
        btnPrevious.Enabled = (txtPageNo.Text > 1)
        btnNext.Enabled = (txtMorePage.Text > 0)
        btnLast.Enabled = (txtMorePage.Text > 0)

        'set the "Records in this page" and the Page X of Y
        lblPageRecordCount.Text = "Record(s) in this page: " & DataGrid.Items.Count.ToString & ". " &
                                    "Page " & txtPageNo.Text & " of " & (Val(txtPageNo.Text) + Val(txtMorePage.Text)) & ". "

        'close connection
        objConnection.Close()

    End Sub
    Public Shared Sub SaveToAuditTrail(ByVal strSys_User As String,
                                    ByVal strSys_Event As String,
                                    ByVal strSys_Table As String,
                                    ByVal strSys_Reference As String,
                                    ByVal intHDR_ID As Integer,
                                    ByVal intDTL_ID As Integer)
        'saves to audit trail

        Dim objConnection As SqlConnection = Sys_Class.NewConnection()
        Dim objCommand As New SqlCommand("Sys_Audit_Save", objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@Sys_User", strSys_User)
        objCommand.Parameters.Add("@Sys_Event", strSys_Event)
        objCommand.Parameters.Add("@Sys_Table", strSys_Table)
        objCommand.Parameters.Add("@Sys_Reference", strSys_Reference)
        objCommand.Parameters.Add("@hdr_id", intHDR_ID)
        objCommand.Parameters.Add("@dtl_id", intDTL_ID)
        objConnection.Open()
        objCommand.ExecuteNonQuery()
        objConnection.Close()
    End Sub
    Public Shared Sub MutliSaveToAuditTrail(ByVal strSys_User As String,
                                    ByVal strPRCode As String,
                                    ByVal strSys_Event As String,
                                    ByVal strSys_Table As String,
                                    ByVal strSys_Reference As String,
                                    ByVal intHDR_ID As Integer,
                                    ByVal intDTL_ID As Integer)
        'saves to audit trail

        Dim objConnection As SqlConnection = Sys_Class.NewConnection()
        Dim objCommand As New SqlCommand("Sys_Audit_MultiSave", objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@Sys_User", strSys_User)
        objCommand.Parameters.Add("@PRCOde", strPRCode)
        objCommand.Parameters.Add("@Sys_Event", strSys_Event)
        objCommand.Parameters.Add("@Sys_Table", strSys_Table)
        objCommand.Parameters.Add("@Sys_Reference", strSys_Reference)
        objCommand.Parameters.Add("@hdr_id", intHDR_ID)
        objCommand.Parameters.Add("@dtl_id", intDTL_ID)
        objConnection.Open()
        objCommand.ExecuteNonQuery()
        objConnection.Close()
    End Sub



    Public Shared Sub DataGrid_ItemCreated(ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs,
                                ByVal aColumns As Array,
                                ByVal aHeaders As Array,
                                ByVal aSortKeys As Array,
                                ByVal aDisableFields As ArrayList,
                                ByVal session_SortKey As String,
                                ByVal strStoredproc As String,
                                ByVal session_Sys_AccessList As ArrayList)
        'generic handler for each item(ROW) created

        'loop counter
        Dim i As Integer

        'loop though each cells(columns of that item(ROW)) created regardless of type
        For i = 0 To (e.Item.Cells.Count - 1)

            'if type is header
            If e.Item.ItemType = ListItemType.Header _
                And e.Item.Cells(i).HasControls Then

                'convert to the item to link button
                Dim objItem As LinkButton
                objItem = CType(e.Item.Cells(i).Controls(0), LinkButton)

                'get the item's index from aColumns
                Dim intColumnIndex As Integer = Array.IndexOf(aColumns, objItem.Text)

                'is the header item NOT on the aColumn list?
                If intColumnIndex < 0 Then
                    'then hide
                    e.Item.Cells(i).Visible = False

                    'then add to disablefield list (for later disabling of items in this field)
                    aDisableFields.Add(i)

                Else 'the column is in the display (aColumns)list 

                    'display the desired header
                    objItem.Text = aHeaders(intColumnIndex)

                    'is there a sort key 
                    If aSortKeys(intColumnIndex) <> "" Then

                        'is the aSortKeys(intColumnIndex) = session("SortKey") (the current sort key)
                        If aSortKeys(intColumnIndex) = session_SortKey Then
                            'disable the sortability and mark the header
                            e.Item.Cells(i).Text = aHeaders(intColumnIndex) &
                            "<img src='images\greenarrow.gif' alt='Records are sorted by this column.'>"

                        Else
                            'pass the desired sort key 
                            objItem.CommandArgument = aSortKeys(intColumnIndex)

                            'if the column is tagged as sortable ONLY (not searchable)
                            If Left(objItem.CommandArgument, 1) = "*" Then
                                'enhance the tooltip
                                objItem.ToolTip = "Sort by this column. Search feature on this column (along with others tagged with *) is disabled."
                            Else
                                objItem.ToolTip = "Sort by this column."
                            End If

                        End If

                    Else
                        'disable the sortability
                        e.Item.Cells(i).Text = aHeaders(intColumnIndex)

                    End If

                End If


            ElseIf e.Item.ItemType = ListItemType.Item Or
                e.Item.ItemType = ListItemType.AlternatingItem Or
                e.Item.ItemType = ListItemType.SelectedItem Then   'items goes here

                'is the item on the aDisableColumn list?
                If aDisableFields.IndexOf(i) >= 0 Then
                    'then hide the item
                    e.Item.Cells(i).Visible = False

                Else
                    'trying to disable the edit and delete based on Session("Sys_AccessList")
                    'HasControls must be to edit and delte linkbuttons
                    If e.Item.Cells(i).HasControls Then
                        'convert to the item to link button
                        Dim objItem As LinkButton
                        objItem = CType(e.Item.Cells(i).Controls(0), LinkButton)

                        'check if linkbutton is enabled at Session("Sys_AccessList")
                        'applies to EDIT, DELETE, APPROVE, CANCEL, etc.
                        If session_Sys_AccessList.IndexOf(strStoredproc.ToLower & "_" & objItem.Text.ToLower) < 0 Then
                            objItem.Text() = ""
                        End If

                    End If

                End If

            ElseIf e.Item.ItemType = ListItemType.Footer Then

                If aDisableFields.IndexOf(i) >= 0 Then
                    'then hide the item
                    e.Item.Cells(i).Visible = False
                Else
                    e.Item.Cells(i).Text = i
                End If
            End If
        Next
    End Sub


    Public Shared Sub DataGrid_ItemCreated_v2(ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs,
                                    ByVal aColumns As Array,
                                    ByVal aHeaders As Array,
                                    ByVal aFormats As Array,
                                    ByVal aSortKeys As Array,
                                    ByVal aFooters As Array,
                                    ByVal aEnableFields_List As ArrayList,
                                    ByVal aEnableFields_Format As ArrayList,
                                    ByVal aEnableFields_Footer As ArrayList,
                                    ByVal session_SortKey As String,
                                    ByVal strStoredproc As String,
                                    ByVal session_Sys_AccessList As ArrayList,
                                    Optional ByVal strStatus As String = "",
                                    Optional ByVal dataGrid As DataGrid = Nothing)
        'generic handler for each item(ROW) created

        'loop counter
        Dim i As Integer

        'loop though each cells(columns of that item(ROW)) created regardless of type
        For i = 0 To (e.Item.Cells.Count - 1)
            'if type is header            
            If e.Item.ItemType = ListItemType.Header Then
                If e.Item.Cells(i).HasControls Then

                    'center the header
                    e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Center

                    'convert to the item to link button
                    Dim objItem As LinkButton
                    objItem = CType(e.Item.Cells(i).Controls(0), LinkButton)
                    objItem.ForeColor = Color.Green

                    'get the item's index from aColumns
                    Dim intColumnIndex As Integer = Array.IndexOf(aColumns, objItem.Text)

                    'is the header item NOT on the aColumn list?
                    If intColumnIndex < 0 Then
                        'then hide
                        e.Item.Cells(i).Visible = False

                    Else 'the column is in the display (aColumns)list 
                        'then add to enablefield list (for later enabling of items in this field)
                        'e.Item.Cells(i).Visible = true by default
                        aEnableFields_List.Add(i)
                        'add the format specified 
                        aEnableFields_Format.Add(aFormats(intColumnIndex))
                        'add the footer specified 
                        aEnableFields_Footer.Add(aFooters(intColumnIndex))
                        'display the desired header
                        objItem.Text = aHeaders(intColumnIndex)

                        'is there a sort key 
                        If aSortKeys(intColumnIndex) <> "" Then
                            'is the aSortKeys(intColumnIndex) = session("SortKey") (the current sort key)
                            If aSortKeys(intColumnIndex) = session_SortKey Then
                                'disable the sortability and mark the header
                                e.Item.Cells(i).Text = aHeaders(intColumnIndex) &
                                "<img src='images\greenarrow.gif' alt='Records are sorted by this column.'>"

                            Else
                                'pass the desired sort key 
                                objItem.CommandArgument = aSortKeys(intColumnIndex)

                                'if the column is tagged as sortable ONLY (not searchable)
                                If Left(objItem.CommandArgument, 1) = "*" Then
                                    'enhance the tooltip
                                    objItem.ToolTip = "Sort by this column. Search feature on this column (along with others tagged with *) is disabled."
                                Else
                                    objItem.ToolTip = "Sort by this column."
                                End If
                            End If

                        Else
                            'disable the sortability
                            e.Item.Cells(i).Text = aHeaders(intColumnIndex)
                        End If
                    End If
                Else
                End If



            ElseIf e.Item.ItemType = ListItemType.Item Or
                e.Item.ItemType = ListItemType.AlternatingItem Or
                e.Item.ItemType = ListItemType.SelectedItem Then   'items goes here


                'does it have linkbuttons?
                If e.Item.Cells(i).HasControls Then

                    'convert the item to a link button
                    Dim objItem As LinkButton
                    objItem = CType(e.Item.Cells(i).Controls(0), LinkButton)
                    objItem.ForeColor = Color.Green


                    'diff cases and hardcodings for the item links
                    Select Case objItem.Text
                        Case "Open"
                            'do nothing - serial link remains regardless of trx status
                            'objitem.Text = "<img src='images\delete.png'>"

                        Case "Void"
                            'void can only be done where record is posted
                            If strStatus <> "Posted" Then
                                objItem.Text = ""
                            End If

                        Case Else
                            'check and disable if linkbutton is NOT enabled(included) at Session("Sys_AccessList")
                            'or DISABLE controls if status is cancelled  or posted
                            'applies to EDIT, DELETE, APPROVE, CANCEL, etc. (ALL control links)
                            If session_Sys_AccessList.IndexOf(strStoredproc.ToLower & "_" & objItem.Text.ToLower) < 0 Or
                                                    strStatus = "POSTED" Or
                                                    strStatus = "CANCELLED" Or
                                                    strStatus = "APPROVED" Or
                                                    strStatus = "CANVASSING" Or
                                                    strStatus = "DELIVERED" Or
                                                    strStatus = "COMPLETED" Or
                                                    strStatus = "LIQUIDATED" Or
                                                    strStatus = "DISAPPROVED" Or
                                                    strStatus = "RECEIVED" Then


                                objItem.Text = ""
                            End If
                    End Select

                    aEnableFields_List.Add(i)
                    'add a blank format 
                    aEnableFields_Format.Add("")
                    'add a blank footer 
                    aEnableFields_Footer.Add("")


                Else ' no link controls 
                    'is I on the aEnableField list?
                    If aEnableFields_List.IndexOf(i) >= 0 Then

                        'if YES, disable the edit and delete based on Session("Sys_AccessList")

                    Else
                        'if NOT then hide the item
                        e.Item.Cells(i).Visible = False
                    End If
                End If


            ElseIf e.Item.ItemType = ListItemType.Footer Then
                'get the index from aColumns
                Dim intColumnIndex As Integer = aEnableFields_List.IndexOf(i)

                'is I on the aEnableField list?
                If aEnableFields_List.IndexOf(i) >= 0 Then
                    'is there a specified footer?
                    If aEnableFields_Footer(intColumnIndex) <> "" Then
                        'what kind?

                        'show in bold
                        e.Item.Cells(i).Font.Bold = True

                        If aEnableFields_Footer(intColumnIndex) = "_COUNT_RECORD_" Then
                            'SYSTEM: COUNT RECORDS on this grid
                            If Not dataGrid Is Nothing Then
                                e.Item.Cells(i).Text = "Total record/s : " & FormatNumber(dataGrid.Items.Count, 0)
                            End If


                        ElseIf aEnableFields_Footer(intColumnIndex) = "_SUM_" Or aEnableFields_Footer(intColumnIndex) = "_AVG_" Then
                            'SYSTEM: SUM RECORDS on this grid column
                            If Not dataGrid Is Nothing Then
                                Dim _SUM_Ctr As Integer
                                Dim _SUM_Field As Double = 0
                                Dim _SUM_AllBlank As Boolean = True


                                For _SUM_Ctr = 0 To (dataGrid.Items.Count - 1)

                                    If dataGrid.Items(_SUM_Ctr).Cells(i).Text <> "" And _SUM_AllBlank Then
                                        _SUM_AllBlank = False
                                    End If

                                    If IsNumeric(dataGrid.Items(_SUM_Ctr).Cells(i).Text) Then
                                        _SUM_Field += dataGrid.Items(_SUM_Ctr).Cells(i).Text
                                    End If
                                Next

                                If Not _SUM_AllBlank Then
                                    e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Right 'hardcoded assuming you sum only those numerics ian@20051112
                                    If aEnableFields_Footer(intColumnIndex) = "_SUM_" Then
                                        e.Item.Cells(i).Text = FormatNumber(_SUM_Field, Mid(aEnableFields_Format(intColumnIndex), 2, 1))
                                    Else : aEnableFields_Footer(intColumnIndex) = "_AVG_"
                                        e.Item.Cells(i).Text = FormatNumber(_SUM_Field / dataGrid.Items.Count, Mid(aEnableFields_Format(intColumnIndex), 2, 1))
                                    End If

                                End If

                            End If

                        Else

                            Select Case Left(aEnableFields_Format(intColumnIndex), 1)

                                Case "D" ' Date
                                    Select Case Mid(aEnableFields_Format(intColumnIndex), 2, 1)
                                        Case "L" ' long date
                                            e.Item.Cells(i).Text = FormatDateTime(aEnableFields_Footer(intColumnIndex), DateFormat.LongDate)
                                        Case "S" ' short date
                                            e.Item.Cells(i).Text = FormatDateTime(aEnableFields_Footer(intColumnIndex), DateFormat.ShortDate)
                                        Case "M" ' Long Time
                                            e.Item.Cells(i).Text = FormatDateTime(aEnableFields_Footer(intColumnIndex), DateFormat.LongTime)
                                        Case "O" ' short Time
                                            e.Item.Cells(i).Text = FormatDateTime(aEnableFields_Footer(intColumnIndex), DateFormat.ShortTime)
                                        Case Else 'general date
                                            e.Item.Cells(i).Text = FormatDateTime(aEnableFields_Footer(intColumnIndex), DateFormat.GeneralDate)
                                    End Select

                                Case "C"
                                    Select Case Mid(aEnableFields_Format(intColumnIndex), 2, 1)
                                        Case ""
                                            e.Item.Cells(i).Text = aEnableFields_Footer(intColumnIndex)
                                        Case Else
                                            e.Item.Cells(i).Text = Left(aEnableFields_Footer(intColumnIndex), Mid(aEnableFields_Format(intColumnIndex), 2))
                                    End Select

                                Case "N"
                                    e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Right
                                    Select Case Mid(aEnableFields_Format(intColumnIndex), 2, 1)
                                        Case ""
                                            e.Item.Cells(i).Text = FormatNumber(aEnableFields_Footer(intColumnIndex), 0)
                                        Case Else
                                            e.Item.Cells(i).Text = FormatNumber(aEnableFields_Footer(intColumnIndex), Mid(aEnableFields_Format(intColumnIndex), 2, 1))
                                    End Select

                                Case Else
                                    ' "" goes here - display as is 
                                    e.Item.Cells(i).Text = aEnableFields_Footer(intColumnIndex)
                            End Select
                        End If

                    End If

                Else
                    e.Item.Cells(i).Visible = False
                End If
            End If
        Next

        If i >= e.Item.Cells.Count And
            e.Item.ItemType = ListItemType.Footer Then
            'ian@2004/11/15 
            'clean up this variables to avoid being reused by other calling modules
            aEnableFields_List.Clear()
            aEnableFields_Format.Clear()
            aEnableFields_Footer.Clear()
        End If

    End Sub


    Public Shared Sub DataGrid_ItemDataBound_v2(ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs,
                                                ByVal aEnableFields_Lists As ArrayList,
                                                ByVal aEnableFields_Format As ArrayList)

        'intPictCol is only specifically used for the display of product image 
        'in the product master list

        Dim i As Integer

        For i = 0 To (e.Item.Cells.Count - 1)

            e.Item.Cells(i).VerticalAlign = VerticalAlign.Top

            Dim intColumnIndex As Integer = aEnableFields_Lists.IndexOf(i)

            If e.Item.ItemType = ListItemType.Header And
                intColumnIndex >= 0 Then

                'is there a specified format?
                If aEnableFields_Format(intColumnIndex) <> "" Then
                    'what kind?
                    Select Case Left(aEnableFields_Format(intColumnIndex), 1)

                        Case "N" ' numeric 
                            e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Right
                    End Select

                Else ' left justified by default

                    e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Left
                End If


                'ListItemType.Item Or _
                'e.Item.ItemType = ListItemType.AlternatingItem) And _
                'e.Item.Cells(i).HasControls = False And _
                'intColumnIndex >= 0 Then


            ElseIf (e.Item.ItemType = ListItemType.Item Or
                e.Item.ItemType = ListItemType.AlternatingItem Or
                e.Item.ItemType = ListItemType.SelectedItem) And
                e.Item.Cells(i).HasControls = False And
                intColumnIndex >= 0 Then

                Dim cellValue As String = e.Item.Cells(i).Text

                'is there a specified format?
                If aEnableFields_Format(intColumnIndex) <> "" Then  'And Trim(cellValue) <> ""

                    '20131212 (Ian) [start]: this IF..EndIF solves UI error when nulls (resulting to "&nbsp;") are returned by record set 
                    If cellValue <> "&nbsp;" Then

                        'what kind?
                        Select Case Left(aEnableFields_Format(intColumnIndex), 1)

                            Case "D" ' Date
                                Select Case Mid(aEnableFields_Format(intColumnIndex), 2, 1)
                                    Case "L" ' long date
                                        e.Item.Cells(i).Text = FormatDateTime(cellValue, DateFormat.LongDate)
                                    Case "S" ' short date
                                        e.Item.Cells(i).Text = FormatDateTime(cellValue, DateFormat.ShortDate)
                                    Case Else 'general date
                                        e.Item.Cells(i).Text = FormatDateTime(cellValue, DateFormat.GeneralDate)
                                End Select

                            Case "C" ' character 
                                e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Center
                                Select Case Mid(aEnableFields_Format(intColumnIndex), 2, 1)
                                    Case ""
                                        'e.Item.Cells(i).Text = cellValue 'no need to reverse 
                                    Case Else
                                        e.Item.Cells(i).Text = Left(cellValue, Mid(aEnableFields_Format(intColumnIndex), 2))
                                End Select

                            Case "R" ' character 
                                e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Right
                                Select Case Mid(aEnableFields_Format(intColumnIndex), 2, 1)
                                    Case ""
                                        'e.Item.Cells(i).Text = cellValue 'no need to reverse 
                                    Case Else
                                        e.Item.Cells(i).Text = Left(cellValue, Mid(aEnableFields_Format(intColumnIndex), 2))
                                End Select

                            Case "N" ' numeric 
                                e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Right

                                If Trim(cellValue) <> "" And
                                        cellValue <> "&nbsp;" Then
                                    Select Case Mid(aEnableFields_Format(intColumnIndex), 2, 1)
                                        Case ""
                                            e.Item.Cells(i).Text = FormatNumber(cellValue, 0)
                                        Case Else
                                            e.Item.Cells(i).Text = FormatNumber(cellValue, Mid(aEnableFields_Format(intColumnIndex), 2, 1))
                                    End Select
                                Else
                                    e.Item.Cells(i).Text = ""
                                End If


                            Case "B" ' boolean - true or false 
                                If cellValue.ToLower = "true" Then
                                    e.Item.Cells(i).Text = "<img src='images\checkbox.gif' >"
                                Else
                                    e.Item.Cells(i).Text = " "
                                End If


                            Case "M" ' email link display 
                                If cellValue <> "" And InStr(cellValue, "@") <> 0 Then
                                    e.Item.Cells(i).Text = "<A HREF='mailto:" & cellValue & "'>" & cellValue & "</A>"
                                End If


                            Case "W" ' url link display 
                                If cellValue <> "" Then
                                    e.Item.Cells(i).Text = "<A HREF='http://" & cellValue & "'>" & cellValue & "</A>"
                                End If

                            Case "X" ' the special case specifier
                                Select Case Mid(aEnableFields_Format(intColumnIndex), 2, 1)
                                    Case "1" ' display product pict
                                        If Dir("c:\inetpub\wwwroot\" &
                                                                ConfigurationSettings.AppSettings("appName") &
                                                                "\images\products\" & Trim(e.Item.Cells(i).Text.ToString) &
                                                                ".jpg") <> "" Then
                                            'then display the image
                                            e.Item.Cells(i).Text = e.Item.Cells(i).Text &
                                                                                        "<br><img src='images\products\" &
                                                                                        Trim(e.Item.Cells(i).Text.ToString) &
                                                                                        ".jpg' width='30' alt='Product picture'>"
                                        End If

                                    Case "2" ' mark the entire row if bit=1 
                                        e.Item.Cells(i).Text = " "

                                        If cellValue.ToLower = "true" Then
                                            e.Item.ForeColor = System.Drawing.Color.Gray
                                            'e.Item.ForeColor = System.Drawing.Color.Orange '.LightPink
                                            'e.Item.Font.Italic = True
                                            e.Item.Font.Strikeout = True
                                            'e.Item.
                                        End If

                                    Case "3" 'display counter of ALL ITEMS
                                        e.Item.Cells(i).Text = (e.Item.ItemIndex + 1)

                                    Case "4" 'pads the item with 10 zeros from left
                                        e.Item.Cells(i).Text = e.Item.Cells(i).Text.PadLeft(10, "0")

                                    Case "5" 'display the image whose filename is base on the column value where this is placed
                                        If Trim(cellValue) <> "" And
                                        cellValue <> "&nbsp;" And
                                        Dir("c:\inetpub\wwwroot\unizap\images\products\" & cellValue & ".jpg") <> "" Then
                                            e.Item.Cells(i).Text = "<A target='_blank' HREF='images/products/" & cellValue & ".jpg' >" & "<img  width='40' alt='Product photo.' src ='images/products/" & cellValue & ".jpg' > " & "</A>"
                                            e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Center
                                        Else
                                            e.Item.Cells(i).Text = ""
                                        End If

                                    Case "6" ' mark the entire row if bit=1 
                                        e.Item.Cells(i).Text = " "

                                        If cellValue.ToLower <> "" Then
                                            e.Item.ForeColor = System.Drawing.Color.FromName(cellValue)
                                            'e.Item.BackColor = System.Drawing.Color.FromName(cellValue)
                                            ' System.Drawing.Color.Gray
                                            'e.Item.ForeColor = System.Drawing.Color.Orange '.LightPink
                                            'e.Item.Font.Italic = True
                                            'e.Item.Font.Strikeout = True
                                            'e.Item.
                                        End If

                                    Case "7" 'display the image whose filename is base on the column value where this is placed
                                        If Trim(cellValue) <> "" And cellValue <> "&nbsp;" Then

                                            e.Item.Cells(i).Text = "<A target='_blank' HREF='" & cellValue & "' >" & Mid(aEnableFields_Format(intColumnIndex), 3) & "</A>"
                                            'aEnableFields_Format(intColumnIndex)
                                            'mid(aEnableFields_Format(intColumnIndex), 3,3)
                                            e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Center
                                        Else
                                            e.Item.Cells(i).Text = ""
                                        End If

                                    Case "8" ' mark the entire row if bit=1 
                                        e.Item.Cells(i).Text = " "

                                        If cellValue.ToLower <> "" Then
                                            'e.Item.ForeColor = System.Drawing.Color.FromName(cellValue)
                                            e.Item.BackColor = System.Drawing.Color.FromName(cellValue)
                                            ' System.Drawing.Color.Gray
                                            'e.Item.ForeColor = System.Drawing.Color.Orange '.LightPink
                                            'e.Item.Font.Italic = True
                                            'e.Item.Font.Strikeout = True
                                            'e.Item.
                                        End If

                                End Select


                            Case Else
                                ' "" goes here - display as is 
                                'e.Item.Cells(i).Text = aEnableFields_Footer(intColumnIndex) 'no need to reverse 
                        End Select

                    Else
                        e.Item.Cells(i).Text = ""

                    End If
                    ' 20131212 (Ian) [end]: this IF..EndIF solves UI error when nulls (resulting to "&nbsp;") are returned by record set                     

                End If
            End If
        Next

    End Sub


    Public Shared Sub DataGrid_ItemDataBound(ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs,
                                               Optional ByVal intPictCol As Integer = 0)

        'intPictCol is only specifically used for the display of product image 
        'in the product master list

        Dim i As Integer

        For i = 0 To (e.Item.Cells.Count - 1)

            e.Item.Cells(i).VerticalAlign = VerticalAlign.Top

            If (e.Item.ItemType = ListItemType.Item Or
                e.Item.ItemType = ListItemType.AlternatingItem) And
                e.Item.Cells(i).HasControls = False Then

                'e.Item.Cells(i).VerticalAlign = VerticalAlign.Top

                Dim thisValue As String = e.Item.Cells(i).Text

                If IsNumeric(thisValue) Then
                    'numeric mods

                    If InStr(thisValue, ".") <> 0 Then

                        e.Item.Cells(i).Text = FormatNumber(e.Item.Cells(i).Text)
                        e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Right
                    End If

                ElseIf InStr(thisValue, "@") <> 0 Then
                    'must be an email address?
                    'If IsValidEmail(thisValue) Then
                    e.Item.Cells(i).Text = "<A HREF='mailto:" & thisValue & "'>" & thisValue & "</A>"
                    'End If

                ElseIf thisValue.ToLower = "true" Or thisValue.ToLower = "false" Then
                    'boolean mods
                    If thisValue = True Then
                        e.Item.Cells(i).Text = "<img src='images\checkbox.gif' >"
                    Else
                        e.Item.Cells(i).Text = " "
                    End If
                End If

                'condition for displaying the product image
                If intPictCol <> 0 And i = intPictCol Then

                    'does the file exist?
                    If Dir("c:\inetpub\wwwroot\" &
                        ConfigurationSettings.AppSettings("appName") &
                        "\images\products\" & Trim(e.Item.Cells(i).Text.ToString) &
                        ".jpg") <> "" Then
                        'then display the image
                        e.Item.Cells(i).Text = e.Item.Cells(i).Text &
                                                                    "<br><img src='images\products\" &
                                                                    Trim(e.Item.Cells(i).Text.ToString) &
                                                                    ".jpg' width='30' alt='Product picture'>"
                    End If

                End If

            End If


        Next
    End Sub
    Public Shared Sub DataGrid_ItemCreated_v3(ByVal e As System.Web.UI.WebControls.DataGridItemEventArgs,
                                        ByVal aColumns As Array,
                                        ByVal aHeaders As Array,
                                        ByVal aFormats As Array,
                                        ByVal aSortKeys As Array,
                                        ByVal aFooters As Array,
                                        ByVal aEnableFields_List As ArrayList,
                                        ByVal aEnableFields_Format As ArrayList,
                                        ByVal aEnableFields_Footer As ArrayList,
                                        ByVal session_SortKey As String,
                                        ByVal strStoredproc As String,
                                        ByVal session_Sys_AccessList As ArrayList,
                                        Optional ByVal strStatus As String = "",
                                        Optional ByVal dataGrid As DataGrid = Nothing)
        'generic handler for each item(ROW) created

        'loop counter
        Dim i As Integer

        'loop though each cells(columns of that item(ROW)) created regardless of type
        For i = 0 To (e.Item.Cells.Count - 1)
            'if type is header
            If e.Item.ItemType = ListItemType.Header Then
                If e.Item.Cells(i).HasControls Then

                    'center the header
                    e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Center

                    'convert to the item to link button
                    Dim objItem As LinkButton
                    objItem = CType(e.Item.Cells(i).Controls(0), LinkButton)

                    'get the item's index from aColumns
                    Dim intColumnIndex As Integer = Array.IndexOf(aColumns, objItem.Text)

                    'is the header item NOT on the aColumn list?
                    If intColumnIndex < 0 Then
                        'then hide
                        e.Item.Cells(i).Visible = False

                    Else 'the column is in the display (aColumns)list 
                        'then add to enablefield list (for later enabling of items in this field)
                        'e.Item.Cells(i).Visible = true by default
                        aEnableFields_List.Add(i)
                        'add the format specified 
                        aEnableFields_Format.Add(aFormats(intColumnIndex))
                        'add the footer specified 
                        aEnableFields_Footer.Add(aFooters(intColumnIndex))
                        'display the desired header
                        objItem.Text = aHeaders(intColumnIndex)

                        'is there a sort key 
                        If aSortKeys(intColumnIndex) <> "" Then
                            'is the aSortKeys(intColumnIndex) = session("SortKey") (the current sort key)
                            If aSortKeys(intColumnIndex) = session_SortKey Then
                                'disable the sortability and mark the header
                                e.Item.Cells(i).Text = aHeaders(intColumnIndex) &
                                "<img src='images\greenarrow.gif' alt='Records are sorted by this column.'>"

                            Else
                                'pass the desired sort key 
                                objItem.CommandArgument = aSortKeys(intColumnIndex)

                                'if the column is tagged as sortable ONLY (not searchable)
                                If Left(objItem.CommandArgument, 1) = "*" Then
                                    'enhance the tooltip
                                    objItem.ToolTip = "Sort by this column. Search feature on this column (along with others tagged with *) is disabled."
                                Else
                                    objItem.ToolTip = "Sort by this column."
                                End If
                            End If

                        Else
                            'disable the sortability
                            e.Item.Cells(i).Text = aHeaders(intColumnIndex)
                        End If
                    End If
                Else
                End If



            ElseIf e.Item.ItemType = ListItemType.Item Or
                e.Item.ItemType = ListItemType.AlternatingItem Or
                e.Item.ItemType = ListItemType.SelectedItem Then   'items goes here


                'does it have linkbuttons?
                If e.Item.Cells(i).HasControls Then

                    'convert the item to a link button
                    Dim objItem As LinkButton
                    objItem = CType(e.Item.Cells(i).Controls(0), LinkButton)

                    'diff cases and hardcodings for the item links
                    Select Case objItem.Text
                        Case "Serial"
                            'do nothing - serial link remains regardless of trx status

                        Case "Void"
                            'void can only be done where record is posted
                            If strStatus <> "Posted" Then
                                objItem.Text = ""
                            End If

                        Case Else
                            'check and disable if linkbutton is NOT enabled(included) at Session("Sys_AccessList")
                            'or DISABLE controls if status is cancelled  or posted
                            'applies to EDIT, DELETE, APPROVE, CANCEL, etc. (ALL control links)
                            If session_Sys_AccessList.IndexOf(strStoredproc.ToLower & "_" & objItem.Text.ToLower) < 0 Or
                                                    strStatus = "Posted" Or
                                                    strStatus = "Cancelled" Or
                                                    strStatus = "Approved" Or
                                                    strStatus = "Rejected" Then

                                objItem.Text = ""
                            End If
                    End Select

                    aEnableFields_List.Add(i)
                    'add a blank format 
                    aEnableFields_Format.Add("")
                    'add a blank footer 
                    aEnableFields_Footer.Add("")


                Else ' no link controls 
                    'is I on the aEnableField list?
                    If aEnableFields_List.IndexOf(i) >= 0 Then

                        'if YES, disable the edit and delete based on Session("Sys_AccessList")

                    Else
                        'if NOT then hide the item
                        e.Item.Cells(i).Visible = False
                    End If
                End If


            ElseIf e.Item.ItemType = ListItemType.Footer Then
                'get the index from aColumns
                Dim intColumnIndex As Integer = aEnableFields_List.IndexOf(i)

                'is I on the aEnableField list?
                If aEnableFields_List.IndexOf(i) >= 0 Then
                    'is there a specified footer?
                    If aEnableFields_Footer(intColumnIndex) <> "" Then
                        'what kind?

                        'show in bold
                        e.Item.Cells(i).Font.Bold = True

                        If aEnableFields_Footer(intColumnIndex) = "_COUNT_RECORD_" Then
                            'SYSTEM: COUNT RECORDS on this grid
                            If Not dataGrid Is Nothing Then
                                e.Item.Cells(i).Text = "TOTAL"
                            End If


                        ElseIf aEnableFields_Footer(intColumnIndex) = "_SUM_" Or aEnableFields_Footer(intColumnIndex) = "_AVG_" Then
                            'SYSTEM: SUM RECORDS on this grid column
                            If Not dataGrid Is Nothing Then
                                Dim _SUM_Ctr As Integer
                                Dim _SUM_Field As Double = 0
                                Dim _SUM_AllBlank As Boolean = True


                                For _SUM_Ctr = 0 To (dataGrid.Items.Count - 1)

                                    If dataGrid.Items(_SUM_Ctr).Cells(i).Text <> "" And _SUM_AllBlank Then
                                        _SUM_AllBlank = False
                                    End If

                                    If IsNumeric(dataGrid.Items(_SUM_Ctr).Cells(i).Text) Then
                                        _SUM_Field += dataGrid.Items(_SUM_Ctr).Cells(i).Text
                                    End If
                                Next

                                If Not _SUM_AllBlank Then
                                    e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Right 'hardcoded assuming you sum only those numerics ian@20051112
                                    If aEnableFields_Footer(intColumnIndex) = "_SUM_" Then
                                        e.Item.Cells(i).Text = FormatNumber(_SUM_Field, Mid(aEnableFields_Format(intColumnIndex), 2, 1))
                                    Else : aEnableFields_Footer(intColumnIndex) = "_AVG_"
                                        e.Item.Cells(i).Text = FormatNumber(_SUM_Field / dataGrid.Items.Count, Mid(aEnableFields_Format(intColumnIndex), 2, 1))
                                    End If

                                End If

                            End If

                        Else

                            Select Case Left(aEnableFields_Format(intColumnIndex), 1)

                                Case "D" ' Date
                                    Select Case Mid(aEnableFields_Format(intColumnIndex), 2, 1)
                                        Case "L" ' long date
                                            e.Item.Cells(i).Text = FormatDateTime(aEnableFields_Footer(intColumnIndex), DateFormat.LongDate)
                                        Case "S" ' short date
                                            e.Item.Cells(i).Text = FormatDateTime(aEnableFields_Footer(intColumnIndex), DateFormat.ShortDate)
                                        Case "M" ' Long Time
                                            e.Item.Cells(i).Text = FormatDateTime(aEnableFields_Footer(intColumnIndex), DateFormat.LongTime)
                                        Case "O" ' short Time
                                            e.Item.Cells(i).Text = FormatDateTime(aEnableFields_Footer(intColumnIndex), DateFormat.ShortTime)
                                        Case Else 'general date
                                            e.Item.Cells(i).Text = FormatDateTime(aEnableFields_Footer(intColumnIndex), DateFormat.GeneralDate)
                                    End Select

                                Case "C"
                                    e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Center
                                    Select Case Mid(aEnableFields_Format(intColumnIndex), 2, 1)
                                        Case "C"
                                            e.Item.Cells(i).Text = aEnableFields_Footer(intColumnIndex)
                                        Case Else
                                            e.Item.Cells(i).Text = Left(aEnableFields_Footer(intColumnIndex), Mid(aEnableFields_Format(intColumnIndex), 2))
                                    End Select

                                Case "N"
                                    e.Item.Cells(i).HorizontalAlign = HorizontalAlign.Right
                                    Select Case Mid(aEnableFields_Format(intColumnIndex), 2, 1)
                                        Case ""
                                            e.Item.Cells(i).Text = FormatNumber(aEnableFields_Footer(intColumnIndex), 0)
                                        Case Else
                                            e.Item.Cells(i).Text = FormatNumber(aEnableFields_Footer(intColumnIndex), Mid(aEnableFields_Format(intColumnIndex), 2, 1))
                                    End Select
                                Case Else
                                    ' "" goes here - display as is 
                                    e.Item.Cells(i).Text = aEnableFields_Footer(intColumnIndex)
                            End Select
                        End If

                    End If

                Else
                    e.Item.Cells(i).Visible = False
                End If
            End If
        Next


        If i >= e.Item.Cells.Count And _
            e.Item.ItemType = ListItemType.Footer Then
            'ian@2004/11/15 
            'clean up this variables to avoid being reused by other calling modules
            aEnableFields_List.Clear()
            aEnableFields_Format.Clear()
            aEnableFields_Footer.Clear()
        End If

    End Sub

    Public Shared Function IsValidEmail(ByVal strIn As String) As Boolean
        ' Return true if strIn is in valid e-mail format.
        Dim validator1 As String = "^([0-9a-zA-Z]([-.\w]*[0-9a-zA-Z])*@(([0-9a-zA-Z])+([-\w]*[0-9a-zA-Z])*\.)+[a-zA-Z]{2,9})$"
        Dim validator2 As String = "^([\w-\.]+)@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.)|(([\w-]+\.)+))([a-zA-Z]{2,4}|[0-9]{1,3})(\]?)$"


        Return Regex.IsMatch(strIn, (validator1))
    End Function

    Public Shared Sub SaveToAuditTrail_v2(ByVal strSys_User, _
                                    ByVal strSys_Event, _
                                    ByVal strSys_Table, _
                                    ByVal strSys_Reference, _
                                    ByVal strSys_Sub_Ref, _
                                    ByVal intHDR_ID, _
                                    ByVal intDTL_ID, _
                                    ByVal intB_ID, _
                                    ByVal intOB_ID)
        'saves to audit trail

        Dim objConnection As SqlConnection = Sys_Class.NewConnection()
        Dim objCommand As New SqlCommand("Sys_Audit_Save", objConnection)
        objCommand.CommandType = CommandType.StoredProcedure
        objCommand.Parameters.Add("@Sys_User", strSys_User)
        objCommand.Parameters.Add("@Sys_Event", strSys_Event)
        objCommand.Parameters.Add("@Sys_Table", strSys_Table)
        objCommand.Parameters.Add("@Sys_Reference", strSys_Reference)
        objCommand.Parameters.Add("@Sys_Sub_Ref", strSys_Sub_Ref)
        objCommand.Parameters.Add("@hdr_id", intHDR_ID)
        objCommand.Parameters.Add("@dtl_id", intDTL_ID)
        objCommand.Parameters.Add("@b_id", intB_ID)
        objCommand.Parameters.Add("@ob_id", intOB_ID)
        objConnection.Open()
        objCommand.ExecuteNonQuery()
        objConnection.Close()
    End Sub

    Public Shared Sub ShowMessage(ByVal page As Page, ByVal title As String, ByVal message As String, ByVal type As String)
        Dim script As String = String.Empty
        Dim panelClass As String = ""
        Dim titleColorClass As String = ""

        Select Case type.ToLower()
            Case "success"
                panelClass = "w3-green"
                titleColorClass = "w3-text-white"
            Case "info"
                panelClass = "w3-blue"
                titleColorClass = "w3-text-white"
            Case "warning"
                panelClass = "w3-yellow"
                titleColorClass = "w3-text-black"
            Case "error"
                panelClass = "w3-red"
                titleColorClass = "w3-text-white"
            Case Else
                panelClass = "w3-light-grey"
                titleColorClass = "w3-text-black"
        End Select

        ' JavaScript to update the alert panel and display it
        script = "<script type='text/javascript'>" &
                 "document.addEventListener('DOMContentLoaded', function() {" &
                 "   var alertPanel = document.getElementById('alertPanel');" &
                 "   var lblAlertTitle = document.getElementById('lblAlertTitle');" &
                 "   var lblAlertMessage = document.getElementById('lblAlertMessage');" &
                 "   var btnCloseAlert = document.getElementById('btnCloseAlert');" &
                 "   if (alertPanel && lblAlertTitle && lblAlertMessage && btnCloseAlert) {" &
                 "       alertPanel.className = 'w3-panel w3-card-4 w3-display-container ' + '" & panelClass & "';" &
                 "       lblAlertTitle.innerHTML = '<b class=""w3-large " & titleColorClass & """>" & title.Replace("'", "\'") & "</b>';" &
                 "       lblAlertMessage.innerHTML = '" & message.Replace("'", "\'").Replace(vbCrLf, "<br/>") & "';" &
                 "       alertPanel.style.display = 'block';" &
                 "       btnCloseAlert.onclick = function() { alertPanel.style.display = 'none'; };" &
                 "   }" &
                 "});" &
                 "</script>"

        ' Register the startup script to execute after the page loads
        page.ClientScript.RegisterStartupScript(page.GetType(), "ShowMessageScript", script)
    End Sub
End Class

