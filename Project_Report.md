# Pakistan Economic Analytics Project Report

## Acknowledgement
We would like to express our gratitude to our course instructor and all those who provided guidance and support throughout the development of this project. Their insights and encouragement were invaluable in completing this work.

## Abstract
This project, Pakistan Economic Analytics, is a comprehensive web-based platform designed to manage, analyze, and visualize economic data for Pakistan. It leverages advanced database management concepts, including stored procedures, triggers, functions, and views, to ensure data integrity, security, and efficient reporting. The system supports user roles, approval workflows, audit logging, and dynamic dashboards, making it a robust tool for economic data analysis.

## Table of Contents
1. Acknowledgement
2. Abstract
3. Introduction
4. Problem Statement
5. Existing Systems
6. Objectives and Goals
7. Project Scope
8. ER Diagram
9. Overview of Project
10. Tools and Technologies
11. Project Features
12. DBMS Concepts Implemented
13. Output
14. Future Work
15. Conclusion
16. References

## Introduction
Economic data management is critical for policy-making and research. Traditional systems often lack automation, auditability, and user-friendly analytics. This project addresses these gaps by providing a modern, secure, and feature-rich platform for economic data management and analysis.

## Problem Statement
Existing economic data management systems are often fragmented, lack real-time analytics, and do not provide robust audit trails or approval workflows. There is a need for a unified platform that ensures data integrity, supports collaborative workflows, and offers advanced analytics.

## Existing Systems (Comparison)
Traditional systems rely on manual data entry, spreadsheets, or basic database applications. These lack:
- Automated approval workflows
- Audit logging
- Role-based access control
- Dynamic dashboards
- Integrated analytics

Our project differentiates itself by integrating all these features, providing a seamless and secure experience for users.

## Objectives and Goals
- Centralize economic data management
- Implement robust approval and audit workflows
- Provide real-time analytics and dashboards
- Ensure data integrity and security
- Support multiple user roles and permissions

## Project Scope
The project covers:
- Database schema design
- Stored procedures, triggers, functions, and views
- Web application backend and frontend
- User management and authentication
- Data approval and audit logging
- Analytics and reporting dashboards

## ER Diagram
(Insert ER diagram here. The schema includes tables for users, roles, sectors, indicators, economic data, approval requests, audit logs, etc.)

## Overview of Project
The system is built using a modular approach:
- **Database Layer:** Advanced SQL with procedures, triggers, functions, and views
- **Backend:** Python (Django) for business logic and API
- **Frontend:** HTML/CSS/JS templates for user interaction
- **Analytics:** Dynamic dashboards and reports

## Tools and Technologies
- MySQL (Database)
- Python (Django Framework)
- HTML, CSS, JavaScript
- Bootstrap (UI)
- Chart.js (Visualization)

## Project Features
### Functional Requirements
- User registration, login, and role management
- Data entry, editing, and approval workflows
- Audit logging for all critical actions
- Dynamic dashboards and reports
- Search and filter economic indicators

### Non-Functional Requirements
- Security (hashed passwords, role-based access)
- Performance (optimized queries, indexing)
- Usability (responsive UI, clear navigation)
- Reliability (transactional integrity, error handling)

## DBMS Concepts Implemented (with code references)
**Use of SQL JOINs:**
Joins are extensively used throughout the project to combine data from multiple related tables for reporting, analytics, and application logic. For example:
	- In views like `v_indicator_data`, multiple tables (economic_data, indicators, sectors, categories, units, data_sources, fiscal_years) are joined to provide a comprehensive dataset for analytics and dashboards.
	- Stored procedures such as `sp_get_economic_data`, `sp_get_user_details`, and `sp_get_pending_requests` use INNER JOINs and LEFT JOINs to fetch related information (e.g., user roles, sector names, indicator details) in a single query.
	- Joins are also used in reporting procedures to aggregate and summarize data across sectors, indicators, and years.
This use of JOINs ensures data integrity, reduces redundancy, and enables complex queries for business intelligence and user interfaces.
**Stored Procedures:** (see `database/02_procedures.sql`, `sql/`)
*User Management*
	- `sp_authenticate_user`: Authenticates a user by username and password.
	- `sp_get_user_details`: Retrieves details for a specific user.
	- `sp_get_all_users`: Lists all users (admin only).
	- `sp_create_user`: Adds a new user to the system.
	- `sp_update_user`: Updates user information.
	- `sp_change_password`: Changes a user's password.
	- `sp_delete_user`: Deactivates (soft deletes) a user.
*Sector Management*
	- `sp_get_sectors`: Lists all sectors, optionally filtering by active status.
	- `sp_get_sector_by_id`: Gets details for a specific sector.
	- `sp_create_sector`: Adds a new sector.
	- `sp_update_sector`: Updates sector information.
	- `sp_delete_sector`: Deletes or deactivates a sector.
*Indicator Management*
	- `sp_get_indicators_by_sector`: Lists indicators by sector.
	- `sp_get_indicator_by_id`: Gets details for a specific indicator.
	- `sp_create_indicator`: Adds a new indicator.
	- `sp_update_indicator`: Updates indicator information.
	- `sp_delete_indicator`: Deletes or deactivates an indicator.
	- `sp_search_indicators`: Searches indicators by name/code/sector/category.
*Economic Data Management*
	- `sp_get_economic_data`: Retrieves economic data with filters.
	- `sp_insert_economic_data`: Inserts new economic data.
	- `sp_update_economic_data`: Updates economic data.
	- `sp_delete_economic_data`: Deletes economic data.
*Approval Workflow*
	- `sp_create_change_request`: Submits a request to change existing data.
	- `sp_create_new_data_request`: Submits a request to add new data.
	- `sp_get_pending_requests`: Lists all pending approval requests.
	- `sp_get_all_requests`: Lists all requests with filters.
	- `sp_approve_change_request`: Approves a data change request.
	- `sp_approve_new_data_request`: Approves a new data request.
	- `sp_reject_request`: Rejects a data change or new data request.
*Reporting & Analytics*
	- `sp_get_sector_summary`: Summarizes sector data.
	- `sp_get_key_statistics`: Retrieves key statistics for overview.
	- `sp_get_trend_data`: Gets trend data for indicators.
*Audit & Activity Logging*
	- `sp_get_activity_log`: Retrieves the audit log.
	- `sp_log_activity`: Logs user activity.
	- `sp_log_login`: Logs user login attempts.
*Fiscal Year & Dashboard*
	- `sp_get_fiscal_years`: Lists fiscal years.
	- `sp_get_year_range`: Gets the range of years with data.
	- `sp_get_gdp_trend_data`: Gets GDP trend data for dashboard.
	- `sp_get_sector_distribution`: Gets sector distribution for dashboard.
	- `sp_get_dashboard_stats`: Gets dashboard statistics.
	- `sp_get_recent_indicators`: Gets recent indicators for dashboard.
*Other Procedures (from `sql/` folder)*
	- `sp_hard_delete_user`: Permanently deletes a user.
	- `sp_log_logout`, `sp_log_user_login`, `sp_log_user_logout`, `sp_log_user_register`: Additional login/logout and registration logging.
	- Procedures for restoring and fixing audit logs and activity logs.

**Triggers:** (see `database/04_triggers.sql`, `sql/complete_triggers.sql`, `sql/`)
*Economic Data Triggers*
	- `trg_economic_data_after_insert`: Audits inserts into economic_data.
	- `trg_economic_data_after_update`: Audits updates to economic_data.
	- `trg_economic_data_after_delete`: Audits deletions from economic_data.
	- `trg_economic_data_before_insert`: Validates and calculates growth before insert.
	- `trg_economic_data_before_update`: Validates and recalculates growth before update.
	- `trg_economic_data_update_next`: Updates next year's previous value after update.
*Indicator, Sector, User Triggers*
	- `trg_indicators_after_insert`, `trg_indicators_after_update`: Audits changes to indicators.
	- `trg_sectors_after_insert`, `trg_sectors_after_update`: Audits changes to sectors.
	- `trg_users_after_insert`, `trg_users_after_update`: Audits changes to users.
*Validation & Integrity*
	- `trg_sector_before_delete`: Prevents deletion of sectors with indicators.
	- `trg_indicator_before_delete`: Prevents deletion of indicators with data.
	- `trg_user_before_delete`: Prevents deletion of active users.
*Approval Workflow*
	- `trg_change_request_approved`: Audits approval of data change requests.
	- `trg_new_request_approved`: Audits approval of new data requests.
*Other Audit Triggers (from `sql/complete_triggers.sql`)*
	- `trg_data_sources_after_insert`, `trg_data_sources_after_update`, `trg_data_sources_before_delete`: Audits changes to data_sources.
	- `trg_categories_after_insert`, `trg_categories_after_update`, `trg_categories_before_delete`: Audits changes to indicator_categories.
	- `trg_units_after_insert`, `trg_units_after_update`, `trg_units_before_delete`: Audits changes to units.
	- `trg_fiscal_years_after_insert`, `trg_fiscal_years_after_update`, `trg_fiscal_years_before_delete`: Audits changes to fiscal_years.
	- `trg_user_roles_after_insert`, `trg_user_roles_after_update`, `trg_user_roles_before_delete`: Audits changes to user_roles.
	- `trg_data_update_requests_after_insert`, `trg_data_update_requests_after_update`: Audits changes to data_update_requests.
*Other Triggers (from `sql/` folder)*
	- Additional triggers for restoring, fixing, and testing audit and delete logic.

**Functions:** (see `database/03_views_functions.sql`)
	- `fn_format_number`: Formats numbers with suffixes (K, M, B, T).
	- `fn_calculate_growth_rate`: Calculates growth rate between two values.
	- `fn_get_latest_value`: Gets the latest value for an indicator.
	- `fn_get_latest_data_year`: Gets the latest year with data.
	- `fn_get_previous_year_value`: Gets previous year's value for an indicator.
	- `fn_check_permission`: Checks user permissions for actions.
	- `fn_get_user_role`: Gets the role name for a user.
	- `fn_get_pending_count`: Gets the count of pending requests.
	- `fn_get_fy_id`: Gets fiscal year ID by calendar year.
	- `fn_get_indicator_id`: Gets indicator ID by code.
	- `fn_format_currency`: Formats a value as currency.
	- `fn_calculate_cagr`: Calculates compound annual growth rate.
	- `fn_get_sector_color`: Gets the color code for a sector.

**Views:** (see `database/03_views_functions.sql`)
	- `v_indicator_data`: Complete indicator data with all joins.
	- `v_sector_overview`: Sector overview with statistics.
	- `v_latest_data`: Latest economic data for each indicator.
	- `v_gdp_indicators`: GDP and growth indicators.
	- `v_trade_indicators`: Trade indicators.
	- `v_fiscal_indicators`: Fiscal indicators.
	- `v_inflation_indicators`: Inflation indicators.
	- `v_monetary_indicators`: Monetary indicators.
	- `v_social_indicators`: Social indicators.
	- `v_user_details`: User details with role info.
	- `v_pending_approvals`: Pending approvals summary.
	- `v_approval_history`: Approval history.
	- `v_dashboard_stats`: Dashboard statistics.
	- `v_yoy_growth`: Year-over-year growth analysis.

## Output (Screenshots with Details)
(Insert screenshots of login, dashboard, data entry, approval, and analytics pages. Describe each screenshot and its functionality.)

## Future Work
- Integration with external data sources
- Advanced predictive analytics
- Mobile application support
- Enhanced visualization options

## Conclusion
Pakistan Economic Analytics provides a modern, secure, and efficient platform for economic data management. By leveraging advanced DBMS concepts, it ensures data integrity, auditability, and user collaboration, setting a new standard for economic analytics platforms.

## References
[1] IEEE Citation for MySQL Documentation
[2] IEEE Citation for Django Documentation
[3] IEEE Citation for Chart.js Documentation
[4] IEEE Citation for Bootstrap Documentation
[5] IEEE Citation for official economic data sources

---

*Note: For the ER diagram and screenshots, please insert the relevant images in the final PDF.*
