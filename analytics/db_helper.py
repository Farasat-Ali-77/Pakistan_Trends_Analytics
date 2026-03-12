"""
Database Connection Helper - Pure MySQL Operations
No ORM - All queries through stored procedures, views, and raw SQL
Compatible with mysqlclient (MySQLdb) which Django uses
"""

from django.db import connection
from contextlib import contextmanager
import json


class DatabaseHelper:
    """Helper class for executing raw MySQL queries"""
    
    @staticmethod
    @contextmanager
    def get_cursor():
        """Context manager for database cursor"""
        cursor = connection.cursor()
        try:
            yield cursor
        finally:
            cursor.close()
    
    @staticmethod
    def execute_query(query, params=None):
        """Execute a SELECT query and return results as list of dicts"""
        with DatabaseHelper.get_cursor() as cursor:
            cursor.execute(query, params or [])
            columns = [col[0] for col in cursor.description] if cursor.description else []
            results = cursor.fetchall()
            return [dict(zip(columns, row)) for row in results]
    
    @staticmethod
    def execute_procedure(procedure_name, params=None):
        """Execute a stored procedure and return results using CALL statement.
        Compatible with mysqlclient which doesn't support stored_results()."""
        # Build CALL statement with placeholders
        if params:
            placeholders = ', '.join(['%s'] * len(params))
            call_query = f"CALL {procedure_name}({placeholders})"
        else:
            call_query = f"CALL {procedure_name}()"
        
        with DatabaseHelper.get_cursor() as cursor:
            cursor.execute(call_query, params or [])
            
            # Check if there are results
            if cursor.description:
                columns = [col[0] for col in cursor.description]
                results = cursor.fetchall()
                return [dict(zip(columns, row)) for row in results]
            return []
    
    @staticmethod
    def call_procedure_with_out_params(procedure_name, in_params, out_param_names):
        """Execute a stored procedure with output parameters using session variables.
        Returns dict with output parameter values.
        
        Example:
            result = call_procedure_with_out_params('sp_authenticate_user', 
                ['admin', 'pass'], ['user_id', 'result'])
            # Returns: {'user_id': 1, 'result': 'SUCCESS'}
        """
        out_vars = [f'@{name}' for name in out_param_names]
        # Set session variables to NULL before calling the procedure (fixes output param retrieval)
        set_nulls = 'SET ' + ', '.join([f'{v}=NULL' for v in out_vars])
        # Build CALL statement
        if in_params:
            in_placeholders = ', '.join(['%s'] * len(in_params))
            call_query = f"CALL {procedure_name}({in_placeholders}, {', '.join(out_vars)})"
        else:
            call_query = f"CALL {procedure_name}({', '.join(out_vars)})"
        with DatabaseHelper.get_cursor() as cursor:
            # Set session variables to NULL
            cursor.execute(set_nulls)
            # Execute the procedure
            cursor.execute(call_query, list(in_params) if in_params else [])
            # Consume any result set (required by mysqlclient)
            try:
                cursor.fetchall()
            except:
                pass
            # Fetch output parameters using SELECT
            select_query = 'SELECT ' + ', '.join([f'{v} AS {n}' for v, n in zip(out_vars, out_param_names)])
            cursor.execute(select_query)
            row = cursor.fetchone()
            if row:
                return dict(zip(out_param_names, row))
            return {name: None for name in out_param_names}
    
    @staticmethod
    def execute_insert(query, params=None):
        """Execute an INSERT query and return the last inserted ID"""
        with DatabaseHelper.get_cursor() as cursor:
            cursor.execute(query, params or [])
            return cursor.lastrowid
    
    @staticmethod
    def execute_update(query, params=None):
        """Execute an UPDATE query and return affected rows"""
        with DatabaseHelper.get_cursor() as cursor:
            cursor.execute(query, params or [])
            return cursor.rowcount
    
    @staticmethod
    def execute_delete(query, params=None):
        """Execute a DELETE query and return affected rows"""
        with DatabaseHelper.get_cursor() as cursor:
            cursor.execute(query, params or [])
            return cursor.rowcount
    
    @staticmethod
    def call_function(function_name, params=None):
        """Call a MySQL function and return the result"""
        params_str = ', '.join(['%s'] * len(params)) if params else ''
        query = f"SELECT {function_name}({params_str})"
        with DatabaseHelper.get_cursor() as cursor:
            cursor.execute(query, params or [])
            result = cursor.fetchone()
            return result[0] if result else None


class UserRepository:
    """Repository for user operations using stored procedures"""
    
    @staticmethod
    def authenticate(username, password):
        """Authenticate user using stored procedure"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_authenticate_user',
            [username, password],
            ['user_id', 'result']
        )
        if result and result.get('result') == 'SUCCESS':
            return {'user_id': result['user_id'], 'result': result['result']}
        return {'user_id': None, 'result': result.get('result', 'ERROR') if result else 'ERROR'}
    
    @staticmethod
    def register(username, email, password, first_name, last_name):
        """Register a new user as viewer using stored procedure"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_register_user',
            [username, email, password, first_name, last_name],
            ['result', 'user_id']
        )
        return result
    
    @staticmethod
    def get_user_details(user_id):
        """Get user details using stored procedure"""
        return DatabaseHelper.execute_procedure('sp_get_user_details', [user_id])
    
    @staticmethod
    def get_all_users():
        """Get all users using stored procedure"""
        return DatabaseHelper.execute_procedure('sp_get_all_users')
    
    @staticmethod
    def create_user(username, email, password, first_name, last_name, role_id):
        """Create a new user (admin function)"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_create_user',
            [username, email, password, first_name, last_name, int(role_id)],
            ['new_user_id', 'result']
        )
        return result
    
    @staticmethod
    def update_user(user_id, email, first_name, last_name, role_id, is_active):
        """Update user details"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_update_user',
            [user_id, email, first_name, last_name, role_id, is_active],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'
    
    @staticmethod
    def delete_user(user_id, deleted_by=None):
        """Permanently delete user using hard delete"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_hard_delete_user',
            [user_id, deleted_by],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'
    
    @staticmethod
    def deactivate_user(user_id):
        """Soft delete (deactivate) user"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_delete_user',
            [user_id],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'
    
    @staticmethod
    def get_user_by_id(user_id):
        """Get user by ID using view"""
        query = "SELECT * FROM v_user_details WHERE user_id = %s"
        results = DatabaseHelper.execute_query(query, [user_id])
        return results[0] if results else None
    
    @staticmethod
    def log_login(user_id, ip_address, user_agent, status, failure_reason=None):
        """Log login attempt"""
        DatabaseHelper.execute_procedure('sp_log_login', 
            [user_id, ip_address, user_agent, status, failure_reason])
    
    @staticmethod
    def log_logout(user_id, ip_address, user_agent):
        """Log user logout and update login_history - uses stored procedure that also logs to audit_log"""
        try:
            DatabaseHelper.execute_procedure('sp_log_logout', [user_id, ip_address, user_agent])
        except Exception as e:
            print(f"Error logging logout: {e}")
    
    @staticmethod
    def log_activity(user_id, activity_type, description, page_url=None, ip_address=None, user_agent=None):
        """Log user activity to user_activity_log"""
        try:
            DatabaseHelper.execute_insert(
                """INSERT INTO user_activity_log 
                   (user_id, activity_type, activity_description, page_url, ip_address, user_agent)
                   VALUES (%s, %s, %s, %s, %s, %s)""",
                [user_id, activity_type, description, page_url, ip_address, user_agent]
            )
        except Exception as e:
            print(f"Error logging activity: {e}")


class SectorRepository:
    """Repository for sector operations"""
    
    @staticmethod
    def get_all_sectors(active_only=True):
        """Get all sectors"""
        return DatabaseHelper.execute_procedure('sp_get_sectors', [active_only])
    
    @staticmethod
    def get_sector_by_id(sector_id):
        """Get sector by ID"""
        results = DatabaseHelper.execute_procedure('sp_get_sector_by_id', [sector_id])
        return results[0] if results else None
    
    @staticmethod
    def get_sector_summary(sector_id=None):
        """Get sector summary with statistics"""
        return DatabaseHelper.execute_procedure('sp_get_sector_summary', [sector_id])
    
    @staticmethod
    def get_sector_overview():
        """Get sector overview from view"""
        return DatabaseHelper.execute_query("SELECT * FROM v_sector_overview WHERE is_active = TRUE ORDER BY display_order")
    
    @staticmethod
    def create_sector(name, code, description, parent_id, order, icon, color):
        """Create a new sector"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_create_sector',
            [name, code, description, parent_id, order, icon, color],
            ['sector_id', 'result']
        )
        return result
    
    @staticmethod
    def update_sector(sector_id, name, description, order, icon, color, is_active):
        """Update sector"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_update_sector',
            [sector_id, name, description, order, icon, color, is_active],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'
    
    @staticmethod
    def delete_sector(sector_id):
        """Delete or deactivate sector"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_delete_sector',
            [sector_id],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'


class IndicatorRepository:
    """Repository for indicator operations"""
    
    @staticmethod
    def get_indicators_by_sector(sector_id=None, active_only=True):
        """Get indicators by sector"""
        return DatabaseHelper.execute_procedure('sp_get_indicators_by_sector', [sector_id, active_only])
    
    @staticmethod
    def get_indicator_by_id(indicator_id):
        """Get indicator by ID"""
        results = DatabaseHelper.execute_procedure('sp_get_indicator_by_id', [indicator_id])
        return results[0] if results else None
    
    @staticmethod
    def search_indicators(search_term=None, sector_id=None, category_id=None):
        """Search indicators"""
        # Convert empty strings to None
        search_term = search_term if search_term and search_term != '' and search_term != 'None' else None
        sector_id = sector_id if sector_id and sector_id != '' else None
        category_id = category_id if category_id and category_id != '' else None
        return DatabaseHelper.execute_procedure('sp_search_indicators', [search_term, sector_id, category_id])
    
    @staticmethod
    def create_indicator(name, code, description, sector_id, category_id, unit_id, 
                        source_id, frequency, is_percentage, is_currency, currency_code, order):
        """Create a new indicator"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_create_indicator',
            [name, code, description, sector_id, category_id, unit_id,
             source_id, frequency, is_percentage, is_currency, currency_code, order],
            ['indicator_id', 'result']
        )
        return result
    
    @staticmethod
    def update_indicator(indicator_id, name, description, sector_id, category_id, unit_id,
                        source_id, frequency, is_percentage, is_active, order):
        """Update indicator"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_update_indicator',
            [indicator_id, name, description, sector_id, category_id,
             unit_id, source_id, frequency, is_percentage, is_active, order],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'
    
    @staticmethod
    def delete_indicator(indicator_id):
        """Delete or deactivate indicator"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_delete_indicator',
            [indicator_id],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'


class EconomicDataRepository:
    """Repository for economic data operations"""
    
    @staticmethod
    def get_data(indicator_id=None, sector_id=None, start_year=None, end_year=None, limit=None):
        """Get economic data with filters"""
        # Convert empty strings to None
        indicator_id = indicator_id if indicator_id and indicator_id != '' else None
        sector_id = sector_id if sector_id and sector_id != '' else None
        start_year = start_year if start_year and start_year != '' and start_year != 'min_year' else None
        end_year = end_year if end_year and end_year != '' and end_year != 'max_year' else None
        limit = limit if limit else 500
        return DatabaseHelper.execute_procedure('sp_get_economic_data', 
            [indicator_id, sector_id, start_year, end_year, limit])
    
    @staticmethod
    def get_data_list(indicator_id=None, sector_id=None, year_from=None, year_to=None, limit=100):
        """Get economic data list for data list page with year-by-year filters"""
        # Convert empty strings to None
        indicator_id = int(indicator_id) if indicator_id and indicator_id != '' else None
        sector_id = int(sector_id) if sector_id and sector_id != '' else None
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        limit = int(limit) if limit else 100
        return DatabaseHelper.execute_procedure('sp_get_economic_data_list', 
            [indicator_id, sector_id, year_from, year_to, limit])
    
    @staticmethod
    def get_data_list_stats():
        """Get statistics for data list page"""
        results = DatabaseHelper.execute_procedure('sp_get_data_list_stats')
        return results[0] if results else {'total_count': 0, 'indicator_count': 0, 'sector_count': 0}
    
    @staticmethod
    def get_chart_data(indicator_ids, start_year, end_year):
        """Get data for charts"""
        # Convert list to comma-separated string
        ids_str = ','.join(map(str, indicator_ids)) if isinstance(indicator_ids, list) else indicator_ids
        return DatabaseHelper.execute_procedure('sp_get_chart_data', [ids_str, start_year, end_year])
    
    @staticmethod
    def get_dashboard_data(sector_id=None):
        """Get latest data for dashboard"""
        return DatabaseHelper.execute_procedure('sp_get_dashboard_data', [sector_id])
    
    @staticmethod
    def get_comparison_data(indicator_id, year1, year2):
        """Get year-over-year comparison"""
        return DatabaseHelper.execute_procedure('sp_get_comparison_data', [indicator_id, year1, year2])
    
    @staticmethod
    def get_key_statistics():
        """Get key statistics for overview"""
        return DatabaseHelper.execute_procedure('sp_get_key_statistics')
    
    @staticmethod
    def get_trend_data(indicator_code, years=10):
        """Get trend data for an indicator"""
        return DatabaseHelper.execute_procedure('sp_get_trend_data', [indicator_code, years])
    
    @staticmethod
    def get_latest_data():
        """Get latest data using view"""
        return DatabaseHelper.execute_query("SELECT * FROM v_latest_data ORDER BY sector_name, indicator_name")
    
    @staticmethod
    def get_gdp_indicators():
        """Get GDP related indicators"""
        return DatabaseHelper.execute_query("SELECT * FROM v_gdp_indicators")
    
    @staticmethod
    def get_trade_indicators():
        """Get trade indicators"""
        return DatabaseHelper.execute_query("SELECT * FROM v_trade_indicators")
    
    @staticmethod
    def get_inflation_indicators():
        """Get inflation indicators"""
        return DatabaseHelper.execute_query("SELECT * FROM v_inflation_indicators")
    
    @staticmethod
    def get_indicator_data_from_view(sector_code=None, start_year=None, end_year=None):
        """Get indicator data from main view with filters"""
        query = "SELECT * FROM v_indicator_data WHERE 1=1"
        params = []
        
        if sector_code:
            query += " AND sector_code = %s"
            params.append(sector_code)
        if start_year:
            query += " AND calendar_year >= %s"
            params.append(start_year)
        if end_year:
            query += " AND calendar_year <= %s"
            params.append(end_year)
        
        query += " ORDER BY sector_name, indicator_name, calendar_year DESC"
        return DatabaseHelper.execute_query(query, params)
    
    @staticmethod
    def insert_data(indicator_id, fy_id, data_value, is_estimated, source_id, created_by):
        """Insert new economic data (Admin only)"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_insert_economic_data',
            [indicator_id, fy_id, data_value, is_estimated, source_id, created_by],
            ['data_id', 'result']
        )
        return result
    
    @staticmethod
    def update_data(data_id, data_value, is_estimated, is_revised, revision_note, updated_by):
        """Update economic data (Admin only)"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_update_economic_data',
            [data_id, data_value, is_estimated, is_revised, revision_note, updated_by],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'
    
    @staticmethod
    def delete_data(data_id, deleted_by):
        """Delete economic data (Admin only)"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_delete_economic_data',
            [data_id, deleted_by],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'


class ApprovalRepository:
    """Repository for approval workflow operations"""
    
    @staticmethod
    def create_change_request(data_id, proposed_value, reason, requested_by):
        """Create a data change request (Data Editor)"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_create_change_request',
            [data_id, proposed_value, reason, requested_by],
            ['request_id', 'result']
        )
        return result
    
    @staticmethod
    def create_new_data_request(indicator_id, fy_id, proposed_value, is_estimated, reason, requested_by):
        """Create a new data request (Data Editor)"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_create_new_data_request',
            [indicator_id, fy_id, proposed_value, is_estimated, reason, requested_by],
            ['request_id', 'result']
        )
        return result
    
    @staticmethod
    def get_pending_requests():
        """Get all pending requests"""
        return DatabaseHelper.execute_procedure('sp_get_pending_requests')
    
    @staticmethod
    def get_pending_approvals_view():
        """Get pending approvals from view"""
        return DatabaseHelper.execute_query("SELECT * FROM v_pending_approvals ORDER BY requested_at DESC")
    
    @staticmethod
    def get_all_requests(status_id=None, requested_by=None, limit=100):
        """Get all requests with filters"""
        return DatabaseHelper.execute_procedure('sp_get_all_requests', [status_id, requested_by, limit])
    
    @staticmethod
    def get_approval_history():
        """Get approval history from view"""
        return DatabaseHelper.execute_query("SELECT * FROM v_approval_history ORDER BY requested_at DESC LIMIT 100")
    
    @staticmethod
    def approve_change_request(request_id, reviewed_by, review_notes):
        """Approve a data change request (Admin)"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_approve_change_request',
            [request_id, reviewed_by, review_notes],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'
    
    @staticmethod
    def approve_new_data_request(request_id, reviewed_by, review_notes):
        """Approve a new data request (Admin)"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_approve_new_data_request',
            [request_id, reviewed_by, review_notes],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'
    
    @staticmethod
    def reject_request(request_type, request_id, reviewed_by, review_notes):
        """Reject a request (Admin)"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_reject_request',
            [request_type, request_id, reviewed_by, review_notes],
            ['result']
        )
        return result.get('result', 'ERROR') if result else 'ERROR'
    
    @staticmethod
    def get_pending_count():
        """Get count of pending approvals"""
        result = DatabaseHelper.call_function('fn_get_pending_count')
        return result or 0


class FiscalYearRepository:
    """Repository for fiscal year operations"""
    
    @staticmethod
    def get_fiscal_years(has_data_only=False):
        """Get all fiscal years"""
        return DatabaseHelper.execute_procedure('sp_get_fiscal_years', [has_data_only])
    
    @staticmethod
    def get_year_range():
        """Get min and max years with data"""
        results = DatabaseHelper.execute_procedure('sp_get_year_range')
        return results[0] if results else {'min_year': 1970, 'max_year': 2025}
    
    @staticmethod
    def get_year_list():
        """Get list of years for dropdown selection"""
        return DatabaseHelper.execute_procedure('sp_get_year_list')


class OverviewRepository:
    """Repository for overview page data"""
    
    @staticmethod
    def get_overview_data(sector_id=None, indicator_id=None, year_from=None, year_to=None, limit=50):
        """Get overview page data with filters"""
        sector_id = int(sector_id) if sector_id and sector_id != '' else None
        indicator_id = int(indicator_id) if indicator_id and indicator_id != '' else None
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        limit = int(limit) if limit else 50
        return DatabaseHelper.execute_procedure('sp_get_overview_data', 
            [sector_id, indicator_id, year_from, year_to, limit])
    
    @staticmethod
    def get_overview_metrics():
        """Get key metrics for overview dashboard"""
        results = DatabaseHelper.execute_procedure('sp_get_overview_metrics')
        return results[0] if results else {}
    
    @staticmethod
    def get_gdp_trend(year_from=None, year_to=None):
        """Get GDP trend data for chart"""
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        return DatabaseHelper.execute_procedure('sp_get_overview_gdp_trend', [year_from, year_to])
    
    @staticmethod
    def get_sector_contribution(year=None):
        """Get sector contribution data for pie chart"""
        year = int(year) if year and year != '' else None
        return DatabaseHelper.execute_procedure('sp_get_sector_contribution', [year])
    
    @staticmethod
    def get_trade_chart_data(year_from=None, year_to=None):
        """Get trade chart data (imports vs exports)"""
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        return DatabaseHelper.execute_procedure('sp_get_trade_chart_data', [year_from, year_to])
    
    @staticmethod
    def get_budget_chart_data(year_from=None, year_to=None):
        """Get budget chart data (revenue vs expenditure)"""
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        return DatabaseHelper.execute_procedure('sp_get_budget_chart_data', [year_from, year_to])
    
    @staticmethod
    def get_sectors_for_filter():
        """Get sectors for filter dropdown"""
        return DatabaseHelper.execute_procedure('sp_get_sectors_for_filter')
    
    @staticmethod
    def get_indicators_for_filter(sector_id=None):
        """Get indicators for filter dropdown"""
        sector_id = int(sector_id) if sector_id and sector_id != '' else None
        return DatabaseHelper.execute_procedure('sp_get_indicators_for_filter', [sector_id])


class LookupRepository:
    """Repository for lookup tables"""
    
    @staticmethod
    def get_units():
        """Get all units"""
        return DatabaseHelper.execute_query("SELECT * FROM units ORDER BY unit_name")
    
    @staticmethod
    def get_data_sources():
        """Get all data sources"""
        return DatabaseHelper.execute_query("SELECT * FROM data_sources ORDER BY source_name")
    
    @staticmethod
    def get_categories():
        """Get all indicator categories"""
        return DatabaseHelper.execute_query("SELECT * FROM indicator_categories WHERE is_active = TRUE ORDER BY display_order")
    
    @staticmethod
    def get_user_roles():
        """Get all user roles"""
        return DatabaseHelper.execute_query("SELECT * FROM user_roles ORDER BY role_id")
    
    @staticmethod
    def get_approval_statuses():
        """Get all approval statuses"""
        return DatabaseHelper.execute_query("SELECT * FROM approval_status ORDER BY status_id")


class DashboardRepository:
    """Repository for dashboard statistics"""
    
    @staticmethod
    def get_dashboard_stats():
        """Get dashboard statistics from stored procedure"""
        results = DatabaseHelper.execute_procedure('sp_get_dashboard_stats')
        return results[0] if results else {}
    
    @staticmethod
    def get_gdp_trend_data(start_year=None, end_year=None):
        """Get GDP growth trend data for dashboard chart"""
        return DatabaseHelper.execute_procedure('sp_get_gdp_trend_data', [start_year, end_year])
    
    @staticmethod
    def get_sector_distribution():
        """Get sector distribution data for dashboard chart"""
        return DatabaseHelper.execute_procedure('sp_get_sector_distribution')
    
    @staticmethod
    def get_recent_indicators(limit=5):
        """Get recent indicators for dashboard"""
        return DatabaseHelper.execute_procedure('sp_get_recent_indicators', [limit])
    
    @staticmethod
    def get_yoy_growth(indicator_code=None):
        """Get year-over-year growth data"""
        if indicator_code:
            return DatabaseHelper.execute_query(
                "SELECT * FROM v_yoy_growth WHERE indicator_code = %s ORDER BY current_year DESC",
                [indicator_code]
            )
        return DatabaseHelper.execute_query("SELECT * FROM v_yoy_growth ORDER BY indicator_name, current_year DESC")


class AuditRepository:
    """Repository for audit log operations"""
    
    @staticmethod
    def get_activity_log(user_id=None, action_type=None, date_from=None, date_to=None, limit=100):
        """Get activity log with filters"""
        return DatabaseHelper.execute_procedure('sp_get_activity_log', 
            [user_id, action_type, date_from, date_to, limit])
    
    @staticmethod
    def log_login(user_id, ip_address, user_agent):
        """Log user login to audit log"""
        DatabaseHelper.execute_procedure('sp_log_user_login', [user_id, ip_address, user_agent])
    
    @staticmethod
    def log_logout(user_id, ip_address, user_agent):
        """Log user logout to audit log"""
        DatabaseHelper.execute_procedure('sp_log_user_logout', [user_id, ip_address, user_agent])
    
    @staticmethod
    def log_register(user_id, username, ip_address, user_agent):
        """Log user registration to audit log"""
        DatabaseHelper.execute_procedure('sp_log_user_register', [user_id, username, ip_address, user_agent])


class DataUpdateApprovalRepository:
    """Repository for data update approval workflow"""
    
    @staticmethod
    def submit_update_request(data_id, proposed_value, change_reason, user_id):
        """Submit a data update request for approval"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_submit_data_update_request',
            [data_id, proposed_value, change_reason, user_id],
            ['request_id', 'message']
        )
        return result
    
    @staticmethod
    def get_pending_requests(status=None, limit=50):
        """Get pending update requests for admin review"""
        return DatabaseHelper.execute_procedure('sp_get_pending_update_requests', [status, limit])
    
    @staticmethod
    def review_request(request_id, action, review_comment, admin_user_id):
        """Approve or reject an update request"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_review_update_request',
            [request_id, action, review_comment, admin_user_id],
            ['success', 'message']
        )
        return result
    
    @staticmethod
    def get_request_stats():
        """Get statistics about update requests (all requests - for admin)"""
        results = DatabaseHelper.execute_procedure('sp_get_update_request_stats')
        return results[0] if results else {}
    
    @staticmethod
    def get_editor_request_stats(user_id):
        """Get statistics about update requests for a specific editor"""
        results = DatabaseHelper.execute_procedure('sp_get_editor_request_stats', [user_id])
        return results[0] if results else {}
    
    @staticmethod
    def get_my_requests(user_id, status=None, limit=50):
        """Get requests submitted by a specific user"""
        return DatabaseHelper.execute_procedure('sp_get_my_update_requests', [user_id, status, limit])
    
    @staticmethod
    def get_data_for_edit(data_id):
        """Get data details for editing"""
        results = DatabaseHelper.execute_procedure('sp_get_data_for_edit', [data_id])
        return results[0] if results else None
    
    @staticmethod
    def get_data_history(data_id):
        """Get update history for a data point"""
        return DatabaseHelper.execute_procedure('sp_get_data_update_history', [data_id])
    
    @staticmethod
    def cancel_request(request_id, user_id):
        """Cancel a pending request"""
        result = DatabaseHelper.call_procedure_with_out_params(
            'sp_cancel_update_request',
            [request_id, user_id],
            ['success', 'message']
        )
        return result
    
    @staticmethod
    def get_data_for_editor(indicator_id=None, sector_id=None, start_year=None, end_year=None, limit=50):
        """Get economic data for the editor page with pending request indicators"""
        return DatabaseHelper.execute_procedure('sp_get_economic_data_for_editor', 
            [indicator_id, sector_id, start_year, end_year, limit])


class ReportRepository:
    """Repository for report generation operations"""
    
    @staticmethod
    def get_year_list():
        """Get list of years that have data for dropdowns"""
        return DatabaseHelper.execute_procedure('sp_get_report_year_list')
    
    @staticmethod
    def get_gdp_report(year_from=None, year_to=None):
        """Get GDP analysis report data"""
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        return DatabaseHelper.execute_procedure('sp_get_gdp_report', [year_from, year_to])
    
    @staticmethod
    def get_trade_report(year_from=None, year_to=None):
        """Get trade analysis report data"""
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        return DatabaseHelper.execute_procedure('sp_get_trade_report', [year_from, year_to])
    
    @staticmethod
    def get_inflation_report(year_from=None, year_to=None):
        """Get inflation report data"""
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        return DatabaseHelper.execute_procedure('sp_get_inflation_report', [year_from, year_to])
    
    @staticmethod
    def get_sector_report(year_from=None, year_to=None):
        """Get sector performance report data"""
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        return DatabaseHelper.execute_procedure('sp_get_sector_report', [year_from, year_to])
    
    @staticmethod
    def get_fiscal_report(year_from=None, year_to=None):
        """Get fiscal policy report data"""
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        return DatabaseHelper.execute_procedure('sp_get_fiscal_report', [year_from, year_to])
    
    @staticmethod
    def get_demographics_report(year_from=None, year_to=None):
        """Get demographics report data"""
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        return DatabaseHelper.execute_procedure('sp_get_demographics_report', [year_from, year_to])
    
    @staticmethod
    def get_custom_report(sector_id=None, indicator_id=None, year_from=None, year_to=None):
        """Get custom report data"""
        sector_id = int(sector_id) if sector_id and sector_id != '' else None
        indicator_id = int(indicator_id) if indicator_id and indicator_id != '' else None
        year_from = int(year_from) if year_from and year_from != '' else None
        year_to = int(year_to) if year_to and year_to != '' else None
        return DatabaseHelper.execute_procedure('sp_get_custom_report', [sector_id, indicator_id, year_from, year_to])
