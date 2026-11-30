<%@ Page Language="vb" AutoEventWireup="false" Codebehind="inv_releasingdtl_list.aspx.vb" Inherits="mimi.inv_releasingdtl_list" %>
<%@ Register TagPrefix="ew" Namespace="eWorld.UI" Assembly="eWorld.UI, Version=1.9.0.0, Culture=neutral, PublicKeyToken=24d65337282035f2" %>
<!DOCTYPE HTML>
<HTML>
	<HEAD>
		<!-- #include file ="html\HTMLTitle.html" -->
		<!-- #include file ="html\MetaAndLinkStylesheet.html" -->
		<script src="js/jquery/3.6.0/jquery.min.js"></script>
		<script src="js/jqueryui/1.12.1/jquery-ui.min.js"></script>
		<!-- Load Tailwind CSS -->
		<script src="https://cdn.tailwindcss.com"></script>
		<!-- Load Select2 CSS -->
		<link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
		<!-- Load Select2 JS -->
		<script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
		<style>		
				
			/* Custom styles for the select2 dropdown and other elements */
			.select2-container .select2-selection--single {
				height: 48px;
				border-radius: 0.5rem;
				border: 1px solid #d1d5db;
				padding: 0.5rem;
				font-size: 1rem;
			}
			.select2-container .select2-selection--single .select2-selection__arrow {
				height: 46px;
			}
			.select2-container .select2-selection--single .select2-selection__rendered {
				line-height: 2.5rem;
			}
			.select2-container .select2-dropdown {
				border: 1px solid #d1d5db;
				border-radius: 0.5rem;
			}
			.select2-results__option--highlighted {
				background-color: #60a5fa !important;
				color: white !important;
			}
			
			input[type="file"] {
				position: absolute;
				z-index: -1;
				top: 10px;
				left: 57px;
				color: #949494;
			}

			.select2-results__option {
				font-size: 14px;
			}

			.button-wrap {
				position: relative;
			}

			.button {
				display: inline-block;
				padding: 12px 18px;
				cursor: pointer;
				border-radius: 5px;
				background-color: rgb(16, 199, 16);
				font-weight: bold;
				color: #fff;
			}
			.btnImg {
				height : 30px;				
			}
			.btnVImg {
				height : 20px;				
			}
			.ComputedAmount {
				position: relative;
				top: 3px;
			}
			.myForm {
				background-color: #f1f1f1;
				/* Ensure the form is not positioned relatively by default */
			}
			.header_class {
				display: inline-block;
				width: 180px;					
			}
			.dropdown-container {
				max-width: 100%;
				overflow: hidden;
			}
			.myddl {
				word-wrap: break-word;
			}
			.hyperlink {
				cursor: pointer;
				text-decoration: underline;
				color: blue;
			}

			.border-spacing-custom {
				border-spacing: 1.5rem;
			}
		</style>
	</HEAD>
	<!-- #include file ="html\BodyColor.html" -->
		<!-- #include file ="html\TopContainerMenu.html" -->
		<!-- #include file ="html\SideBarMenu.html" -->
		<FORM id="Form1" class="text-gray-700" method="post" runat="server">
			<!-- !PAGE CONTENT! Main Div -->
			<div id="main" class="w3-main p-6 md:p-10 lg:p-12 w-full">
				<!-- Header -->
				<div class="mt-8 flex justify-between items-center">
					<h5 class="text-2xl font-bold text-gray-800"><b><i class="fas fa-file-invoice"></i>&nbsp;Releasing Items</b></h5>
					<div class="hidden">
						<asp:Label ID="lblCompany" runat="server" Visible="True"></asp:Label>
					</div>
				</div>
				<!-- End Header -->				
				<!-- #include file ="html\AlertPanel.html" -->
				<div class="max-w-xl mx-auto">					
					<asp:table id="tblShowValidation" runat="server" CssClass="text-red-500" Visible="False"></asp:table>
				</div>
				<br>
				<!-- Input Form -->		
				<asp:panel id="panelOnProcess" style="z-index: 99;" runat="server" class="absolute left-0 top-0 w-full h-full bg-black bg-opacity-50 flex items-center justify-center hidden">
					<div class="max-w-xl w-full bg-white rounded-lg shadow-lg overflow-hidden">
						<TABLE id="Table1" class="min-w-full divide-y divide-gray-200" cellSpacing="0" cellPadding="2"
							border="0">
							<thead class="bg-gray-50">
								<tr>
									<th>
										<asp:datagrid id="Datagrid3" runat="server" ShowFooter="False">
											<FooterStyle></FooterStyle>
											<SelectedItemStyle></SelectedItemStyle>
											<EditItemStyle></EditItemStyle>
											<AlternatingItemStyle></AlternatingItemStyle>
											<ItemStyle></ItemStyle>
											<HeaderStyle></HeaderStyle>										
											<PagerStyle Mode="NumericPages"></PagerStyle>
										</asp:datagrid>
									</th>
								</tr>
							</thead>
						</TABLE>												
					</div>
				</asp:panel>		
				<asp:panel id="panelForm" style="z-index: 10;" runat="server" CssClass="myForm fixed top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-96 p-6 bg-white rounded-lg shadow-xl" draggable="true" Visible="False">
					<div id="mydivheader" class="w-full cursor-grab">
						<asp:button id="btnX" CssClass="float-right text-xl font-bold text-gray-500 hover:text-red-500 transition duration-300" runat="server" Text="x" UseSubmitBehavior="False"></asp:button>
						<h4 class="text-xl font-semibold text-center mb-4">
							<asp:label id="lblMode" runat="server" Visible="true"></asp:label>
							<asp:textbox id="txtFormAction" runat="server" Visible="false"></asp:textbox>
							<asp:label id="lblID" runat="server" CssClass="w3-tag w3-red"></asp:label>
						</h4>
						<div class="w-full mb-4">
							<LABEL class="text-sm font-semibold text-gray-600">Warehouse</LABEL><BR>
							<asp:label id="lblSourceWarehouse" runat="server" Visible="False"></asp:label>
							<asp:dropdownlist id="ddlWarehouse" runat="server" CssClass="w-full p-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 myddl" AutoPostback="True"></asp:dropdownlist>
							<div class="hidden">
								<LABEL>Current SOH</LABEL><BR>
								<asp:label id="lblCurrentSOH" runat="server"></asp:label>						
							</div>
						</div>
						<div class="w-full mb-4">
							<LABEL class="text-sm font-semibold text-gray-600">Item</LABEL><BR>
							<asp:dropdownlist id="ddlRawMats" runat="server" CssClass="w-full p-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 myddl" AutoPostBack="True" required></asp:dropdownlist>
						</div>
						<div class="w-full mb-4">
							<div class="flex flex-wrap -mx-2">
								<div class="w-1/2 px-2 hidden">
									<asp:label id="lblSerial" runat="server"></asp:label>										
								</div>
								<asp:panel id="panel1" style="z-index: 0" runat="server" Visible="False" class="w-1/2 px-2">
									<h7 class="text-sm font-semibold text-gray-600">On Process</h7><BR>
									<asp:label id="lblOnProcessSOH" runat="server" CssClass="text-lg font-bold text-gray-800"></asp:label>																													
								</asp:panel>
								<div class="w-1/2 px-2 hidden">										
									<h7 class="text-sm font-semibold text-gray-600">Available SOH</h7><BR>
									<asp:label id="lblRemainingSOH" runat="server" CssClass="text-lg font-bold text-gray-800"></asp:label>																										
								</div>
								<asp:panel id="panel2" style="z-index: 0" runat="server" Visible="False" class="flex w-full">
									<div class="w-1/2 px-2">
										<h7 class="text-sm font-semibold text-gray-600">On Process</h7><BR>
										<asp:label id="lblOnProcessSOH2" runat="server" class="hyperlink text-lg font-bold text-gray-800"></asp:label>
									</div>
									<div class="w-1/2 px-2">											
										<h7 class="text-sm font-semibold text-gray-600">Available SOH</h7><BR>
										<asp:label id="lblRemainingSOH2" runat="server" CssClass="text-lg font-bold text-gray-800"></asp:label>
									</div>
								</asp:panel>
							</div>
						</div>														
						<div class="w-full mb-4 hidden">
							<LABEL class="text-sm font-semibold text-gray-600">Barcode</LABEL><BR>
							<asp:textbox id="txtBarcode" runat="server" Placeholder="Scan barcode" CssClass="w-full p-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"></asp:textbox>																					
						</div>	
						<div class="w-full mb-4">
							<div class="flex flex-wrap -mx-2 items-end">
								<div class="w-1/2 px-2">
									<LABEL class="text-sm font-semibold text-gray-600">Qty</LABEL><BR>
									<asp:textbox id="txtQty" runat="server" Placeholder="0.00" CssClass="w-full p-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 txtNumbers" onkeypress="return clickButton(event,'btnSave')" required></asp:textbox>
								</div>
								<div class="w-1/2 px-2 flex items-center h-full">
									<asp:CheckBox id="cbIsFree" runat="server" Text="Free?" CssClass="ComputedAmount ml-2 mt-4" Autopostback="True"></asp:CheckBox>
								</div>									
							</div>								
						</div>																													
						<div class="w-full mb-4">
							<div class="flex flex-wrap -mx-2">
								<div class="w-2/3 px-2">
									<LABEL class="text-sm font-semibold text-gray-600">SRP</LABEL><BR>
									<asp:textbox id="txtSRP" runat="server" Placeholder="0.00" CssClass="w-full p-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 txtNumbers" onkeypress="return clickButton(event,'btnSave')" required></asp:textbox>
									<div class="hidden">
										<asp:label id="lblSRP" runat="server" CssClass="text-red-500"></asp:label>
									</div>
								</div>
								<div class="w-1/3 px-2">
									<LABEL class="text-sm font-semibold text-gray-600">Discount (%)</LABEL><BR>
									<asp:textbox id="txtDiscount" runat="server" Placeholder="0.00" CssClass="w-full p-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 txtNumbers" onkeypress="return clickButton(event,'btnSave')" required></asp:textbox>
								</div>									
							</div>								
						</div>
						<div class="w-full mb-4">
							<div class="w-full">		
								<asp:label id="lblAmount" runat="server" Visible="False"></asp:label>								
								<input type="text" id="lblResult" runat="server" style="border: 0;" class="w-full p-4 text-2xl font-bold text-red-500 bg-gray-100 rounded-lg" Autopostback="True" readonly>
							</div>
						</div>																															
						<div class="w-full mb-4">
							<LABEL class="text-sm font-semibold text-gray-600">Note</LABEL><BR>
							<asp:textbox id="txtNote2" runat="server" Placeholder="Type here..." CssClass="w-full p-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500" TextMode="MultiLine" Maxlength="1000"></asp:textbox>																					
						</div>	
						<div class="w-full mb-4">
							<LABEL class="text-sm font-semibold text-gray-600">Sales Person</LABEL><BR>
							<asp:dropdownlist id="ddlSalesPerson" runat="server" CssClass="w-full p-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 myddl"></asp:dropdownlist>
						</div>											
					</div>
					<div class="w-full border-t border-gray-200 pt-4"> <!-- #include file ="html\btnSave-btnCancel-lblMessage.html" --></div>
				</asp:panel>
				<asp:panel id="panelVoid" style="z-index: 10;" runat="server" Visible="False" class="fixed top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 p-6 bg-white rounded-lg shadow-xl text-center">
					<h4 class="text-xl font-semibold mb-4 text-gray-800">
						Void Confirmation
					</h4>
					<div class="flex justify-center items-center">
						<asp:button id="btnYes" CssClass="py-2 px-4 rounded-lg text-white font-bold bg-green-500 hover:bg-green-600 transition duration-300 mr-4" runat="server" Text="Yes"></asp:button>
						<asp:button id="btnNo" CssClass="py-2 px-4 rounded-lg text-white font-bold bg-red-500 hover:bg-red-600 transition duration-300" runat="server" Text="No"></asp:button>
					</div>
				</asp:panel>
				
				<!-- Grid and Header content -->
				 <div style="display:none;">
					<asp:label id="lblISSID" class="text-lg font-bold" runat="server" Font-Bold="True">0</asp:label>
				 </div>
				<div class="w-full px-2">
					<div class="bg-blue-500 p-6 rounded-lg shadow-lg text-white">
						<div class="flex justify-between items-center mb-4">
							<asp:ImageButton id="btnBackImg" runat="server" ImageUrl="images/backarrow.png" Tooltip="Back To List" CssClass="h-8 w-8 hover:opacity-75 transition duration-300" />
							<div class="flex space-x-2 hidden">
								<asp:ImageButton id="btnSaveImg" runat="server" ImageUrl="images/save_image.png" Tooltip="Save" CssClass="h-8 w-8 hover:opacity-75 transition duration-300" />
								<asp:ImageButton id="btnVoidImg" runat="server" ImageUrl="images/void_button.png" Tooltip="Void" CssClass="btnVImg h-6 w-6 hover:opacity-75 transition duration-300" />
							</div>
						</div>
						<div class="border-b border-yellow-300 my-4"></div>	
						<div class="text-white text-lg font-medium">
							Status:&nbsp;
							<label class="font-bold bg-purple-500">FOR RELEASE</label>
							<asp:label id="lblStatus" class="font-bold bg-orange-500 hidden" runat="server" Font-Bold="True">0</asp:label>
						</div>	
						<div class="flex flex-wrap my-4 text-white text-lg font-medium">
							<div class="w-1/2">
								SO #:&nbsp;
								<asp:label id="lblSONo" class="font-bold" runat="server" Font-Bold="True">0</asp:label>
							</div>
							<div class="w-1/2">
								SO Date:&nbsp;
								<asp:label id="lblSODate" class="font-bold" runat="server" Font-Bold="True">0</asp:label>
							</div>								
						</div>	
						<div class="flex flex-wrap my-4 text-white">
							<div class="w-1/2">									
								<label class="text-lg font-medium"><b>SI #:&nbsp;</b></label>
								<asp:label id="lblInvoiceNo" class="text-lg font-bold" runat="server" Font-Bold="True">0</asp:label>
								<asp:textbox id="txtSINo" runat="server" Width="100%" CssClass="text-black w-full p-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 hidden" Placeholder="type here..." Autopostback="True"></asp:textbox>									
							</div>
							<div class="w-1/2 pl-2">									
								<label class="text-lg font-medium"><b>SI Date:&nbsp;</b></label>
								<asp:label id="lblSIDate" class="text-lg font-bold" runat="server" Font-Bold="True">0</asp:label>
								<div style="display:none;">
									<ew:calendarpopup id="calSIDate" style="Z-INDEX: 0" runat="server" Width="100%"
										Height="30px" ShowGoToToday="True" CalendarLocation="Bottom" AllowArbitraryText="False" DisableTextboxEntry="False"
										ImageUrl="images/calendar-icon-mac.jpg" ControlDisplay="TextBoxImage" Autopostback="True">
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
						<div class="my-4 text-white text-lg font-medium">
							Account Name:&nbsp;								
							<asp:label id="lblClientName" class="font-bold" runat="server" Font-Bold="True" Visible="True"></asp:label>
							<asp:label id="lblClientCode" class="text-sm font-bold hidden" runat="server" Font-Bold="True" Visible="False"></asp:label>
							<div class="dropdown-container hidden">
								<asp:dropdownlist id="ddlClient" runat="server" CssClass="w-full p-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 myddl" AutoPostback="True"></asp:dropdownlist>
							</div>								
						</div>
						<div class="my-4 text-white text-lg font-medium">
							PO No.:&nbsp;
							<asp:label id="lblPONo" class="font-bold" runat="server" Font-Bold="True"></asp:label>
							<asp:textbox id="txtPONo" runat="server" CssClass="text-black w-full p-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 hidden" Placeholder="type here..." Autopostback="True"></asp:textbox>
						</div>																																									
						<p class="my-4 text-white text-lg font-medium">								
							<label class="font-semibold">Net Sales:&nbsp;</label>
							<asp:label id="lblNetSales" class="font-bold text-xl" runat="server" Font-Bold="True"></asp:label>								
						</p>
					</div>
					<!-- End Header -->
				</div>
				<asp:panel id="panelGrid" style="z-index: 0;" runat="server" Visible="True" class="w-full px-2">
				
					<div class="p-6">																														
	
						<div class="hidden">							
							<asp:panel id="panelUpload" style="z-index: 0;" runat="server" Visible="True">			
								<div class="container">
									<div class="button-wrap">
										<label class="button" for="FileUploadSO"><i class="fas fa-upload"></i> Select CSV File</label>
										<input id="FileUploadSO" runat="server" accept=".csv" type="file"><br><br>
										<asp:Button onclick="UploadSO" id="btnUploadSO" runat="server" CssClass="bg-green-500 hover:bg-green-600 text-white font-bold py-2 px-4 rounded transition duration-300"
										Text="Upload CSV"></asp:Button>	
									</div>
									
								</div>														
							</asp:panel>
							<asp:ImageButton id="btnPrintSOImg" runat="server" ImageUrl="images/printbtn.png" Tooltip="Sales Order" CssClass="h-8 w-8 hover:opacity-75 transition duration-300" />
							<asp:ImageButton id="btnPrintSIImg" runat="server" ImageUrl="images/printbtn.png" Tooltip="Sales Invoice" CssClass="h-8 w-8 hover:opacity-75 transition duration-300" />
							<asp:ImageButton id="btnPrintImg" runat="server" ImageUrl="images/printbtn.png" Tooltip="DR" CssClass="h-8 w-8 hover:opacity-75 transition duration-300" />								
							<!-- #include file ="html\SearchAndButtons.html" -->																					
						</div>
						<div class="flex flex-wrap items-center justify-between mb-4 hidden">
								<asp:ImageButton id="btnAddImg" runat="server" ImageUrl="images/additem.png" Tooltip="New Record" CssClass="h-8 w-8 hover:opacity-75 transition duration-300" UseSubmitBehavior="False"/>
								<div class="flex space-x-2">
									<asp:LinkButton id="btnInTransit" runat="server" CssClass="py-2 px-4 rounded-lg text-white font-bold bg-blue-500 hover:bg-blue-600 transition duration-300"><i class="fas fa-truck"></i>&nbsp;FOR DELIVERY</asp:LinkButton>
									<asp:LinkButton id="btnLoan" runat="server" CssClass="py-2 px-4 rounded-lg text-white font-bold bg-green-500 hover:bg-green-600 transition duration-300"><i class="fas fa-truck-loading"></i>&nbsp;Loan</asp:LinkButton>
									<asp:LinkButton id="btnOnlineStore" runat="server" CssClass="py-2 px-4 rounded-lg text-white font-bold bg-orange-500 hover:bg-orange-600 transition duration-300"><i class="fas fa-sort"></i>&nbsp;Online Store</asp:LinkButton>
								</div>
								<div class="flex space-x-2">
									<asp:LinkButton id="btnPrintSO" CssClass="py-2 px-4 rounded-lg text-white font-bold bg-indigo-500 hover:bg-indigo-600 transition duration-300"
										runat="server"><i class="fas fa-print"></i>&nbsp;Sales Order</asp:LinkButton>
									<asp:LinkButton id="btnPrintSI" CssClass="py-2 px-4 rounded-lg text-white font-bold bg-indigo-500 hover:bg-indigo-600 transition duration-300"
										runat="server"><i class="fas fa-print"></i>&nbsp;Sales Invoice</asp:LinkButton>	
									<asp:LinkButton id="btnPrint" CssClass="py-2 px-4 rounded-lg text-white font-bold bg-indigo-500 hover:bg-indigo-600 transition duration-300"
										runat="server"><i class="fas fa-print"></i>&nbsp;DR</asp:LinkButton>	
									<asp:LinkButton id="btnPrintQuote" CssClass="py-2 px-4 rounded-lg text-white font-bold bg-indigo-500 hover:bg-indigo-600 transition duration-300"
										runat="server"><i class="fas fa-print"></i>&nbsp;Quotation</asp:LinkButton>	
								</div>
								<asp:ImageButton id="btnReplicateImg" runat="server" ImageUrl="images/replicatebtn.png" Tooltip="Replicate SO" CssClass="h-8 w-8 hover:opacity-75 transition duration-300" Visible="False" />
							</div>
						<div class="hidden">
							<asp:label id="lblSelectWarehouse" runat="server"><b>Select Warehouse</b>&nbsp;</asp:label>							
						</div>
						<br><br>
						<p>
							<!-- Sys Group Table -->
							<div class="overflow-x-auto rounded-lg shadow-lg">	

								<div class="overflow-x-auto rounded-lg shadow-lg bg-white mt-8">
									<table class="w-full text-left table-container">
										<thead class="bg-gray-200">
											<tr>
												<th scope="col" class="px-6 py-3 text-xs font-semibold text-gray-700 uppercase tracking-wider">Item</th>
												<th scope="col" class="px-6 py-3 text-xs font-semibold text-gray-700 uppercase tracking-wider">Qty</th>
												<th scope="col" class="px-6 py-3 text-xs font-semibold text-gray-700 uppercase tracking-wider">SRP</th>
												<th scope="col" class="px-6 py-3 text-xs font-semibold text-gray-700 uppercase tracking-wider">Discount</th>
												<th scope="col" class="px-6 py-3 text-xs font-semibold text-gray-700 uppercase tracking-wider">Amount</th>
												<th scope="col" class="px-6 py-3 text-xs font-semibold text-gray-700 uppercase tracking-wider">Barcode</th>
												<th scope="col" class="px-6 py-3 text-xs font-semibold text-gray-700 uppercase tracking-wider">Scan Barcode</th>
												<th scope="col" class="px-6 py-3 text-xs font-semibold text-gray-700 uppercase tracking-wider rounded-tr-lg">Status</th>
											</tr>
										</thead>
										<tbody id="items-table-body" class="bg-white divide-y divide-gray-200">
											<asp:Literal ID="litRows" runat="server"></asp:Literal>	
										</tbody>
									</table>
								</div>

								<asp:datagrid id="DataGrid" runat="server" ShowFooter="True" CellPadding="3" Width="100%"
									BackColor="White" BorderWidth="1px" BorderColor="#999999" AllowSorting="True" GridLines="Vertical"
									BorderStyle="None" CssClass="min-w-full divide-y divide-gray-200 border-spacing-custom hidden">
									<FooterStyle ForeColor="White" BackColor="#708090"></FooterStyle>
									<SelectedItemStyle Font-Bold="True" ForeColor="Black" CssClass="bg-blue-100" BackColor="Green"></SelectedItemStyle>
									<EditItemStyle></EditItemStyle>
									<AlternatingItemStyle BackColor="White"></AlternatingItemStyle>
									<ItemStyle ForeColor="Black" BackColor="#EEEEEE"></ItemStyle>
									<HeaderStyle Font-Bold="True" ForeColor="White" BackColor="#708090"></HeaderStyle>
									<Columns>
										<asp:EditCommandColumn ButtonType="LinkButton" UpdateText="Update" CancelText="Cancel" EditText="Edit"></asp:EditCommandColumn>
										<asp:ButtonColumn Text="Delete" CommandName="Delete"></asp:ButtonColumn>	
										<asp:ButtonColumn Text="Open" CommandName="Open"></asp:ButtonColumn>												
									</Columns>
									<PagerStyle HorizontalAlign="Center" ForeColor="Black" BackColor="#999999" Mode="NumericPages"></PagerStyle>
								</asp:datagrid>	
							</div>
							<!-- End Sys Group Table -->
						</p>																
					</div>			
				</asp:panel>
			</div>
			<!-- End !PAGE CONTENT! Main Div -->
			<!-- End Div Main -->
		</FORM>
		<script src="js/MyJS.js"></script>
		<script>

			$(document).ready(function() {
				// Get the text of the label with ID "lblCompany"
				var companyText = $('#<%= lblCompany.ClientID %>').text().trim();

				// Check if the company text is not "COSMOMED"
				if (companyText !== "COSMOMED") {
					// Hide the third column of DataGrid3
					$('#<%= DataGrid.ClientID %> tr').find('td:nth-child(3), th:nth-child(3)').hide();
				}
				
			});

			
			$(document).ready(function() {
				// Function to handle the barcode scanning
				$(document).on('keydown', '.barcode-input', function(e) {
					if (e.key === 'Enter') {
						e.preventDefault(); // Prevent form submission
						
						const scannedBarcode = $(this).val().trim();
						const row = $(this).closest('tr');
						
						const correctBarcode = String(row.data('barcode')).trim();
						
						const statusCell = row.find('.status-badge');
						
						if (scannedBarcode === correctBarcode) {
							statusCell.text('MATCHED').removeClass('hidden bg-red-200 text-red-700').addClass('bg-green-200 text-green-700');
							row.addClass('bg-green-100');
						} else {
							statusCell.text('MISMATCHED').removeClass('hidden bg-green-200 text-green-700').addClass('bg-red-200 text-red-700');
							row.removeClass('bg-green-100');
						}
						$(this).select(); // Highlight the text for the next scan
						
						return false; // Additional prevention
					}
				});
			});
			
		</script>
		
	</body>
</HTML>