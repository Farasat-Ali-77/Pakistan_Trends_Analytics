"""
Django Views for Pakistan Economic Analytics
Pure MySQL Implementation - No ORM
All data operations through stored procedures, views, and functions
"""

from django.shortcuts import render, redirect
from django.http import JsonResponse, HttpResponse
from django.views import View
from django.views.decorators.http import require_http_methods
from django.views.decorators.csrf import csrf_exempt
from django.utils.decorators import method_decorator
from django.contrib import messages
import json
from decimal import Decimal
from datetime import datetime, date

from .db_helper import (
    UserRepository, SectorRepository, IndicatorRepository,
    EconomicDataRepository, ApprovalRepository, FiscalYearRepository,
    LookupRepository, DashboardRepository, AuditRepository, DatabaseHelper,
    OverviewRepository, DataUpdateApprovalRepository, ReportRepository
)


class DecimalEncoder(json.JSONEncoder):
    """JSON encoder that handles Decimal and datetime types"""
    def default(self, obj):
        if isinstance(obj, Decimal):
            return float(obj)
        if isinstance(obj, datetime):
            return obj.isoformat()
        if isinstance(obj, date):
            return obj.isoformat()
        return super().default(obj)


def json_response(data, status=200):
    """Helper function for JSON responses"""
    return JsonResponse(data, encoder=DecimalEncoder, status=status, safe=False)


# ============================================================
# AUTHENTICATION VIEWS
# ============================================================

class LoginView(View):
    """User login view"""
    
    def get(self, request):
        if request.session.get('user_id'):
            return redirect('dashboard')
        return render(request, 'auth/login.html')
    
    def post(self, request):
        username = request.POST.get('username')
        password = request.POST.get('password')
        
        if not username or not password:
            messages.error(request, 'Please enter both username and password.')
            return render(request, 'auth/login.html')
        
        result = UserRepository.authenticate(username, password)
        
        if result['result'] == 'SUCCESS':
            user = UserRepository.get_user_by_id(result['user_id'])
            
            # Store user info in session
            request.session['user_id'] = user['user_id']
            request.session['username'] = user['username']
            request.session['role'] = user['role_name']
            request.session['role_id'] = user['role_id']
            request.session['can_edit'] = user['can_edit']
            request.session['can_delete'] = user['can_delete']
            request.session['can_approve'] = user['can_approve']
            request.session['full_name'] = user['full_name']
            request.session['first_name'] = user['first_name']
            request.session['last_name'] = user['last_name']
            
            # Log login
            UserRepository.log_login(
                user['user_id'],
                request.META.get('REMOTE_ADDR'),
                request.META.get('HTTP_USER_AGENT', '')[:500],
                'success',
                None
            )
            
            # Log to activity log
            UserRepository.log_activity(
                user['user_id'],
                'LOGIN',
                f'User logged in successfully',
                request.path,
                request.META.get('REMOTE_ADDR'),
                request.META.get('HTTP_USER_AGENT', '')[:500]
            )
            
            messages.success(request, f'Welcome back, {user["first_name"]}!')
            return redirect('dashboard')
        else:
            error_messages = {
                'USER_NOT_FOUND': 'User not found.',
                'USER_INACTIVE': 'Your account is inactive. Please contact admin.',
                'INVALID_PASSWORD': 'Invalid password.'
            }
            messages.error(request, error_messages.get(result['result'], 'Login failed.'))
            
            # Log failed login
            UserRepository.log_login(
                None,
                request.META.get('REMOTE_ADDR'),
                request.META.get('HTTP_USER_AGENT', '')[:500],
                'failed',
                result['result']
            )
            
            return render(request, 'auth/login.html')


class LogoutView(View):
    """User logout view"""
    
    def get(self, request):
        user_id = request.session.get('user_id')
        if user_id:
            # Log logout before flushing session
            UserRepository.log_logout(
                user_id,
                request.META.get('REMOTE_ADDR'),
                request.META.get('HTTP_USER_AGENT', '')[:500]
            )
        request.session.flush()
        messages.success(request, 'You have been logged out successfully.')
        return redirect('welcome')
    
    def post(self, request):
        user_id = request.session.get('user_id')
        if user_id:
            # Log logout before flushing session
            UserRepository.log_logout(
                user_id,
                request.META.get('REMOTE_ADDR'),
                request.META.get('HTTP_USER_AGENT', '')[:500]
            )
        request.session.flush()
        messages.success(request, 'You have been logged out successfully.')
        return redirect('welcome')


class WelcomeView(View):
    """Welcome/Landing page - shown before login"""
    
    def get(self, request):
        # If already logged in, redirect to dashboard
        if request.session.get('user_id'):
            return redirect('dashboard')
        return render(request, 'welcome.html')


class RegisterView(View):
    """User registration view - Viewers only"""
    
    def get(self, request):
        if request.session.get('user_id'):
            return redirect('dashboard')
        return render(request, 'auth/register.html')
    
    def post(self, request):
        username = request.POST.get('username', '').strip()
        email = request.POST.get('email', '').strip()
        password = request.POST.get('password', '')
        confirm_password = request.POST.get('confirm_password', '')
        first_name = request.POST.get('first_name', '').strip()
        last_name = request.POST.get('last_name', '').strip()
        
        # Validation
        errors = []
        if not username or len(username) < 3:
            errors.append('Username must be at least 3 characters.')
        if not email or '@' not in email:
            errors.append('Please enter a valid email address.')
        if not password or len(password) < 6:
            errors.append('Password must be at least 6 characters.')
        if password != confirm_password:
            errors.append('Passwords do not match.')
        if not first_name:
            errors.append('First name is required.')
        
        if errors:
            for error in errors:
                messages.error(request, error)
            return render(request, 'auth/register.html', {
                'username': username,
                'email': email,
                'first_name': first_name,
                'last_name': last_name,
            })
        
        # Register user as viewer (role_id=3)
        result = UserRepository.register(username, email, password, first_name, last_name)
        
        if result and result.get('result') == 'SUCCESS':
            # Log registration activity
            UserRepository.log_activity(
                result.get('user_id'),
                'REGISTER',
                f'New user registered: {username}',
                request.path,
                request.META.get('REMOTE_ADDR'),
                request.META.get('HTTP_USER_AGENT', '')[:500]
            )
            messages.success(request, 'Registration successful! Please login with your credentials.')
            return redirect('login')
        else:
            error_messages = {
                'USERNAME_EXISTS': 'This username is already taken.',
                'EMAIL_EXISTS': 'This email is already registered.',
            }
            error_msg = error_messages.get(result.get('result'), 'Registration failed. Please try again.')
            messages.error(request, error_msg)
            return render(request, 'auth/register.html', {
                'username': username,
                'email': email,
                'first_name': first_name,
                'last_name': last_name,
            })


# ============================================================
# DASHBOARD VIEWS
# ============================================================

class DashboardView(View):
    """Main dashboard view"""
    
    def get(self, request):
        # Get dashboard statistics from stored procedure
        stats = DashboardRepository.get_dashboard_stats()
        
        # Get sector overview
        sectors = SectorRepository.get_sector_overview()
        
        # Get key statistics
        key_stats = EconomicDataRepository.get_key_statistics()
        
        # Get year range for filters
        year_range = FiscalYearRepository.get_year_range()
        min_year = year_range.get('min_year', 1970)
        max_year = year_range.get('max_year', 2025)
        
        # Get GDP trend data from database (full range)
        gdp_trend = DashboardRepository.get_gdp_trend_data(min_year, max_year)
        
        # Prepare chart data
        gdp_years = []
        gdp_values = []
        for row in gdp_trend:
            year = row.get('calendar_year')
            value = row.get('data_value')
            if year is not None and value is not None:
                gdp_years.append(str(year))
                gdp_values.append(float(value))
        
        # Get sector distribution for pie chart
        sector_dist = DashboardRepository.get_sector_distribution()
        sector_labels = []
        sector_data = []
        sector_colors = []
        default_colors = ['#01796F', '#3B82F6', '#F59E0B', '#EC4899', '#8B5CF6', '#10B981', '#EF4444', '#6366F1']
        for i, row in enumerate(sector_dist):
            sector_labels.append(row.get('sector_name', 'Unknown'))
            sector_data.append(row.get('data_count', 0))
            sector_colors.append(row.get('color_code') or default_colors[i % len(default_colors)])
        
        # Get recent indicators
        recent_indicators = DashboardRepository.get_recent_indicators(5)
        
        # Get pending approvals count (for admin)
        pending_count = 0
        if request.session.get('can_approve'):
            pending_count = ApprovalRepository.get_pending_count()
        
        context = {
            'stats': stats,
            'sectors': sectors,
            'key_stats': key_stats,
            'year_range': year_range,
            'min_year': min_year,
            'max_year': max_year,
            'gdp_years': gdp_years,
            'gdp_values': gdp_values,
            'sector_labels': sector_labels,
            'sector_data': sector_data,
            'sector_colors': sector_colors,
            'recent_indicators': recent_indicators,
            'pending_count': pending_count,
        }
        
        return render(request, 'dashboard/index.html', context)


class OverviewView(View):
    """Economic overview page"""
    
    def get(self, request):
        # Get year list for dropdown (year-by-year selection)
        year_list = FiscalYearRepository.get_year_list()
        year_range = [year['year'] for year in year_list]  # Extract just the year values
        
        # Get filter parameters from request
        sector_id = request.GET.get('sector')
        indicator_id = request.GET.get('indicator')
        year_from = request.GET.get('year_from')
        year_to = request.GET.get('year_to')
        
        # Get sectors and indicators for filter dropdowns
        sectors = OverviewRepository.get_sectors_for_filter()
        indicators = OverviewRepository.get_indicators_for_filter(sector_id)
        
        # Get key metrics
        metrics = OverviewRepository.get_overview_metrics()
        
        # Get data points for the table
        data_points = OverviewRepository.get_overview_data(
            sector_id=sector_id,
            indicator_id=indicator_id,
            year_from=year_from,
            year_to=year_to,
            limit=50
        )
        
        # Get chart data
        gdp_trend = OverviewRepository.get_gdp_trend(year_from, year_to)
        sector_contribution = OverviewRepository.get_sector_contribution()
        trade_data = OverviewRepository.get_trade_chart_data(year_from, year_to)
        budget_data = OverviewRepository.get_budget_chart_data(year_from, year_to)
        
        # Prepare chart data for JavaScript
        chart_data = {
            'gdp': {
                'labels': [d.get('year_label', str(d.get('year', ''))) for d in gdp_trend],
                'gdp_growth': [float(d.get('gdp_growth') or 0) for d in gdp_trend],
                'inflation': [float(d.get('inflation') or 0) for d in gdp_trend],
                'trade_balance': [float(d.get('trade_balance') or 0) for d in gdp_trend],
            },
            'sectors': {
                'labels': [d.get('sector_name', '') for d in sector_contribution],
                'data': [float(d.get('contribution') or 0) for d in sector_contribution],
                'colors': [d.get('color_code', '#01796F') for d in sector_contribution],
            },
            'trade': {
                'labels': [d.get('year_label', str(d.get('year', ''))) for d in trade_data],
                'exports': [float(d.get('exports') or 0) for d in trade_data],
                'imports': [float(d.get('imports') or 0) for d in trade_data],
            },
            'budget': {
                'labels': [d.get('year_label', str(d.get('year', ''))) for d in budget_data],
                'revenue': [float(d.get('revenue') or 0) for d in budget_data],
                'expenditure': [float(d.get('expenditure') or 0) for d in budget_data],
            },
        }
        
        context = {
            'sectors': sectors,
            'indicators': indicators,
            'year_range': year_range,
            'metrics': metrics,
            'data_points': data_points,
            'chart_data': json.dumps(chart_data),
            'selected_sector': sector_id,
            'selected_indicator': indicator_id,
            'selected_year_from': year_from,
            'selected_year_to': year_to,
        }
        
        return render(request, 'dashboard/overview.html', context)


# ============================================================
# SECTOR VIEWS
# ============================================================

class SectorListView(View):
    """List all sectors"""
    
    def get(self, request):
        sectors = SectorRepository.get_sector_overview()
        return render(request, 'sectors/list.html', {'sectors': sectors})


class SectorDetailView(View):
    """Sector detail view with indicators and data"""
    
    def get(self, request, sector_id):
        sector = SectorRepository.get_sector_by_id(sector_id)
        
        if not sector:
            messages.error(request, 'Sector not found.')
            return redirect('sector_list')
        
        # Get indicators for this sector
        indicators = IndicatorRepository.get_indicators_by_sector(sector_id)
        
        # Get year range and fiscal years from database
        year_range = FiscalYearRepository.get_year_range()
        fiscal_years = FiscalYearRepository.get_fiscal_years(has_data_only=True)
        
        # Get filters from query params - use full range from database
        start_year = request.GET.get('start_year', year_range.get('min_year', 1970))
        end_year = request.GET.get('end_year', year_range.get('max_year', 2025))
        
        # Get data for this sector from database
        data = EconomicDataRepository.get_data(
            sector_id=sector_id,
            start_year=start_year,
            end_year=end_year
        )
        
        # Prepare chart data from database results (group by year)
        yearly_data = {}
        total_data_points = 0
        for row in data:
            year = row.get('calendar_year')
            value = row.get('data_value')
            if year:
                if year not in yearly_data:
                    yearly_data[year] = 0
                if value:
                    yearly_data[year] += float(value)
                total_data_points += 1
        
        # Sort by year
        sorted_years = sorted(yearly_data.keys())
        chart_labels = [str(y) for y in sorted_years]
        chart_values = [yearly_data[y] for y in sorted_years]
        
        # Get min and max years from data
        min_year = year_range.get('min_year', 1970)
        max_year = year_range.get('max_year', 2025)
        
        # Prepare indicator data with chart data for first indicator
        first_indicator_data = {'labels': [], 'values': []}
        if indicators:
            first_indicator_id = indicators[0].get('indicator_id')
            indicator_data = EconomicDataRepository.get_data(
                indicator_id=first_indicator_id,
                start_year=start_year,
                end_year=end_year
            )
            # Sort by year ascending for chart
            sorted_indicator_data = sorted(indicator_data, key=lambda x: x.get('calendar_year', 0))
            for row in sorted_indicator_data:
                year = row.get('calendar_year')
                value = row.get('data_value')
                if year and value is not None:
                    first_indicator_data['labels'].append(str(year))
                    first_indicator_data['values'].append(float(value))
        
        context = {
            'sector': sector,
            'indicators': indicators,
            'data': data,
            'chart_labels': chart_labels,
            'chart_values': chart_values,
            'first_indicator_data': first_indicator_data,
            'total_data_points': total_data_points,
            'year_range': year_range,
            'fiscal_years': fiscal_years,
            'start_year': int(start_year),
            'end_year': int(end_year),
            'min_year': min_year,
            'max_year': max_year,
        }
        
        return render(request, 'sectors/detail.html', context)


class SectorManageView(View):
    """Manage sectors (Admin only)"""
    
    def get(self, request, sector_id=None):
        if not request.session.get('can_delete'):
            messages.error(request, 'Access denied.')
            return redirect('sector_list')
        
        sector = None
        if sector_id:
            sector = SectorRepository.get_sector_by_id(sector_id)
        
        sectors = SectorRepository.get_all_sectors(active_only=False)
        
        return render(request, 'sectors/manage.html', {
            'sector': sector,
            'sectors': sectors,
        })
    
    def post(self, request, sector_id=None):
        if not request.session.get('can_delete'):
            return json_response({'error': 'Access denied'}, 403)
        
        action = request.POST.get('action')
        
        if action == 'create':
            result = SectorRepository.create_sector(
                name=request.POST.get('sector_name'),
                code=request.POST.get('sector_code'),
                description=request.POST.get('sector_description'),
                parent_id=request.POST.get('parent_sector_id') or None,
                order=request.POST.get('display_order', 0),
                icon=request.POST.get('icon_class'),
                color=request.POST.get('color_code')
            )
            if result and result['result'] == 'SUCCESS':
                messages.success(request, 'Sector created successfully.')
            else:
                messages.error(request, 'Failed to create sector.')
        
        elif action == 'update' and sector_id:
            result = SectorRepository.update_sector(
                sector_id=sector_id,
                name=request.POST.get('sector_name'),
                description=request.POST.get('sector_description'),
                order=request.POST.get('display_order', 0),
                icon=request.POST.get('icon_class'),
                color=request.POST.get('color_code'),
                is_active=request.POST.get('is_active') == 'on'
            )
            if result == 'SUCCESS':
                messages.success(request, 'Sector updated successfully.')
            else:
                messages.error(request, 'Failed to update sector.')
        
        elif action == 'delete' and sector_id:
            result = SectorRepository.delete_sector(sector_id)
            if result in ['SUCCESS', 'SOFT_DELETED']:
                messages.success(request, 'Sector deleted successfully.')
            else:
                messages.error(request, 'Failed to delete sector.')
        
        return redirect('sector_manage')


# ============================================================
# INDICATOR VIEWS
# ============================================================

class IndicatorListView(View):
    """List all indicators"""
    
    def get(self, request):
        sector_id = request.GET.get('sector_id')
        category_id = request.GET.get('category_id')
        search = request.GET.get('search')
        
        indicators = IndicatorRepository.search_indicators(search, sector_id, category_id)
        sectors = SectorRepository.get_all_sectors()
        categories = LookupRepository.get_categories()
        fiscal_years = FiscalYearRepository.get_fiscal_years(has_data_only=True)
        year_range = FiscalYearRepository.get_year_range()
        
        return render(request, 'indicators/list.html', {
            'indicators': indicators,
            'sectors': sectors,
            'categories': categories,
            'fiscal_years': fiscal_years,
            'year_range': year_range,
            'selected_sector': sector_id,
            'selected_category': category_id,
            'search': search,
        })


class IndicatorDetailView(View):
    """Indicator detail view with time series data"""
    
    def get(self, request, indicator_id):
        indicator = IndicatorRepository.get_indicator_by_id(indicator_id)
        
        if not indicator:
            messages.error(request, 'Indicator not found.')
            return redirect('indicator_list')
        
        # Get year range and fiscal years
        year_range = FiscalYearRepository.get_year_range()
        fiscal_years = FiscalYearRepository.get_fiscal_years(has_data_only=True)
        
        # Get filters - use full range from database
        start_year = request.GET.get('start_year', year_range.get('min_year', 1970))
        end_year = request.GET.get('end_year', year_range.get('max_year', 2025))
        
        # Get data for this indicator from database
        data = EconomicDataRepository.get_data(
            indicator_id=indicator_id,
            start_year=start_year,
            end_year=end_year
        )
        
        # Sort data by year ascending for chart display
        sorted_data = sorted(data, key=lambda x: x.get('calendar_year', 0))
        
        # Prepare chart data from database results
        data_points = []
        years = []
        values = []
        prev_value = None
        
        for row in sorted_data:
            year = row.get('calendar_year')
            value = row.get('data_value')
            
            # Calculate year-over-year change
            change = None
            if prev_value and prev_value != 0 and value is not None:
                change = round(((value - prev_value) / prev_value) * 100, 2)
            
            data_points.append({
                'data_id': row.get('data_id'),
                'year': year,
                'value': value,
                'change': change,
                'source_name': row.get('source_abbreviation'),
            })
            
            if year and value is not None:
                years.append(str(year))
                values.append(float(value) if value else 0)
            
            prev_value = value
        
        # Get latest value and change
        latest_value = values[-1] if values else None
        latest_year = years[-1] if years else None
        yoy_change = data_points[-1].get('change') if data_points else 0
        
        context = {
            'indicator': indicator,
            'data': data,
            'data_points': data_points,
            'years': years,
            'values': values,
            'latest_value': latest_value,
            'latest_year': latest_year,
            'change': yoy_change,
            'year_range': year_range,
            'fiscal_years': fiscal_years,
            'start_year': int(start_year),
            'end_year': int(end_year),
            'min_year': year_range.get('min_year', 1970),
            'max_year': year_range.get('max_year', 2025),
        }
        
        return render(request, 'indicators/detail.html', context)


class IndicatorManageView(View):
    """Manage indicators (Admin only)"""
    
    def get(self, request, indicator_id=None):
        if not request.session.get('can_delete'):
            messages.error(request, 'Access denied.')
            return redirect('indicator_list')
        
        indicator = None
        if indicator_id:
            indicator = IndicatorRepository.get_indicator_by_id(indicator_id)
        
        sectors = SectorRepository.get_all_sectors()
        categories = LookupRepository.get_categories()
        units = LookupRepository.get_units()
        sources = LookupRepository.get_data_sources()
        
        return render(request, 'indicators/manage.html', {
            'indicator': indicator,
            'sectors': sectors,
            'categories': categories,
            'units': units,
            'sources': sources,
        })
    
    def post(self, request, indicator_id=None):
        if not request.session.get('can_delete'):
            return json_response({'error': 'Access denied'}, 403)
        
        action = request.POST.get('action')
        
        if action == 'create':
            category_id = request.POST.get('category_id')
            if not category_id:
                messages.error(request, 'Please select a category.')
                return render(request, 'indicators/manage.html', {
                    'indicator': None,
                    'sectors': SectorRepository.get_all_sectors(),
                    'categories': LookupRepository.get_categories(),
                    'units': LookupRepository.get_units(),
                    'sources': LookupRepository.get_data_sources(),
                    'error': 'Please select a category.'
                })
            result = IndicatorRepository.create_indicator(
                name=request.POST.get('indicator_name'),
                code=request.POST.get('indicator_code'),
                description=request.POST.get('indicator_description'),
                sector_id=request.POST.get('sector_id'),
                category_id=category_id,
                unit_id=request.POST.get('unit_id'),
                source_id=request.POST.get('source_id') or None,
                frequency=request.POST.get('frequency', 'annual'),
                is_percentage=request.POST.get('is_percentage') == 'on',
                is_currency=request.POST.get('is_currency') == 'on',
                currency_code=request.POST.get('currency_code', 'PKR'),
                order=request.POST.get('display_order', 0)
            )
            if result and result['result'] == 'SUCCESS':
                messages.success(request, 'Indicator created successfully.')
            else:
                messages.error(request, 'Failed to create indicator.')
        
        elif action == 'update' and indicator_id:
            result = IndicatorRepository.update_indicator(
                indicator_id=indicator_id,
                name=request.POST.get('indicator_name'),
                description=request.POST.get('indicator_description'),
                sector_id=request.POST.get('sector_id'),
                category_id=request.POST.get('category_id'),
                unit_id=request.POST.get('unit_id'),
                source_id=request.POST.get('source_id') or None,
                frequency=request.POST.get('frequency', 'annual'),
                is_percentage=request.POST.get('is_percentage') == 'on',
                is_active=request.POST.get('is_active') == 'on',
                order=request.POST.get('display_order', 0)
            )
            if result == 'SUCCESS':
                messages.success(request, 'Indicator updated successfully.')
            else:
                messages.error(request, 'Failed to update indicator.')
        
        elif action == 'delete' and indicator_id:
            result = IndicatorRepository.delete_indicator(indicator_id)
            if result in ['SUCCESS', 'SOFT_DELETED']:
                messages.success(request, 'Indicator deleted successfully.')
            else:
                messages.error(request, 'Failed to delete indicator.')
        
        return redirect('indicator_list')


# ============================================================
# DATA MANAGEMENT VIEWS
# ============================================================

class DataListView(View):
    """List economic data with filters"""
    
    def get(self, request):
        # Get filter parameters - using year_from/year_to to match template
        sector_id = request.GET.get('sector_id')
        indicator_id = request.GET.get('indicator_id')
        year_from = request.GET.get('year_from')
        year_to = request.GET.get('year_to')
        
        # Get data using new procedure
        data_points = EconomicDataRepository.get_data_list(
            indicator_id=indicator_id,
            sector_id=sector_id,
            year_from=year_from,
            year_to=year_to,
            limit=500
        )
        
        # Get filter options
        sectors = SectorRepository.get_all_sectors()
        
        # Get year list for dropdowns (year-by-year selection)
        year_list = FiscalYearRepository.get_year_list()
        year_range = [year['year'] for year in year_list]  # Extract just the year values
        
        # Get indicators for selected sector
        indicators = []
        if sector_id:
            indicators = IndicatorRepository.get_indicators_by_sector(sector_id)
        
        # Get stats for display
        stats = EconomicDataRepository.get_data_list_stats()
        
        context = {
            'data_points': data_points,
            'sectors': sectors,
            'indicators': indicators,
            'year_range': year_range,
            'selected_sector': sector_id,
            'selected_indicator': indicator_id,
            'selected_year_from': year_from,
            'selected_year_to': year_to,
            'total_count': stats.get('total_count', 0),
            'indicator_count': stats.get('indicator_count', 0),
            'sector_count': stats.get('sector_count', 0),
        }
        
        return render(request, 'data/list.html', context)


class DataManageView(View):
    """Manage economic data (Admin/Editor)"""
    
    def get(self, request, data_id=None):
        if not request.session.get('can_edit'):
            messages.error(request, 'Access denied.')
            return redirect('data_list')
        
        # Get lookup data for form
        sectors = SectorRepository.get_all_sectors()
        fiscal_years = FiscalYearRepository.get_fiscal_years()
        sources = LookupRepository.get_data_sources()
        
        data = None
        if data_id:
            data_list = EconomicDataRepository.get_data(indicator_id=None, sector_id=None, 
                                                        start_year=None, end_year=None, limit=1)
            # Find the specific data entry
            query = "SELECT * FROM v_indicator_data WHERE data_id = %s"
            data_list = DatabaseHelper.execute_query(query, [data_id])
            if data_list:
                data = data_list[0]
        
        return render(request, 'data/manage.html', {
            'data': data,
            'sectors': sectors,
            'fiscal_years': fiscal_years,
            'sources': sources,
        })
    
    def post(self, request, data_id=None):
        user_id = request.session.get('user_id')
        is_admin = request.session.get('can_delete')
        can_edit = request.session.get('can_edit')
        
        if not can_edit:
            return json_response({'error': 'Access denied'}, 403)
        
        action = request.POST.get('action')
        
        if action == 'create':
            if is_admin:
                # Admin can directly insert data
                result = EconomicDataRepository.insert_data(
                    indicator_id=request.POST.get('indicator_id'),
                    fy_id=request.POST.get('fy_id'),
                    data_value=request.POST.get('data_value'),
                    is_estimated=request.POST.get('is_estimated') == 'on',
                    source_id=request.POST.get('source_id') or None,
                    created_by=user_id
                )
                if result and result['result'] == 'SUCCESS':
                    messages.success(request, 'Data added successfully.')
                else:
                    messages.error(request, f'Failed to add data: {result.get("result", "Unknown error")}')
            else:
                # Data editor creates a request
                result = ApprovalRepository.create_new_data_request(
                    indicator_id=request.POST.get('indicator_id'),
                    fy_id=request.POST.get('fy_id'),
                    proposed_value=request.POST.get('data_value'),
                    is_estimated=request.POST.get('is_estimated') == 'on',
                    reason=request.POST.get('reason', 'New data entry'),
                    requested_by=user_id
                )
                if result and result['result'] == 'SUCCESS':
                    messages.success(request, 'Data request submitted for approval.')
                else:
                    messages.error(request, f'Failed to submit request: {result.get("result", "Unknown error")}')
        
        elif action == 'update' and data_id:
            if is_admin:
                # Admin can directly update data
                result = EconomicDataRepository.update_data(
                    data_id=data_id,
                    data_value=request.POST.get('data_value'),
                    is_estimated=request.POST.get('is_estimated') == 'on',
                    is_revised=True,
                    revision_note=request.POST.get('revision_note', ''),
                    updated_by=user_id
                )
                if result == 'SUCCESS':
                    messages.success(request, 'Data updated successfully.')
                else:
                    messages.error(request, 'Failed to update data.')
            else:
                # Data editor creates a change request
                result = ApprovalRepository.create_change_request(
                    data_id=data_id,
                    proposed_value=request.POST.get('data_value'),
                    reason=request.POST.get('reason', 'Data correction'),
                    requested_by=user_id
                )
                if result and result['result'] == 'SUCCESS':
                    messages.success(request, 'Change request submitted for approval.')
                else:
                    messages.error(request, f'Failed to submit request: {result.get("result", "Unknown error")}')
        
        elif action == 'delete' and data_id:
            if not is_admin:
                messages.error(request, 'Only admins can delete data.')
            else:
                result = EconomicDataRepository.delete_data(data_id, user_id)
                if result == 'SUCCESS':
                    messages.success(request, 'Data deleted successfully.')
                else:
                    messages.error(request, 'Failed to delete data.')
        
        return redirect('data_list')


class DataDeleteView(View):
    """Delete economic data (Admin only)"""
    
    def post(self, request, data_id):
        if not request.session.get('can_delete'):
            messages.error(request, 'Access denied. Only admins can delete data.')
            return redirect('data_list')
        
        user_id = request.session.get('user_id')
        result = EconomicDataRepository.delete_data(data_id, user_id)
        
        if result == 'SUCCESS':
            messages.success(request, 'Data deleted successfully.')
        else:
            messages.error(request, 'Failed to delete data.')
        
        return redirect('data_list')


# ============================================================
# APPROVAL VIEWS
# ============================================================

class ApprovalListView(View):
    """List pending approvals (Admin only)"""
    
    def get(self, request):
        if not request.session.get('can_approve'):
            messages.error(request, 'Access denied.')
            return redirect('dashboard')
        
        pending = ApprovalRepository.get_pending_approvals_view()
        history = ApprovalRepository.get_approval_history()
        
        # Calculate stats
        pending_count = len(pending)
        approved_count = sum(1 for h in history if h.get('status') == 'APPROVED')
        rejected_count = sum(1 for h in history if h.get('status') == 'REJECTED')
        
        return render(request, 'approvals/list.html', {
            'pending': pending,
            'history': history,
            'pending_count': pending_count,
            'approved_count': approved_count,
            'rejected_count': rejected_count,
        })


class ApprovalActionView(View):
    """Handle approval/rejection actions"""
    
    def post(self, request, request_type, request_id):
        if not request.session.get('can_approve'):
            return json_response({'error': 'Access denied'}, 403)
        
        action = request.POST.get('action')
        review_notes = request.POST.get('review_notes', '')
        user_id = request.session.get('user_id')
        
        if action == 'approve':
            if request_type == 'change':
                result = ApprovalRepository.approve_change_request(request_id, user_id, review_notes)
            else:  # new
                result = ApprovalRepository.approve_new_data_request(request_id, user_id, review_notes)
            
            if result == 'SUCCESS':
                messages.success(request, 'Request approved successfully.')
            else:
                messages.error(request, f'Failed to approve request: {result}')
        
        elif action == 'reject':
            result = ApprovalRepository.reject_request(request_type, request_id, user_id, review_notes)
            
            if result == 'SUCCESS':
                messages.success(request, 'Request rejected.')
            else:
                messages.error(request, f'Failed to reject request: {result}')
        
        return redirect('approval_list')


# ============================================================
# USER MANAGEMENT VIEWS
# ============================================================

class UserListView(View):
    """List all users (Admin only)"""
    
    def get(self, request):
        if not request.session.get('can_delete'):
            messages.error(request, 'Access denied.')
            return redirect('dashboard')
        
        users = UserRepository.get_all_users()
        
        # Calculate stats
        total_users = len(users)
        active_users = sum(1 for u in users if u.get('is_active'))
        admin_count = sum(1 for u in users if u.get('role_id') == 1)
        
        return render(request, 'users/list.html', {
            'users': users,
            'total_users': total_users,
            'active_users': active_users,
            'admin_count': admin_count,
        })


class UserManageView(View):
    """Manage users (Admin only)"""
    
    def get(self, request, user_id=None):
        if not request.session.get('can_delete'):
            messages.error(request, 'Access denied.')
            return redirect('dashboard')
        
        user = None
        if user_id:
            user = UserRepository.get_user_by_id(user_id)
        
        roles = LookupRepository.get_user_roles()
        
        return render(request, 'users/manage.html', {
            'user': user,
            'roles': roles,
        })
    
    def post(self, request, user_id=None):
        if not request.session.get('can_delete'):
            return json_response({'error': 'Access denied'}, 403)
        
        action = request.POST.get('action')
        
        if action == 'create':
            result = UserRepository.create_user(
                username=request.POST.get('username'),
                email=request.POST.get('email'),
                password=request.POST.get('password'),
                first_name=request.POST.get('first_name'),
                last_name=request.POST.get('last_name'),
                role_id=request.POST.get('role_id')
            )
            if result and result['result'] == 'SUCCESS':
                messages.success(request, 'User created successfully.')
            else:
                messages.error(request, f'Failed to create user: {result.get("result", "Unknown error")}')
        
        elif action == 'update' and user_id:
            result = UserRepository.update_user(
                user_id=user_id,
                email=request.POST.get('email'),
                first_name=request.POST.get('first_name'),
                last_name=request.POST.get('last_name'),
                role_id=request.POST.get('role_id'),
                is_active=request.POST.get('is_active') == 'on'
            )
            if result == 'SUCCESS':
                messages.success(request, 'User updated successfully.')
            else:
                messages.error(request, 'Failed to update user.')
        
        elif action == 'delete' and user_id:
            result = UserRepository.delete_user(user_id)
            if result == 'SUCCESS':
                messages.success(request, 'User deactivated successfully.')
            else:
                messages.error(request, 'Failed to deactivate user.')
        
        return redirect('user_list')


class UserToggleView(View):
    """Toggle user active status (Admin only)"""
    
    def post(self, request, user_id):
        if not request.session.get('can_delete'):
            messages.error(request, 'Access denied.')
            return redirect('dashboard')
        
        # Get current user status
        user = UserRepository.get_user_by_id(user_id)
        if user:
            new_status = not user.get('is_active', True)
            result = UserRepository.update_user(
                user_id=user_id,
                email=user['email'],
                first_name=user['first_name'],
                last_name=user['last_name'],
                role_id=user['role_id'],
                is_active=new_status
            )
            if result == 'SUCCESS':
                status_text = 'activated' if new_status else 'deactivated'
                messages.success(request, f'User {status_text} successfully.')
            else:
                messages.error(request, 'Failed to update user status.')
        else:
            messages.error(request, 'User not found.')
        
        return redirect('user_list')


class UserDeleteView(View):
    """Permanently delete a user (Admin only)"""
    
    def post(self, request, user_id):
        if not request.session.get('can_delete'):
            messages.error(request, 'Access denied.')
            return redirect('dashboard')
        
        # Prevent self-deletion
        current_user_id = request.session.get('user_id')
        if user_id == current_user_id:
            messages.error(request, 'You cannot delete your own account.')
            return redirect('user_list')
        
        # Get user info before deletion
        user = UserRepository.get_user_by_id(user_id)
        if not user:
            messages.error(request, 'User not found.')
            return redirect('user_list')
        
        result = UserRepository.delete_user(user_id, deleted_by=current_user_id)
        if result == 'SUCCESS':
            messages.success(request, f'User "{user["username"]}" has been deleted.')
        else:
            messages.error(request, 'Failed to delete user.')
        
        return redirect('user_list')


# ============================================================
# API VIEWS (JSON Endpoints)
# ============================================================

class ApiSectorsView(View):
    """API endpoint for sectors"""
    
    def get(self, request):
        sectors = SectorRepository.get_sector_overview()
        return json_response(sectors)


class ApiIndicatorsView(View):
    """API endpoint for indicators"""
    
    def get(self, request):
        sector_id = request.GET.get('sector_id')
        indicators = IndicatorRepository.get_indicators_by_sector(sector_id)
        return json_response(indicators)


class ApiIndicatorDataView(View):
    """API endpoint for indicator time series data (for charts)"""
    
    def get(self, request, indicator_id):
        # Get indicator info
        indicator = IndicatorRepository.get_indicator_by_id(indicator_id)
        if not indicator:
            return json_response({'error': 'Indicator not found'}, 404)
        
        # Get year range from database
        year_range = FiscalYearRepository.get_year_range()
        start_year = request.GET.get('start_year', year_range.get('min_year', 1970))
        end_year = request.GET.get('end_year', year_range.get('max_year', 2025))
        
        # Get data from database
        data = EconomicDataRepository.get_data(
            indicator_id=indicator_id,
            start_year=start_year,
            end_year=end_year
        )
        
        # Sort by year ascending for charts
        sorted_data = sorted(data, key=lambda x: x.get('calendar_year', 0))
        
        # Prepare chart-ready data
        years = []
        values = []
        for row in sorted_data:
            year = row.get('calendar_year')
            value = row.get('data_value')
            if year and value is not None:
                years.append(str(year))
                values.append(float(value))
        
        return json_response({
            'indicator_id': indicator_id,
            'indicator_name': indicator.get('indicator_name'),
            'unit': indicator.get('unit_of_measurement'),
            'years': years,
            'values': values,
            'start_year': start_year,
            'end_year': end_year
        })


class ApiDataView(View):
    """API endpoint for economic data"""
    
    def get(self, request):
        indicator_id = request.GET.get('indicator_id')
        sector_id = request.GET.get('sector_id')
        start_year = request.GET.get('start_year')
        end_year = request.GET.get('end_year')
        
        data = EconomicDataRepository.get_data(
            indicator_id=indicator_id,
            sector_id=sector_id,
            start_year=start_year,
            end_year=end_year
        )
        return json_response(data)


class ApiChartDataView(View):
    """API endpoint for chart data"""
    
    def get(self, request):
        indicator_ids = request.GET.get('indicator_ids', '')
        start_year = request.GET.get('start_year', 2010)
        end_year = request.GET.get('end_year', 2025)
        
        if not indicator_ids:
            return json_response({'error': 'indicator_ids required'}, 400)
        
        data = EconomicDataRepository.get_chart_data(indicator_ids, start_year, end_year)
        return json_response(data)


class ApiDashboardDataView(View):
    """API endpoint for dashboard data"""
    
    def get(self, request):
        sector_id = request.GET.get('sector_id')
        data = EconomicDataRepository.get_dashboard_data(sector_id)
        return json_response(data)


class ApiGdpTrendView(View):
    """API endpoint for GDP trend data (dashboard chart)"""
    
    def get(self, request):
        # Get year range from database
        year_range = FiscalYearRepository.get_year_range()
        min_year = year_range.get('min_year', 1970)
        max_year = year_range.get('max_year', 2025)
        
        # Get years filter from request (10, 20, or all)
        years_filter = request.GET.get('years', 'all')
        
        if years_filter == 'all':
            start_year = min_year
        else:
            try:
                years_back = int(years_filter)
                start_year = max_year - years_back + 1
            except:
                start_year = min_year
        
        # Get GDP trend data from database
        gdp_trend = DashboardRepository.get_gdp_trend_data(start_year, max_year)
        
        # Prepare chart data
        years = []
        values = []
        for row in gdp_trend:
            year = row.get('calendar_year')
            value = row.get('data_value')
            if year is not None and value is not None:
                years.append(str(year))
                values.append(float(value))
        
        return json_response({
            'years': years,
            'values': values,
            'start_year': start_year,
            'end_year': max_year
        })


class ApiTrendDataView(View):
    """API endpoint for trend data"""
    
    def get(self, request):
        indicator_code = request.GET.get('indicator_code')
        years = int(request.GET.get('years', 10))
        
        if not indicator_code:
            return json_response({'error': 'indicator_code required'}, 400)
        
        data = EconomicDataRepository.get_trend_data(indicator_code, years)
        return json_response(data)


class ApiKeyStatsView(View):
    """API endpoint for key statistics"""
    
    def get(self, request):
        data = EconomicDataRepository.get_key_statistics()
        return json_response(data)


class ApiFiscalYearsView(View):
    """API endpoint for fiscal years"""
    
    def get(self, request):
        has_data = request.GET.get('has_data', 'false').lower() == 'true'
        years = FiscalYearRepository.get_fiscal_years(has_data)
        return json_response(years)


class ApiYearRangeView(View):
    """API endpoint for year range"""
    
    def get(self, request):
        year_range = FiscalYearRepository.get_year_range()
        return json_response(year_range)


# ============================================================
# REPORT VIEWS
# ============================================================

class ReportView(View):
    """Generate reports"""
    
    def get(self, request):
        sectors = SectorRepository.get_all_sectors()
        year_list = ReportRepository.get_year_list()
        
        # Get filter parameters
        report_type = request.GET.get('type')
        sector_id = request.GET.get('sector_id')
        indicator_id = request.GET.get('indicator_id')
        year_from = request.GET.get('year_from')
        year_to = request.GET.get('year_to')
        
        report_data = None
        report_title = None
        
        # Handle predefined report types
        if report_type == 'gdp':
            report_data = ReportRepository.get_gdp_report(year_from, year_to)
            report_title = 'GDP Analysis Report'
        elif report_type == 'trade':
            report_data = ReportRepository.get_trade_report(year_from, year_to)
            report_title = 'Trade Analysis Report'
        elif report_type == 'inflation':
            report_data = ReportRepository.get_inflation_report(year_from, year_to)
            report_title = 'Inflation Report'
        elif report_type == 'sector':
            report_data = ReportRepository.get_sector_report(year_from, year_to)
            report_title = 'Sector Performance Report'
        elif report_type == 'fiscal':
            report_data = ReportRepository.get_fiscal_report(year_from, year_to)
            report_title = 'Fiscal Policy Report'
        elif report_type == 'demographics':
            report_data = ReportRepository.get_demographics_report(year_from, year_to)
            report_title = 'Demographics Report'
        elif sector_id or indicator_id:
            # Custom report
            report_data = ReportRepository.get_custom_report(sector_id, indicator_id, year_from, year_to)
            report_title = 'Custom Report'
        
        # Get indicators for the selected sector (for the dropdown)
        indicators = []
        if sector_id:
            indicators = IndicatorRepository.get_indicators_by_sector(sector_id)
        
        return render(request, 'reports/index.html', {
            'sectors': sectors,
            'year_list': year_list,
            'report_data': report_data,
            'report_title': report_title,
            'report_type': report_type,
            'selected_sector': sector_id,
            'selected_indicator': indicator_id,
            'selected_year_from': year_from,
            'selected_year_to': year_to,
            'indicators': indicators,
        })


class ExportDataView(View):
    """Export data to CSV"""
    
    def get(self, request):
        import csv
        
        sector_id = request.GET.get('sector_id')
        indicator_id = request.GET.get('indicator_id')
        start_year = request.GET.get('start_year')
        end_year = request.GET.get('end_year')
        
        data = EconomicDataRepository.get_data(
            indicator_id=indicator_id,
            sector_id=sector_id,
            start_year=start_year,
            end_year=end_year
        )
        
        response = HttpResponse(content_type='text/csv')
        response['Content-Disposition'] = 'attachment; filename="pakistan_economic_data.csv"'
        
        if data:
            writer = csv.DictWriter(response, fieldnames=data[0].keys())
            writer.writeheader()
            writer.writerows(data)
        
        return response


# ============================================================
# AUDIT LOG VIEW
# ============================================================

class AuditLogView(View):
    """View audit logs (Admin only)"""
    
    def get(self, request):
        if not request.session.get('can_delete'):
            messages.error(request, 'Access denied.')
            return redirect('dashboard')
        
        user_id = request.GET.get('user_id') or None
        action_type = request.GET.get('action_type') or None
        date_from = request.GET.get('date_from') or None
        date_to = request.GET.get('date_to') or None
        
        logs = AuditRepository.get_activity_log(user_id, action_type, date_from, date_to, 200)
        users = UserRepository.get_all_users()
        
        return render(request, 'admin/audit_log.html', {
            'logs': logs,
            'users': users,
            'selected_user': user_id,
            'selected_action': action_type,
            'selected_date_from': date_from,
            'selected_date_to': date_to,
        })


# ============================================================
# DATA APPROVAL WORKFLOW VIEWS
# ============================================================

class DataEditorView(View):
    """Data Editor Page - Submit data updates for approval"""
    
    def get(self, request):
        if not request.session.get('user_id'):
            messages.error(request, 'Please login to access this page.')
            return redirect('login')
        
        if not request.session.get('can_edit'):
            messages.error(request, 'You do not have permission to edit data.')
            return redirect('dashboard')
        
        user_id = request.session.get('user_id')
        
        # Get filter parameters
        sector_id = request.GET.get('sector_id')
        indicator_id = request.GET.get('indicator_id')
        year_from = request.GET.get('year_from')
        year_to = request.GET.get('year_to')
        page = int(request.GET.get('page', 1))
        
        # Get data for filters
        sectors = SectorRepository.get_all_sectors()
        indicators = IndicatorRepository.get_indicators_by_sector()
        year_range_data = FiscalYearRepository.get_year_range()
        min_year = int(year_range_data.get('min_year', 1970))
        max_year = int(year_range_data.get('max_year', 2025))
        year_range = list(range(max_year, min_year - 1, -1))
        
        # Get data points based on filters (with pending request indicators)
        data_list = DataUpdateApprovalRepository.get_data_for_editor(
            indicator_id=int(indicator_id) if indicator_id else None,
            sector_id=int(sector_id) if sector_id else None,
            start_year=int(year_from) if year_from else None,
            end_year=int(year_to) if year_to else None,
            limit=50
        )
        
        # Get stats for this specific editor (not all stats)
        stats = DataUpdateApprovalRepository.get_editor_request_stats(user_id)
        
        return render(request, 'data/editor.html', {
            'sectors': sectors,
            'indicators': indicators,
            'year_range': year_range,
            'data_list': data_list,
            'stats': stats,
            'selected_sector': sector_id,
            'selected_indicator': indicator_id,
            'selected_year_from': year_from,
            'selected_year_to': year_to,
            'total_count': len(data_list) if data_list else 0,
        })


class DataEditDetailView(View):
    """View and edit a specific data point"""
    
    def get(self, request, data_id):
        if not request.session.get('user_id'):
            return redirect('login')
        
        if not request.session.get('can_edit'):
            messages.error(request, 'Access denied.')
            return redirect('dashboard')
        
        data = DataUpdateApprovalRepository.get_data_for_edit(data_id)
        if not data:
            messages.error(request, 'Data not found.')
            return redirect('data_editor')
        
        history = DataUpdateApprovalRepository.get_data_history(data_id)
        
        return render(request, 'data/edit_detail.html', {
            'data': data,
            'history': history,
        })
    
    def post(self, request, data_id):
        if not request.session.get('user_id'):
            return redirect('login')
        
        if not request.session.get('can_edit'):
            messages.error(request, 'Access denied.')
            return redirect('dashboard')
        
        user_id = request.session.get('user_id')
        proposed_value = request.POST.get('proposed_value')
        change_reason = request.POST.get('change_reason')
        
        if not proposed_value:
            messages.error(request, 'Please enter a proposed value.')
            return redirect('data_edit_detail', data_id=data_id)
        
        try:
            proposed_value = float(proposed_value)
        except ValueError:
            messages.error(request, 'Invalid value format.')
            return redirect('data_edit_detail', data_id=data_id)
        
        result = DataUpdateApprovalRepository.submit_update_request(
            data_id, proposed_value, change_reason, user_id
        )
        
        if result.get('request_id'):
            messages.success(request, result.get('message', 'Update request submitted successfully.'))
        else:
            messages.error(request, result.get('message', 'Failed to submit request.'))
        
        return redirect('data_editor')


class SubmitUpdateRequestAPI(View):
    """API endpoint to submit update request"""
    
    @method_decorator(csrf_exempt)
    def dispatch(self, *args, **kwargs):
        return super().dispatch(*args, **kwargs)
    
    def post(self, request):
        if not request.session.get('user_id'):
            return json_response({'success': False, 'message': 'Not authenticated'}, 401)
        
        if not request.session.get('can_edit'):
            return json_response({'success': False, 'message': 'Access denied'}, 403)
        
        try:
            data = json.loads(request.body)
            data_id = data.get('data_id')
            proposed_value = data.get('proposed_value')
            change_reason = data.get('change_reason', '')
            user_id = request.session.get('user_id')
            
            if not data_id or proposed_value is None:
                return json_response({'success': False, 'message': 'Missing required fields'}, 400)
            
            result = DataUpdateApprovalRepository.submit_update_request(
                data_id, float(proposed_value), change_reason, user_id
            )
            
            return json_response({
                'success': bool(result.get('request_id')),
                'message': result.get('message'),
                'request_id': result.get('request_id')
            })
        except Exception as e:
            return json_response({'success': False, 'message': str(e)}, 500)


class MyRequestsView(View):
    """View user's own submitted requests"""
    
    def get(self, request):
        if not request.session.get('user_id'):
            return redirect('login')
        
        user_id = request.session.get('user_id')
        status_filter = request.GET.get('status', '')
        
        requests_list = DataUpdateApprovalRepository.get_my_requests(user_id, status_filter if status_filter else None, 100)
        stats = DataUpdateApprovalRepository.get_editor_request_stats(user_id)
        
        return render(request, 'data/my_requests.html', {
            'requests': requests_list,
            'stats': stats,
            'status_filter': status_filter,
        })


class CancelRequestView(View):
    """Cancel a pending request"""
    
    def post(self, request, request_id):
        if not request.session.get('user_id'):
            return json_response({'success': False, 'message': 'Not authenticated'}, 401)
        
        user_id = request.session.get('user_id')
        result = DataUpdateApprovalRepository.cancel_request(request_id, user_id)
        
        return json_response({
            'success': bool(result.get('success')),
            'message': result.get('message', 'Request cancelled' if result.get('success') else 'Failed to cancel')
        })


# ============================================================
# ADMIN APPROVAL VIEWS
# ============================================================

class PendingApprovalsView(View):
    """Admin view for pending approvals"""
    
    def get(self, request):
        if not request.session.get('user_id'):
            return redirect('login')
        
        if not request.session.get('can_approve'):
            messages.error(request, 'You do not have permission to approve requests.')
            return redirect('dashboard')
        
        status_filter = request.GET.get('status', 'PENDING')
        
        requests_list = DataUpdateApprovalRepository.get_pending_requests(status_filter if status_filter != 'ALL' else None, 100)
        stats = DataUpdateApprovalRepository.get_request_stats()
        
        return render(request, 'admin/pending_approvals.html', {
            'requests': requests_list,
            'stats': stats,
            'status_filter': status_filter,
        })


class ReviewRequestView(View):
    """Admin view to review and approve/reject a request"""
    
    def get(self, request, request_id):
        if not request.session.get('user_id'):
            return redirect('login')
        
        if not request.session.get('can_approve'):
            messages.error(request, 'Access denied.')
            return redirect('dashboard')
        
        # Get the specific request
        requests_list = DataUpdateApprovalRepository.get_pending_requests(None, 1000)
        request_data = next((r for r in requests_list if r['request_id'] == request_id), None)
        
        if not request_data:
            messages.error(request, 'Request not found.')
            return redirect('pending_approvals')
        
        # Get data history
        history = DataUpdateApprovalRepository.get_data_history(request_data['data_id'])
        
        return render(request, 'admin/review_request.html', {
            'request_data': request_data,
            'history': history,
        })
    
    def post(self, request, request_id):
        if not request.session.get('user_id'):
            return redirect('login')
        
        if not request.session.get('can_approve'):
            messages.error(request, 'Access denied.')
            return redirect('dashboard')
        
        action = request.POST.get('action')  # 'APPROVE' or 'REJECT'
        review_comment = request.POST.get('review_comment', '')
        admin_user_id = request.session.get('user_id')
        
        if action not in ['APPROVE', 'REJECT']:
            messages.error(request, 'Invalid action.')
            return redirect('review_request', request_id=request_id)
        
        result = DataUpdateApprovalRepository.review_request(
            request_id, action, review_comment, admin_user_id
        )
        
        if result.get('success'):
            messages.success(request, result.get('message'))
        else:
            messages.error(request, result.get('message'))
        
        return redirect('pending_approvals')


class ApproveRequestAPI(View):
    """API endpoint to approve/reject request"""
    
    @method_decorator(csrf_exempt)
    def dispatch(self, *args, **kwargs):
        return super().dispatch(*args, **kwargs)
    
    def post(self, request):
        if not request.session.get('user_id'):
            return json_response({'success': False, 'message': 'Not authenticated'}, 401)
        
        if not request.session.get('can_approve'):
            return json_response({'success': False, 'message': 'Access denied'}, 403)
        
        try:
            data = json.loads(request.body)
            request_id = data.get('request_id')
            action = data.get('action')  # 'APPROVE' or 'REJECT'
            review_comment = data.get('review_comment', '')
            admin_user_id = request.session.get('user_id')
            
            if not request_id or action not in ['APPROVE', 'REJECT']:
                return json_response({'success': False, 'message': 'Invalid parameters'}, 400)
            
            result = DataUpdateApprovalRepository.review_request(
                request_id, action, review_comment, admin_user_id
            )
            
            return json_response({
                'success': bool(result.get('success')),
                'message': result.get('message')
            })
        except Exception as e:
            return json_response({'success': False, 'message': str(e)}, 500)

