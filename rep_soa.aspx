<%@ Page Language="vb" AutoEventWireup="false" Codebehind="rep_soa.aspx.vb" Inherits="mimi.rep_soa" %>
<%@ Register TagPrefix="ew" Namespace="eWorld.UI" Assembly="eWorld.UI, Version=1.9.0.0, Culture=neutral, PublicKeyToken=24d65337282035f2" %>
<!DOCTYPE HTML>
<HTML>
<HEAD>
	<meta charset="utf-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>SOA Report</title>
	<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css" crossorigin="anonymous" referrerpolicy="no-referrer" />

    <!--  Desktop Favicons  -->
    <link rel="icon" type="image/png" href="./images/favicon_96x96.ico" sizes="96x96">

	<!-- Using a specific version of Tailwind to avoid the warning -->
	<script src="https://cdn.tailwindcss.com"></script>
	<script>
		tailwind.config = {
			corePlugins: {
				preflight: false,
			}
		}
	</script>
	<style>
		@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap');
    body {
      font-family: 'Inter', sans-serif;
      background-color: #f3f4f6;
    }

    /* Styling for the original hidden elements - Keep them hidden */
    .backImg { height: 30px; }
    .asp-controls { display: none; }

    /* Enhanced table container with proper frozen header */
    .table-container {
      position: relative;
      max-height: 500px;
      overflow: auto;
      border: 1px solid #e5e7eb;
      border-radius: 0.5rem;
      background: white;
      z-index: 1;
    }

    #customerDropdownContent,
    #businessNameDropdownContent {
        z-index: 1001 !important; /* Higher than table's z-index */
    }

    /* Reset table styles for better control */
    #dgList {
      width: 100%;
      border-collapse: separate;
      border-spacing: 0;
      margin: 0;
      background: white;
    }

    /* Frozen header implementation */
    #dgList thead {
      position: sticky;
      top: 0;
      z-index: 20;
      background: #bfdbfe;
    }

    #dgList thead th {
      position: sticky;
      top: 0;
      background: #bfdbfe;
      color: #1e3a8a;
      font-weight: 600;
      text-transform: uppercase;
      font-size: 0.875rem;
      padding: 0.75rem 1rem;
      border-bottom: 2px solid #93c5fd;
      border-right: 1px solid #93c5fd;
      cursor: pointer;
      user-select: none;
      transition: background-color 0.2s;
      white-space: nowrap;
    }

    #dgList thead th:last-child {
      border-right: none;
    }

    #dgList thead th:hover {
      background: #93c5fd;
    }

    /* Sortable header styling */
    #dgList thead th.sortable {
      position: relative;
      padding-right: 2rem;
    }

    #dgList thead th .sort-indicator {
      position: absolute;
      right: 0.5rem;
      top: 50%;
      transform: translateY(-50%);
      width: 0;
      height: 0;
      opacity: 0.5;
    }

    #dgList thead th.sort-asc .sort-indicator {
      border-left: 5px solid transparent;
      border-right: 5px solid transparent;
      border-bottom: 8px solid #1e3a8a;
      opacity: 1;
    }

    #dgList thead th.sort-desc .sort-indicator {
      border-left: 5px solid transparent;
      border-right: 5px solid transparent;
      border-top: 8px solid #1e3a8a;
      opacity: 1;
    }

    #dgList thead th:not(.sort-asc):not(.sort-desc) .sort-indicator {
      border-left: 5px solid transparent;
      border-right: 5px solid transparent;
      border-bottom: 6px solid #6b7280;
      border-top: 2px solid transparent;
    }

    /* Body rows styling */
    #dgList tbody tr {
      background: white;
      border-bottom: 1px solid #e5e7eb;
    }

    #dgList tbody tr:nth-child(even) {
      background: #f9fafb;
    }

    #dgList tbody tr:hover {
      background: #f3f4f6;
    }

    #dgList tbody td {
      padding: 0.75rem 1rem;
      border-right: 1px solid #e5e7eb;
      vertical-align: middle;
    }

    #dgList tbody td:last-child {
      border-right: none;
    }

    /* Target the 6th column (Particulars) specifically */
    #dgList tbody tr td:nth-child(7) {
      white-space: pre-line; /* This will preserve line breaks and wrap text */
      line-height: 1.5;
      min-width: 300px;
      max-width: 500px; /* Optional: limit maximum width */
    }

    /* Footer styling */
    #dgList tfoot tr {
      background: #374151;
      color: white;
      font-weight: 600;
      position: sticky;
      bottom: 0;
      z-index: 10;
    }

    #dgList tfoot td {
      padding: 0.75rem 1rem;
      border-right: 1px solid #4b5563;
      border-top: 2px solid #6b7280;
    }

    #dgList tfoot td:last-child {
      border-right: none;
    }

    /* Scrollbar styling */
    .table-container::-webkit-scrollbar {
      width: 8px;
      height: 8px;
    }

    .table-container::-webkit-scrollbar-track {
      background: #f1f1f1;
      border-radius: 4px;
    }

    .table-container::-webkit-scrollbar-thumb {
      background: #c1c1c1;
      border-radius: 4px;
    }

    .table-container::-webkit-scrollbar-thumb:hover {
      background: #a1a1a1;
    }

    /* Styling for the included menus */
    .w3-main {
      margin-left: 200px; /* Adjust based on your sidebar width */
    }
    .w3-container.w3-main {
      padding-top: 43px; /* Adjust for top menu height */
    }
    
    /* Calendar popup styling */
    .calendarPopup {
      z-index: 1000;
      position: absolute;
      background: white;
      border: 1px solid #ccc;
      padding: 5px;
      border-radius: 4px;
      box-shadow: 0 2px 10px rgba(0,0,0,0.1);
    }
    
    /* Hide the original ASP.NET calendar controls but keep them functional */
    .asp-calendar {
      position: absolute;
      left: -9999px;
    }
    
    /* Custom calendar popup styling */
    .custom-calendar {
      position: absolute;
      background: white;
      border: 1px solid #ccc;
      border-radius: 4px;
      padding: 10px;
      box-shadow: 0 2px 10px rgba(0,0,0,0.1);
      z-index: 1000;
    }

    /* Add these styles to your existing CSS */
        .dropdown-search-container {
            padding: 8px;
            border-bottom: 1px solid #e5e7eb;
            background-color: #f9fafb;
            position: sticky;
            top: 0;
            z-index: 1002;
        }
        
        .dropdown-search {
            width: 100%;
            padding: 8px 12px;
            border: 1px solid #d1d5db;
            border-radius: 4px;
            font-size: 14px;
            box-sizing: border-box;
        }
        
        .dropdown-search:focus {
            outline: none;
            border-color: #9333ea;
            box-shadow: 0 0 0 3px rgba(147, 51, 234, 0.1);
        }
        
        .dropdown-no-results {
            padding: 12px;
            text-align: center;
            color: #6b7280;
            font-style: italic;
        }
        
        .dropdown-option {
            padding: 8px 12px;
            cursor: pointer;
            transition: background-color 0.2s;
            position: relative;
            z-index: 1;
        }
        
        .dropdown-option:hover {
            background-color: #f3f4f6;
        }
        
        .dropdown-option.highlighted {
            background-color: #ede9fe;
            color: #7c3aed;
        }

        #customerDropdownContent,
        #businessNameDropdownContent {
            box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05);
        }
	</style>
</HEAD>
<body class="bg-gray-100 text-gray-800">

	<div class="asp-controls">
		<!-- #include file ="html\TopContainerMenu.html" -->
		<!-- #include file ="html\SideBarMenu.html" -->
	</div>

	<!-- Original ASP.NET Form and controls are now part of the visible UI for a single form -->
	<FORM id="Form1" method="post" runat="server">
		
		<!-- Hidden fields to store the date values -->
		<asp:HiddenField ID="hdnDateFrom" runat="server" />
		<asp:HiddenField ID="hdnDateTo" runat="server" />
		
		<!-- !PAGE CONTENT! New professional UI -->
		<div class="container mx-auto px-4 sm:px-6 lg:px-8 mt-10">

			<!-- Header Section -->
			<div class="flex items-center justify-between pb-4 border-b-2 border-purple-500 mb-6">
				<div class="flex items-center space-x-4">
					<button id="backButton" class="text-gray-500 hover:text-gray-700 transition-colors duration-200">
						<i class="fas fa-arrow-left text-2xl"></i>
					</button>
					<h1 class="text-3xl font-bold text-gray-900" id="mainTitle">SOA Report</h1>
				</div>
				<div class="flex-grow text-right">
					<span class="text-lg font-semibold text-red-600" id="messageLabel"></span>
				</div>
			</div>

			<!-- Main Filters Section -->
			<div class="bg-white p-6 rounded-xl shadow-lg">
				<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
					
					<!-- Original ASP.NET controls are now hidden within the UI -->
					<div class="asp-controls">
						<asp:ImageButton id="btnBackImg" runat="server" ImageUrl="images/backarrow.png" Tooltip="Back To Reports" CssClass="backImg w3-hover-opacity" UseSubmitBehavior="False"/>
						<asp:label id="lblTitle" text="SOA Report" runat="server" ForeColor="Red" CssClass="Class: w3-bar-item w3-mobile"></asp:label>
						<ew:calendarpopup id="calDateFrom" runat="server" Format="MM/dd/yyyy" CssClass="asp-calendar"></ew:calendarpopup>
						<ew:calendarpopup id="calDateTo" runat="server" Format="MM/dd/yyyy" CssClass="asp-calendar"></ew:calendarpopup>
						<asp:radiobuttonlist id="rdoAccount" runat="server" AutoPostBack="True">
							<asp:ListItem Value="1" Selected="True">Account Name</asp:ListItem>
						</asp:radiobuttonlist>
						<asp:listbox id="lstCategories" runat="server" SelectionMode="Multiple"></asp:listbox>
						<asp:listbox id="lstSubCategories" runat="server" SelectionMode="Multiple"></asp:listbox>
						<asp:panel id="panelAccountName" runat="server" Visible="False">
							<asp:listbox id="lstCustomer" runat="server" SelectionMode="Single"></asp:listbox>
						</asp:panel>
						<asp:panel id="panelBusinessName" runat="server" Visible="True">
							<asp:listbox id="lstBusinessName" runat="server" SelectionMode="Single"></asp:listbox>
						</asp:panel>
						<asp:button id="btnGenerate" runat="server" Text="Generate!"></asp:button>
						<asp:button id="btnDownload" runat="server" Text="Export To Excel"></asp:button>
						<asp:button id="btnPrint" runat="server" Text="Print SOA"></asp:button>
						<asp:button id="btnFullView" runat="server" Text="Full View"></asp:button>
					</div>
					
					<!-- Date From -->
					<div class="flex flex-col">
						<label for="dateFrom" class="text-sm font-medium text-gray-700 mb-1">Date From</label>
						<div class="relative flex items-center">
							<input type="text" id="dateFrom" placeholder="MM/DD/YYYY" class="date-input form-input px-4 py-2 border rounded-lg focus:ring-purple-500 focus:border-purple-500 transition-colors duration-200 w-full pr-10" value="<%= calDateFrom.SelectedDate.ToString("MM/dd/yyyy") %>">
							<button id="calDateFromBtn" class="absolute right-0 mr-2 text-gray-500 hover:text-purple-600 transition-colors duration-200">
								<i class="fas fa-calendar-alt"></i>
							</button>
						</div>
					</div>

					<!-- Date To -->
					<div class="flex flex-col">
						<label for="dateTo" class="text-sm font-medium text-gray-700 mb-1">Date To</label>
						<div class="relative flex items-center">
							<input type="text" id="dateTo" placeholder="MM/DD/YYYY" class="date-input form-input px-4 py-2 border rounded-lg focus:ring-purple-500 focus:border-purple-500 transition-colors duration-200 w-full pr-10" value="<%= calDateTo.SelectedDate.ToString("MM/dd/yyyy") %>">
							<button id="calDateToBtn" class="absolute right-0 mr-2 text-gray-500 hover:text-purple-600 transition-colors duration-200">
								<i class="fas fa-calendar-alt"></i>
							</button>
						</div>
					</div>

					<!-- Account Selection -->
					<div class="col-span-1 md:col-span-2 lg:col-span-3">
						<div class="flex items-center space-x-4">
							<label class="inline-flex items-center">
								<input type="radio" name="accountType" value="1" id="rdoAccountName" class="form-radio h-4 w-4 text-purple-600 border-gray-300" checked>
								<span class="ml-2 text-gray-700">Account Name</span>
							</label>
						</div>
					</div>

					<!-- Account Name Listbox -->
					<div id="accountNamePanel" class="col-span-1 md:col-span-2 lg:col-span-3 flex flex-col space-y-2">
						<label class="text-sm font-medium text-gray-700 mb-1">Account Name</label>
						<div class="relative">
							<div id="customerDropdown" class="w-full bg-gray-50 border border-gray-300 rounded-lg px-4 py-2 cursor-pointer flex justify-between items-center transition-colors duration-200 hover:bg-gray-100">
								<span id="customerDropdownText">Select an Account</span>
								<i class="fas fa-chevron-down text-gray-500 text-xs"></i>
							</div>
							<div id="customerDropdownContent" class="absolute z-10 w-full mt-1 bg-white border border-gray-200 rounded-lg shadow-lg max-h-60 overflow-y-auto hidden">
								<!-- Options will be dynamically populated here -->
							</div>
						</div>
					</div>

					<!-- Business Name Listbox is now removed from the UI -->
					<div id="businessNamePanel" class="col-span-1 md:col-span-2 lg:col-span-3 flex-col space-y-2 hidden">
						<label class="text-sm font-medium text-gray-700 mb-1">Business Name</label>
						<div class="relative">
							<div id="businessNameDropdown" class="w-full bg-gray-50 border border-gray-300 rounded-lg px-4 py-2 cursor-pointer flex justify-between items-center transition-colors duration-200 hover:bg-gray-100">
								<span id="businessNameDropdownText">Select a Business</span>
								<i class="fas fa-chevron-down text-gray-500 text-xs"></i>
							</div>
							<div id="businessNameDropdownContent" class="absolute z-10 w-full mt-1 bg-white border border-gray-200 rounded-lg shadow-lg max-h-60 overflow-y-auto hidden">
								<!-- Options will be dynamically populated here -->
							</div>
						</div>
					</div>

				</div>
			</div>

			<!-- Action Buttons -->
			<div class="flex flex-wrap gap-4 justify-center mt-6">
				<button id="generateBtn" class="bg-purple-600 text-white px-6 py-3 rounded-lg font-semibold hover:bg-purple-700 transition-colors duration-200 shadow-md">
					Generate Report
				</button>
				<button id="downloadBtn" class="bg-green-600 text-white px-6 py-3 rounded-lg font-semibold hover:bg-green-700 transition-colors duration-200 shadow-md">
					Export to Excel
				</button>
				<button id="printBtn" class="bg-blue-600 text-white px-6 py-3 rounded-lg font-semibold hover:bg-blue-700 transition-colors duration-200 shadow-md">
					Print SOA
				</button>
			</div>

			<!-- Report Table & Message -->
			<div class="bg-white p-6 rounded-xl shadow-lg mt-6">
				<div class="table-container">
					<asp:datagrid id="dgList" runat="server" ItemStyle-Wrap="False" CellPadding="3" BackColor="White" BorderWidth="1px" BorderColor="#999999" AllowSorting="True" GridLines="Vertical" BorderStyle="None" ShowFooter="True" Width="100%"></asp:datagrid>
				</div>

				<div class="flex justify-between items-center mt-6">
					<button style="display:none;" id="fullViewBtn" class="bg-indigo-600 text-white px-4 py-2 rounded-lg font-semibold hover:bg-indigo-700 transition-colors duration-200 shadow-md hidden">
						Full View
					</button>
					<asp:label id="lblMessage" runat="server" ForeColor="Red"></asp:label>
				</div>
			</div>

		</div>

	</FORM>

	<script>
		// Vanilla JS equivalent of jQuery's $ and a bit of custom logic
const qs = s => document.querySelector(s);
const qsa = s => document.querySelectorAll(s);

document.addEventListener('DOMContentLoaded', () => {
  const dateFromInput = qs('#dateFrom');
  const dateToInput = qs('#dateTo');
  const hdnDateFrom = qs('#<%= hdnDateFrom.ClientID %>');
  const hdnDateTo = qs('#<%= hdnDateTo.ClientID %>');
  const generateBtn = qs('#generateBtn');
  const aspGenerateBtn = qs('#btnGenerate');
  const downloadBtn = qs('#downloadBtn');
  const aspDownloadBtn = qs('#btnDownload');
  const printBtn = qs('#printBtn');
  const aspPrintBtn = qs('#btnPrint');
  const backBtn = qs('#backButton');
  const aspBackBtn = qs('#btnBackImg');
  const fullViewBtn = qs('#fullViewBtn');
  const aspFullViewBtn = qs('#btnFullView');
  const customerDropdown = qs('#customerDropdown');
  const customerDropdownContent = qs('#customerDropdownContent');
  const businessNameDropdown = qs('#businessNameDropdown');
  const businessNameDropdownContent = qs('#businessNameDropdownContent');
  
  // Table sorting variables
  let table = qs('#dgList');
  let tableBody = table ? table.querySelector('tbody') : null;
  let tableRows = [];
  let currentSortColumn = -1;
  let currentSortDirection = 'asc';

  // Initialize dates from server-side values
  if (dateFromInput && hdnDateFrom) {
    dateFromInput.value = hdnDateFrom.value;
  }
  if (dateToInput && hdnDateTo) {
    dateToInput.value = hdnDateTo.value;
  }

  // Date formatting function
  const dateFormatter = (e) => {
    const input = e.target;
    let value = input.value.replace(/\D/g, '');
    
    if (value.length > 8) {
      value = value.substring(0, 8);
    }
    
    // Format as MM/DD/YYYY
    if (value.length > 4) {
      input.value = value.substring(0, 2) + '/' + value.substring(2, 4) + '/' + value.substring(4);
    } else if (value.length > 2) {
      input.value = value.substring(0, 2) + '/' + value.substring(2);
    } else {
      input.value = value;
    }
  };

  // Add event listeners for date formatting
  if (dateFromInput) {
    dateFromInput.addEventListener('input', dateFormatter);
    dateFromInput.addEventListener('change', () => {
      if (hdnDateFrom) hdnDateFrom.value = dateFromInput.value;
    });
  }
  if (dateToInput) {
    dateToInput.addEventListener('input', dateFormatter);
    dateToInput.addEventListener('change', () => {
      if (hdnDateTo) hdnDateTo.value = dateToInput.value;
    });
  }
  
  // Simple calendar functionality
  const createSimpleCalendar = (inputElement) => {
    const calendar = document.createElement('div');
    calendar.className = 'custom-calendar bg-white p-4 rounded shadow-lg';
    calendar.style.display = 'none';
    calendar.style.position = 'absolute';
    calendar.style.zIndex = '1000';
    
    // Get position of input element
    const rect = inputElement.getBoundingClientRect();
    calendar.style.top = (rect.bottom + window.scrollY) + 'px';
    calendar.style.left = (rect.left + window.scrollX) + 'px';
    
    // Create calendar content
    const today = new Date();
    const month = today.getMonth();
    const year = today.getFullYear();
    
    // Calendar header
    const header = document.createElement('div');
    header.className = 'flex justify-between items-center mb-2';
    header.innerHTML = `
      <button class="prev-month px-2 py-1 rounded hover:bg-gray-200">&lt;</button>
      <span class="font-semibold">${today.toLocaleString('default', { month: 'long' })} ${year}</span>
      <button class="next-month px-2 py-1 rounded hover:bg-gray-200">&gt;</button>
    `;
    
    // Calendar days
    const daysContainer = document.createElement('div');
    daysContainer.className = 'grid grid-cols-7 gap-1';
    
    // Day headers
    const dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    dayNames.forEach(day => {
      const dayElement = document.createElement('div');
      dayElement.className = 'text-center font-semibold text-sm';
      dayElement.textContent = day;
      daysContainer.appendChild(dayElement);
    });
    
    // Get first day of month
    const firstDay = new Date(year, month, 1).getDay();
    
    // Get days in month
    const daysInMonth = new Date(year, month + 1, 0).getDate();
    
    // Add empty cells for days before the first day of the month
    for (let i = 0; i < firstDay; i++) {
      const emptyCell = document.createElement('div');
      emptyCell.className = 'h-8';
      daysContainer.appendChild(emptyCell);
    }
    
    // Add cells for each day of the month
    for (let i = 1; i <= daysInMonth; i++) {
      const dayCell = document.createElement('div');
      dayCell.className = 'text-center cursor-pointer p-1 rounded hover:bg-purple-100';
      dayCell.textContent = i;
      
      dayCell.addEventListener('click', () => {
        const formattedDate = `${(month + 1).toString().padStart(2, '0')}/${i.toString().padStart(2, '0')}/${year}`;
        inputElement.value = formattedDate;
        if (inputElement === dateFromInput && hdnDateFrom) {
          hdnDateFrom.value = formattedDate;
        } else if (inputElement === dateToInput && hdnDateTo) {
          hdnDateTo.value = formattedDate;
        }
        calendar.style.display = 'none';
      });
      
      daysContainer.appendChild(dayCell);
    }
    
    // Add header and days to calendar
    calendar.appendChild(header);
    calendar.appendChild(daysContainer);
    
    // Add calendar to body
    document.body.appendChild(calendar);
    
    // Show/hide calendar
    return {
      show: () => {
        // Hide any other calendars
        document.querySelectorAll('.custom-calendar').forEach(cal => {
          cal.style.display = 'none';
        });
        
        // Position calendar
        const rect = inputElement.getBoundingClientRect();
        calendar.style.top = (rect.bottom + window.scrollY) + 'px';
        calendar.style.left = (rect.left + window.scrollX) + 'px';
        
        // Show calendar
        calendar.style.display = 'block';
      },
      hide: () => {
        calendar.style.display = 'none';
      }
    };
  };
  
  // Create calendars
  let fromCalendar, toCalendar;
  if (dateFromInput) {
    fromCalendar = createSimpleCalendar(dateFromInput);
  }
  if (dateToInput) {
    toCalendar = createSimpleCalendar(dateToInput);
  }
  
  // Add click handlers for the calendar icons
  const calDateFromBtn = qs('#calDateFromBtn');
  if (calDateFromBtn && fromCalendar) {
    calDateFromBtn.addEventListener('click', (e) => {
      e.preventDefault();
      e.stopPropagation();
      fromCalendar.show();
    });
  }

  const calDateToBtn = qs('#calDateToBtn');
  if (calDateToBtn && toCalendar) {
    calDateToBtn.addEventListener('click', (e) => {
      e.preventDefault();
      e.stopPropagation();
      toCalendar.show();
    });
  }
  
  // Close calendar when clicking outside
  document.addEventListener('click', (e) => {
    if (!e.target.closest('.custom-calendar') && 
      !e.target.closest('#calDateFromBtn') && 
      !e.target.closest('#calDateToBtn')) {
      if (fromCalendar) fromCalendar.hide();
      if (toCalendar) toCalendar.hide();
    }
  });

  // Function to populate and manage custom dropdowns
  const setupCustomDropdown = (dropdown, aspListbox, dropdownContent, dropdownText) => {
    if (aspListbox) {
      // Populate custom dropdown with options from the hidden listbox
      Array.from(aspListbox.options).forEach(option => {
        const optionDiv = document.createElement('div');
        optionDiv.classList.add('px-4', 'py-2', 'cursor-pointer', 'hover:bg-gray-100');
        optionDiv.textContent = option.textContent;
        optionDiv.dataset.value = option.value;
        dropdownContent.appendChild(optionDiv);

        optionDiv.addEventListener('click', () => {
          // Update hidden ASP.NET listbox selection
          Array.from(aspListbox.options).forEach(o => o.selected = false);
          const selectedOption = Array.from(aspListbox.options).find(o => o.value === optionDiv.dataset.value);
          if (selectedOption) {
            selectedOption.selected = true;
            dropdownText.textContent = optionDiv.textContent;
            dropdownContent.classList.add('hidden');
          }
        });
      });
    }

    // Toggle dropdown visibility
    if (dropdown) {
      dropdown.addEventListener('click', () => {
        dropdownContent.classList.toggle('hidden');
      });
    }
    
    // Hide dropdown when clicking outside
    document.addEventListener('click', (e) => {
      if (dropdown && !dropdown.contains(e.target) && !dropdownContent.contains(e.target)) {
        dropdownContent.classList.add('hidden');
      }
    });
  };

  // Initialize both dropdowns
  setupCustomerDropdownWithSearch(customerDropdown, qs('#lstCustomer'), customerDropdownContent, qs('#customerDropdownText'));
  setupCustomDropdown(businessNameDropdown, qs('#lstBusinessName'), businessNameDropdownContent, qs('#businessNameDropdownText'));

  // Syncing buttons
  if (generateBtn) {
    generateBtn.addEventListener('click', (e) => {
      e.preventDefault();
      // Update the ASP.NET calendar values from hidden fields
      if (hdnDateFrom && hdnDateTo) {
        // These values will be used in the code-behind
        if (aspGenerateBtn) aspGenerateBtn.click();
      }
    });
  }
  if (downloadBtn) {
    downloadBtn.addEventListener('click', (e) => {
      e.preventDefault();
      if (aspDownloadBtn) aspDownloadBtn.click();
    });
  }
  if (printBtn) {
    printBtn.addEventListener('click', (e) => {
      e.preventDefault();
      if (aspPrintBtn) aspPrintBtn.click();
    });
  }
  if (backBtn) {
    backBtn.addEventListener('click', (e) => {
      e.preventDefault();
      if (aspBackBtn) aspBackBtn.click();
    });
  }

  if (aspFullViewBtn) {
    // Show the button if the ASP.NET control is visible
    if (aspFullViewBtn.style.visibility !== 'hidden' && aspFullViewBtn.style.display !== 'none') {
      if (fullViewBtn) fullViewBtn.classList.remove('hidden');
    }
    if (fullViewBtn) {
      fullViewBtn.addEventListener('click', (e) => {
        e.preventDefault();
        if (aspFullViewBtn) aspFullViewBtn.click();
      });
    }
  }

  // Syncing message label
  const aspMessage = qs('#lblMessage');
  const messageLabel = qs('#messageLabel');
  if (aspMessage && messageLabel) {
    // Using MutationObserver to watch for changes in the ASP.NET label
    const observer = new MutationObserver((mutations) => {
      mutations.forEach((mutation) => {
        if (mutation.type === 'childList' || mutation.type === 'characterData') {
          messageLabel.textContent = aspMessage.textContent;
        }
      });
    });
    observer.observe(aspMessage, { childList: true, subtree: true, characterData: true });
    messageLabel.textContent = aspMessage.textContent; // Initial sync
  }
  
  class DataGridSorter {
    constructor(tableId) {
        this.table = document.getElementById(tableId);
        if (!this.table) return;
        
        this.tbody = this.table.querySelector('tbody');
        this.currentSort = { column: -1, direction: 'asc' };
        
        this.init();
    }
    
    init() {
        // Add sortable class and indicators to existing headers
        this.addSortableHeaders();
        
        // Add click listeners to sortable headers
        const headers = this.table.querySelectorAll('thead th.sortable');
        headers.forEach((header, index) => {
            header.addEventListener('click', () => {
                const dataType = this.determineColumnType(index);
                this.sortTable(index, dataType);
            });
            
            // Add keyboard support
            header.setAttribute('tabindex', '0');
            header.addEventListener('keydown', (e) => {
                if (e.key === 'Enter' || e.key === ' ') {
                    e.preventDefault();
                    header.click();
                }
            });
        });
    }
    
    addSortableHeaders() {
        const headers = this.table.querySelectorAll('thead th');
        headers.forEach(header => {
            if (!header.classList.contains('sortable')) {
                header.classList.add('sortable');
                
                // Add sort indicator
                const indicator = document.createElement('span');
                indicator.className = 'sort-indicator';
                header.appendChild(indicator);
            }
        });
    }
    
    determineColumnType(columnIndex) {
        const rows = this.tbody.querySelectorAll('tr');
        if (rows.length === 0) return 'text';
        
        const cellContent = rows[0].cells[columnIndex]?.textContent?.trim() || '';
        
        // Check if it's a number (with possible currency symbols, commas, etc.)
        if (/^[\$€£]?[-+]?[0-9,]*\.?[0-9]+([eE][-+]?[0-9]+)?%?$/.test(cellContent)) {
            return 'number';
        }
        
        // Check if it's a date
        const potentialDate = new Date(cellContent);
        if (!isNaN(potentialDate.getTime()) && cellContent.match(/\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4}|\d{4}-\d{2}-\d{2}/)) {
            return 'date';
        }
        
        return 'text';
    }
    
    sortTable(columnIndex, dataType) {
        // Determine sort direction
        let direction = 'asc';
        if (this.currentSort.column === columnIndex && this.currentSort.direction === 'asc') {
            direction = 'desc';
        }
        
        // Update current sort
        this.currentSort = { column: columnIndex, direction: direction };
        
        // Update header classes
        this.updateHeaderClasses(columnIndex, direction);
        
        // Get all rows except footer
        const rows = Array.from(this.tbody.querySelectorAll('tr'));
        
        // Sort rows
        const sortedRows = this.sortRows(rows, columnIndex, dataType, direction);
        
        // Re-append rows to tbody
        this.tbody.innerHTML = '';
        sortedRows.forEach(row => this.tbody.appendChild(row));
    }
    
    updateHeaderClasses(activeColumn, direction) {
        const headers = this.table.querySelectorAll('thead th.sortable');
        headers.forEach((header, index) => {
            header.classList.remove('sort-asc', 'sort-desc');
            if (index === activeColumn) {
                header.classList.add(`sort-${direction}`);
            }
        });
    }
    
    sortRows(rows, columnIndex, dataType, direction) {
        return rows.sort((a, b) => {
            const aValue = this.getCellValue(a, columnIndex, dataType);
            const bValue = this.getCellValue(b, columnIndex, dataType);
            
            let comparison = 0;
            
            if (aValue < bValue) {
                comparison = -1;
            } else if (aValue > bValue) {
                comparison = 1;
            }
            
            return direction === 'desc' ? comparison * -1 : comparison;
        });
    }
    
    getCellValue(row, columnIndex, dataType) {
        const cell = row.cells[columnIndex];
        if (!cell) return '';
        
        const text = cell.textContent.trim();
        
        switch (dataType) {
            case 'number':
                // Remove currency symbols, commas, and convert to number
                const numericValue = parseFloat(text.replace(/[\$,€£%]/g, '')) || 0;
                return numericValue;
                
            case 'date':
                // Parse date
                const dateValue = new Date(text);
                return isNaN(dateValue.getTime()) ? new Date(0) : dateValue;
                
            case 'text':
            default:
                // Case-insensitive text comparison
                return text.toLowerCase();
        }
    }
    
    // Method to reinitialize after table content changes (for ASP.NET postbacks)
    reinitialize() {
        if (!this.table) return;
        
        this.tbody = this.table.querySelector('tbody');
        this.currentSort = { column: -1, direction: 'asc' };
        
        // Clear existing event listeners by replacing headers
        const headers = this.table.querySelectorAll('thead th.sortable');
        headers.forEach(header => {
            const newHeader = header.cloneNode(true);
            header.parentNode.replaceChild(newHeader, header);
        });
        
        // Reinitialize
        this.init();
    }
}

// Replace your existing table initialization code with this:
document.addEventListener('DOMContentLoaded', () => {
    // Your existing code here...
    
    // Initialize DataGrid Sorter
    const initializeDataGridSorter = () => {
        if (document.getElementById('dgList')) {
            window.dataGridSorter = new DataGridSorter('dgList');
        }
    };
    
    // Initial initialization
    initializeDataGridSorter();
    
    // Re-initialize after any AJAX updates or postbacks
    const observer = new MutationObserver((mutations) => {
        mutations.forEach((mutation) => {
            if (mutation.addedNodes.length > 0) {
                mutation.addedNodes.forEach((node) => {
                    if (node.nodeType === 1 && (node.id === 'dgList' || node.querySelector('#dgList'))) {
                        setTimeout(initializeDataGridSorter, 100);
                    }
                });
            }
        });
    });
    
    const tableContainer = document.querySelector('.table-container');
    if (tableContainer) {
        observer.observe(tableContainer, { childList: true, subtree: true });
    }
    
    // For ASP.NET UpdatePanels
    if (typeof Sys !== 'undefined') {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function() {
            setTimeout(initializeDataGridSorter, 100);
        });
    }
    
    // Your existing code continues here...
});

// Global function to manually reinitialize (call this after programmatic table updates)
window.reinitializeDataGrid = function() {
    if (window.dataGridSorter) {
        window.dataGridSorter.reinitialize();
    } else {
        window.dataGridSorter = new DataGridSorter('dgList');
    }
};
});

        // Add this function to fix table structure
        function fixTableStructure() {
            const table = document.getElementById('dgList');
            if (!table) return;

            // Check if thead already exists
            if (table.querySelector('thead')) return;

            const tbody = table.querySelector('tbody');
            if (!tbody) return;

            // Get the first row (header row)
            const headerRow = tbody.querySelector('tr:first-child');
            if (!headerRow) return;

            // Create a new thead element
            const thead = document.createElement('thead');
            thead.appendChild(headerRow.cloneNode(true));
            table.insertBefore(thead, tbody);

            // Remove the original header row from tbody
            headerRow.remove();

            // Convert all td elements in thead to th
            const headerCells = thead.querySelectorAll('td');
            headerCells.forEach(cell => {
                const th = document.createElement('th');
                th.innerHTML = cell.innerHTML;
                // Copy all attributes
                Array.from(cell.attributes).forEach(attr => {
                    th.setAttribute(attr.name, attr.value);
                });
                th.style.cssText = cell.style.cssText;
                cell.parentNode.replaceChild(th, cell);
            });

            // Apply sticky styles to the header
            const style = document.createElement('style');
            style.textContent = `
        #dgList thead tr {
            position: sticky;
            top: 0;
            z-index: 10;
            background: #bfdbfe !important;
        }
        #dgList thead th {
            position: sticky;
            top: 0;
            background: #bfdbfe;
            color: #1e3a8a;
            font-weight: 600;
            text-transform: uppercase;
            font-size: 0.875rem;
            padding: 0.75rem 1rem;
            border-bottom: 2px solid #93c5fd;
            border-right: 1px solid #93c5fd;
            cursor: pointer;
            user-select: none;
            transition: background-color 0.2s;
            white-space: nowrap;
        }
        #dgList thead th:last-child {
            border-right: none;
        }
    `;
            document.head.appendChild(style);
        }

        // Call this function when the page loads and after any updates
        document.addEventListener('DOMContentLoaded', function () {
            // Initial fix
            fixTableStructure();

            // Also fix after any potential ASP.NET postbacks
            if (typeof Sys !== 'undefined') {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                    setTimeout(fixTableStructure, 100);
                });
            }

            // Reinitialize DataGridSorter after fixing table structure
            if (window.dataGridSorter) {
                window.dataGridSorter.reinitialize();
            }
        });

        // Update the setupCustomDropdown function for customer dropdown
        const setupCustomerDropdownWithSearch = (dropdown, aspListbox, dropdownContent, dropdownText) => {
            // Set high z-index for the dropdown content
            dropdownContent.style.zIndex = '1001';

            if (aspListbox) {

                // Store original options for filtering
                const originalOptions = Array.from(aspListbox.options).map(option => ({
                    text: option.textContent,
                    value: option.value,
                    element: option
                }));

                // Create search input
                const searchContainer = document.createElement('div');
                searchContainer.className = 'dropdown-search-container';

                const searchInput = document.createElement('input');
                searchInput.type = 'text';
                searchInput.className = 'dropdown-search';
                searchInput.placeholder = 'Search accounts...';

                searchContainer.appendChild(searchInput);
                dropdownContent.appendChild(searchContainer);

                // Function to filter and populate options
                const populateFilteredOptions = (searchTerm = '') => {
                    // Clear existing options (except search container)
                    while (dropdownContent.children.length > 1) {
                        dropdownContent.removeChild(dropdownContent.lastChild);
                    }

                    // Filter options based on search term
                    const filteredOptions = originalOptions.filter(option =>
                        option.text.toLowerCase().includes(searchTerm.toLowerCase())
                    );

                    // Display results or no results message
                    if (filteredOptions.length === 0) {
                        const noResults = document.createElement('div');
                        noResults.className = 'dropdown-no-results';
                        noResults.textContent = 'No accounts found';
                        dropdownContent.appendChild(noResults);
                    } else {
                        // Add filtered options
                        filteredOptions.forEach(option => {
                            const optionDiv = document.createElement('div');
                            optionDiv.className = 'dropdown-option';
                            optionDiv.textContent = option.text;
                            optionDiv.dataset.value = option.value;

                            optionDiv.addEventListener('click', () => {
                                // Update hidden ASP.NET listbox selection
                                Array.from(aspListbox.options).forEach(o => o.selected = false);
                                option.element.selected = true;

                                // Update dropdown text
                                dropdownText.textContent = option.text;

                                // Hide dropdown
                                dropdownContent.classList.add('hidden');

                                // Clear search
                                searchInput.value = '';
                            });

                            dropdownContent.appendChild(optionDiv);
                        });
                    }
                };

                // Initial population
                populateFilteredOptions();

                // Add input event listener for search
                searchInput.addEventListener('input', (e) => {
                    populateFilteredOptions(e.target.value);
                });

                // Add keyboard navigation
                searchInput.addEventListener('keydown', (e) => {
                    const options = dropdownContent.querySelectorAll('.dropdown-option');
                    let highlighted = dropdownContent.querySelector('.dropdown-option.highlighted');

                    if (e.key === 'ArrowDown') {
                        e.preventDefault();

                        if (!highlighted) {
                            // Highlight first option
                            if (options.length > 0) {
                                options[0].classList.add('highlighted');
                            }
                        } else {
                            // Move to next option
                            const index = Array.from(options).indexOf(highlighted);
                            if (index < options.length - 1) {
                                highlighted.classList.remove('highlighted');
                                options[index + 1].classList.add('highlighted');
                                options[index + 1].scrollIntoView({ block: 'nearest' });
                            }
                        }
                    } else if (e.key === 'ArrowUp') {
                        e.preventDefault();

                        if (highlighted) {
                            const index = Array.from(options).indexOf(highlighted);
                            if (index > 0) {
                                highlighted.classList.remove('highlighted');
                                options[index - 1].classList.add('highlighted');
                                options[index - 1].scrollIntoView({ block: 'nearest' });
                            }
                        }
                    } else if (e.key === 'Enter') {
                        e.preventDefault();

                        if (highlighted) {
                            highlighted.click();
                        }
                    }
                });
            }

            // Toggle dropdown visibility and focus on search input
            if (dropdown) {
                dropdown.addEventListener('click', () => {
                    const isHidden = dropdownContent.classList.contains('hidden');

                    // Hide all other dropdowns
                    document.querySelectorAll('.custom-dropdown-content').forEach(content => {
                        if (content !== dropdownContent) {
                            content.classList.add('hidden');
                        }
                    });

                    // Toggle this dropdown
                    dropdownContent.classList.toggle('hidden');

                    // Focus on search input when dropdown is shown
                    if (isHidden) {
                        setTimeout(() => {
                            const searchInput = dropdownContent.querySelector('.dropdown-search');
                            if (searchInput) {
                                searchInput.focus();
                            }
                        }, 10);
                    }
                });
            }

            // Hide dropdown when clicking outside
            document.addEventListener('click', (e) => {
                if (dropdown && !dropdown.contains(e.target) && !dropdownContent.contains(e.target)) {
                    dropdownContent.classList.add('hidden');
                }
            });
        };
    </script>
</body>
</HTML>
