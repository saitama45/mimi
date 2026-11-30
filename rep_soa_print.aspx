<%@ Page Language="vb" AutoEventWireup="false" Codebehind="rep_soa_print.aspx.vb" Inherits="mimi.rep_soa_print" %>
<%@ Register TagPrefix="ew" Namespace="eWorld.UI" Assembly="eWorld.UI, Version=1.9.0.0, Culture=neutral, PublicKeyToken=24d65337282035f2" %>
<!DOCTYPE html>
<HTML>
	<HEAD>
		<!-- #include file ="html\HTMLTitle.html" -->
		<!--  Desktop Favicons  -->
		<link rel="icon" type="image/png" href="./images/favicon_96x96.ico" sizes="96x96">
		<link href="css/print_forms.css" rel="stylesheet" />
		<script src="js/jquery/3.6.0/jquery.min.js"></script>
		<style>
			BODY { FONT-SIZE: 11px; FONT-FAMILY: Verdana }	
			DIV.form_title { POSITION: absolute;PADDING-LEFT: 30em; TOP: 5px }
			DIV.company_logo { POSITION: absolute;PADDING-LEFT: 6em; TOP: 1px; }
			DIV.printed_on { FONT-SIZE: 12px; POSITION: absolute; PADDING-LEFT: 3em; TOP: 950px }
			DIV.business_name { FONT-SIZE: 12px; POSITION: absolute; PADDING-LEFT: 3em; TOP: 150px }			
			DIV.client { FONT-SIZE: 12px; POSITION: absolute;PADDING-LEFT: 3em; TOP: 150px }						
			DIV.address { FONT-SIZE: 12px; POSITION: absolute; PADDING-LEFT: 3em; TOP: 90px }
			DIV.tin_no { FONT-SIZE: 12px; POSITION: absolute; PADDING-LEFT: 3em; TOP: 110px }
			DIV.note { FONT-SIZE: 12px; POSITION: absolute; PADDING-LEFT: 43em; TOP: 145px }								
					
			DIV.received_by { FONT-SIZE: 12px; display: flex; flex-wrap: wrap; row-gap: 10px; column-gap: 3em; }

			.created_by { FONT-SIZE: 12px; PADDING-LEFT: 3em; }	
			DIV.createdby_esign { PADDING-LEFT: 3em; display: inline-block; }		
			.approved_by { FONT-SIZE: 12px; PADDING-LEFT: 45em; }
			DIV.approvedby_esign { PADDING-LEFT: 35em; display: inline-block; }
			#imgCreatedByESignResize { WIDTH: 150px }
			#imgApprovedByESignResize { WIDTH: 150px }
			LABEL.received { MARGIN-LEFT: 200px }
			LABEL.authorize { POSITION: absolute; PADDING-LEFT: 25em; TOP: 720px }
			LABEL.signature { MARGIN-LEFT: 280px }				
			.centerHeaderText td { text-align: center; }
			.page-header, .page-header-space {
				height: 180px;
			}

			.page-footer, .page-footer-space {
				height: 60px;
			}
				
			.page-header {
				position: fixed;
				top: 0mm;
				width: 100%;

			}

			.page-footer {
				position: fixed;
				bottom: 0;
				width: 100%;

			}

			.page {
				page-break-after: auto;
			}
			
			@page {
				margin: 15mm
			}

			.push_left {
				margin-left: auto;
			}

			@media print {
				thead {display: table-header-group;} 
				tfoot {display: table-footer-group;}
				
				button {display: none;}
				
				body {margin: 0;}
			}			

			.image_header {
				position: relative;				
			}
			
			#dgList {
				table-layout: auto;
				width: 100%; 				
			}
			
			DIV.datagrid { FONT-SIZE: 11px; WIDTH: 850px;  PADDING-LEFT: 2.5em;  }
			
			/* New style for wrapping the Particulars column */
			.wrap-particulars {
				white-space: normal !important;
				word-wrap: break-word;
				max-width: 350px; /* Adjust as needed */
			}

			/* Override the nowrap from the ItemStyle */
			#dgList tr td:nth-child(7) {
				white-space: normal !important;
			}
		</style>
	</HEAD>
	<body>		
		<form id="Form1" runat="server">
			<div style="display:none;">
				<button id="btnPrinting" type="button" onClick="window.print()" style="background: khaki">
					Print
				</button>
			</div>
			<div class="page-header">
				<div class="form_title">
					<h1>Statement of Account</h1>
					<asp:label id="lblTitle" runat="server" Visible="False"></asp:label>
				</div>		
				<div class="company_logo">
					<a target="_blank">
						<div id="divCompanyLogo" runat="server"></div>
					</a>		
				</div>
				<div class="address">
					<asp:label id="lblAddress" runat="server"></asp:label>
				</div>
				<div class="tin_no">
					<asp:label id="lblTinNo" runat="server"></asp:label>
				</div>
				<asp:panel id="panelBusinessName" runat="server" Visible="True">
				<div class="business_name">
					Business Name:&nbsp;<asp:label id="lblBusinessName" runat="server"></asp:label>
				</div>
			</asp:panel>
			<asp:panel id="panelClientName" runat="server" Visible="False">
				<div class="client">
					Client Name:&nbsp;<asp:label id="lblClient" runat="server"></asp:label>
				</div>														
			</asp:panel>
			</div>						
			
			<div class="page-footer">
				<div class="received_by">
					<label STYLE="FONT-SIZE: 12px; FONT-WEIGHT: bold; PADDING-LEFT: 2em;">RECEIVED BY:</label>
					<label STYLE="FONT-SIZE: 12px; FONT-WEIGHT: bold; PADDING-LEFT: 35em; display:none">APPROVED BY:</label>
					<div class="push_left">
						Printed On:&nbsp;<asp:label id="lblPrintedOn" runat="server"></asp:label>
					</div>	
				</div>							
				<br><br>
				<div id="divCreatedByESignDrag" class="createdby_esign" runat="server"></div>
				<div id="divApprovedByESignDrag" class="approvedby_esign" runat="server" Visbile="False"></div>
				<br>
				<asp:label id="lblCreatedBy" Cssclass= "created_by" runat="server" Font-Bold="True"></asp:label>								
				<asp:label id="lblApprovedBy" Cssclass= "approved_by" runat="server" Font-Bold="True" Visible="False"></asp:label>	
			</div>
			
			<table>
				<thead>
					<tr>
						<td>
							<!--place holder for the fixed-position header-->
							<div class="page-header-space"></div>
						</td>
					</tr>
				</thead>
			
				<tbody>
					<tr>
						<td>
							<div class="page">
								<!--*** CONTENT GOES HERE ***-->
								<div class="datagrid">
									<asp:datagrid id="dgList" runat="server" ItemStyle-Wrap="false" CellPadding="1" BackColor="Transparent" 
										BorderWidth="1px" BorderColor="Black" AllowSorting="True" GridLines="both" BorderStyle="Solid"
										ShowFooter="True">
										<ItemStyle Wrap="False" HorizontalAlign="Left"></ItemStyle>
										<HeaderStyle Font-Bold="True" ForeColor="Black" BackColor="White" CssClass="centerHeaderText"></HeaderStyle>
										<FooterStyle Font-Bold="True" ForeColor="Black" HorizontalAlign="Center"></FooterStyle>
										<PagerStyle HorizontalAlign="Center" VerticalAlign="Middle" ForeColor="Black" BackColor="#999999" Mode="NumericPages"></PagerStyle>
									</asp:datagrid>							
								</div>	
							</div>
						</td>
					</tr>
				 </tbody>
			
				<tfoot>
					<tr>
						<td>
							<!--place holder for the fixed-position footer-->
							<div class="page-footer-space"></div>
						</td>
					</tr>
				</tfoot>
			</table>
								
			<div style="display:none">
				<asp:button id="BtnFirst" style="Z-INDEX: 0" accessKey="F" runat="server" Width="40px" CausesValidation="False"
					Text="(F)irst" Visible="False" ToolTip="Go to the first page of records. Alt-F."></asp:button>
				<asp:button id="btnPrevious" style="Z-INDEX: 0" accessKey="P" runat="server" Width="64px" CausesValidation="False"
					Text="(P)revious" Visible="False" ToolTip="Go to the previous page of records. Alt-P."></asp:button>
				<asp:button id="BtnNext" style="Z-INDEX: 0" accessKey="N" runat="server" Width="40px" CausesValidation="False"
					Text="(N)ext" Visible="False" ToolTip="Go to the next page of records. Alt-N."></asp:button>
				<asp:button id="btnLast" style="Z-INDEX: 0" accessKey="L" runat="server" Width="40px" CausesValidation="False"
					Text="(L)ast" Visible="False" ToolTip="Go to the last page of records. Alt-L."></asp:button>
				<asp:dropdownlist id="ddlRecordsPerPage" style="Z-INDEX: 0" runat="server" Width="44px" Height="54px"
					Visible="False" AutoPostBack="False">
					<asp:ListItem Value="5">5</asp:ListItem>
					<asp:ListItem Value="10">10</asp:ListItem>
					<asp:ListItem Value="25">25</asp:ListItem>
					<asp:ListItem Value="5000" Selected="True">5000</asp:ListItem>
				</asp:dropdownlist>
				<asp:textbox id="txtSearch" style="Z-INDEX: 0" accessKey="K" runat="server" Width="90px" Visible="False"
					ToolTip="Type your search key here and press the search button to perform search on the sorted column. Alt-K."
					MaxLength="20"></asp:textbox>
				<asp:textbox id="txtFormAction" style="Z-INDEX: 0" runat="server" Width="56px" Visible="False"></asp:textbox>
				<asp:button id="btnSearch" style="Z-INDEX: 0" accessKey="S" runat="server" Width="64px" CausesValidation="False"
					Text="(S)earch!" Height="24px" Visible="False" ToolTip="Press this button after typing your search key to perform search on the sorted column. Alt-S."></asp:button>
				<asp:label id="lblPageRecordCount" style="Z-INDEX: 0" runat="server" Visible="False">Records in this page - Page X of Y</asp:label>
				<asp:textbox id="txtMorePage" style="Z-INDEX: 0" runat="server" Width="32px" Height="18px" Visible="False">0</asp:textbox>
				<asp:textbox id="txtPageNo" style="Z-INDEX: 0" runat="server" Width="32px" Height="18px" Visible="False">0</asp:textbox>
				<asp:label id="lblClient_ID" style="Z-INDEX: 0" runat="server" Visible="False" Font-Size="X-Small"
					Font-Bold="True" Font-Names="Verdana" ForeColor="Black"></asp:label>
			</div>
			
		</form>
		<script>			
            $(function () { $("#divCreatedByESignDrag").draggable(); });
            $(function () { $("#imgCreatedByESignResize").resizable(); });

            $(function () { $("#divApprovedByESignDrag").draggable(); });
            $(function () { $("#imgApprovedByESignResize").resizable(); });

            $(document).ready(function () {
                // Function to find and wrap the Particulars column
                function wrapParticularsColumn() {
                    // Find the table headers
                    var headers = $("#dgList th");
                    var particularsIndex = -1;

                    // Find the index of the "Particulars" column
                    headers.each(function (index) {
                        if ($(this).text().trim() === "Particulars") {
                            particularsIndex = index;
                            return false; // break out of the loop
                        }
                    });

                    // If we found the Particulars column
                    if (particularsIndex !== -1) {
                        // Apply wrapping to all cells in the Particulars column
                        $("#dgList tr").each(function () {
                            var cell = $(this).find("td").eq(particularsIndex);
                            cell.addClass("wrap-particulars");
                        });
                    }
                }

                // Call the function to wrap the Particulars column
                wrapParticularsColumn();

                // Trigger the print after a short delay to allow DOM updates
                setTimeout(function () {
                    $('#btnPrinting').click();
                }, 100);
            });
        </script>
	</body>
</HTML>
