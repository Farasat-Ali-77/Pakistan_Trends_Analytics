
USE pe_database;

DELIMITER //

-- ============================================================
-- USER MANAGEMENT PROCEDURES
-- ============================================================

-- Authenticate User
CREATE PROCEDURE sp_authenticate_user(
    IN p_username VARCHAR(100),
    IN p_password VARCHAR(255),
    OUT p_user_id INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_stored_hash VARCHAR(255);
    DECLARE v_is_active BOOLEAN;
    DECLARE v_role_id INT;
    
    SELECT user_id, password_hash, is_active, role_id 
    INTO p_user_id, v_stored_hash, v_is_active, v_role_id
    FROM users 
    WHERE username = p_username;
    
    IF p_user_id IS NULL THEN
        SET p_result = 'USER_NOT_FOUND';
    ELSEIF v_is_active = FALSE THEN
        SET p_result = 'USER_INACTIVE';
    ELSEIF v_stored_hash = SHA2(p_password, 256) THEN
        UPDATE users SET last_login = CURRENT_TIMESTAMP WHERE user_id = p_user_id;
        SET p_result = 'SUCCESS';
    ELSE
        SET p_result = 'INVALID_PASSWORD';
    END IF;
END//

-- Get User Details
CREATE PROCEDURE sp_get_user_details(IN p_user_id INT)
BEGIN
    SELECT 
        u.user_id,
        u.username,
        u.email,
        u.first_name,
        u.last_name,
        u.role_id,
        r.role_name,
        r.can_view,
        r.can_edit,
        r.can_delete,
        r.can_approve,
        u.is_active,
        u.last_login,
        u.created_at
    FROM users u
    JOIN user_roles r ON u.role_id = r.role_id
    WHERE u.user_id = p_user_id;
END//

-- Get All Users (Admin only)
CREATE PROCEDURE sp_get_all_users()
BEGIN
    SELECT 
        u.user_id,
        u.username,
        u.email,
        u.first_name,
        u.last_name,
        r.role_name,
        u.is_active,
        u.last_login,
        u.created_at
    FROM users u
    JOIN user_roles r ON u.role_id = r.role_id
    ORDER BY u.created_at DESC;
END//

-- Create User
CREATE PROCEDURE sp_create_user(
    IN p_username VARCHAR(100),
    IN p_email VARCHAR(255),
    IN p_password VARCHAR(255),
    IN p_first_name VARCHAR(100),
    IN p_last_name VARCHAR(100),
    IN p_role_id INT,
    OUT p_new_user_id INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_exists FROM users WHERE username = p_username OR email = p_email;
    
    IF v_exists > 0 THEN
        SET p_result = 'USER_EXISTS';
        SET p_new_user_id = NULL;
    ELSE
        INSERT INTO users (username, email, password_hash, first_name, last_name, role_id)
        VALUES (p_username, p_email, SHA2(p_password, 256), p_first_name, p_last_name, p_role_id);
        
        SET p_new_user_id = LAST_INSERT_ID();
        SET p_result = 'SUCCESS';
    END IF;
END//

-- Update User
CREATE PROCEDURE sp_update_user(
    IN p_user_id INT,
    IN p_email VARCHAR(255),
    IN p_first_name VARCHAR(100),
    IN p_last_name VARCHAR(100),
    IN p_role_id INT,
    IN p_is_active BOOLEAN,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_exists FROM users WHERE user_id = p_user_id;
    
    IF v_exists = 0 THEN
        SET p_result = 'USER_NOT_FOUND';
    ELSE
        UPDATE users 
        SET email = p_email,
            first_name = p_first_name,
            last_name = p_last_name,
            role_id = p_role_id,
            is_active = p_is_active
        WHERE user_id = p_user_id;
        
        SET p_result = 'SUCCESS';
    END IF;
END//

-- Change Password
CREATE PROCEDURE sp_change_password(
    IN p_user_id INT,
    IN p_old_password VARCHAR(255),
    IN p_new_password VARCHAR(255),
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_stored_hash VARCHAR(255);
    
    SELECT password_hash INTO v_stored_hash FROM users WHERE user_id = p_user_id;
    
    IF v_stored_hash IS NULL THEN
        SET p_result = 'USER_NOT_FOUND';
    ELSEIF v_stored_hash != SHA2(p_old_password, 256) THEN
        SET p_result = 'INVALID_OLD_PASSWORD';
    ELSE
        UPDATE users SET password_hash = SHA2(p_new_password, 256) WHERE user_id = p_user_id;
        SET p_result = 'SUCCESS';
    END IF;
END//

-- Delete User
CREATE PROCEDURE sp_delete_user(
    IN p_user_id INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_exists FROM users WHERE user_id = p_user_id;
    
    IF v_exists = 0 THEN
        SET p_result = 'USER_NOT_FOUND';
    ELSE
        -- Soft delete - deactivate user
        UPDATE users SET is_active = FALSE WHERE user_id = p_user_id;
        SET p_result = 'SUCCESS';
    END IF;
END//

-- ============================================================
-- SECTOR MANAGEMENT PROCEDURES
-- ============================================================

-- Get All Sectors
CREATE PROCEDURE sp_get_sectors(IN p_active_only BOOLEAN)
BEGIN
    IF p_active_only THEN
        SELECT * FROM sectors WHERE is_active = TRUE ORDER BY display_order;
    ELSE
        SELECT * FROM sectors ORDER BY display_order;
    END IF;
END//

-- Get Sector By ID
CREATE PROCEDURE sp_get_sector_by_id(IN p_sector_id INT)
BEGIN
    SELECT s.*, ps.sector_name as parent_sector_name
    FROM sectors s
    LEFT JOIN sectors ps ON s.parent_sector_id = ps.sector_id
    WHERE s.sector_id = p_sector_id;
END//

-- Create Sector
CREATE PROCEDURE sp_create_sector(
    IN p_sector_name VARCHAR(100),
    IN p_sector_code VARCHAR(20),
    IN p_sector_description TEXT,
    IN p_parent_sector_id INT,
    IN p_display_order INT,
    IN p_icon_class VARCHAR(50),
    IN p_color_code VARCHAR(7),
    OUT p_new_sector_id INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_exists FROM sectors WHERE sector_code = p_sector_code;
    
    IF v_exists > 0 THEN
        SET p_result = 'SECTOR_EXISTS';
        SET p_new_sector_id = NULL;
    ELSE
        INSERT INTO sectors (sector_name, sector_code, sector_description, parent_sector_id, display_order, icon_class, color_code)
        VALUES (p_sector_name, p_sector_code, p_sector_description, p_parent_sector_id, p_display_order, p_icon_class, p_color_code);
        
        SET p_new_sector_id = LAST_INSERT_ID();
        SET p_result = 'SUCCESS';
    END IF;
END//

-- Update Sector
CREATE PROCEDURE sp_update_sector(
    IN p_sector_id INT,
    IN p_sector_name VARCHAR(100),
    IN p_sector_description TEXT,
    IN p_display_order INT,
    IN p_icon_class VARCHAR(50),
    IN p_color_code VARCHAR(7),
    IN p_is_active BOOLEAN,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_exists FROM sectors WHERE sector_id = p_sector_id;
    
    IF v_exists = 0 THEN
        SET p_result = 'SECTOR_NOT_FOUND';
    ELSE
        UPDATE sectors 
        SET sector_name = p_sector_name,
            sector_description = p_sector_description,
            display_order = p_display_order,
            icon_class = p_icon_class,
            color_code = p_color_code,
            is_active = p_is_active
        WHERE sector_id = p_sector_id;
        
        SET p_result = 'SUCCESS';
    END IF;
END//

-- Delete Sector (Soft Delete)
CREATE PROCEDURE sp_delete_sector(
    IN p_sector_id INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_has_data INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_has_data 
    FROM indicators WHERE sector_id = p_sector_id;
    
    IF v_has_data > 0 THEN
        -- Soft delete
        UPDATE sectors SET is_active = FALSE WHERE sector_id = p_sector_id;
        SET p_result = 'SOFT_DELETED';
    ELSE
        DELETE FROM sectors WHERE sector_id = p_sector_id;
        SET p_result = 'SUCCESS';
    END IF;
END//

-- ============================================================
-- INDICATOR MANAGEMENT PROCEDURES
-- ============================================================

-- Get Indicators by Sector
CREATE PROCEDURE sp_get_indicators_by_sector(
    IN p_sector_id INT,
    IN p_active_only BOOLEAN
)
BEGIN
    IF p_sector_id IS NULL THEN
        IF p_active_only THEN
            SELECT i.*, s.sector_name, c.category_name, u.unit_symbol, d.source_abbreviation
            FROM indicators i
            JOIN sectors s ON i.sector_id = s.sector_id
            JOIN indicator_categories c ON i.category_id = c.category_id
            JOIN units u ON i.unit_id = u.unit_id
            LEFT JOIN data_sources d ON i.source_id = d.source_id
            WHERE i.is_active = TRUE
            ORDER BY s.display_order, i.display_order;
        ELSE
            SELECT i.*, s.sector_name, c.category_name, u.unit_symbol, d.source_abbreviation
            FROM indicators i
            JOIN sectors s ON i.sector_id = s.sector_id
            JOIN indicator_categories c ON i.category_id = c.category_id
            JOIN units u ON i.unit_id = u.unit_id
            LEFT JOIN data_sources d ON i.source_id = d.source_id
            ORDER BY s.display_order, i.display_order;
        END IF;
    ELSE
        IF p_active_only THEN
            SELECT i.*, s.sector_name, c.category_name, u.unit_symbol, d.source_abbreviation
            FROM indicators i
            JOIN sectors s ON i.sector_id = s.sector_id
            JOIN indicator_categories c ON i.category_id = c.category_id
            JOIN units u ON i.unit_id = u.unit_id
            LEFT JOIN data_sources d ON i.source_id = d.source_id
            WHERE i.sector_id = p_sector_id AND i.is_active = TRUE
            ORDER BY i.display_order;
        ELSE
            SELECT i.*, s.sector_name, c.category_name, u.unit_symbol, d.source_abbreviation
            FROM indicators i
            JOIN sectors s ON i.sector_id = s.sector_id
            JOIN indicator_categories c ON i.category_id = c.category_id
            JOIN units u ON i.unit_id = u.unit_id
            LEFT JOIN data_sources d ON i.source_id = d.source_id
            WHERE i.sector_id = p_sector_id
            ORDER BY i.display_order;
        END IF;
    END IF;
END//

-- Get Indicator By ID
CREATE PROCEDURE sp_get_indicator_by_id(IN p_indicator_id INT)
BEGIN
    SELECT i.*, s.sector_name, c.category_name, u.unit_name, u.unit_symbol, d.source_name, d.source_abbreviation
    FROM indicators i
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN indicator_categories c ON i.category_id = c.category_id
    JOIN units u ON i.unit_id = u.unit_id
    LEFT JOIN data_sources d ON i.source_id = d.source_id
    WHERE i.indicator_id = p_indicator_id;
END//

-- Search Indicators
CREATE PROCEDURE sp_search_indicators(
    IN p_search_term VARCHAR(100),
    IN p_sector_id INT,
    IN p_category_id INT
)
BEGIN
    SELECT i.*, s.sector_name, c.category_name, u.unit_symbol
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

-- Create Indicator
CREATE PROCEDURE sp_create_indicator(
    IN p_indicator_name VARCHAR(255),
    IN p_indicator_code VARCHAR(50),
    IN p_indicator_description TEXT,
    IN p_sector_id INT,
    IN p_category_id INT,
    IN p_unit_id INT,
    IN p_source_id INT,
    IN p_frequency VARCHAR(20),
    IN p_is_percentage BOOLEAN,
    IN p_is_currency BOOLEAN,
    IN p_currency_code VARCHAR(3),
    IN p_display_order INT,
    OUT p_new_indicator_id INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_exists FROM indicators WHERE indicator_code = p_indicator_code;
    
    IF v_exists > 0 THEN
        SET p_result = 'INDICATOR_EXISTS';
        SET p_new_indicator_id = NULL;
    ELSE
        INSERT INTO indicators (
            indicator_name, indicator_code, indicator_description, sector_id, 
            category_id, unit_id, source_id, frequency, is_percentage, 
            is_currency, currency_code, display_order
        ) VALUES (
            p_indicator_name, p_indicator_code, p_indicator_description, p_sector_id,
            p_category_id, p_unit_id, p_source_id, p_frequency, p_is_percentage,
            p_is_currency, p_currency_code, p_display_order
        );
        
        SET p_new_indicator_id = LAST_INSERT_ID();
        SET p_result = 'SUCCESS';
    END IF;
END//

-- Update Indicator
CREATE PROCEDURE sp_update_indicator(
    IN p_indicator_id INT,
    IN p_indicator_name VARCHAR(255),
    IN p_indicator_description TEXT,
    IN p_sector_id INT,
    IN p_category_id INT,
    IN p_unit_id INT,
    IN p_source_id INT,
    IN p_frequency VARCHAR(20),
    IN p_is_percentage BOOLEAN,
    IN p_is_active BOOLEAN,
    IN p_display_order INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_exists FROM indicators WHERE indicator_id = p_indicator_id;
    
    IF v_exists = 0 THEN
        SET p_result = 'INDICATOR_NOT_FOUND';
    ELSE
        UPDATE indicators 
        SET indicator_name = p_indicator_name,
            indicator_description = p_indicator_description,
            sector_id = p_sector_id,
            category_id = p_category_id,
            unit_id = p_unit_id,
            source_id = p_source_id,
            frequency = p_frequency,
            is_percentage = p_is_percentage,
            is_active = p_is_active,
            display_order = p_display_order
        WHERE indicator_id = p_indicator_id;
        
        SET p_result = 'SUCCESS';
    END IF;
END//

-- Delete Indicator
CREATE PROCEDURE sp_delete_indicator(
    IN p_indicator_id INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_has_data INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_has_data FROM economic_data WHERE indicator_id = p_indicator_id;
    
    IF v_has_data > 0 THEN
        UPDATE indicators SET is_active = FALSE WHERE indicator_id = p_indicator_id;
        SET p_result = 'SOFT_DELETED';
    ELSE
        DELETE FROM indicators WHERE indicator_id = p_indicator_id;
        SET p_result = 'SUCCESS';
    END IF;
END//

-- ============================================================
-- ECONOMIC DATA PROCEDURES
-- ============================================================

-- Get Economic Data with Filters
CREATE PROCEDURE sp_get_economic_data(
    IN p_indicator_id INT,
    IN p_sector_id INT,
    IN p_start_year INT,
    IN p_end_year INT,
    IN p_limit INT
)
BEGIN
    SELECT 
        ed.data_id,
        ed.indicator_id,
        i.indicator_name,
        i.indicator_code,
        s.sector_name,
        s.sector_code,
        c.category_name,
        fy.fiscal_year,
        fy.calendar_year,
        ed.data_value,
        ed.previous_value,
        ed.growth_rate,
        u.unit_symbol,
        i.is_percentage,
        i.decimal_places,
        ed.is_estimated,
        ed.is_revised,
        ds.source_abbreviation,
        ed.created_at
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN indicator_categories c ON i.category_id = c.category_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    JOIN units u ON i.unit_id = u.unit_id
    LEFT JOIN data_sources ds ON ed.source_id = ds.source_id
    WHERE (p_indicator_id IS NULL OR ed.indicator_id = p_indicator_id)
        AND (p_sector_id IS NULL OR i.sector_id = p_sector_id)
        AND (p_start_year IS NULL OR fy.calendar_year >= p_start_year)
        AND (p_end_year IS NULL OR fy.calendar_year <= p_end_year)
    ORDER BY i.display_order, fy.calendar_year DESC
    LIMIT COALESCE(p_limit, 1000);
END//

-- Get Data for Chart (Time Series)
CREATE PROCEDURE sp_get_chart_data(
    IN p_indicator_ids VARCHAR(500),
    IN p_start_year INT,
    IN p_end_year INT
)
BEGIN
    SET @sql = CONCAT('
        SELECT 
            ed.indicator_id,
            i.indicator_name,
            i.indicator_code,
            fy.fiscal_year,
            fy.calendar_year,
            ed.data_value,
            ed.growth_rate,
            u.unit_symbol,
            i.is_percentage,
            i.decimal_places,
            s.color_code
        FROM economic_data ed
        JOIN indicators i ON ed.indicator_id = i.indicator_id
        JOIN sectors s ON i.sector_id = s.sector_id
        JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
        JOIN units u ON i.unit_id = u.unit_id
        WHERE ed.indicator_id IN (', p_indicator_ids, ')
            AND fy.calendar_year >= ', p_start_year, '
            AND fy.calendar_year <= ', p_end_year, '
        ORDER BY fy.calendar_year ASC, ed.indicator_id
    ');
    
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END//

-- Get Latest Data for Dashboard
CREATE PROCEDURE sp_get_dashboard_data(IN p_sector_id INT)
BEGIN
    SELECT 
        ed.data_id,
        ed.indicator_id,
        i.indicator_name,
        i.indicator_code,
        s.sector_name,
        s.sector_code,
        s.icon_class,
        s.color_code,
        fy.fiscal_year,
        fy.calendar_year,
        ed.data_value,
        ed.previous_value,
        ed.growth_rate,
        u.unit_symbol,
        i.is_percentage,
        i.decimal_places,
        ed.is_estimated
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    JOIN units u ON i.unit_id = u.unit_id
    WHERE (p_sector_id IS NULL OR i.sector_id = p_sector_id)
        AND i.is_active = TRUE
        AND fy.calendar_year = (
            SELECT MAX(fy2.calendar_year) 
            FROM economic_data ed2 
            JOIN fiscal_years fy2 ON ed2.fy_id = fy2.fy_id 
            WHERE ed2.indicator_id = ed.indicator_id
        )
    ORDER BY s.display_order, i.display_order;
END//

-- Get Comparison Data (Year over Year)
CREATE PROCEDURE sp_get_comparison_data(
    IN p_indicator_id INT,
    IN p_year1 INT,
    IN p_year2 INT
)
BEGIN
    SELECT 
        i.indicator_name,
        i.indicator_code,
        u.unit_symbol,
        fy1.fiscal_year AS year1_fy,
        ed1.data_value AS year1_value,
        fy2.fiscal_year AS year2_fy,
        ed2.data_value AS year2_value,
        CASE 
            WHEN ed1.data_value != 0 THEN 
                ROUND(((ed2.data_value - ed1.data_value) / ed1.data_value) * 100, 2)
            ELSE NULL 
        END AS change_percent
    FROM indicators i
    JOIN units u ON i.unit_id = u.unit_id
    LEFT JOIN economic_data ed1 ON i.indicator_id = ed1.indicator_id
    LEFT JOIN fiscal_years fy1 ON ed1.fy_id = fy1.fy_id AND fy1.calendar_year = p_year1
    LEFT JOIN economic_data ed2 ON i.indicator_id = ed2.indicator_id
    LEFT JOIN fiscal_years fy2 ON ed2.fy_id = fy2.fy_id AND fy2.calendar_year = p_year2
    WHERE i.indicator_id = p_indicator_id;
END//

-- Insert Economic Data (Admin)
CREATE PROCEDURE sp_insert_economic_data(
    IN p_indicator_id INT,
    IN p_fy_id INT,
    IN p_data_value DECIMAL(20, 4),
    IN p_is_estimated BOOLEAN,
    IN p_source_id INT,
    IN p_created_by INT,
    OUT p_new_data_id BIGINT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_prev_value DECIMAL(20, 4);
    DECLARE v_growth_rate DECIMAL(10, 4);
    DECLARE v_prev_fy_id INT;
    
    -- Check if data already exists
    SELECT COUNT(*) INTO v_exists FROM economic_data 
    WHERE indicator_id = p_indicator_id AND fy_id = p_fy_id;
    
    IF v_exists > 0 THEN
        SET p_result = 'DATA_EXISTS';
        SET p_new_data_id = NULL;
    ELSE
        -- Get previous year's value for growth rate calculation
        SELECT fy_id INTO v_prev_fy_id FROM fiscal_years WHERE fy_id = p_fy_id - 1;
        
        IF v_prev_fy_id IS NOT NULL THEN
            SELECT data_value INTO v_prev_value 
            FROM economic_data 
            WHERE indicator_id = p_indicator_id AND fy_id = v_prev_fy_id;
            
            IF v_prev_value IS NOT NULL AND v_prev_value != 0 THEN
                SET v_growth_rate = ((p_data_value - v_prev_value) / v_prev_value) * 100;
            END IF;
        END IF;
        
        INSERT INTO economic_data (
            indicator_id, fy_id, data_value, previous_value, growth_rate, 
            is_estimated, source_id, created_by
        ) VALUES (
            p_indicator_id, p_fy_id, p_data_value, v_prev_value, v_growth_rate,
            p_is_estimated, p_source_id, p_created_by
        );
        
        SET p_new_data_id = LAST_INSERT_ID();
        SET p_result = 'SUCCESS';
    END IF;
END//

-- Update Economic Data (Admin)
CREATE PROCEDURE sp_update_economic_data(
    IN p_data_id BIGINT,
    IN p_data_value DECIMAL(20, 4),
    IN p_is_estimated BOOLEAN,
    IN p_is_revised BOOLEAN,
    IN p_revision_note VARCHAR(500),
    IN p_updated_by INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_prev_value DECIMAL(20, 4);
    DECLARE v_growth_rate DECIMAL(10, 4);
    DECLARE v_indicator_id INT;
    DECLARE v_fy_id INT;
    DECLARE v_prev_fy_id INT;
    
    SELECT COUNT(*), indicator_id, fy_id INTO v_exists, v_indicator_id, v_fy_id 
    FROM economic_data WHERE data_id = p_data_id
    GROUP BY indicator_id, fy_id;
    
    IF v_exists = 0 THEN
        SET p_result = 'DATA_NOT_FOUND';
    ELSE
        -- Recalculate growth rate
        SELECT fy_id INTO v_prev_fy_id FROM fiscal_years WHERE fy_id = v_fy_id - 1;
        
        IF v_prev_fy_id IS NOT NULL THEN
            SELECT data_value INTO v_prev_value 
            FROM economic_data 
            WHERE indicator_id = v_indicator_id AND fy_id = v_prev_fy_id;
            
            IF v_prev_value IS NOT NULL AND v_prev_value != 0 THEN
                SET v_growth_rate = ((p_data_value - v_prev_value) / v_prev_value) * 100;
            END IF;
        END IF;
        
        UPDATE economic_data 
        SET data_value = p_data_value,
            previous_value = v_prev_value,
            growth_rate = v_growth_rate,
            is_estimated = p_is_estimated,
            is_revised = p_is_revised,
            revision_note = p_revision_note
        WHERE data_id = p_data_id;
        
        SET p_result = 'SUCCESS';
    END IF;
END//

-- Delete Economic Data (Admin)
CREATE PROCEDURE sp_delete_economic_data(
    IN p_data_id BIGINT,
    IN p_deleted_by INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_exists FROM economic_data WHERE data_id = p_data_id;
    
    IF v_exists = 0 THEN
        SET p_result = 'DATA_NOT_FOUND';
    ELSE
        DELETE FROM economic_data WHERE data_id = p_data_id;
        SET p_result = 'SUCCESS';
    END IF;
END//

-- ============================================================
-- APPROVAL WORKFLOW PROCEDURES
-- ============================================================

-- Create Data Change Request (Data Editor)
CREATE PROCEDURE sp_create_change_request(
    IN p_data_id BIGINT,
    IN p_proposed_value DECIMAL(20, 4),
    IN p_change_reason TEXT,
    IN p_requested_by INT,
    OUT p_request_id BIGINT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_indicator_id INT;
    DECLARE v_fy_id INT;
    DECLARE v_current_value DECIMAL(20, 4);
    DECLARE v_pending INT DEFAULT 0;
    
    -- Get current data
    SELECT indicator_id, fy_id, data_value INTO v_indicator_id, v_fy_id, v_current_value
    FROM economic_data WHERE data_id = p_data_id;
    
    IF v_indicator_id IS NULL THEN
        SET p_result = 'DATA_NOT_FOUND';
        SET p_request_id = NULL;
    ELSE
        -- Check if there's already a pending request
        SELECT COUNT(*) INTO v_pending FROM data_change_requests 
        WHERE data_id = p_data_id AND status_id = 1;
        
        IF v_pending > 0 THEN
            SET p_result = 'PENDING_REQUEST_EXISTS';
            SET p_request_id = NULL;
        ELSE
            INSERT INTO data_change_requests (
                data_id, indicator_id, fy_id, current_value, proposed_value, 
                change_reason, requested_by
            ) VALUES (
                p_data_id, v_indicator_id, v_fy_id, v_current_value, p_proposed_value,
                p_change_reason, p_requested_by
            );
            
            SET p_request_id = LAST_INSERT_ID();
            SET p_result = 'SUCCESS';
        END IF;
    END IF;
END//

-- Create New Data Request (Data Editor)
CREATE PROCEDURE sp_create_new_data_request(
    IN p_indicator_id INT,
    IN p_fy_id INT,
    IN p_proposed_value DECIMAL(20, 4),
    IN p_is_estimated BOOLEAN,
    IN p_request_reason TEXT,
    IN p_requested_by INT,
    OUT p_request_id BIGINT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_data_exists INT DEFAULT 0;
    DECLARE v_pending INT DEFAULT 0;
    
    -- Check if data already exists
    SELECT COUNT(*) INTO v_data_exists FROM economic_data 
    WHERE indicator_id = p_indicator_id AND fy_id = p_fy_id;
    
    IF v_data_exists > 0 THEN
        SET p_result = 'DATA_ALREADY_EXISTS';
        SET p_request_id = NULL;
    ELSE
        -- Check for pending requests
        SELECT COUNT(*) INTO v_pending FROM new_data_requests 
        WHERE indicator_id = p_indicator_id AND fy_id = p_fy_id AND status_id = 1;
        
        IF v_pending > 0 THEN
            SET p_result = 'PENDING_REQUEST_EXISTS';
            SET p_request_id = NULL;
        ELSE
            INSERT INTO new_data_requests (
                indicator_id, fy_id, proposed_value, is_estimated, 
                request_reason, requested_by
            ) VALUES (
                p_indicator_id, p_fy_id, p_proposed_value, p_is_estimated,
                p_request_reason, p_requested_by
            );
            
            SET p_request_id = LAST_INSERT_ID();
            SET p_result = 'SUCCESS';
        END IF;
    END IF;
END//

-- Get Pending Requests (Admin)
CREATE PROCEDURE sp_get_pending_requests()
BEGIN
    -- Get data change requests
    SELECT 
        'change' AS request_type,
        dcr.request_id,
        dcr.data_id,
        i.indicator_name,
        fy.fiscal_year,
        dcr.current_value,
        dcr.proposed_value,
        dcr.change_reason,
        aps.status_name,
        u.username AS requested_by,
        dcr.requested_at
    FROM data_change_requests dcr
    JOIN indicators i ON dcr.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON dcr.fy_id = fy.fy_id
    JOIN approval_status aps ON dcr.status_id = aps.status_id
    JOIN users u ON dcr.requested_by = u.user_id
    WHERE dcr.status_id = 1
    
    UNION ALL
    
    -- Get new data requests
    SELECT 
        'new' AS request_type,
        ndr.request_id,
        NULL AS data_id,
        i.indicator_name,
        fy.fiscal_year,
        NULL AS current_value,
        ndr.proposed_value,
        ndr.request_reason AS change_reason,
        aps.status_name,
        u.username AS requested_by,
        ndr.requested_at
    FROM new_data_requests ndr
    JOIN indicators i ON ndr.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ndr.fy_id = fy.fy_id
    JOIN approval_status aps ON ndr.status_id = aps.status_id
    JOIN users u ON ndr.requested_by = u.user_id
    WHERE ndr.status_id = 1
    
    ORDER BY requested_at DESC;
END//

-- Get All Requests with Filters
CREATE PROCEDURE sp_get_all_requests(
    IN p_status_id INT,
    IN p_requested_by INT,
    IN p_limit INT
)
BEGIN
    SELECT 
        'change' AS request_type,
        dcr.request_id,
        dcr.data_id,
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
    WHERE (p_status_id IS NULL OR dcr.status_id = p_status_id)
        AND (p_requested_by IS NULL OR dcr.requested_by = p_requested_by)
    
    UNION ALL
    
    SELECT 
        'new' AS request_type,
        ndr.request_id,
        NULL AS data_id,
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
    WHERE (p_status_id IS NULL OR ndr.status_id = p_status_id)
        AND (p_requested_by IS NULL OR ndr.requested_by = p_requested_by)
    
    ORDER BY requested_at DESC
    LIMIT COALESCE(p_limit, 100);
END//

-- Approve Change Request (Admin)
CREATE PROCEDURE sp_approve_change_request(
    IN p_request_id BIGINT,
    IN p_reviewed_by INT,
    IN p_review_notes TEXT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_data_id BIGINT;
    DECLARE v_proposed_value DECIMAL(20, 4);
    DECLARE v_status_id INT;
    
    SELECT data_id, proposed_value, status_id INTO v_data_id, v_proposed_value, v_status_id
    FROM data_change_requests WHERE request_id = p_request_id;
    
    IF v_data_id IS NULL THEN
        SET p_result = 'REQUEST_NOT_FOUND';
    ELSEIF v_status_id != 1 THEN
        SET p_result = 'REQUEST_ALREADY_PROCESSED';
    ELSE
        -- Update the economic data
        UPDATE economic_data 
        SET data_value = v_proposed_value,
            is_revised = TRUE,
            revision_note = 'Updated via approval workflow'
        WHERE data_id = v_data_id;
        
        -- Update the request status
        UPDATE data_change_requests 
        SET status_id = 2,
            reviewed_by = p_reviewed_by,
            review_notes = p_review_notes,
            reviewed_at = CURRENT_TIMESTAMP
        WHERE request_id = p_request_id;
        
        SET p_result = 'SUCCESS';
    END IF;
END//

-- Approve New Data Request (Admin)
CREATE PROCEDURE sp_approve_new_data_request(
    IN p_request_id BIGINT,
    IN p_reviewed_by INT,
    IN p_review_notes TEXT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_indicator_id INT;
    DECLARE v_fy_id INT;
    DECLARE v_proposed_value DECIMAL(20, 4);
    DECLARE v_is_estimated BOOLEAN;
    DECLARE v_status_id INT;
    DECLARE v_requested_by INT;
    
    SELECT indicator_id, fy_id, proposed_value, is_estimated, status_id, requested_by 
    INTO v_indicator_id, v_fy_id, v_proposed_value, v_is_estimated, v_status_id, v_requested_by
    FROM new_data_requests WHERE request_id = p_request_id;
    
    IF v_indicator_id IS NULL THEN
        SET p_result = 'REQUEST_NOT_FOUND';
    ELSEIF v_status_id != 1 THEN
        SET p_result = 'REQUEST_ALREADY_PROCESSED';
    ELSE
        -- Insert the new economic data
        INSERT INTO economic_data (indicator_id, fy_id, data_value, is_estimated, created_by)
        VALUES (v_indicator_id, v_fy_id, v_proposed_value, v_is_estimated, v_requested_by);
        
        -- Update the request status
        UPDATE new_data_requests 
        SET status_id = 2,
            reviewed_by = p_reviewed_by,
            review_notes = p_review_notes,
            reviewed_at = CURRENT_TIMESTAMP
        WHERE request_id = p_request_id;
        
        SET p_result = 'SUCCESS';
    END IF;
END//

-- Reject Request (Admin)
CREATE PROCEDURE sp_reject_request(
    IN p_request_type VARCHAR(10),
    IN p_request_id BIGINT,
    IN p_reviewed_by INT,
    IN p_review_notes TEXT,
    OUT p_result VARCHAR(50)
)
BEGIN
    IF p_request_type = 'change' THEN
        UPDATE data_change_requests 
        SET status_id = 3,
            reviewed_by = p_reviewed_by,
            review_notes = p_review_notes,
            reviewed_at = CURRENT_TIMESTAMP
        WHERE request_id = p_request_id AND status_id = 1;
        
        IF ROW_COUNT() > 0 THEN
            SET p_result = 'SUCCESS';
        ELSE
            SET p_result = 'REQUEST_NOT_FOUND_OR_PROCESSED';
        END IF;
    ELSEIF p_request_type = 'new' THEN
        UPDATE new_data_requests 
        SET status_id = 3,
            reviewed_by = p_reviewed_by,
            review_notes = p_review_notes,
            reviewed_at = CURRENT_TIMESTAMP
        WHERE request_id = p_request_id AND status_id = 1;
        
        IF ROW_COUNT() > 0 THEN
            SET p_result = 'SUCCESS';
        ELSE
            SET p_result = 'REQUEST_NOT_FOUND_OR_PROCESSED';
        END IF;
    ELSE
        SET p_result = 'INVALID_REQUEST_TYPE';
    END IF;
END//

-- ============================================================
-- REPORTING AND STATISTICS PROCEDURES
-- ============================================================

-- Get Sector Summary
CREATE PROCEDURE sp_get_sector_summary(IN p_sector_id INT)
BEGIN
    SELECT 
        s.sector_id,
        s.sector_name,
        s.sector_code,
        s.icon_class,
        s.color_code,
        COUNT(DISTINCT i.indicator_id) AS indicator_count,
        COUNT(DISTINCT ed.data_id) AS data_points,
        MIN(fy.calendar_year) AS earliest_year,
        MAX(fy.calendar_year) AS latest_year
    FROM sectors s
    LEFT JOIN indicators i ON s.sector_id = i.sector_id
    LEFT JOIN economic_data ed ON i.indicator_id = ed.indicator_id
    LEFT JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    WHERE (p_sector_id IS NULL OR s.sector_id = p_sector_id)
        AND s.is_active = TRUE
    GROUP BY s.sector_id, s.sector_name, s.sector_code, s.icon_class, s.color_code
    ORDER BY s.display_order;
END//

-- Get Key Statistics for Overview
CREATE PROCEDURE sp_get_key_statistics()
BEGIN
    -- Get key indicators for the latest year
    SELECT 
        i.indicator_code,
        i.indicator_name,
        ed.data_value AS current_value,
        ed.previous_value,
        ed.growth_rate,
        u.unit_symbol,
        s.color_code,
        fy.fiscal_year
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    JOIN units u ON i.unit_id = u.unit_id
    WHERE i.indicator_code IN ('GDP_TOTAL', 'GDP_GROWTH', 'CPI_INFLATION', 'EXPORTS', 'IMPORTS', 'FDI', 'REMIT', 'FX_RESERVES')
        AND fy.calendar_year = (
            SELECT MAX(fy2.calendar_year) 
            FROM economic_data ed2 
            JOIN fiscal_years fy2 ON ed2.fy_id = fy2.fy_id
        )
    ORDER BY i.display_order;
END//

-- Get Trend Data for Multiple Years
CREATE PROCEDURE sp_get_trend_data(
    IN p_indicator_code VARCHAR(50),
    IN p_years INT
)
BEGIN
    DECLARE v_max_year INT;
    
    SELECT MAX(calendar_year) INTO v_max_year FROM fiscal_years 
    WHERE fy_id IN (SELECT fy_id FROM economic_data);
    
    SELECT 
        fy.fiscal_year,
        fy.calendar_year,
        ed.data_value,
        ed.growth_rate,
        i.indicator_name,
        u.unit_symbol
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    JOIN units u ON i.unit_id = u.unit_id
    WHERE i.indicator_code = p_indicator_code
        AND fy.calendar_year > (v_max_year - p_years)
    ORDER BY fy.calendar_year ASC;
END//

-- Get Activity Log (Admin)
CREATE PROCEDURE sp_get_activity_log(
    IN p_user_id INT,
    IN p_days INT,
    IN p_limit INT
)
BEGIN
    SELECT 
        al.log_id,
        al.table_name,
        al.record_id,
        al.action_type,
        al.old_values,
        al.new_values,
        u.username,
        al.changed_at,
        al.ip_address
    FROM audit_log al
    LEFT JOIN users u ON al.changed_by = u.user_id
    WHERE (p_user_id IS NULL OR al.changed_by = p_user_id)
        AND al.changed_at >= DATE_SUB(CURRENT_TIMESTAMP, INTERVAL COALESCE(p_days, 30) DAY)
    ORDER BY al.changed_at DESC
    LIMIT COALESCE(p_limit, 100);
END//

-- Log User Activity
CREATE PROCEDURE sp_log_activity(
    IN p_user_id INT,
    IN p_activity_type VARCHAR(100),
    IN p_activity_description TEXT,
    IN p_page_url VARCHAR(500),
    IN p_ip_address VARCHAR(45),
    IN p_user_agent VARCHAR(500)
)
BEGIN
    INSERT INTO user_activity_log (user_id, activity_type, activity_description, page_url, ip_address, user_agent)
    VALUES (p_user_id, p_activity_type, p_activity_description, p_page_url, p_ip_address, p_user_agent);
END//

-- Log Login
CREATE PROCEDURE sp_log_login(
    IN p_user_id INT,
    IN p_ip_address VARCHAR(45),
    IN p_user_agent VARCHAR(500),
    IN p_status VARCHAR(20),
    IN p_failure_reason VARCHAR(255)
)
BEGIN
    INSERT INTO login_history (user_id, ip_address, user_agent, login_status, failure_reason)
    VALUES (p_user_id, p_ip_address, p_user_agent, p_status, p_failure_reason);
END//

-- ============================================================
-- FISCAL YEAR PROCEDURES
-- ============================================================

-- Get Fiscal Years
CREATE PROCEDURE sp_get_fiscal_years(IN p_has_data_only BOOLEAN)
BEGIN
    IF p_has_data_only THEN
        SELECT DISTINCT fy.* 
        FROM fiscal_years fy
        INNER JOIN economic_data ed ON fy.fy_id = ed.fy_id
        ORDER BY fy.calendar_year DESC;
    ELSE
        SELECT * FROM fiscal_years ORDER BY calendar_year DESC;
    END IF;
END//

-- Get Year Range
CREATE PROCEDURE sp_get_year_range()
BEGIN
    SELECT 
        MIN(fy.calendar_year) AS min_year,
        MAX(fy.calendar_year) AS max_year
    FROM fiscal_years fy
    INNER JOIN economic_data ed ON fy.fy_id = ed.fy_id;
END//

-- ============================================================
-- DASHBOARD CHART PROCEDURES
-- ============================================================

-- Get GDP Trend Data for Dashboard Chart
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

-- Get Sector Distribution for Dashboard Chart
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

-- Get Dashboard Statistics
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

-- Get Recent Indicators for Dashboard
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

SELECT 'All stored procedures created successfully!' AS Status;
