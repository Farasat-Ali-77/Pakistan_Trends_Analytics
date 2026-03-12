
USE pe_database;

DELIMITER //

-- ============================================================
-- DROP EXISTING PROCEDURES
-- ============================================================
DROP PROCEDURE IF EXISTS sp_get_gdp_report//
DROP PROCEDURE IF EXISTS sp_get_trade_report//
DROP PROCEDURE IF EXISTS sp_get_inflation_report//
DROP PROCEDURE IF EXISTS sp_get_sector_report//
DROP PROCEDURE IF EXISTS sp_get_fiscal_report//
DROP PROCEDURE IF EXISTS sp_get_demographics_report//
DROP PROCEDURE IF EXISTS sp_get_custom_report//
DROP PROCEDURE IF EXISTS sp_get_report_year_list//

-- ============================================================
-- GET YEAR LIST FOR REPORT DROPDOWNS
-- ============================================================
CREATE PROCEDURE sp_get_report_year_list()
BEGIN
    SELECT DISTINCT 
        fy.calendar_year AS year,
        fy.fiscal_year AS fiscal_year_label
    FROM fiscal_years fy
    INNER JOIN economic_data ed ON fy.fy_id = ed.fy_id
    ORDER BY fy.calendar_year DESC;
END//

-- ============================================================
-- GDP ANALYSIS REPORT
-- ============================================================
CREATE PROCEDURE sp_get_gdp_report(
    IN p_year_from INT,
    IN p_year_to INT
)
BEGIN
    -- Get GDP related data
    SELECT 
        fy.calendar_year,
        fy.fiscal_year,
        i.indicator_name,
        i.indicator_code,
        ed.data_value,
        ed.growth_rate,
        u.unit_symbol,
        u.unit_name,
        s.sector_name
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    JOIN units u ON i.unit_id = u.unit_id
    JOIN sectors s ON i.sector_id = s.sector_id
    WHERE i.indicator_code IN ('GDP_TOTAL', 'GDP_GROWTH', 'GDP_AGRI', 'GDP_IND', 'GDP_SERV', 'GDP_PER_CAPITA')
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
    ORDER BY fy.calendar_year DESC, i.display_order;
END//

-- ============================================================
-- TRADE ANALYSIS REPORT
-- ============================================================
CREATE PROCEDURE sp_get_trade_report(
    IN p_year_from INT,
    IN p_year_to INT
)
BEGIN
    -- Get trade related data
    SELECT 
        fy.calendar_year,
        fy.fiscal_year,
        i.indicator_name,
        i.indicator_code,
        ed.data_value,
        ed.growth_rate,
        u.unit_symbol,
        u.unit_name,
        s.sector_name
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    JOIN units u ON i.unit_id = u.unit_id
    JOIN sectors s ON i.sector_id = s.sector_id
    WHERE i.indicator_code IN ('EXPORTS', 'IMPORTS', 'TRADE_BAL', 'FDI', 'REMIT', 'FX_RESERVES', 'CAD')
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
    ORDER BY fy.calendar_year DESC, i.display_order;
END//

-- ============================================================
-- INFLATION REPORT
-- ============================================================
CREATE PROCEDURE sp_get_inflation_report(
    IN p_year_from INT,
    IN p_year_to INT
)
BEGIN
    -- Get inflation related data
    SELECT 
        fy.calendar_year,
        fy.fiscal_year,
        i.indicator_name,
        i.indicator_code,
        ed.data_value,
        ed.growth_rate,
        u.unit_symbol,
        u.unit_name,
        s.sector_name
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    JOIN units u ON i.unit_id = u.unit_id
    JOIN sectors s ON i.sector_id = s.sector_id
    WHERE i.indicator_code IN ('CPI_INFLATION', 'FOOD_INF', 'CORE_INF', 'WPI', 'SPI')
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
    ORDER BY fy.calendar_year DESC, i.display_order;
END//

-- ============================================================
-- SECTOR PERFORMANCE REPORT
-- ============================================================
CREATE PROCEDURE sp_get_sector_report(
    IN p_year_from INT,
    IN p_year_to INT
)
BEGIN
    -- Get sector performance data
    SELECT 
        fy.calendar_year,
        fy.fiscal_year,
        s.sector_name,
        s.sector_code,
        i.indicator_name,
        i.indicator_code,
        ed.data_value,
        ed.growth_rate,
        u.unit_symbol,
        u.unit_name
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    JOIN units u ON i.unit_id = u.unit_id
    JOIN sectors s ON i.sector_id = s.sector_id
    WHERE i.indicator_code IN ('GDP_AGRI', 'GDP_IND', 'GDP_SERV', 'AGRI_GROWTH', 'IND_GROWTH', 'SERV_GROWTH', 'LSM_GROWTH')
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
    ORDER BY fy.calendar_year DESC, s.display_order, i.display_order;
END//

-- ============================================================
-- FISCAL POLICY REPORT
-- ============================================================
CREATE PROCEDURE sp_get_fiscal_report(
    IN p_year_from INT,
    IN p_year_to INT
)
BEGIN
    -- Get fiscal policy data
    SELECT 
        fy.calendar_year,
        fy.fiscal_year,
        i.indicator_name,
        i.indicator_code,
        ed.data_value,
        ed.growth_rate,
        u.unit_symbol,
        u.unit_name,
        s.sector_name
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    JOIN units u ON i.unit_id = u.unit_id
    JOIN sectors s ON i.sector_id = s.sector_id
    WHERE i.indicator_code IN ('TAX_REV', 'NON_TAX', 'TOTAL_REV', 'CURR_EXP', 'DEV_EXP', 'BUDGET_DEF', 'FISCAL_DEF', 'PUB_DEBT')
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
    ORDER BY fy.calendar_year DESC, i.display_order;
END//

-- ============================================================
-- DEMOGRAPHICS REPORT
-- ============================================================
CREATE PROCEDURE sp_get_demographics_report(
    IN p_year_from INT,
    IN p_year_to INT
)
BEGIN
    -- Get demographics data
    SELECT 
        fy.calendar_year,
        fy.fiscal_year,
        i.indicator_name,
        i.indicator_code,
        ed.data_value,
        ed.growth_rate,
        u.unit_symbol,
        u.unit_name,
        s.sector_name
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    JOIN units u ON i.unit_id = u.unit_id
    JOIN sectors s ON i.sector_id = s.sector_id
    WHERE i.indicator_code IN ('POP_TOTAL', 'POP_GROWTH', 'LABOR_FORCE', 'UNEMP_RATE', 'LIT_RATE', 'HDI')
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
    ORDER BY fy.calendar_year DESC, i.display_order;
END//

-- ============================================================
-- CUSTOM REPORT (by sector and/or indicator)
-- ============================================================
CREATE PROCEDURE sp_get_custom_report(
    IN p_sector_id INT,
    IN p_indicator_id INT,
    IN p_year_from INT,
    IN p_year_to INT
)
BEGIN
    SELECT 
        fy.calendar_year,
        fy.fiscal_year,
        s.sector_name,
        s.sector_code,
        i.indicator_name,
        i.indicator_code,
        ed.data_value,
        ed.growth_rate,
        u.unit_symbol,
        u.unit_name
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    JOIN units u ON i.unit_id = u.unit_id
    JOIN sectors s ON i.sector_id = s.sector_id
    WHERE (p_sector_id IS NULL OR s.sector_id = p_sector_id)
        AND (p_indicator_id IS NULL OR i.indicator_id = p_indicator_id)
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
    ORDER BY fy.calendar_year DESC, s.display_order, i.display_order;
END//

DELIMITER ;

-- ============================================================
-- VERIFY PROCEDURES CREATED
-- ============================================================
SELECT 'Report Procedures Created Successfully' AS status;

SHOW PROCEDURE STATUS WHERE Db = 'pe_database' AND Name LIKE 'sp_get_%_report%';
