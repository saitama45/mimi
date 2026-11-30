<%@ Page Language="vb" AutoEventWireup="false" Codebehind="inv_issuance_approval.aspx.vb" Inherits="mimi.inv_issuance_approval" %>
<%@ Register TagPrefix="ew" Namespace="eWorld.UI" Assembly="eWorld.UI, Version=1.9.0.0, Culture=neutral, PublicKeyToken=24d65337282035f2" %>

<!DOCTYPE HTML>
<HTML>
	<HEAD>
		<!-- #include file ="html\HTMLTitle.html" -->
		<!-- #include file ="html\MetaAndLinkStylesheet.html" -->
		<style>
			/* Hiding of column ID in datagrid */			
			.myDataGrid tr th:nth-child(3),
			.myDataGrid tr td:nth-child(3) {
				display: none;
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
				<div style="MARGIN-BOTTOM: 50px; PADDING-TOP: 20px">
					<h5 class="w3-left"><b><i class="fas fa-file-invoice"></i>&nbsp;SO Approval</b></h5>
				</div>
				<!-- End Header -->
				<!-- #include file ="html\AlertPanel.html" -->
				<!-- Input Form -->
				<asp:panel id="panelForm" style="Z-INDEX: 0" runat="server" Visible="False">
					<DIV id="id01" class="w3-card-4" style="margin: auto;MAX-WIDTH: 800px">
						<HEADER class="w3-container w3-light-grey w3-display-container w3-responsive">
							<%response.write("<a class='w3-hover-blue' href='inv_issuance_approval'><span class='w3-button w3-large w3-hover-red w3-display-topright'>x</span></a>")%>
							<H2 class="w3-center">
								<asp:label id="lblMode" runat="server" Visible="true"></asp:label>
								<asp:textbox id="txtFormAction" runat="server" Visible="true"></asp:textbox></H2>
						</HEADER>
						<DIV class="w3-container w3-section w3-medium">
							<P style="display:none;"><LABEL><B>DR#</B></LABEL><BR>
								<asp:label id="lblDRNum" runat="server" CssClass="w3-medium"></asp:label>
								<asp:label id="lblStatus" runat="server" CssClass="w3-medium"></asp:label>
								<asp:label id="lblOnlineStoreCustomerEmail" runat="server" CssClass="w3-medium"></asp:label>								
								<asp:label id="lblOrderNo" runat="server" CssClass="w3-medium"></asp:label>
								<asp:label id="lblFirstname" runat="server" CssClass="w3-medium"></asp:label>
								<asp:label id="lblLastname" runat="server" CssClass="w3-medium"></asp:label>
								<asp:label id="lblFullname" runat="server" CssClass="w3-medium"></asp:label>
								<asp:label id="lblPayType" runat="server" CssClass="w3-medium"></asp:label>
								<asp:label id="lblCartTotalShow" runat="server" CssClass="w3-medium"></asp:label>
								<asp:label id="lblShippingFeeShow" runat="server" CssClass="w3-medium"></asp:label>
								<asp:label id="lblOrderTotalShow" runat="server" CssClass="w3-medium"></asp:label>
							</P>
							<P><LABEL><B>SI#</B></LABEL><BR>
								<asp:label id="lblSINum" runat="server" CssClass="w3-medium"></asp:label>
							</P>
							<div class="w3-row">
								<div class="w3-half">
									<P><LABEL><B>Net Amount</B></LABEL><BR>
										<asp:label id="lblDRNetAmount" runat="server" CssClass="w3-large"></asp:label>
										<asp:label id="lblID" runat="server" CssClass="w3-tag w3-red" Visible="False"></asp:label>
										<asp:label id="lblApprovedBy" runat="server" CssClass="w3-tag w3-red" Visible="False"></asp:label>
									</P>																			
								</div>
								<div class="w3-half">
									<asp:CheckBox tabIndex="3" id="chbNoExpiryDate" runat="server" Text=" Is Delivered?" Checked="True" AutoPostBack="True"></asp:CheckBox>&nbsp;
									<P><asp:label runat="server" id="lblDateDelivered"><B>Date Delivered</B></asp:label><BR>
										<ew:calendarpopup tabIndex="1" id="calDeliveryDate" style="Z-INDEX: 0" runat="server" Width="53%"
											Height="30px" ShowGoToToday="True" CalendarLocation="Bottom" AllowArbitraryText="False" DisableTextboxEntry="False"
											ImageUrl="images/calendar-icon-mac.jpg" ControlDisplay="TextBoxImage">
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
									</P>
								</div>
							</div>							
							<P>
								<!-- Sys Group Table -->
								<div class="w3-responsive">
									<TABLE id="tblGroupList" class="w3-table-all w3-hoverable" cellSpacing="0" cellPadding="2"
										border="0">
										<tr>
											<th>
												<asp:datagrid id="DataGrid2" runat="server" ShowFooter="False" CellPadding="3" Width="100%" Height="24px"
													BackColor="White" BorderWidth="1px" BorderColor="#999999" AllowSorting="True" GridLines="Vertical"
													BorderStyle="None">
													<FooterStyle ForeColor="White" BackColor="#708090"></FooterStyle>
													<SelectedItemStyle Font-Bold="True" ForeColor="Black" CssClass="w3-pale-blue" BackColor="Green"></SelectedItemStyle>
													<EditItemStyle></EditItemStyle>
													<AlternatingItemStyle BackColor="White"></AlternatingItemStyle>
													<ItemStyle ForeColor="Black" BackColor="#EEEEEE"></ItemStyle>
													<HeaderStyle Font-Bold="True" ForeColor="White" BackColor="#708090"></HeaderStyle>													
													<PagerStyle HorizontalAlign="Center" ForeColor="Black" BackColor="#999999" Mode="NumericPages"></PagerStyle>
												</asp:datagrid>
											</th>
										</tr>
									</TABLE>
								</div>
								<!-- End Sys Group Table -->				
							</P>											
						</DIV>
						<FOOTER class="w3-container"> <!-- #include file ="html\btnSave-btnCancel-lblMessage.html" --></FOOTER>
					</DIV>
				</asp:panel>
				<!-- End Input Form -->
				<div class="w3-rest w3-padding w3-mobile">
					<!-- Hidden Paginations -->
					<asp:textbox id="txtMorePage" style="POSITION: absolute; LEFT: 440px; Z-INDEX: 101; TOP: 8px" runat="server" Width="32px" Visible="False" Height="18px">0</asp:textbox>
					<asp:label id="Label2" style="POSITION: absolute; LEFT: 368px; Z-INDEX: 102; TOP: 8px" runat="server" Width="64px" Visible="False" Height="2px">More Page</asp:label>
					<asp:label id="Label3" style="POSITION: absolute; LEFT: 488px; Z-INDEX: 103; TOP: 8px" runat="server" Visible="False" Width="48px" Height="8px">Page #</asp:label>
					<asp:textbox id="txtPageNo" style="POSITION: absolute; LEFT: 544px; Z-INDEX: 104; TOP: 8px" runat="server" Visible="False" Width="32px" Height="18px">0</asp:textbox>
					<!-- End Hidden Paginations -->

					<!-- Pagination Buttons -->
					<div class="w3-cell-row">
						<div class="w3-bar w3-margin-right w3-mobile w3-responsive">
							<p>    
								<asp:button id="btnApplyInvoice" CssClass="w3-bar-item w3-btn w3-green w3-mobile" tabIndex="15"
									style="Z-INDEX: 0" runat="server" Visible="False" CausesValidation="False" Text="Apply Invoice"></asp:button>
								<asp:button id="btnUnpost" CssClass="w3-bar-item w3-btn w3-blue w3-mobile" runat="server" Text="Unpost" Visible="False"></asp:button>
								<asp:button id="btnBack" CssClass="w3-bar-item w3-btn w3-khaki w3-mobile" runat="server" Text="Back to List"
									CausesValidation="False" Visible="False"></asp:button>       
								<asp:LinkButton id="btnAddRecord" accessKey="R" runat="server" CssClass="w3-bar-item w3-block w3-btn w3-ripple w3-green w3-mobile"
									Text="New Record" ToolTip="Add a new record. Alt-R." CausesValidation="False"></asp:LinkButton>            
								<asp:button id="BtnFirst" accessKey="F" runat="server" CssClass="w3-bar-item w3-block w3-btn w3-ripple w3-blue-grey w3-mobile"
									Text="(F)irst" ToolTip="Go to the first page of records. Alt-F." CausesValidation="False" Visible="False"></asp:button>
								<asp:button id="btnPrevious" accessKey="P" runat="server" Text="(P)revious" CssClass="w3-bar-item w3-block w3-btn w3-ripple w3-blue-grey w3-mobile"
									CausesValidation="False" ToolTip="Go to the previous page of records. Alt-P." Visible="False"></asp:button>
								<asp:button id="BtnNext2" accessKey="N" runat="server" Text="(N)ext" CssClass="w3-bar-item w3-block w3-btn w3-ripple w3-blue-grey w3-mobile"
									CausesValidation="False" ToolTip="Go to the next page of records. Alt-N." Visible="False"></asp:button>
								<asp:button id="btnLast" accessKey="L" runat="server" CssClass="w3-bar-item w3-block w3-btn w3-ripple w3-blue-grey w3-mobile"
									Text="(L)ast" ToolTip="Go to the last page of records. Alt-L." CausesValidation="False" Visible="False"></asp:button>
								<asp:panel id="panelSearchBy" runat="server" Visible="False">
									<label id="lblSearchBy" class="w3-bar-item w3-block"><b>Search By:&nbsp;</b></label>
									<asp:dropdownlist id="ddlSearchBy" runat="server" CssClass="w3-bar-item w3-tag w3-blue w3-hover-blue w3-mobile" AutoPostBack="False">
										<asp:ListItem Value="0">Billing #</asp:ListItem>
										<asp:ListItem Value="1" Selected="True">Invoice #</asp:ListItem>
										<asp:ListItem Value="2">Particulars</asp:ListItem>
										<asp:ListItem Value="3">BS Amount (w/o comma ",")</asp:ListItem> 
										<asp:ListItem Value="4">Client Name</asp:ListItem>        
									</asp:dropdownlist>
								</asp:panel>            
								<asp:textbox id="txtSearch" class="w3-bar-item w3-input w3-white w3-border w3-mobile" accessKey="K" runat="server" Placeholder="Search.." MaxLength="50" onkeypress="return clickButton(event,'btnSearch')"></asp:textbox>
								<asp:button id="btnSearch" accessKey="S" runat="server" Text="Go" CssClass="w3-bar-item w3-btn w3-green w3-mobile" CausesValidation="False" OnClientClick="searchButtonClick()"></asp:button>																	
								<asp:hyperlink id="hlViewFullTrail" class="w3-bar-item w3-tag w3-khaki w3-small w3-mobile" runat="server" Target="_blank" ToolTip="View transaction trail" Visible="False">Audit Trail</asp:hyperlink>            									
							</p>
						</div>      
					</div>
					<!-- End Pagination Buttons -->
					<br>
					<!-- Page Records -->
					<div class="w3-padding w3-light-grey w3-bottombar w3-border-blue-grey w3-border w3-medium" style="display:none;">
						<asp:label id="lblPageRecordCount" runat="server" Height="16px" Visible="False">Records in this page - Page X of Y</asp:label>
						&nbsp;Records per page:
						<asp:dropdownlist id="ddlRecordsPerPage" runat="server" AutoPostBack="True">
							<asp:ListItem Value="5">5</asp:ListItem>
							<asp:ListItem Value="10">10</asp:ListItem>
							<asp:ListItem Value="25">25</asp:ListItem>
							<asp:ListItem Value="100" Selected="True">100</asp:ListItem>
						</asp:dropdownlist>
					</div>
					<asp:panel id="panelPaginations" runat="server">
						<asp:button runat="server" id="btnPrev" CssClass="w3-text-small w3-button w3-hover-blue" Text="&#10094;" Enabled="False" style="background-color: #708090;"></asp:button>
						<span>Page&nbsp;</span><b><asp:textbox runat="server" id="txtCurrentPage" CssClass="w3-text-small w3-center" width="30px" Autopostback="True">1</asp:textbox></b>&nbsp;of&nbsp;<b><asp:label runat="server" id="lblPageTotal" CssClass="w3-text-small">1</asp:label></b>
						<asp:button runat="server" id="btnNext" CssClass="w3-text-small w3-button w3-hover-blue" Text="&#10095;" style="background-color: #708090;"></asp:button>
					</asp:panel>						
					<!-- End Page Records -->
					<!-- Sys Group Table -->
					<div class="w3-responsive">
						<TABLE id="tblGroupList" class="w3-table-all w3-hoverable" cellSpacing="0" cellPadding="2"
							border="0">
							<tr>
								<th>
									<asp:datagrid id="DataGrid" runat="server" ShowFooter="False" CellPadding="3" Width="100%" Height="24px"
										BackColor="White" BorderWidth="1px" BorderColor="#999999" AllowSorting="True" GridLines="Vertical"
										BorderStyle="None" Cssclass="myDataGrid">
										<FooterStyle ForeColor="White" BackColor="#708090"></FooterStyle>
										<SelectedItemStyle Font-Bold="True" ForeColor="Black" CssClass="w3-pale-blue" BackColor="Green"></SelectedItemStyle>
										<EditItemStyle></EditItemStyle>
										<AlternatingItemStyle BackColor="White"></AlternatingItemStyle>
										<ItemStyle ForeColor="Black" BackColor="#EEEEEE"></ItemStyle>
										<HeaderStyle Font-Bold="True" ForeColor="White" BackColor="#708090"></HeaderStyle>
										<Columns>											
											<asp:ButtonColumn Text="Approve" CommandName="Approve"></asp:ButtonColumn>
											<asp:ButtonColumn Text="Cancel" CommandName="Cancel"></asp:ButtonColumn>
										</Columns>
										<PagerStyle HorizontalAlign="Center" ForeColor="Black" BackColor="#999999" Mode="NumericPages"></PagerStyle>
									</asp:datagrid>
								</th>
							</tr>
						</TABLE>
						<asp:label id="lblTotalRecords" style="Z-INDEX: 0" runat="server" Font-Bold="True"></asp:label>
					</div>
					<!-- End Sys Group Table -->
				</div>
			</div>
			<DIV></DIV>
			<!-- End !PAGE CONTENT! Main Div -->
			<!-- End Div Main -->
		</FORM>
		<script src="js/MyJS.js"></script>
		<script>
            
            
            // Function to Disable comma when typing
			$('#txtCost').keyup(function(event) {

				// skip for arrow keys
				if(event.which >= 37 && event.which <= 40) return;

				// format number
				$(this).val(function(index, value) {
					return value
					.replace(/,/g, '');					
				});
			});

			$(document).ready(function() {
				// Select all <a> elements in the table with the specified href attribute
				var approveLinks = $("td a[href*='__doPostBack']:contains('Approve')");
				var cancelLinks = $("td a[href*='__doPostBack']:contains('Cancel')");

				// Apply styles for "Approve"
				approveLinks.css("color", "green");

				// Apply styles for "Cancel"
				cancelLinks.css("color", "red");
			});

			$(document).ready(function() {
				// 1. Get the company name
				var companyName = $("[id$='lblCompanyName']").text().trim();

				// 2. Find the 1-based index of the 'Trans #' column

				// Target the specific header row (the first row inside the tbody)
				var $headerRow = $('#DataGrid > tbody > tr:first');
				var transNumColumnIndex = -1;

				// Iterate through all header cells (th and td) in the header row
				$headerRow.find('th, td').each(function(index) {
					// Check if the cell's content contains 'Trans #' (case-insensitive)
					if ($(this).text().trim().includes('Trans #')) {
						// Found it! The index is 0-based, so we store index + 1
						transNumColumnIndex = index + 1;
						return false; // Break the .each loop
					}
				});

				// 3. Check if the column was found and apply the visibility logic
				if (transNumColumnIndex !== -1) {
					// Create the selector string using the dynamically found 1-based index
					// This selector targets the cell at the correct position in ALL rows
					var columnSelector = '#DataGrid tr > *:nth-child(' + transNumColumnIndex + ')';

					if (companyName === 'Keruilai') {
						// Show the column
						$(columnSelector).show();
						// Original logic
						$('.Keruilai').show(); 
						
					} else {
						// Hide the column
						$(columnSelector).hide();
						// Original logic
						$('.Keruilai').hide();
					}
				} else {
					console.error("Column header 'Trans #' was not found.");
				}
			});
		</script>
	</body>
</HTML>
