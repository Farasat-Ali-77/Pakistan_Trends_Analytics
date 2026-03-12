-- Add dashboard stored procedures
USE pe_database;

DROP PROCEDURE IF EXISTS sp_get_gdp_trend_data;
DROP PROCEDURE IF EXISTS sp_get_sector_distribution;
DROP PROCEDURE IF EXISTS sp_get_dashboard_stats;
DROP PROCEDURE IF EXISTS sp_get_recent_indicators;

DELIMITER //

CREATE PROCEDURE sp_get_gdp_trend_data(
    IN p_start_year INT,
    IN p_end_year INT
)
BEGIN
    SELECT 
        fy.calendar_year,
        fy.fiscal_year,
        ed.data_value,
        ed.growth_rate
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    WHERE i.indicator_code = 'GDP_GROWTH'
        AND (p_start_year IS NULL OR fy.calendar_year >= p_start_year)
        AND (p_end_year IS NULL OR fy.calendar_year <= p_end_year)
    ORDER BY fy.calendar_year ASC;
END//

CREATE PROCEDURE sp_get_sector_distribution()
BEGIN
    SELECT 
        s.sector_name,
        s.color_code,
        COUNT(DISTINCT i.indicator_id) as indicator_count,
        COUNT(DISTINCT ed.data_id) as data_count
    FROM sectors s
    LEFT JOIN indicators i ON s.sector_id = i.sector_id AND i.is_active = TRUE
    LEFT JOIN economic_data ed ON i.indicator_id = ed.indicator_id
    WHERE s.is_active = TRUE
    GROUP BY s.sector_id, s.sector_name, s.color_code
    ORDER BY data_count DESC
    LIMIT 10;
END//

CREATE PROCEDURE sp_get_dashboard_stats()
BEGIN
    SELECT 
        (SELECT COUNT(*) FROM sectors WHERE is_active = TRUE) as sector_count,
        (SELECT COUNT(*) FROM indicators WHERE is_active = TRUE) as indicator_count,
        (SELECT COUNT(*) FROM economic_data) as data_count,
        (SELECT MAX(calendar_year) - MIN(calendar_year) + 1 
         FROM fiscal_years fy 
         INNER JOIN economic_data ed ON fy.fy_id = ed.fy_id) as year_span;
END//

CREATE PROCEDURE sp_get_recent_indicators(IN p_limit INT)
BEGIN
    DECLARE v_limit INT DEFAULT 5;
    IF p_limit IS NOT NULL THEN
        SET v_limit = p_limit;
    END IF;
    
    SELECT 
        i.indicator_id,
        i.indicator_name,
        i.indicator_code,
        s.sector_name,
        u.unit_symbol as unit,
        (SELECT ed.data_value 
         FROM economic_data ed 
         JOIN fiscal_years fy ON ed.fy_id = fy.fy_id 
         WHERE ed.indicator_id = i.indicator_id 
         ORDER BY fy.calendar_year DESC LIMIT 1) as latest_value,
        (SELECT ed.growth_rate 
         FROM economic_data ed 
         JOIN fiscal_years fy ON ed.fy_id = fy.fy_id 
         WHERE ed.indicator_id = i.indicator_id 
         ORDER BY fy.calendar_year DESC LIMIT 1) as growth_rate
    FROM indicators i
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN units u ON i.unit_id = u.unit_id
    WHERE i.is_active = TRUE
    ORDER BY i.created_at DESC
    LIMIT v_limit;
END//

DELIMITER ;

SELECT 'Dashboard procedures created successfully!' AS Status;
