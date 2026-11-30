<%@ Page Language="vb" AutoEventWireup="false" Codebehind="inv_itemdtl_list.aspx.vb" Inherits="mimi.inv_itemdtl_list" %>
<%@ Register TagPrefix="ew" Namespace="eWorld.UI" Assembly="eWorld.UI, Version=1.9.0.0, Culture=neutral, PublicKeyToken=24d65337282035f2" %>
<!DOCTYPE HTML>
<HTML>
	<HEAD>
		<!-- #include file ="html\HTMLTitle.html" -->
		<!-- #include file ="html\MetaAndLinkStylesheet.html" -->
		<script src="js/jqueryui/1.12.1/jquery-ui.min.js"></script>
		<script src="js/jquery.draggableTouch.js"></script>
		<style>
			#mydivheader {				
				cursor: move;
				z-index: 10;								
			}
			p {
				font-size: 14px !important;
				color: black;
			}
			.btnImg {
				height: 30px;				
			}
			.myForm {
				margin: auto;
				position: absolute;
				z-index: 10;
				background-color: #f1f1f1;
			}
			/* Modal styles */
			.w3-modal {
				z-index: 20;
				display: none;
				padding-top: 100px;
				position: fixed;
				left: 0;
				top: 0;
				width: 100%;
				height: 100%;
				overflow: auto;
				background-color: rgb(0,0,0);
				background-color: rgba(0,0,0,0.4);
			}
			.w3-modal-content {
				margin: auto;
				background-color: #fff;
				position: relative;
				padding: 0;
				width: 400px;
				box-shadow: 0 4px 8px 0 rgba(0,0,0,0.2),0 6px 20px 0 rgba(0,0,0,0.19);
			}
			.w3-modal-header {
				padding: 10px 16px;
				background-color: #5cb85c;
				color: white;
			}
			.w3-modal-body {
				padding: 16px;
			}
			.w3-modal-footer {
				padding: 10px 16px;
				background-color: #f1f1f1;
			}
		</style>
	</HEAD>
	<!-- #include file ="html\BodyColor.html" -->
		<!-- #include file ="html\TopContainerMenu.html" -->
		<!-- #include file ="html\SideBarMenu.html" -->
		<FORM id="Form1" style="FONT: menu" method="post" runat="server">
			<!-- !PAGE CONTENT! Main Div -->
			<div id="main" class="w3-container w3-main" style="MARGIN-TOP: 43px">
				<!-- Header -->
				<div style="MARGIN-TOP: 30px">
					<h5 class="w3-left"><b><i class="fas fa-file-invoice"></i>&nbsp;Receiving Items</b></h5>
				</div>
				<!-- End Header -->
				<!-- #include file ="html\AlertPanel.html" -->
				<!-- Input Form -->
				<asp:panel id="panelForm" style="Z-INDEX: 0" runat="server" Visible="False">										
					<DIV id="id01" class="w3-card-4 w3-third myForm">
						<HEADER class="w3-light-grey w3-display-container w3-responsive" style="display:none">													
							<H4 class="w3-center">
								<asp:label id="lblMode" runat="server" Visible="true"></asp:label>
								<asp:textbox id="txtFormAction" runat="server" Visible="true"></asp:textbox>
							</H4>
						</HEADER>
						<DIV class="w3-medium" id="mydivheader">
							<asp:button id="btnX" CssClass="w3-button w3-large w3-hover-red w3-right" runat="server" Text="x"></asp:button>
							<P style="display:none"><LABEL><B>Ref#</B></LABEL>
								<asp:label id="lblID" runat="server" CssClass="w3-tag w3-red"></asp:label>
							</P>
							<div class="w3-container">
								<div class="w3-row">
									<div class="w3-half" style="display:none">
										<LABEL><B>P.O. Qty</B></LABEL>&nbsp;
										<asp:label id="lblPO_Qty" runat="server"></asp:label>&nbsp;
									</div>									
									<div class="w3-half">
										<LABEL><B>Total Qty</B></LABEL>&nbsp;
										<asp:label id="lblTotalReceived_Qty" runat="server"></asp:label>
									</div>
								</div>																
							</div>
							<br>		
							<div class="w3-container">
								<div class="w3-row">
									<div class="w3-half" style="display:none">
										<LABEL><B>P.O. Date</B></LABEL>&nbsp;
										<asp:label id="lblPO_Date" runat="server"></asp:label>
									</div>
									<div>
										<LABEL><B>Item Desc</B></LABEL><BR>
										<asp:label id="lblItem" runat="server"></asp:label>
									</div>
								</div>
							</div>
							<br>
							<div class="w3-container">
								<div class="w3-row">
									<div class="w3-half">
										<LABEL><B>Serial #</B></LABEL><BR>
										<asp:textbox id="txtSerial" runat="server" Placeholder="type here..." CssClass="w3-input" onkeypress="return clickButton(event,'btnSave')"></asp:textbox>
									</div>
									<div class="w3-half">										
										<LABEL><B>Received Date</B></LABEL>
										<ew:calendarpopup required tabIndex="3" id="calReceivedDate" style="Z-INDEX: 0" runat="server" Width="53%"
											Height="30px" ShowGoToToday="True" CalendarLocation="Bottom" AllowArbitraryText="False" DisableTextboxEntry="False"
											ImageUrl="images/calendar-icon-mac.jpg" ControlDisplay="TextBoxImage" Enabled="False">
											<WeekdayStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="White"></WeekdayStyle>
											<MonthHeaderStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="#8080FF"></MonthHeaderStyle>
											<OffMonthStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Gray"
												BackColor="AntiqueWhite"></OffMonthStyle>
											<GoToTodayStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="White"></GoToTodayStyle>
											<TodayDayStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="LightGoldenrodYellow"></TodayDayStyle>
											<DayHeaderStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="MediumSeaGreen"></DayHeaderStyle>
											<WeekendStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="LightGray"></WeekendStyle>
											<SelectedDateStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="Yellow"></SelectedDateStyle>
											<ClearDateStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="White"></ClearDateStyle>
											<HolidayStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="White"></HolidayStyle>
										</ew:calendarpopup>
									</div>
								</div>								
							</div>	
							<div class="w3-container" style="display:none;">
								<div class="w3-row">
									<div class="w3-half">
										<LABEL><B>Engine #</B></LABEL><BR>
										<asp:textbox id="txtEngineNo" runat="server" Placeholder="type here..." CssClass="w3-input w3-border" onkeypress="return clickButton(event,'btnSave')"></asp:textbox>
									</div>
									<div class="w3-half">
										<LABEL><B>Frame #</B></LABEL><BR>
										<asp:textbox id="txtFrameNo" runat="server" Placeholder="type here..." CssClass="w3-input w3-border" onkeypress="return clickButton(event,'btnSave')"></asp:textbox>
									</div>
								</div>
							</div>	
							<div class="w3-container" style="display:none;">
								<div class="w3-row">
									<div class="w3-half">
										<LABEL><B>Color</B></LABEL><BR>
										<asp:textbox id="txtColor" runat="server" Placeholder="type here..." CssClass="w3-input w3-border" onkeypress="return clickButton(event,'btnSave')"></asp:textbox>
									</div>
									<div class="w3-half">
										<LABEL><B>Model #</B></LABEL><BR>
										<asp:textbox id="txtModelNo" runat="server" Placeholder="type here..." CssClass="w3-input w3-border" onkeypress="return clickButton(event,'btnSave')"></asp:textbox>
									</div>
								</div>
							</div>	
							<div class="w3-container" style="display:none;">
								<div class="w3-row">
									<div class="w3-half">
										<LABEL><B>Chasis #</B></LABEL><BR>
										<asp:textbox id="txtChasisNo" runat="server" Placeholder="type here..." CssClass="w3-input w3-border" onkeypress="return clickButton(event,'btnSave')"></asp:textbox>
									</div>
									<div class="w3-half">
										<LABEL><B>Remarks</B></LABEL><BR>
										<asp:textbox id="txtRemarks" runat="server" Placeholder="type here..." CssClass="w3-input w3-border" onkeypress="return clickButton(event,'btnSave')"></asp:textbox>
									</div>
								</div>
							</div>																
							<div class="w3-container" style="display:true;">
								<div class="w3-row">
									<div class="w3-half">
										<asp:CheckBox id="chbNoExpiryDate" runat="server" Text=" w/o Expiry" Checked="True" AutoPostBack="True"></asp:CheckBox>&nbsp;
									</div>
									<div class="w3-half">
										<LABEL><B>Expiry Date</B></LABEL>
										<ew:calendarpopup required tabIndex="4" id="calExpiryDate" style="Z-INDEX: 0" runat="server" Width="53%"
											Height="30px" ShowGoToToday="True" CalendarLocation="Bottom" AllowArbitraryText="False" DisableTextboxEntry="False"
											ImageUrl="images/calendar-icon-mac.jpg" ControlDisplay="TextBoxImage" Enabled="False">
											<WeekdayStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="White"></WeekdayStyle>
											<MonthHeaderStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="#8080FF"></MonthHeaderStyle>
											<OffMonthStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Gray"
												BackColor="AntiqueWhite"></OffMonthStyle>
											<GoToTodayStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="White"></GoToTodayStyle>
											<TodayDayStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="LightGoldenrodYellow"></TodayDayStyle>
											<DayHeaderStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="MediumSeaGreen"></DayHeaderStyle>
											<WeekendStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="LightGray"></WeekendStyle>
											<SelectedDateStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="Yellow"></SelectedDateStyle>
											<ClearDateStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="White"></ClearDateStyle>
											<HolidayStyle Font-Size="Medium" Font-Names="Verdana,Helvetica,Tahoma,Arial" ForeColor="Black"
												BackColor="White"></HolidayStyle>
										</ew:calendarpopup>
									</div>
								</div>
							</div>
							<br>
							<div class="w3-container">
								<div class="w3-row">
									<div class="w3-half">
										<LABEL><B>Received Qty</B></LABEL><BR>
											<asp:textbox id="txtActualQty" runat="server" required Cssclass="w3-input w3-border" onkeypress="return clickButton(event,'btnSave')"></asp:textbox>
									</div>
									<div class="w3-half">
										<LABEL><B>Free Qty Received</B></LABEL><BR>
											<asp:textbox id="txtFreeQty" runat="server" required Cssclass="w3-input w3-border" onkeypress="return clickButton(event,'btnSave')"></asp:textbox>
									</div>
								</div>	
							</div>	
							<br>						
							<asp:panel id="panelCost" style="Z-INDEX: 0" runat="server" Visible="False">
								<div class="w3-container">
									<P><LABEL><B>Cost</B></LABEL><BR>
										<asp:textbox id="txtCost" runat="server" Placeholder="type here..." CssClass="w3-input" onkeypress="return clickButton(event,'btnSave')"></asp:textbox>
									</P>
								</div>	
							</asp:panel>																									
						</DIV>
						<FOOTER class="w3-container"> <!-- #include file ="html\btnSave-btnCancel-lblMessage.html" --></FOOTER>
					</DIV>
				</asp:panel>
				<!-- End Input Form -->
				<!-- Import CSV Modal -->
				<div id="importModal" class="w3-modal">
					<div class="w3-modal-content">
						<div class="w3-modal-header">
							<h4>Import CSV File</h4>
						</div>
						<div class="w3-modal-body">
							<p>
								<LABEL><B>Select CSV File</B></LABEL><BR>
								<asp:FileUpload ID="fileUploadCSV" runat="server" CssClass="w3-input w3-border" />
							</p>
							<p>
								<asp:Label ID="lblModalValidate" runat="server" CssClass="w3-text-red" Visible="False"></asp:Label>
							</p>
						</div>
						<div class="w3-modal-footer">
							<asp:Button ID="btnImportSubmit" runat="server" Text="Import" CssClass="w3-button w3-green" OnClientClick="return validateCSVFile();" />
							<button type="button" class="w3-button w3-red" onclick="closeModal();">Cancel</button>
						</div>
					</div>
				</div>
				<!-- End Import CSV Modal -->
				<asp:panel id="panelGrid" style="Z-INDEX: 0;" runat="server" Visible="True">
				<!-- Header -->
				<div class="w3-row">
					<div class="w3-third">
						<div class="w3-container w3-teal">
							<div style="display:none">								
								<asp:hyperlink id="hlViewFullHistory" class="s6 w3-tag w3-khaki w3-margin-top w3-bar-item" runat="server"
								Target="_blank" ToolTip="View transaction history. ">View Full History</asp:hyperlink>								
								<asp:button id="btnBackToList" CssClass="Style: Class= w3-btn w3-ripple w3-khaki w3-bar-item w3-margin-top w3-mobile w3-right"
								runat="server" Text="Back to list"></asp:button>
							</div>
							<p>
								<asp:ImageButton id="btnBackImg" runat="server" ImageUrl="images/backarrow.png" Tooltip="Back To List" CssClass="btnImg w3-hover-opacity w3-bar-item w3-left" />								
							</p>										
							<br>																											
							<hr class="w3-bottombar w3-border-khaki">							
							<p>
								Status:&nbsp;
								<asp:label id="lblStatus" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True">0</asp:label>
								<asp:label id="lblPRStatus" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True" Visible="False">0</asp:label>
							</p>																																				
							<p>
								PO #:&nbsp;
								<asp:label id="lblPRCode" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True">0</asp:label>
								<asp:label id="lblIsPO" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True" Visible="False">0</asp:label>
							</p>
							<p style="display:none">
								PO Date:&nbsp;
								<asp:label id="lblPRID" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True">0</asp:label>
								<asp:label id="lblPRDate" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True">0</asp:label>
							</p>							
							<p style="display:none">
								Warehouse:&nbsp;
								<asp:label id="lblWarehouse" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True"></asp:label>								
							</p>							
							<div style="display:none">
								Supplier Name:&nbsp;
								<asp:label id="lblVendorName" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True"></asp:label>&nbsp;|
								<asp:label id="lblVendorCode" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True"></asp:label>								
								<p>
									P.O. Qty:&nbsp;
									<asp:label id="lblPOQty" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True"></asp:label>								
								</p>
								<p>
									Payable Amount:&nbsp;
									<asp:label id="lblNetPayable" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True"></asp:label>								
								</p>	
							</div>
							<p>
								Item Desc:&nbsp;
								<asp:label id="lblItemName" class="w3-rest s6 w3-medium w3-red" runat="server" Font-Bold="True"></asp:label>&nbsp;|
								<asp:label id="lblItemCode" class="w3-rest s6 w3-medium w3-red" runat="server" Font-Bold="True"></asp:label>
							</p>														
							<p>
								Received Qty:&nbsp;
								<asp:label id="lblTotalReceivedQty" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True"></asp:label>								
							</p>
							<p>
								Free Qty:&nbsp;
								<asp:label id="lblTotalFreeQty" class="w3-rest s6 w3-medium" runat="server" Font-Bold="True"></asp:label>								
							</p>																				
							<p>
								Note:&nbsp;
								<asp:textbox id="txtNote" runat="server" CssClass="w3-input w3-border w3-white" TextMode="MultiLine" Maxlength="1000" Enabled="False"></asp:textbox>
							</p>						
						</div>
						<!-- End Header -->
					</div>
					<div class="w3-rest w3-padding w3-mobile">
						<div style="display:none">
							<asp:LinkButton id="btnPrint" CssClass="w3-btn w3-ripple w3-indigo w3-bar-item w3-mobile"
							runat="server" Visible="False"><i class="fas fa-print"></i>&nbsp;Receiving Report</asp:LinkButton>												
							<!-- #include file ="html\SearchAndButtons.html" -->
						</div>
						<p>
							<asp:ImageButton id="btnAddImg" runat="server" ImageUrl="images/additem.png" Tooltip="New Record" CssClass="btnImg w3-bar-item w3-hover-opacity" />
							<asp:ImageButton id="btnImportImg" runat="server" ImageUrl="images/import_csv.png" Tooltip="Import CSV" CssClass="btnImg w3-bar-item w3-hover-opacity" OnClientClick="openModal(); return false;" />
							<asp:ImageButton id="btnDeleteAllImg" runat="server" ImageUrl="images/delete_all.png" Tooltip="Delete All Records" CssClass="btnImg w3-bar-item w3-hover-opacity w3-right" OnClientClick="return confirm('Are you sure you want to delete all records for this item?');" />
							<asp:ImageButton id="btnDownloadTemplateImg" runat="server" ImageUrl="images/csv_template.png" Tooltip="Download CSV Template" CssClass="btnImg w3-bar-item w3-hover-opacity w3-right" OnClientClick="downloadCSVTemplate(); return false;" />
						</p>
						<p>
							<!-- Sys Group Table -->
							<div class="w3-responsive">
								<TABLE id="tblGroupList" class="w3-table-all w3-hoverable" cellSpacing="0" cellPadding="2"
									border="0">
									<tr>
										<th>
											<asp:datagrid id="DataGrid" runat="server" ShowFooter="True" CellPadding="3" Width="100%" Height="24px"
												BackColor="White" BorderWidth="1px" BorderColor="#999999" AllowSorting="True" GridLines="Vertical"
												BorderStyle="None">
												<FooterStyle ForeColor="White" BackColor="#708090"></FooterStyle>
												<SelectedItemStyle Font-Bold="True" ForeColor="Black" CssClass="w3-pale-blue" BackColor="Green"></SelectedItemStyle>
												<EditItemStyle></EditItemStyle>
												<AlternatingItemStyle BackColor="White"></AlternatingItemStyle>
												<ItemStyle ForeColor="Black" BackColor="#EEEEEE"></ItemStyle>
												<HeaderStyle Font-Bold="True" ForeColor="White" BackColor="#708090"></HeaderStyle>
												<Columns>
													<asp:EditCommandColumn ButtonType="LinkButton" UpdateText="Update" CancelText="Cancel" EditText="Edit"></asp:EditCommandColumn>
													<asp:ButtonColumn Text="Delete" CommandName="Delete"></asp:ButtonColumn>												
												</Columns>
												<PagerStyle HorizontalAlign="Center" ForeColor="Black" BackColor="#999999" Mode="NumericPages"></PagerStyle>
											</asp:datagrid>
										</th>
									</tr>
								</TABLE>
							</div>
							<!-- End Sys Group Table -->
						</p>						
					</div>
				</div>
				</asp:panel>
			</div>
			<!-- End !PAGE CONTENT! Main Div -->
			<!-- End Div Main -->
		</FORM>
		<script src="js/MyJS.js"></script>
		<script>        
            // Function to Disable comma when typing
            $('#txtActualQty,#txtFreeQty').on('input', function (event) {
                var currentValue = $(this).val();
                var newValue = currentValue.replace(/[^\d.]/g, '');
                $(this).val(newValue);
            });

            $(function () { $("#id01").draggable(); });

            $(document).ready(function () {
                $(".w3-input:text").focus(function () { $(this).select(); });
            });

            // Function to auto-format the date when typing
            $('#calReceivedDate, #calExpiryDate').keyup(function (e) {
                if (e.keyCode != 193 && e.keyCode != 111) {
                    console.log(e.keyCode);
                    if (e.keyCode != 8) {
                        if ($(this).val().length == 2) {
                            $(this).val($(this).val() + "/");
                        } else if ($(this).val().length == 5) {
                            $(this).val($(this).val() + "/");
                        }
                    } else {
                        var temp = $(this).val();
                        if ($(this).val().length == 5) {
                            $(this).val(temp.substring(0, 4));
                        } else if ($(this).val().length == 2) {
                            $(this).val(temp.substring(0, 1));
                        }
                    }
                } else {
                    var temp = $(this).val();
                    var tam = $(this).val().length;
                    $(this).val(temp.substring(0, tam - 1));
                }
            });

            // Modal control functions
            function openModal() {
                document.getElementById('importModal').style.display = 'block';
                $('#lblModalValidate').hide();
                $('#fileUploadCSV').val('');
            }

            function closeModal() {
                document.getElementById('importModal').style.display = 'none';
                $('#lblModalValidate').hide();
                $('#fileUploadCSV').val('');
            }

            function validateCSVFile() {
                var fileInput = document.getElementById('<%= fileUploadCSV.ClientID %>');
                var lblValidate = document.getElementById('<%= lblModalValidate.ClientID %>');
                if (!fileInput.files || fileInput.files.length === 0) {
                    lblValidate.innerText = 'No file selected.';
                    $('#lblModalValidate').show();
                    return false;
                }
                if (!fileInput.files[0].name.toLowerCase().endsWith('.csv')) {
                    lblValidate.innerText = 'Only CSV files are allowed.';
                    $('#lblModalValidate').show();
                    return false;
                }
                return true;
			}

            $(document).ready(function () {
                if ($('#<%= lblStatus.ClientID %>').text() === "RECEIVED") {
                    $('#<%= btnImportImg.ClientID %>').hide();
				} else {
					$('#<%= btnImportImg.ClientID %>').show();
				}
			});

            $(document).ready(function () {
                var lblStatus = $('#<%= lblStatus.ClientID %>').text();
                var hasRecords = <%= DataGrid.Items.Count %> > 0;
				if (lblStatus === "RECEIVED" || !hasRecords) {
					$('#<%= btnDeleteAllImg.ClientID %>').hide();
				} else {
					$('#<%= btnDeleteAllImg.ClientID %>').show();
				}
			});

            function downloadCSVTemplate() {
                const csvData = [
                    "expiry_date,serial,actual_qty,cost,total_payable,received_date",
                    ",,,,," // Empty row as a placeholder
                ].join("\n");
                const blob = new Blob([csvData], { type: 'text/csv;charset=utf-8;' });
                const link = document.createElement("a");
                const url = URL.createObjectURL(blob);
                link.setAttribute("href", url);
                link.setAttribute("download", "items_import_template.csv");
                link.style.visibility = 'hidden';
                document.body.appendChild(link);
                link.click();
                document.body.removeChild(link);
            }
        </script>
		
	</body>
</HTML>
