
USE pe_database;

DELIMITER //

-- Drop existing procedure if it exists
DROP PROCEDURE IF EXISTS sp_get_economic_data_for_editor//

CREATE PROCEDURE sp_get_economic_data_for_editor(
    IN p_indicator_id INT,
    IN p_sector_id INT,
    IN p_start_year INT,
    IN p_end_year INT,
    IN p_limit INT
)
BEGIN
    SET p_limit = COALESCE(p_limit, 50);
    
    SELECT 
        ed.data_id,
        ed.indicator_id,
        i.indicator_name,
        i.indicator_code,
        s.sector_name,
        s.sector_code,
        fy.fiscal_year,
        fy.calendar_year,
        ed.data_value,
        ed.previous_value,
        ed.growth_rate,
        u.unit_symbol,
        u.unit_name AS unit,
        ed.is_estimated,
        ed.is_revised,
        CASE 
            WHEN EXISTS (
                SELECT 1 FROM data_update_requests dur 
                WHERE dur.data_id = ed.data_id 
                AND LOWER(dur.status) = 'pending'
            ) THEN 1 
            ELSE 0 
        END AS has_pending_request
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    LEFT JOIN units u ON i.unit_id = u.unit_id
    WHERE (p_indicator_id IS NULL OR ed.indicator_id = p_indicator_id)
    AND (p_sector_id IS NULL OR s.sector_id = p_sector_id)
    AND (p_start_year IS NULL OR fy.calendar_year >= p_start_year)
    AND (p_end_year IS NULL OR fy.calendar_year <= p_end_year)
    ORDER BY fy.calendar_year DESC, s.sector_name, i.indicator_name
    LIMIT p_limit;
END//

DELIMITER ;

-- Test the procedure
SELECT 'Testing sp_get_economic_data_for_editor...' AS status;
CALL sp_get_economic_data_for_editor(NULL, NULL, NULL, NULL, 5);
