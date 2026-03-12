
USE pe_database;

-- ============================================================
-- SECTION 1: DATABASE VIEWS
-- ============================================================

-- View: Complete Indicator Data with all joins
CREATE OR REPLACE VIEW v_indicator_data AS
SELECT 
    ed.data_id,
    ed.indicator_id,
    i.indicator_name,
    i.indicator_code,
    i.indicator_description,
    i.frequency,
    i.is_percentage,
    i.is_currency,
    i.currency_code,
    i.decimal_places,
    s.sector_id,
    s.sector_name,
    s.sector_code,
    s.icon_class,
    s.color_code,
    c.category_id,
    c.category_name,
    c.category_code,
    u.unit_id,
    u.unit_name,
    u.unit_symbol,
    ds.source_id,
    ds.source_name,
    ds.source_abbreviation,
    fy.fy_id,
    fy.fiscal_year,
    fy.calendar_year,
    fy.is_projected,
    ed.data_value,
    ed.previous_value,
    ed.growth_rate,
    ed.is_estimated,
    ed.is_revised,
    ed.revision_note,
    ed.created_at,
    ed.updated_at
FROM economic_data ed
JOIN indicators i ON ed.indicator_id = i.indicator_id
JOIN sectors s ON i.sector_id = s.sector_id
JOIN indicator_categories c ON i.category_id = c.category_id
JOIN units u ON i.unit_id = u.unit_id
LEFT JOIN data_sources ds ON COALESCE(ed.source_id, i.source_id) = ds.source_id
JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
WHERE i.is_active = TRUE AND s.is_active = TRUE;

-- View: Sector Overview with Statistics
CREATE OR REPLACE VIEW v_sector_overview AS
SELECT 
    s.sector_id,
    s.sector_name,
    s.sector_code,
    s.sector_description,
    s.icon_class,
    s.color_code,
    s.display_order,
    s.is_active,
    COUNT(DISTINCT i.indicator_id) AS total_indicators,
    COUNT(DISTINCT CASE WHEN i.is_active = TRUE THEN i.indicator_id END) AS active_indicators,
    COUNT(DISTINCT ed.data_id) AS total_data_points,
    MIN(fy.calendar_year) AS data_from_year,
    MAX(fy.calendar_year) AS data_to_year,
    MAX(ed.created_at) AS last_updated
FROM sectors s
LEFT JOIN indicators i ON s.sector_id = i.sector_id
LEFT JOIN economic_data ed ON i.indicator_id = ed.indicator_id
LEFT JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
GROUP BY s.sector_id, s.sector_name, s.sector_code, s.sector_description, 
         s.icon_class, s.color_code, s.display_order, s.is_active
ORDER BY s.display_order;

-- View: Latest Economic Data (Most Recent Year)
CREATE OR REPLACE VIEW v_latest_data AS
SELECT 
    vid.*
FROM v_indicator_data vid
INNER JOIN (
    SELECT indicator_id, MAX(calendar_year) AS max_year
    FROM v_indicator_data
    GROUP BY indicator_id
) latest ON vid.indicator_id = latest.indicator_id 
    AND vid.calendar_year = latest.max_year;

-- View: GDP and Growth Indicators
CREATE OR REPLACE VIEW v_gdp_indicators AS
SELECT *
FROM v_indicator_data
WHERE indicator_code IN ('GDP_TOTAL', 'GDP_GROWTH', 'GDP_PERCAP', 'AGRI_GROWTH', 
                          'IND_GROWTH', 'SERV_GROWTH', 'INVEST_GDP', 'SAVINGS_GDP')
ORDER BY calendar_year DESC, indicator_code;

-- View: Trade Indicators
CREATE OR REPLACE VIEW v_trade_indicators AS
SELECT *
FROM v_indicator_data
WHERE indicator_code IN ('EXPORTS', 'IMPORTS', 'TRADE_BAL', 'CAB', 'REMIT', 'FDI', 'TOT')
ORDER BY calendar_year DESC, indicator_code;

-- View: Fiscal Indicators
CREATE OR REPLACE VIEW v_fiscal_indicators AS
SELECT *
FROM v_indicator_data
WHERE indicator_code IN ('TOTAL_REV', 'TAX_REV', 'NONTAX_REV', 'TOTAL_EXP', 
                          'CURR_EXP', 'DEV_EXP', 'FISCAL_DEF', 'PRIM_BAL')
ORDER BY calendar_year DESC, indicator_code;

-- View: Inflation Indicators
CREATE OR REPLACE VIEW v_inflation_indicators AS
SELECT *
FROM v_indicator_data
WHERE indicator_code IN ('CPI', 'WPI', 'CPI_INFLATION', 'FOOD_INF', 'NFOOD_INF', 'CORE_INF')
ORDER BY calendar_year DESC, indicator_code;

-- View: Monetary Indicators
CREATE OR REPLACE VIEW v_monetary_indicators AS
SELECT *
FROM v_indicator_data
WHERE indicator_code IN ('M2', 'M2_GROWTH', 'PRIV_CREDIT', 'POLICY_RATE', 'EX_RATE', 'FX_RESERVES')
ORDER BY calendar_year DESC, indicator_code;

-- View: Social Indicators
CREATE OR REPLACE VIEW v_social_indicators AS
SELECT *
FROM v_indicator_data
WHERE sector_code IN ('EDU', 'HEALTH', 'POP', 'SOCIAL')
ORDER BY calendar_year DESC, sector_code, indicator_code;

-- View: User Details with Role
CREATE OR REPLACE VIEW v_user_details AS
SELECT 
    u.user_id,
    u.username,
    u.email,
    u.first_name,
    u.last_name,
    CONCAT(u.first_name, ' ', u.last_name) AS full_name,
    u.role_id,
    r.role_name,
    r.role_description,
    r.can_view,
    r.can_edit,
    r.can_delete,
    r.can_approve,
    u.is_active,
    u.last_login,
    u.created_at,
    u.updated_at
FROM users u
JOIN user_roles r ON u.role_id = r.role_id;

-- View: Pending Approvals Summary
CREATE OR REPLACE VIEW v_pending_approvals AS
SELECT 
    'change' AS request_type,
    dcr.request_id,
    dcr.data_id,
    i.indicator_id,
    i.indicator_name,
    i.indicator_code,
    s.sector_name,
    fy.fiscal_year,
    fy.calendar_year,
    dcr.current_value,
    dcr.proposed_value,
    (dcr.proposed_value - dcr.current_value) AS value_difference,
    CASE 
        WHEN dcr.current_value != 0 THEN 
            ROUND(((dcr.proposed_value - dcr.current_value) / dcr.current_value) * 100, 2)
        ELSE NULL 
    END AS percent_change,
    dcr.change_reason,
    aps.status_name,
    aps.status_color,
    u.username AS requested_by,
    u.email AS requester_email,
    dcr.requested_at,
    TIMESTAMPDIFF(HOUR, dcr.requested_at, NOW()) AS hours_pending
FROM data_change_requests dcr
JOIN indicators i ON dcr.indicator_id = i.indicator_id
JOIN sectors s ON i.sector_id = s.sector_id
JOIN fiscal_years fy ON dcr.fy_id = fy.fy_id
JOIN approval_status aps ON dcr.status_id = aps.status_id
JOIN users u ON dcr.requested_by = u.user_id
WHERE dcr.status_id = 1

UNION ALL

SELECT 
    'new' AS request_type,
    ndr.request_id,
    NULL AS data_id,
    i.indicator_id,
    i.indicator_name,
    i.indicator_code,
    s.sector_name,
    fy.fiscal_year,
    fy.calendar_year,
    NULL AS current_value,
    ndr.proposed_value,
    ndr.proposed_value AS value_difference,
    NULL AS percent_change,
    ndr.request_reason AS change_reason,
    aps.status_name,
    aps.status_color,
    u.username AS requested_by,
    u.email AS requester_email,
    ndr.requested_at,
    TIMESTAMPDIFF(HOUR, ndr.requested_at, NOW()) AS hours_pending
FROM new_data_requests ndr
JOIN indicators i ON ndr.indicator_id = i.indicator_id
JOIN sectors s ON i.sector_id = s.sector_id
JOIN fiscal_years fy ON ndr.fy_id = fy.fy_id
JOIN approval_status aps ON ndr.status_id = aps.status_id
JOIN users u ON ndr.requested_by = u.user_id
WHERE ndr.status_id = 1;

-- View: Approval History
CREATE OR REPLACE VIEW v_approval_history AS
SELECT 
    'change' AS request_type,
    dcr.request_id,
    i.indicator_name,
    fy.fiscal_year,
    dcr.current_value,
    dcr.proposed_value,
    dcr.change_reason,
    aps.status_name,
    aps.status_color,
    u1.username AS requested_by,
    u2.username AS reviewed_by,
    dcr.review_notes,
    dcr.requested_at,
    dcr.reviewed_at
FROM data_change_requests dcr
JOIN indicators i ON dcr.indicator_id = i.indicator_id
JOIN fiscal_years fy ON dcr.fy_id = fy.fy_id
JOIN approval_status aps ON dcr.status_id = aps.status_id
JOIN users u1 ON dcr.requested_by = u1.user_id
LEFT JOIN users u2 ON dcr.reviewed_by = u2.user_id

UNION ALL

SELECT 
    'new' AS request_type,
    ndr.request_id,
    i.indicator_name,
    fy.fiscal_year,
    NULL AS current_value,
    ndr.proposed_value,
    ndr.request_reason AS change_reason,
    aps.status_name,
    aps.status_color,
    u1.username AS requested_by,
    u2.username AS reviewed_by,
    ndr.review_notes,
    ndr.requested_at,
    ndr.reviewed_at
FROM new_data_requests ndr
JOIN indicators i ON ndr.indicator_id = i.indicator_id
JOIN fiscal_years fy ON ndr.fy_id = fy.fy_id
JOIN approval_status aps ON ndr.status_id = aps.status_id
JOIN users u1 ON ndr.requested_by = u1.user_id
LEFT JOIN users u2 ON ndr.reviewed_by = u2.user_id
ORDER BY requested_at DESC;

-- View: Dashboard Statistics
CREATE OR REPLACE VIEW v_dashboard_stats AS
SELECT 
    (SELECT COUNT(*) FROM sectors WHERE is_active = TRUE) AS total_sectors,
    (SELECT COUNT(*) FROM indicators WHERE is_active = TRUE) AS total_indicators,
    (SELECT COUNT(*) FROM economic_data) AS total_data_points,
    (SELECT COUNT(*) FROM users WHERE is_active = TRUE) AS total_users,
    (SELECT COUNT(*) FROM v_pending_approvals) AS pending_approvals,
    (SELECT MIN(calendar_year) FROM fiscal_years fy 
     INNER JOIN economic_data ed ON fy.fy_id = ed.fy_id) AS data_from_year,
    (SELECT MAX(calendar_year) FROM fiscal_years fy 
     INNER JOIN economic_data ed ON fy.fy_id = ed.fy_id) AS data_to_year;

-- View: Year-over-Year Growth Analysis
CREATE OR REPLACE VIEW v_yoy_growth AS
SELECT 
    curr.indicator_id,
    curr.indicator_name,
    curr.indicator_code,
    curr.sector_name,
    curr.calendar_year AS current_year,
    prev.calendar_year AS previous_year,
    curr.data_value AS current_value,
    prev.data_value AS previous_value,
    curr.unit_symbol,
    CASE 
        WHEN prev.data_value IS NOT NULL AND prev.data_value != 0 THEN
            ROUND(((curr.data_value - prev.data_value) / prev.data_value) * 100, 2)
        ELSE NULL
    END AS yoy_growth_percent,
    (curr.data_value - COALESCE(prev.data_value, 0)) AS absolute_change
FROM v_indicator_data curr
LEFT JOIN v_indicator_data prev ON curr.indicator_id = prev.indicator_id 
    AND prev.calendar_year = curr.calendar_year - 1
ORDER BY curr.sector_name, curr.indicator_name, curr.calendar_year DESC;

-- ============================================================
-- SECTION 2: DATABASE FUNCTIONS
-- ============================================================

DELIMITER //

-- Function: Format Number with Suffix (Billion, Million, Thousand)
CREATE FUNCTION fn_format_number(p_value DECIMAL(20, 4), p_decimals INT)
RETURNS VARCHAR(50)
DETERMINISTIC
BEGIN
    DECLARE v_result VARCHAR(50);
    DECLARE v_abs_value DECIMAL(20, 4);
    
    SET v_abs_value = ABS(p_value);
    
    IF v_abs_value >= 1000000000000 THEN
        SET v_result = CONCAT(ROUND(p_value / 1000000000000, p_decimals), ' T');
    ELSEIF v_abs_value >= 1000000000 THEN
        SET v_result = CONCAT(ROUND(p_value / 1000000000, p_decimals), ' B');
    ELSEIF v_abs_value >= 1000000 THEN
        SET v_result = CONCAT(ROUND(p_value / 1000000, p_decimals), ' M');
    ELSEIF v_abs_value >= 1000 THEN
        SET v_result = CONCAT(ROUND(p_value / 1000, p_decimals), ' K');
    ELSE
        SET v_result = CAST(ROUND(p_value, p_decimals) AS CHAR);
    END IF;
    
    RETURN v_result;
END//

-- Function: Calculate Growth Rate
CREATE FUNCTION fn_calculate_growth_rate(p_current DECIMAL(20, 4), p_previous DECIMAL(20, 4))
RETURNS DECIMAL(10, 4)
DETERMINISTIC
BEGIN
    IF p_previous IS NULL OR p_previous = 0 THEN
        RETURN NULL;
    END IF;
    RETURN ((p_current - p_previous) / p_previous) * 100;
END//

-- Function: Get Latest Value for Indicator
CREATE FUNCTION fn_get_latest_value(p_indicator_code VARCHAR(50))
RETURNS DECIMAL(20, 4)
READS SQL DATA
BEGIN
    DECLARE v_value DECIMAL(20, 4);
    
    SELECT ed.data_value INTO v_value
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    WHERE i.indicator_code = p_indicator_code
    ORDER BY fy.calendar_year DESC
    LIMIT 1;
    
    RETURN v_value;
END//

-- Function: Get Latest Year with Data
CREATE FUNCTION fn_get_latest_data_year()
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_year INT;
    
    SELECT MAX(fy.calendar_year) INTO v_year
    FROM fiscal_years fy
    INNER JOIN economic_data ed ON fy.fy_id = ed.fy_id;
    
    RETURN COALESCE(v_year, 2024);
END//

-- Function: Get Previous Year Value
CREATE FUNCTION fn_get_previous_year_value(p_indicator_id INT, p_current_fy_id INT)
RETURNS DECIMAL(20, 4)
READS SQL DATA
BEGIN
    DECLARE v_value DECIMAL(20, 4);
    
    SELECT ed.data_value INTO v_value
    FROM economic_data ed
    WHERE ed.indicator_id = p_indicator_id
        AND ed.fy_id = p_current_fy_id - 1;
    
    RETURN v_value;
END//

-- Function: Check User Permission
CREATE FUNCTION fn_check_permission(p_user_id INT, p_permission VARCHAR(20))
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_result BOOLEAN DEFAULT FALSE;
    
    IF p_permission = 'view' THEN
        SELECT r.can_view INTO v_result
        FROM users u JOIN user_roles r ON u.role_id = r.role_id
        WHERE u.user_id = p_user_id AND u.is_active = TRUE;
    ELSEIF p_permission = 'edit' THEN
        SELECT r.can_edit INTO v_result
        FROM users u JOIN user_roles r ON u.role_id = r.role_id
        WHERE u.user_id = p_user_id AND u.is_active = TRUE;
    ELSEIF p_permission = 'delete' THEN
        SELECT r.can_delete INTO v_result
        FROM users u JOIN user_roles r ON u.role_id = r.role_id
        WHERE u.user_id = p_user_id AND u.is_active = TRUE;
    ELSEIF p_permission = 'approve' THEN
        SELECT r.can_approve INTO v_result
        FROM users u JOIN user_roles r ON u.role_id = r.role_id
        WHERE u.user_id = p_user_id AND u.is_active = TRUE;
    END IF;
    
    RETURN COALESCE(v_result, FALSE);
END//

-- Function: Get User Role Name
CREATE FUNCTION fn_get_user_role(p_user_id INT)
RETURNS VARCHAR(50)
READS SQL DATA
BEGIN
    DECLARE v_role VARCHAR(50);
    
    SELECT r.role_name INTO v_role
    FROM users u JOIN user_roles r ON u.role_id = r.role_id
    WHERE u.user_id = p_user_id;
    
    RETURN v_role;
END//

-- Function: Get Pending Requests Count
CREATE FUNCTION fn_get_pending_count()
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT;
    
    SELECT 
        (SELECT COUNT(*) FROM data_change_requests WHERE status_id = 1) +
        (SELECT COUNT(*) FROM new_data_requests WHERE status_id = 1)
    INTO v_count;
    
    RETURN COALESCE(v_count, 0);
END//

-- Function: Get Fiscal Year ID by Calendar Year
CREATE FUNCTION fn_get_fy_id(p_calendar_year INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_fy_id INT;
    
    SELECT fy_id INTO v_fy_id
    FROM fiscal_years
    WHERE calendar_year = p_calendar_year;
    
    RETURN v_fy_id;
END//

-- Function: Get Indicator ID by Code
CREATE FUNCTION fn_get_indicator_id(p_indicator_code VARCHAR(50))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_indicator_id INT;
    
    SELECT indicator_id INTO v_indicator_id
    FROM indicators
    WHERE indicator_code = p_indicator_code;
    
    RETURN v_indicator_id;
END//

-- Function: Format Currency
CREATE FUNCTION fn_format_currency(p_value DECIMAL(20, 4), p_currency VARCHAR(3))
RETURNS VARCHAR(50)
DETERMINISTIC
BEGIN
    DECLARE v_symbol VARCHAR(5);
    
    SET v_symbol = CASE p_currency
        WHEN 'PKR' THEN 'Rs. '
        WHEN 'USD' THEN '$ '
        WHEN 'EUR' THEN '€ '
        WHEN 'GBP' THEN '£ '
        ELSE ''
    END;
    
    RETURN CONCAT(v_symbol, fn_format_number(p_value, 2));
END//

-- Function: Calculate CAGR (Compound Annual Growth Rate)
CREATE FUNCTION fn_calculate_cagr(p_start_value DECIMAL(20, 4), p_end_value DECIMAL(20, 4), p_years INT)
RETURNS DECIMAL(10, 4)
DETERMINISTIC
BEGIN
    IF p_start_value IS NULL OR p_start_value <= 0 OR p_end_value IS NULL OR p_years <= 0 THEN
        RETURN NULL;
    END IF;
    
    RETURN (POWER(p_end_value / p_start_value, 1.0 / p_years) - 1) * 100;
END//

-- Function: Get Sector Color
CREATE FUNCTION fn_get_sector_color(p_sector_id INT)
RETURNS VARCHAR(7)
READS SQL DATA
BEGIN
    DECLARE v_color VARCHAR(7);
    
    SELECT color_code INTO v_color FROM sectors WHERE sector_id = p_sector_id;
    
    RETURN COALESCE(v_color, '#6c757d');
END//

DELIMITER ;

SELECT 'All views and functions created successfully!' AS Status;
