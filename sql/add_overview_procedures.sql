
USE pe_database;

-- ==============================================================================
-- PROCEDURE: Get Overview Page Data with Filters
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_overview_data;

DELIMITER //

CREATE PROCEDURE sp_get_overview_data(
    IN p_sector_id INT,
    IN p_indicator_id INT,
    IN p_year_from INT,
    IN p_year_to INT,
    IN p_limit INT
)
BEGIN
    SET p_limit = IFNULL(p_limit, 50);
    
    SELECT 
        ed.data_id,
        i.indicator_id,
        i.indicator_name,
        i.indicator_code,
        s.sector_id,
        s.sector_name,
        s.sector_code,
        fy.fiscal_year AS year,
        fy.calendar_year,
        ed.data_value AS value,
        COALESCE(u.unit_symbol, u.unit_name, '') AS unit,
        ed.growth_rate AS `change`,
        ed.is_estimated,
        s.color_code
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    LEFT JOIN units u ON i.unit_id = u.unit_id
    WHERE i.is_active = TRUE
        AND (p_sector_id IS NULL OR s.sector_id = p_sector_id)
        AND (p_indicator_id IS NULL OR i.indicator_id = p_indicator_id)
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
    ORDER BY fy.calendar_year DESC, s.display_order, i.display_order
    LIMIT p_limit;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Get Key Metrics for Overview Dashboard
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_overview_metrics;

DELIMITER //

CREATE PROCEDURE sp_get_overview_metrics()
BEGIN
    DECLARE v_latest_year INT;
    
    -- Get latest year with data
    SELECT MAX(fy.calendar_year) INTO v_latest_year
    FROM economic_data ed
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id;
    
    SELECT 
        (SELECT CONCAT(FORMAT(ed.data_value, 1), '%')
         FROM economic_data ed
         JOIN indicators i ON ed.indicator_id = i.indicator_id
         JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
         WHERE i.indicator_code = 'GDP_GROWTH' AND fy.calendar_year = v_latest_year
         LIMIT 1) AS latest_gdp,
         
        (SELECT CONCAT(FORMAT(ed.data_value, 1), '%')
         FROM economic_data ed
         JOIN indicators i ON ed.indicator_id = i.indicator_id
         JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
         WHERE i.indicator_code = 'CPI_INFLATION' AND fy.calendar_year = v_latest_year
         LIMIT 1) AS inflation,
         
        (SELECT CONCAT('$', FORMAT(ed.data_value, 1), 'B')
         FROM economic_data ed
         JOIN indicators i ON ed.indicator_id = i.indicator_id
         JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
         WHERE i.indicator_code = 'FOREX_RESERVES' AND fy.calendar_year = v_latest_year
         LIMIT 1) AS forex,
         
        (SELECT CONCAT('$', FORMAT(ed.data_value, 1), 'B')
         FROM economic_data ed
         JOIN indicators i ON ed.indicator_id = i.indicator_id
         JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
         WHERE i.indicator_code = 'TRADE_BALANCE' AND fy.calendar_year = v_latest_year
         LIMIT 1) AS trade,
         
        v_latest_year AS data_year;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Get Chart Data for Overview (GDP Trend)
-- ==============================================================================


DROP PROCEDURE IF EXISTS sp_get_overview_data;

DELIMITER //

CREATE PROCEDURE sp_get_overview_data(
    IN p_sector_id INT,
    IN p_indicator_id INT,
    IN p_year_from INT,
    IN p_year_to INT,
    IN p_limit INT,
    IN p_value_above DECIMAL(20,4)
)
BEGIN
    SET p_limit = IFNULL(p_limit, 50);
    
    SELECT 
        ed.data_id,
        i.indicator_id,
        i.indicator_name,
        i.indicator_code,
        s.sector_id,
        s.sector_name,
        s.sector_code,
        fy.fiscal_year AS year,
        fy.calendar_year,
        ed.data_value AS value,
        COALESCE(u.unit_symbol, u.unit_name, '') AS unit,
        ed.growth_rate AS `change`,
        ed.is_estimated,
        s.color_code
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    LEFT JOIN units u ON i.unit_id = u.unit_id
    WHERE i.is_active = TRUE
        AND (p_sector_id IS NULL OR s.sector_id = p_sector_id)
        AND (p_indicator_id IS NULL OR i.indicator_id = p_indicator_id)
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
        AND (p_value_above IS NULL OR ed.data_value > p_value_above)
    ORDER BY fy.calendar_year DESC, s.display_order, i.display_order
    LIMIT p_limit;
END //
    IF p_year IS NULL THEN
        SELECT MAX(fy.calendar_year) INTO v_year
        FROM economic_data ed
        JOIN fiscal_years fy ON ed.fy_id = fy.fy_id;
    ELSE
        SET v_year = p_year;
    END IF;
    
    -- Get GDP share indicators for main sectors
    SELECT 
        CASE 
            WHEN i.indicator_code = 'AGRI_GDP_SHARE' THEN 'Agriculture'
            WHEN i.indicator_code = 'MANUF_GDP_SHARE' THEN 'Manufacturing'
            WHEN i.indicator_code = 'IND_GDP_SH' THEN 'Industry'
            WHEN i.indicator_code = 'SERV_GDP_SHARE' THEN 'Services'
            ELSE s.sector_name
        END AS sector_name,
        CASE 
            WHEN i.indicator_code = 'AGRI_GDP_SHARE' THEN '#8BC34A'
            WHEN i.indicator_code = 'MANUF_GDP_SHARE' THEN '#FF9800'
            WHEN i.indicator_code = 'IND_GDP_SH' THEN '#3B82F6'
            WHEN i.indicator_code = 'SERV_GDP_SHARE' THEN '#01796F'
            ELSE COALESCE(s.color_code, '#EC4899')
        END AS color_code,
        ROUND(ed.data_value, 1) AS contribution
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    WHERE i.indicator_code IN ('AGRI_GDP_SHARE', 'MANUF_GDP_SHARE', 'IND_GDP_SH', 'SERV_GDP_SHARE')
        AND fy.calendar_year = v_year
    ORDER BY ed.data_value DESC;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Get Trade Chart Data (Imports vs Exports)
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_trade_chart_data;

DELIMITER //

CREATE PROCEDURE sp_get_trade_chart_data(
    IN p_year_from INT,
    IN p_year_to INT
)
BEGIN
    SELECT 
        fy.calendar_year AS year,
        fy.fiscal_year AS year_label,
        MAX(CASE WHEN i.indicator_code = 'EXPORTS' THEN ed.data_value END) AS exports,
        MAX(CASE WHEN i.indicator_code = 'IMPORTS' THEN ed.data_value END) AS imports
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    WHERE i.indicator_code IN ('EXPORTS', 'IMPORTS')
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
    GROUP BY fy.calendar_year, fy.fiscal_year
    ORDER BY fy.calendar_year ASC;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Get Budget Chart Data (Revenue vs Expenditure)
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_budget_chart_data;

DELIMITER //

CREATE PROCEDURE sp_get_budget_chart_data(
    IN p_year_from INT,
    IN p_year_to INT
)
BEGIN
    SELECT 
        fy.calendar_year AS year,
        fy.fiscal_year AS year_label,
        MAX(CASE WHEN i.indicator_code = 'TOTAL_REV' THEN ed.data_value END) AS revenue,
        MAX(CASE WHEN i.indicator_code = 'TOTAL_EXP' THEN ed.data_value END) AS expenditure
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    WHERE i.indicator_code IN ('TOTAL_REV', 'TOTAL_EXP')
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
    GROUP BY fy.calendar_year, fy.fiscal_year
    ORDER BY fy.calendar_year ASC;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Get Sectors for Filter Dropdown
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_sectors_for_filter;

DELIMITER //

CREATE PROCEDURE sp_get_sectors_for_filter()
BEGIN
    SELECT 
        s.sector_id,
        s.sector_name AS name,
        s.sector_code,
        s.color_code,
        COUNT(DISTINCT i.indicator_id) AS indicator_count
    FROM sectors s
    LEFT JOIN indicators i ON s.sector_id = i.sector_id AND i.is_active = TRUE
    WHERE s.is_active = TRUE
    GROUP BY s.sector_id, s.sector_name, s.sector_code, s.color_code
    HAVING indicator_count > 0
    ORDER BY s.display_order, s.sector_name;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Get Indicators for Filter Dropdown (optionally by sector)
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_indicators_for_filter;

DELIMITER //

CREATE PROCEDURE sp_get_indicators_for_filter(
    IN p_sector_id INT
)
BEGIN
    SELECT 
        i.indicator_id,
        i.indicator_name AS name,
        i.indicator_code,
        s.sector_name,
        s.sector_id
    FROM indicators i
    JOIN sectors s ON i.sector_id = s.sector_id
    WHERE i.is_active = TRUE
        AND s.is_active = TRUE
        AND (p_sector_id IS NULL OR s.sector_id = p_sector_id)
    ORDER BY s.display_order, i.display_order, i.indicator_name;
END //

DELIMITER ;

-- ==============================================================================
-- Verify procedures created
-- ==============================================================================

SELECT 'Overview Procedures Created Successfully!' AS Status;

SHOW PROCEDURE STATUS WHERE Db = 'pe_database' AND Name LIKE 'sp_get_overview%' OR Name LIKE 'sp_get_sector%' OR Name LIKE 'sp_get_indicator%' OR Name LIKE 'sp_get_trade_chart%' OR Name LIKE 'sp_get_budget_chart%';
