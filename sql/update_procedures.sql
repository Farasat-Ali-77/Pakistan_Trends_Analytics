-- Update sp_search_indicators to include unit_of_measurement and data_count
DELIMITER //

DROP PROCEDURE IF EXISTS sp_search_indicators//

CREATE PROCEDURE sp_search_indicators(
    IN p_search_term VARCHAR(100),
    IN p_sector_id INT,
    IN p_category_id INT
)
BEGIN
    SELECT 
        i.*,
        s.sector_name,
        c.category_name,
        u.unit_symbol,
        u.unit_name,
        CONCAT(u.unit_name, ' (', u.unit_symbol, ')') AS unit_of_measurement,
        (SELECT COUNT(*) FROM economic_data ed WHERE ed.indicator_id = i.indicator_id) AS data_count
    FROM indicators i
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN indicator_categories c ON i.category_id = c.category_id
    JOIN units u ON i.unit_id = u.unit_id
    WHERE i.is_active = TRUE
        AND (p_search_term IS NULL OR 
             i.indicator_name LIKE CONCAT('%', p_search_term, '%') OR
             i.indicator_code LIKE CONCAT('%', p_search_term, '%'))
        AND (p_sector_id IS NULL OR i.sector_id = p_sector_id)
        AND (p_category_id IS NULL OR i.category_id = p_category_id)
    ORDER BY s.display_order, i.display_order;
END//

-- Update sp_get_indicators_by_sector to include unit_of_measurement and data_count
DROP PROCEDURE IF EXISTS sp_get_indicators_by_sector//

CREATE PROCEDURE sp_get_indicators_by_sector(
    IN p_sector_id INT,
    IN p_active_only BOOLEAN
)
BEGIN
    SELECT 
        i.*,
        s.sector_name,
        c.category_name,
        u.unit_symbol,
        u.unit_name,
        CONCAT(u.unit_name, ' (', u.unit_symbol, ')') AS unit_of_measurement,
        ds.source_abbreviation,
        (SELECT COUNT(*) FROM economic_data ed WHERE ed.indicator_id = i.indicator_id) AS data_count
    FROM indicators i
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN indicator_categories c ON i.category_id = c.category_id
    JOIN units u ON i.unit_id = u.unit_id
    LEFT JOIN data_sources ds ON i.source_id = ds.source_id
    WHERE (p_sector_id IS NULL OR i.sector_id = p_sector_id)
        AND (p_active_only = FALSE OR i.is_active = TRUE)
    ORDER BY s.display_order, i.display_order;
END//

-- Update sp_get_indicator_by_id to include unit_of_measurement and data_count
DROP PROCEDURE IF EXISTS sp_get_indicator_by_id//

CREATE PROCEDURE sp_get_indicator_by_id(
    IN p_indicator_id INT
)
BEGIN
    SELECT 
        i.*,
        s.sector_name,
        c.category_name,
        u.unit_symbol,
        u.unit_name,
        CONCAT(u.unit_name, ' (', u.unit_symbol, ')') AS unit_of_measurement,
        ds.source_name,
        ds.source_abbreviation,
        (SELECT COUNT(*) FROM economic_data ed WHERE ed.indicator_id = i.indicator_id) AS data_count
    FROM indicators i
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN indicator_categories c ON i.category_id = c.category_id
    JOIN units u ON i.unit_id = u.unit_id
    LEFT JOIN data_sources ds ON i.source_id = ds.source_id
    WHERE i.indicator_id = p_indicator_id;
END//

DELIMITER ;
