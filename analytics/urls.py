"""
URL Configuration for Analytics App
"""

from django.urls import path
from . import views

urlpatterns = [
    # Welcome/Landing Page
    path('', views.WelcomeView.as_view(), name='welcome'),
    
    # Authentication
    path('login/', views.LoginView.as_view(), name='login'),
    path('logout/', views.LogoutView.as_view(), name='logout'),
    path('register/', views.RegisterView.as_view(), name='register'),
    
    # Dashboard
    path('dashboard/', views.DashboardView.as_view(), name='dashboard'),
    path('dashboard/home/', views.DashboardView.as_view(), name='dashboard_home'),
    path('overview/', views.OverviewView.as_view(), name='overview'),
    
    # Sectors
    path('sectors/', views.SectorListView.as_view(), name='sector_list'),
    path('sectors/<int:sector_id>/', views.SectorDetailView.as_view(), name='sector_detail'),
    path('sectors/manage/', views.SectorManageView.as_view(), name='sector_manage'),
    path('sectors/manage/<int:sector_id>/', views.SectorManageView.as_view(), name='sector_edit'),
    
    # Indicators
    path('indicators/', views.IndicatorListView.as_view(), name='indicator_list'),
    path('indicators/<int:indicator_id>/', views.IndicatorDetailView.as_view(), name='indicator_detail'),
    path('indicators/manage/', views.IndicatorManageView.as_view(), name='indicator_manage'),
    path('indicators/manage/<int:indicator_id>/', views.IndicatorManageView.as_view(), name='indicator_edit'),
    
    # Economic Data
    path('data/', views.DataListView.as_view(), name='data_list'),
    path('data/manage/', views.DataManageView.as_view(), name='data_manage'),
    path('data/manage/<int:data_id>/', views.DataManageView.as_view(), name='data_edit'),
    path('data/delete/<int:data_id>/', views.DataDeleteView.as_view(), name='data_delete'),
    
    # Data Editor (for data editors to submit updates)
    path('data/editor/', views.DataEditorView.as_view(), name='data_editor'),
    path('data/editor/<int:data_id>/', views.DataEditDetailView.as_view(), name='data_edit_detail'),
    path('data/my-requests/', views.MyRequestsView.as_view(), name='my_requests'),
    path('data/cancel-request/<int:request_id>/', views.CancelRequestView.as_view(), name='cancel_request'),
    
    # Admin Approvals
    path('admin/approvals/', views.PendingApprovalsView.as_view(), name='pending_approvals'),
    path('admin/approvals/<int:request_id>/', views.ReviewRequestView.as_view(), name='review_request'),
    
    # Legacy Approvals (for compatibility)
    path('approvals/', views.ApprovalListView.as_view(), name='approval_list'),
    path('approvals/<str:request_type>/<int:request_id>/', views.ApprovalActionView.as_view(), name='approval_action'),
    
    # Users
    path('users/', views.UserListView.as_view(), name='user_list'),
    path('users/manage/', views.UserManageView.as_view(), name='user_manage'),
    path('users/manage/<int:user_id>/', views.UserManageView.as_view(), name='user_edit'),
    path('users/toggle/<int:user_id>/', views.UserToggleView.as_view(), name='user_toggle'),
    path('users/delete/<int:user_id>/', views.UserDeleteView.as_view(), name='user_delete'),
    
    # Reports
    path('reports/', views.ReportView.as_view(), name='reports'),
    path('export/', views.ExportDataView.as_view(), name='export_data'),
    
    # Audit Log
    path('audit/', views.AuditLogView.as_view(), name='audit_log'),
    
    # API Endpoints
    path('api/sectors/', views.ApiSectorsView.as_view(), name='api_sectors'),
    path('api/indicators/', views.ApiIndicatorsView.as_view(), name='api_indicators'),
    path('api/indicator/<int:indicator_id>/data/', views.ApiIndicatorDataView.as_view(), name='api_indicator_data'),
    path('api/data/', views.ApiDataView.as_view(), name='api_data'),
    path('api/chart-data/', views.ApiChartDataView.as_view(), name='api_chart_data'),
    path('api/dashboard-data/', views.ApiDashboardDataView.as_view(), name='api_dashboard_data'),
    path('api/gdp-trend/', views.ApiGdpTrendView.as_view(), name='api_gdp_trend'),
    path('api/trend-data/', views.ApiTrendDataView.as_view(), name='api_trend_data'),
    path('api/key-stats/', views.ApiKeyStatsView.as_view(), name='api_key_stats'),
    path('api/fiscal-years/', views.ApiFiscalYearsView.as_view(), name='api_fiscal_years'),
    path('api/year-range/', views.ApiYearRangeView.as_view(), name='api_year_range'),
    
    # Approval API Endpoints
    path('api/submit-update/', views.SubmitUpdateRequestAPI.as_view(), name='api_submit_update'),
    path('api/review-request/', views.ApproveRequestAPI.as_view(), name='api_review_request'),
]
