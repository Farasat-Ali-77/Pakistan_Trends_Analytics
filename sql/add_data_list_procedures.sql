
USE pe_database;

DROP PROCEDURE IF EXISTS sp_get_economic_data_list;

DELIMITER //

CREATE PROCEDURE sp_get_economic_data_list(
    IN p_indicator_id INT,
    IN p_sector_id INT,
    IN p_year_from INT,
    IN p_year_to INT,
    IN p_limit INT
)
BEGIN
    -- Set default limit if not provided
    SET p_limit = IFNULL(p_limit, 100);
    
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
        ed.growth_rate,
        ed.is_estimated,
        ed.is_revised,
        COALESCE(ds.source_name, '-') AS source_name,
        ed.created_at
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    LEFT JOIN units u ON i.unit_id = u.unit_id
    LEFT JOIN data_sources ds ON ed.source_id = ds.source_id
    WHERE i.is_active = TRUE
        AND (p_indicator_id IS NULL OR i.indicator_id = p_indicator_id)
        AND (p_sector_id IS NULL OR s.sector_id = p_sector_id)
        AND (p_year_from IS NULL OR fy.calendar_year >= p_year_from)
        AND (p_year_to IS NULL OR fy.calendar_year <= p_year_to)
    ORDER BY fy.calendar_year DESC, s.sector_name, i.indicator_name
    LIMIT p_limit;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE TO GET LIST OF YEARS FOR DROPDOWN
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_year_list;

DELIMITER //

CREATE PROCEDURE sp_get_year_list()
BEGIN
    SELECT DISTINCT 
        fy.calendar_year AS year,
        fy.fiscal_year AS fiscal_year_label
    FROM fiscal_years fy
    ORDER BY fy.calendar_year DESC;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE TO GET STATISTICS FOR DATA LIST PAGE
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_data_list_stats;

DELIMITER //

CREATE PROCEDURE sp_get_data_list_stats()
BEGIN
    SELECT 
        (SELECT COUNT(*) FROM economic_data) AS total_count,
        (SELECT COUNT(*) FROM indicators WHERE is_active = TRUE) AS indicator_count,
        (SELECT COUNT(*) FROM sectors WHERE is_active = TRUE) AS sector_count;
END //

DELIMITER ;

-- ==============================================================================
-- Verify procedures created
-- ==============================================================================

SELECT 'Economic Data List Procedures Created Successfully!' AS Status;

SHOW PROCEDURE STATUS WHERE Db = 'pe_database' AND Name IN ('sp_get_economic_data_list', 'sp_get_year_list', 'sp_get_data_list_stats');
