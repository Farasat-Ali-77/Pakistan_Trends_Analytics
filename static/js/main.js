/**
 * Pakistan Economic Analytics - Main JavaScript
 */

document.addEventListener('DOMContentLoaded', function() {
    // Initialize components
    initSidebar();
    initTooltips();
    initCharts();
    initDataTables();
    initFormValidation();
});

/**
 * Sidebar Toggle for Mobile
 */
function initSidebar() {
    const sidebarToggle = document.getElementById('sidebarToggle');
    const sidebar = document.querySelector('.sidebar');
    
    if (sidebarToggle && sidebar) {
        sidebarToggle.addEventListener('click', function() {
            sidebar.classList.toggle('show');
        });
        
        // Close sidebar when clicking outside on mobile
        document.addEventListener('click', function(e) {
            if (window.innerWidth < 992) {
                if (!sidebar.contains(e.target) && !sidebarToggle.contains(e.target)) {
                    sidebar.classList.remove('show');
                }
            }
        });
    }
}

/**
 * Initialize Bootstrap Tooltips
 */
function initTooltips() {
    const tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
    tooltipTriggerList.map(function(tooltipTriggerEl) {
        return new bootstrap.Tooltip(tooltipTriggerEl);
    });
}

/**
 * Initialize Charts (if Chart.js is present)
 */
function initCharts() {
    if (typeof Chart === 'undefined') return;
    
    // Set default chart options
    Chart.defaults.font.family = "'Segoe UI', sans-serif";
    Chart.defaults.color = '#6c757d';
    Chart.defaults.plugins.legend.labels.usePointStyle = true;
    Chart.defaults.plugins.tooltip.backgroundColor = 'rgba(33, 37, 41, 0.95)';
    Chart.defaults.plugins.tooltip.padding = 12;
    Chart.defaults.plugins.tooltip.cornerRadius = 8;
}

/**
 * Initialize DataTable-like functionality
 */
function initDataTables() {
    const searchInputs = document.querySelectorAll('.data-table-search');
    
    searchInputs.forEach(function(input) {
        const tableId = input.dataset.table;
        const table = document.getElementById(tableId);
        
        if (table) {
            input.addEventListener('keyup', function() {
                const searchText = this.value.toLowerCase();
                const rows = table.querySelectorAll('tbody tr');
                
                rows.forEach(function(row) {
                    const text = row.textContent.toLowerCase();
                    row.style.display = text.includes(searchText) ? '' : 'none';
                });
            });
        }
    });
}

/**
 * Form Validation
 */
function initFormValidation() {
    const forms = document.querySelectorAll('.needs-validation');
    
    Array.prototype.slice.call(forms).forEach(function(form) {
        form.addEventListener('submit', function(event) {
            if (!form.checkValidity()) {
                event.preventDefault();
                event.stopPropagation();
            }
            form.classList.add('was-validated');
        }, false);
    });
}

/**
 * Format Numbers with Commas
 */
function formatNumber(num, decimals = 2) {
    if (num === null || num === undefined) return '--';
    return parseFloat(num).toLocaleString('en-US', {
        minimumFractionDigits: decimals,
        maximumFractionDigits: decimals
    });
}

/**
 * Format Currency (PKR)
 */
function formatCurrency(amount, unit = 'Billion') {
    if (amount === null || amount === undefined) return '--';
    return 'PKR ' + formatNumber(amount) + ' ' + unit;
}

/**
 * Calculate Growth Rate
 */
function calculateGrowth(current, previous) {
    if (!previous || previous === 0) return null;
    return ((current - previous) / Math.abs(previous)) * 100;
}

/**
 * Show Toast Notification
 */
function showToast(message, type = 'info') {
    const toastContainer = document.getElementById('toastContainer') || createToastContainer();
    
    const toastEl = document.createElement('div');
    toastEl.className = `toast align-items-center text-white bg-${type} border-0`;
    toastEl.setAttribute('role', 'alert');
    toastEl.innerHTML = `
        <div class="d-flex">
            <div class="toast-body">${message}</div>
            <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"></button>
        </div>
    `;
    
    toastContainer.appendChild(toastEl);
    const toast = new bootstrap.Toast(toastEl);
    toast.show();
    
    toastEl.addEventListener('hidden.bs.toast', function() {
        toastEl.remove();
    });
}

function createToastContainer() {
    const container = document.createElement('div');
    container.id = 'toastContainer';
    container.className = 'toast-container position-fixed bottom-0 end-0 p-3';
    document.body.appendChild(container);
    return container;
}

/**
 * Show Loading Spinner
 */
function showLoading() {
    let overlay = document.getElementById('loadingOverlay');
    if (!overlay) {
        overlay = document.createElement('div');
        overlay.id = 'loadingOverlay';
        overlay.className = 'spinner-overlay';
        overlay.innerHTML = `
            <div class="spinner-border text-primary" role="status" style="width: 3rem; height: 3rem;">
                <span class="visually-hidden">Loading...</span>
            </div>
        `;
        document.body.appendChild(overlay);
    }
    overlay.style.display = 'flex';
}

function hideLoading() {
    const overlay = document.getElementById('loadingOverlay');
    if (overlay) {
        overlay.style.display = 'none';
    }
}

/**
 * Fetch API Helper
 */
async function fetchAPI(url, options = {}) {
    try {
        showLoading();
        
        const defaultOptions = {
            headers: {
                'Content-Type': 'application/json',
                'X-CSRFToken': getCsrfToken()
            }
        };
        
        const response = await fetch(url, { ...defaultOptions, ...options });
        
        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        return await response.json();
    } catch (error) {
        console.error('API Error:', error);
        showToast('An error occurred. Please try again.', 'danger');
        throw error;
    } finally {
        hideLoading();
    }
}

/**
 * Get CSRF Token
 */
function getCsrfToken() {
    const csrfInput = document.querySelector('[name=csrfmiddlewaretoken]');
    return csrfInput ? csrfInput.value : '';
}

/**
 * Debounce Function
 */
function debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
        const later = () => {
            clearTimeout(timeout);
            func(...args);
        };
        clearTimeout(timeout);
        timeout = setTimeout(later, wait);
    };
}

/**
 * Dynamic Indicator Loading
 */
function loadIndicatorsBySection(sectorId, targetSelect) {
    const select = document.querySelector(targetSelect);
    if (!select) return;
    
    select.innerHTML = '<option value="">Loading...</option>';
    select.disabled = true;
    
    fetch(`/api/indicators/?sector_id=${sectorId}`)
        .then(response => response.json())
        .then(data => {
            select.innerHTML = '<option value="">Select Indicator</option>';
            data.forEach(ind => {
                const option = document.createElement('option');
                option.value = ind.indicator_id;
                option.textContent = ind.indicator_name;
                option.dataset.unit = ind.unit_symbol;
                select.appendChild(option);
            });
            select.disabled = false;
        })
        .catch(error => {
            select.innerHTML = '<option value="">Error loading indicators</option>';
            console.error(error);
        });
}

/**
 * Chart Data Fetching
 */
async function fetchChartData(indicatorId, startYear, endYear) {
    const params = new URLSearchParams({
        indicator_id: indicatorId,
        start_year: startYear || 1970,
        end_year: endYear || 2025
    });
    
    return await fetchAPI(`/api/chart-data/?${params}`);
}

/**
 * Create Time Series Chart
 */
function createTimeSeriesChart(ctx, labels, datasets, options = {}) {
    const defaultOptions = {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
            legend: {
                position: 'top',
            },
            tooltip: {
                mode: 'index',
                intersect: false
            }
        },
        scales: {
            x: {
                grid: {
                    display: false
                }
            },
            y: {
                beginAtZero: false,
                grid: {
                    color: '#f0f0f0'
                }
            }
        },
        interaction: {
            mode: 'nearest',
            axis: 'x',
            intersect: false
        }
    };
    
    return new Chart(ctx, {
        type: options.type || 'line',
        data: {
            labels: labels,
            datasets: datasets
        },
        options: { ...defaultOptions, ...options }
    });
}

/**
 * Create Bar Chart
 */
function createBarChart(ctx, labels, data, label = 'Value', color = '#1a5f2a') {
    return new Chart(ctx, {
        type: 'bar',
        data: {
            labels: labels,
            datasets: [{
                label: label,
                data: data,
                backgroundColor: color,
                borderRadius: 4
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    display: false
                }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    grid: {
                        color: '#f0f0f0'
                    }
                },
                x: {
                    grid: {
                        display: false
                    }
                }
            }
        }
    });
}

/**
 * Create Pie/Doughnut Chart
 */
function createPieChart(ctx, labels, data, colors, isDoughnut = true) {
    return new Chart(ctx, {
        type: isDoughnut ? 'doughnut' : 'pie',
        data: {
            labels: labels,
            datasets: [{
                data: data,
                backgroundColor: colors,
                borderWidth: 0
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    position: 'right'
                }
            },
            cutout: isDoughnut ? '60%' : 0
        }
    });
}

/**
 * Export Table to CSV
 */
function exportTableToCSV(tableId, filename = 'export.csv') {
    const table = document.getElementById(tableId);
    if (!table) return;
    
    let csv = [];
    const rows = table.querySelectorAll('tr');
    
    rows.forEach(function(row) {
        const cols = row.querySelectorAll('td, th');
        const rowData = [];
        
        cols.forEach(function(col) {
            let text = col.innerText.replace(/"/g, '""');
            if (text.includes(',') || text.includes('\n')) {
                text = '"' + text + '"';
            }
            rowData.push(text);
        });
        
        csv.push(rowData.join(','));
    });
    
    const csvContent = csv.join('\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const link = document.createElement('a');
    link.href = URL.createObjectURL(blob);
    link.download = filename;
    link.click();
}

/**
 * Print Section
 */
function printSection(sectionId) {
    const section = document.getElementById(sectionId);
    if (!section) return;
    
    const printWindow = window.open('', '_blank');
    printWindow.document.write(`
        <html>
        <head>
            <title>Pakistan Economic Analytics - Print</title>
            <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
            <style>
                body { padding: 20px; }
                .no-print { display: none !important; }
            </style>
        </head>
        <body>
            ${section.innerHTML}
            <script>window.onload = function() { window.print(); window.close(); }<\/script>
        </body>
        </html>
    `);
    printWindow.document.close();
}

/**
 * Confirm Dialog
 */
function confirmAction(message, callback) {
    if (confirm(message)) {
        callback();
    }
}

/**
 * Date Formatting
 */
function formatDate(dateString, format = 'short') {
    const date = new Date(dateString);
    const options = format === 'short' 
        ? { year: 'numeric', month: 'short', day: 'numeric' }
        : { year: 'numeric', month: 'long', day: 'numeric', hour: '2-digit', minute: '2-digit' };
    return date.toLocaleDateString('en-US', options);
}

/**
 * Auto-refresh Dashboard Data
 */
function initAutoRefresh(intervalMinutes = 5) {
    setInterval(function() {
        if (document.hidden) return; // Don't refresh if tab is not visible
        
        // Refresh dashboard stats
        fetch('/api/dashboard-stats/')
            .then(response => response.json())
            .then(data => {
                updateDashboardStats(data);
            })
            .catch(console.error);
    }, intervalMinutes * 60 * 1000);
}

function updateDashboardStats(data) {
    // Update stat elements if they exist
    Object.keys(data).forEach(key => {
        const element = document.getElementById(`stat-${key}`);
        if (element) {
            element.textContent = formatNumber(data[key], 0);
        }
    });
}

// Expose functions globally
window.formatNumber = formatNumber;
window.formatCurrency = formatCurrency;
window.showToast = showToast;
window.showLoading = showLoading;
window.hideLoading = hideLoading;
window.fetchAPI = fetchAPI;
window.loadIndicatorsBySection = loadIndicatorsBySection;
window.createTimeSeriesChart = createTimeSeriesChart;
window.createBarChart = createBarChart;
window.createPieChart = createPieChart;
window.exportTableToCSV = exportTableToCSV;
window.printSection = printSection;
window.confirmAction = confirmAction;
