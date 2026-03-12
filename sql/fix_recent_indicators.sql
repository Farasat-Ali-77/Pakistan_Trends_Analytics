-- Fix recent indicators procedure to show indicators with actual data
USE pe_database;

DROP PROCEDURE IF EXISTS sp_get_recent_indicators;

DELIMITER //

CREATE PROCEDURE sp_get_recent_indicators(IN p_limit INT)
BEGIN
    DECLARE v_limit INT DEFAULT 5;
    IF p_limit IS NOT NULL THEN
        SET v_limit = p_limit;
    END IF;
    
    -- Get indicators that have economic data, with their latest values
    SELECT 
        i.indicator_id,
        i.indicator_name,
        i.indicator_code,
        s.sector_name,
        u.unit_symbol as unit,
        ed.data_value as latest_value,
        ed.growth_rate as growth_rate,
        fy.calendar_year as latest_year
    FROM indicators i
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN units u ON i.unit_id = u.unit_id
    JOIN economic_data ed ON i.indicator_id = ed.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    WHERE i.is_active = TRUE
        AND ed.data_value IS NOT NULL
        AND fy.calendar_year = (
            SELECT MAX(fy2.calendar_year) 
            FROM economic_data ed2
            JOIN fiscal_years fy2 ON ed2.fy_id = fy2.fy_id
            WHERE ed2.indicator_id = i.indicator_id
                AND ed2.data_value IS NOT NULL
        )
    ORDER BY fy.calendar_year DESC, i.display_order
    LIMIT v_limit;
END//

DELIMITER ;

SELECT 'Fixed sp_get_recent_indicators!' AS Status;
