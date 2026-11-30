<%@ Page Language="vb" AutoEventWireup="false" Codebehind="trx_si_form_fixus.aspx.vb" Inherits="ems.trx_si_form_fixus" %>
<%@ Register TagPrefix="ew" Namespace="eWorld.UI" Assembly="eWorld.UI, Version=1.9.0.0, Culture=neutral, PublicKeyToken=24d65337282035f2" %>
<!DOCTYPE html>
<HTML>
	<HEAD>
		<!-- #include file ="html\HTMLTitle.html" -->
		<!--  Desktop Favicons  -->
		<link rel="icon" type="image/png" href="./images/favicon_96x96.ico" sizes="96x96">
		<link href="css/print_forms.css" rel="stylesheet" />
		<link rel="stylesheet" href="//code.jquery.com/ui/1.12.1/themes/base/jquery-ui.css">
		<script src="js/jquery/3.1.0/jquery.min.js"></script>
		<script src="js/jquery/1.12.4/jquery.js"></script>
		<script src="js/jqueryui/1.12.1/jquery-ui.min.js"></script>
		
		<style>
			BODY { 
					FONT-SIZE: 11px; 
					FONT-FAMILY: Verdana;
					/* background-image: url('./images/siform_fixus.jpg');            
                	background-repeat: no-repeat; */
				}	
			DIV.form_title { POSITION: fixed;PADDING-LEFT: 35em; TOP: 5px }		
			DIV.company_logo { POSITION: fixed;PADDING-LEFT: 6em; TOP: 1px; }
			DIV.printed_on { FONT-SIZE: 12px; POSITION: fixed; PADDING-LEFT: 3em; TOP: 1180px; display:none }
            DIV.invoice_no { FONT-SIZE: 26px; color:red; POSITION: fixed; PADDING-LEFT: 30em; TOP: 80px;display:none }			
			
			DIV.pr_code { FONT-SIZE: 14px; POSITION: fixed; PADDING-LEFT: 40em; TOP: 90px; display:none }
           
			DIV.note { FONT-SIZE: 12px; POSITION: fixed; PADDING-LEFT: 16em; TOP: 550px }                        				
			
			.created_by { FONT-SIZE: 12px; PADDING-LEFT: 3em; }	
			DIV.createdby_esign { PADDING-LEFT: 3em; display: none; }		
			.approved_by { FONT-SIZE: 12px; PADDING-LEFT: 45em; }
			DIV.approvedby_esign { PADDING-LEFT: 35em; display: none; }
			
			#imgCreatedByESignResize { WIDTH: 150px }
			#imgApprovedByESignResize { WIDTH: 150px }					
			

			
			DIV.so_no { FONT-SIZE: 14px; POSITION: fixed; PADDING-LEFT: 40em; TOP: 90px; }
			DIV.pr_date { FONT-SIZE: 14px; POSITION: fixed; PADDING-LEFT: 42em; TOP: 165px }
			DIV.terms { FONT-SIZE: 14px; POSITION: fixed; PADDING-LEFT: 42em; TOP: 193px }
			DIV.vendor_name { FONT-SIZE: 14px; POSITION: fixed; PADDING-LEFT: 12em; TOP: 165px }
			DIV.vendor_address { FONT-SIZE: 14px; POSITION: fixed; PADDING-LEFT: 12em; TOP: 193px }
			DIV.tin_no { FONT-SIZE: 14px; POSITION: fixed; PADDING-LEFT: 12em; TOP: 246px }

			DIV.po_no { FONT-SIZE: 14px; POSITION: fixed; PADDING-LEFT: 12em; TOP: 680px; }
			
			.net_amount {
				FONT-SIZE: 12px;
				FONT-WEIGHT: bold;
				position: fixed; 
				top: 663px;
				left: 678px;
			}

			.vat {
				FONT-SIZE: 12px;
				FONT-WEIGHT: bold;
				position: fixed; 
				top: 692px;
				left: 678px;
			}

			.vat_sales {
				FONT-SIZE: 12px;
				FONT-WEIGHT: bold;
				position: fixed; 
				top: 726px;
				left: 678px;
			}

			.vat_sales2 {
				FONT-SIZE: 12px;
				FONT-WEIGHT: bold;
				position: fixed; 
				top: 787px;
				left: 678px;
			}

			.vat2 {
				FONT-SIZE: 12px;
				FONT-WEIGHT: bold;
				position: fixed; 
				top: 811px;
				left: 678px;
			}

			.net_sales {
				FONT-SIZE: 16px;
				FONT-WEIGHT: bold;
				position: fixed; 
				top: 835px;
				left: 657px;
			}

			.vat3 {
				FONT-SIZE: 12px;
				FONT-WEIGHT: bold;
				position: fixed; 
				top: 815px;
				left: 198px;
			}

			.vat_sales3 {
				FONT-SIZE: 12px;
				FONT-WEIGHT: bold;
				position: fixed;
				top: 720px;
				left: 198px;
			}			

            .label_prepared_by { FONT-SIZE: 12px; POSITION: fixed; LEFT: 210px; top: 930px;}
            .label_approved_by { FONT-SIZE: 12px; POSITION: fixed; LEFT: 330px; top: 930px;}
            .label_delivered_by { FONT-SIZE: 12px; POSITION: fixed; LEFT: 450px; top: 930px;}

			.created_by { FONT-SIZE: 12px; POSITION: fixed; LEFT: 180px; top: 950px;}		

			table {								
				position: fixed;
				margin-left: 40px;
				top: 290px;
				border-style: none;
			}
			table td {				
				word-wrap: break-word;
				border-style: none;
				
			}
			.qty {
				width: 100px; /* Specify the width for the first column */
			}
			.uom {
				width: 70px; /* Specify the width for the second column */
			}
			.item {
				width: 550px; /* Specify the width for the third column */
			}

			.cost {
				width: 176px; /* Specify the width for the third column */
			}
			.netcost {
				width: 180px; /* Specify the width for the third column */
			}

		</style>
	</HEAD>
	<body>		

		<div class="page-header">				
			<div style="display:none;">
				<button id="btnPrinting" type="button" onClick="window.print()" style="background: khaki">
					Print
				</button>
			</div>
			<div class="company_logo" style="display:none">
				<a target="_blank">
					<div id="divCompanyLogo" runat="server"></div>
				</a>
			</div>
			<div class="printed_on">
				Printed On:
				<asp:label id="lblPrintedOn" runat="server"></asp:label>
			</div>
			<div class="invoice_no">
				<asp:label id="lblInvoiceNo" runat="server"></asp:label>
			</div>
			<div class="so_no">
				<asp:label id="lblSONo" runat="server"></asp:label>
			</div>	
			<div class="po_no">
				Customer PO# <asp:label id="lblPONo" runat="server"></asp:label>
			</div>
			<div class="pr_code">
				<asp:label id="lblPRCode" runat="server"></asp:label>
			</div>						
			<div class="pr_date">
				<asp:label id="lblPRDate" runat="server"></asp:label>
			</div>
			<div class="vendor_name">
				<asp:label id="lblVendorName" runat="server"></asp:label>
			</div>
			<div class="vendor_address">
				<asp:label id="lblVendorAddress" runat="server"></asp:label>
			</div>			
			<div class="tin_no">
				<asp:label id="lblVendorTinNo" Runat="server"></asp:label>				
			</div>
			<div class="terms">
				<asp:label id="lblTerms" Runat="server"></asp:label>&nbsp;Days				
			</div>	
			<div class="note">
				<asp:label id="lblNote" Runat="server"></asp:label>	
			</div>		
		</div>

		<div class="page">                                
							
			<!--*** CONTENT GOES HERE ***-->
			<!-- <div class="datagrid"> -->
				<!-- <asp:table id="tblQty" runat="server" CssClass="qty"></asp:table>	
				<asp:table id="tblUOM" runat="server" CssClass="uom"></asp:table>
				<asp:table id="tblItem" runat="server" CssClass="item"></asp:table>	
				<asp:table id="tblCost" runat="server" CssClass="cost"></asp:table>	
				<asp:table id="tblNetCost" runat="server" CssClass="netcost"></asp:table> -->
				<form id="Form1" runat="server">
					<asp:datagrid id="Datagrid" runat="server" BorderStyle="None"
						ShowFooter="False" ShowHeader="False" Cssclass="">
						<SelectedItemStyle></SelectedItemStyle>
						<AlternatingItemStyle></AlternatingItemStyle>
						<ItemStyle></ItemStyle>
						<HeaderStyle></HeaderStyle>
						<FooterStyle></FooterStyle>
						<PagerStyle></PagerStyle>
					</asp:datagrid>
				</form>				

				<asp:label id="lblNetCost" runat="server" CssClass="netcost"></asp:label>																							
								
				<div class="container">
					<div class="net_amount">									
						<asp:label id="lblNetAmount" runat="server" CssClass="net_amount"></asp:label>
					</div>			
					<div class="vat">									
						<asp:label id="lblVAT" runat="server" CssClass="vat"></asp:label>
					</div>	

					<div class="vat_sales">										
						<asp:label id="lblVatableSales" runat="server" CssClass="vat_sales"></asp:label>
					</div>
					
					<div class="vat2">										
						<asp:label id="lblVAT2" runat="server" CssClass="vat2"></asp:label>
					</div>	
					<div class="vat_sales2">										
						<asp:label id="lblVatableSales2" runat="server" CssClass="vat_sales2"></asp:label>
					</div>

					<div class="net_sales">										
						<asp:label id="lblNetSales" runat="server" CssClass="net_sales"></asp:label>
					</div>

					<div class="vat3">										
						<asp:label id="lblVAT3" runat="server" CssClass="vat3"></asp:label>
					</div>	
					<div class="vat_sales3">										
						<asp:label id="lblVatableSales3" runat="server" CssClass="vat_sales3"></asp:label>
					</div>
				</div>									

				<label class="label_prepared_by">Prepared By:</label>
				<label class="label_approved_by">Approved By:</label>
				<label class="label_delivered_by">Delivered By:</label>

				<asp:label id="lblCreatedBy" Cssclass= "created_by" runat="server" Font-Bold="True"></asp:label>
				<asp:label id="lblApprovedBy" Cssclass= "approved_by" runat="server" Font-Bold="True"></asp:label>
			<!-- </div>	 -->
		</div>
		
		<div class="page-footer">
			
			<div id="divCreatedByESignDrag" class="createdby_esign" runat="server"></div>
			<div id="divApprovedByESignDrag" class="approvedby_esign" runat="server"></div>
			
		</div>            						
		
		<script>			
			$(function() { $("#divCreatedByESignDrag").draggable(); });
			$(function() { $("#imgCreatedByESignResize").resizable(); });
			
			$(function() { $("#divApprovedByESignDrag").draggable(); });
			$(function() { $("#imgApprovedByESignResize").resizable(); });

			$(document).ready(function() {

				$('#btnPrinting').click(); // Trigger the button click event
				// Add the CSS classes to the specific td elements within the DataGrid
				$("#Datagrid td:nth-child(1)").addClass("qty");
				$("#Datagrid td:nth-child(2)").addClass("uom");
				$("#Datagrid td:nth-child(3)").addClass("item");
				$("#Datagrid td:nth-child(4)").addClass("cost");
				$("#Datagrid td:nth-child(5)").addClass("netcost");
			});

			$(document).ready(function() {
				// Get the text of lblTerms and trim any leading/trailing spaces
				var termsText = $("#<%= lblTerms.ClientID %>").text().trim();
				
				// Check if the text is "0" or empty
				if (termsText === "0" || termsText === "") {
					// If lblTerms text is "0" or empty, display "COD"
					var value = $(".terms").text("COD");
					console.log(value);
				} else {
					// If lblTerms has any other value, display "{value} Days"
					var value = $(".terms").text(termsText + " Days");
					console.log(value);
				}
			});

		</script>
	</body>
</HTML>
