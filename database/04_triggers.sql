
USE pe_database;

DELIMITER //

-- ============================================================
-- AUDIT TRIGGERS FOR ECONOMIC DATA
-- ============================================================

-- Trigger: After Insert on Economic Data
CREATE TRIGGER trg_economic_data_after_insert
AFTER INSERT ON economic_data
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by)
    VALUES (
        'economic_data',
        NEW.data_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'data_id', NEW.data_id,
            'indicator_id', NEW.indicator_id,
            'fy_id', NEW.fy_id,
            'data_value', NEW.data_value,
            'is_estimated', NEW.is_estimated,
            'created_by', NEW.created_by
        ),
        NEW.created_by
    );
END//

-- Trigger: After Update on Economic Data
CREATE TRIGGER trg_economic_data_after_update
AFTER UPDATE ON economic_data
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by)
    VALUES (
        'economic_data',
        NEW.data_id,
        'UPDATE',
        JSON_OBJECT(
            'data_value', OLD.data_value,
            'previous_value', OLD.previous_value,
            'growth_rate', OLD.growth_rate,
            'is_estimated', OLD.is_estimated,
            'is_revised', OLD.is_revised
        ),
        JSON_OBJECT(
            'data_value', NEW.data_value,
            'previous_value', NEW.previous_value,
            'growth_rate', NEW.growth_rate,
            'is_estimated', NEW.is_estimated,
            'is_revised', NEW.is_revised,
            'revision_note', NEW.revision_note
        ),
        NEW.created_by
    );
END//

-- Trigger: After Delete on Economic Data
CREATE TRIGGER trg_economic_data_after_delete
AFTER DELETE ON economic_data
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by)
    VALUES (
        'economic_data',
        OLD.data_id,
        'DELETE',
        JSON_OBJECT(
            'data_id', OLD.data_id,
            'indicator_id', OLD.indicator_id,
            'fy_id', OLD.fy_id,
            'data_value', OLD.data_value
        ),
        NULL,
        OLD.created_by
    );
END//

-- ============================================================
-- AUDIT TRIGGERS FOR INDICATORS
-- ============================================================

-- Trigger: After Insert on Indicators
CREATE TRIGGER trg_indicators_after_insert
AFTER INSERT ON indicators
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by)
    VALUES (
        'indicators',
        NEW.indicator_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'indicator_id', NEW.indicator_id,
            'indicator_name', NEW.indicator_name,
            'indicator_code', NEW.indicator_code,
            'sector_id', NEW.sector_id,
            'category_id', NEW.category_id,
            'is_active', NEW.is_active
        ),
        NULL
    );
END//

-- Trigger: After Update on Indicators
CREATE TRIGGER trg_indicators_after_update
AFTER UPDATE ON indicators
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by)
    VALUES (
        'indicators',
        NEW.indicator_id,
        'UPDATE',
        JSON_OBJECT(
            'indicator_name', OLD.indicator_name,
            'sector_id', OLD.sector_id,
            'category_id', OLD.category_id,
            'is_active', OLD.is_active
        ),
        JSON_OBJECT(
            'indicator_name', NEW.indicator_name,
            'sector_id', NEW.sector_id,
            'category_id', NEW.category_id,
            'is_active', NEW.is_active
        ),
        NULL
    );
END//

-- ============================================================
-- AUDIT TRIGGERS FOR SECTORS
-- ============================================================

-- Trigger: After Insert on Sectors
CREATE TRIGGER trg_sectors_after_insert
AFTER INSERT ON sectors
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by)
    VALUES (
        'sectors',
        NEW.sector_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'sector_id', NEW.sector_id,
            'sector_name', NEW.sector_name,
            'sector_code', NEW.sector_code,
            'is_active', NEW.is_active
        ),
        NULL
    );
END//

-- Trigger: After Update on Sectors
CREATE TRIGGER trg_sectors_after_update
AFTER UPDATE ON sectors
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by)
    VALUES (
        'sectors',
        NEW.sector_id,
        'UPDATE',
        JSON_OBJECT(
            'sector_name', OLD.sector_name,
            'is_active', OLD.is_active
        ),
        JSON_OBJECT(
            'sector_name', NEW.sector_name,
            'is_active', NEW.is_active
        ),
        NULL
    );
END//

-- ============================================================
-- AUDIT TRIGGERS FOR USERS
-- ============================================================

-- Trigger: After Insert on Users
CREATE TRIGGER trg_users_after_insert
AFTER INSERT ON users
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by)
    VALUES (
        'users',
        NEW.user_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'user_id', NEW.user_id,
            'username', NEW.username,
            'email', NEW.email,
            'role_id', NEW.role_id,
            'is_active', NEW.is_active
        ),
        NULL
    );
END//

-- Trigger: After Update on Users
CREATE TRIGGER trg_users_after_update
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
    -- Only log if significant changes (not just last_login)
    IF OLD.email != NEW.email OR OLD.role_id != NEW.role_id OR OLD.is_active != NEW.is_active THEN
        INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by)
        VALUES (
            'users',
            NEW.user_id,
            'UPDATE',
            JSON_OBJECT(
                'email', OLD.email,
                'role_id', OLD.role_id,
                'is_active', OLD.is_active
            ),
            JSON_OBJECT(
                'email', NEW.email,
                'role_id', NEW.role_id,
                'is_active', NEW.is_active
            ),
            NULL
        );
    END IF;
END//

-- ============================================================
-- VALIDATION TRIGGERS
-- ============================================================

-- Trigger: Before Insert on Economic Data (Validate and Calculate)
CREATE TRIGGER trg_economic_data_before_insert
BEFORE INSERT ON economic_data
FOR EACH ROW
BEGIN
    DECLARE v_prev_value DECIMAL(20, 4);
    DECLARE v_prev_fy_id INT;
    
    -- Get previous fiscal year ID
    SET v_prev_fy_id = NEW.fy_id - 1;
    
    -- Get previous year's value if exists
    SELECT data_value INTO v_prev_value
    FROM economic_data
    WHERE indicator_id = NEW.indicator_id AND fy_id = v_prev_fy_id;
    
    -- Set previous value
    SET NEW.previous_value = v_prev_value;
    
    -- Calculate growth rate if previous value exists
    IF v_prev_value IS NOT NULL AND v_prev_value != 0 THEN
        SET NEW.growth_rate = ((NEW.data_value - v_prev_value) / v_prev_value) * 100;
    ELSE
        SET NEW.growth_rate = NULL;
    END IF;
END//

-- Trigger: Before Update on Economic Data (Recalculate Growth)
CREATE TRIGGER trg_economic_data_before_update
BEFORE UPDATE ON economic_data
FOR EACH ROW
BEGIN
    DECLARE v_prev_value DECIMAL(20, 4);
    DECLARE v_prev_fy_id INT;
    
    -- Only recalculate if data_value changed
    IF OLD.data_value != NEW.data_value THEN
        SET v_prev_fy_id = NEW.fy_id - 1;
        
        SELECT data_value INTO v_prev_value
        FROM economic_data
        WHERE indicator_id = NEW.indicator_id AND fy_id = v_prev_fy_id;
        
        SET NEW.previous_value = v_prev_value;
        
        IF v_prev_value IS NOT NULL AND v_prev_value != 0 THEN
            SET NEW.growth_rate = ((NEW.data_value - v_prev_value) / v_prev_value) * 100;
        ELSE
            SET NEW.growth_rate = NULL;
        END IF;
    END IF;
END//

-- Trigger: After Update on Economic Data (Update Next Year's Previous Value)
CREATE TRIGGER trg_economic_data_update_next
AFTER UPDATE ON economic_data
FOR EACH ROW
BEGIN
    DECLARE v_next_fy_id INT;
    
    -- Only update if data_value changed
    IF OLD.data_value != NEW.data_value THEN
        SET v_next_fy_id = NEW.fy_id + 1;
        
        -- Update next year's previous_value and recalculate growth_rate
        UPDATE economic_data
        SET previous_value = NEW.data_value,
            growth_rate = CASE 
                WHEN NEW.data_value != 0 THEN ((data_value - NEW.data_value) / NEW.data_value) * 100
                ELSE NULL
            END
        WHERE indicator_id = NEW.indicator_id AND fy_id = v_next_fy_id;
    END IF;
END//

-- ============================================================
-- APPROVAL WORKFLOW TRIGGERS
-- ============================================================

-- Trigger: After Update on Data Change Requests (When Approved)
CREATE TRIGGER trg_change_request_approved
AFTER UPDATE ON data_change_requests
FOR EACH ROW
BEGIN
    -- Log when request status changes
    IF OLD.status_id != NEW.status_id THEN
        INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by)
        VALUES (
            'data_change_requests',
            NEW.request_id,
            'UPDATE',
            JSON_OBJECT('status_id', OLD.status_id),
            JSON_OBJECT(
                'status_id', NEW.status_id,
                'reviewed_by', NEW.reviewed_by,
                'review_notes', NEW.review_notes
            ),
            NEW.reviewed_by
        );
    END IF;
END//

-- Trigger: After Update on New Data Requests (When Approved)
CREATE TRIGGER trg_new_request_approved
AFTER UPDATE ON new_data_requests
FOR EACH ROW
BEGIN
    -- Log when request status changes
    IF OLD.status_id != NEW.status_id THEN
        INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by)
        VALUES (
            'new_data_requests',
            NEW.request_id,
            'UPDATE',
            JSON_OBJECT('status_id', OLD.status_id),
            JSON_OBJECT(
                'status_id', NEW.status_id,
                'reviewed_by', NEW.reviewed_by,
                'review_notes', NEW.review_notes
            ),
            NEW.reviewed_by
        );
    END IF;
END//

-- ============================================================
-- DATA INTEGRITY TRIGGERS
-- ============================================================

-- Trigger: Prevent deletion of sectors with indicators
CREATE TRIGGER trg_sector_before_delete
BEFORE DELETE ON sectors
FOR EACH ROW
BEGIN
    DECLARE v_count INT;
    
    SELECT COUNT(*) INTO v_count FROM indicators WHERE sector_id = OLD.sector_id;
    
    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete sector with associated indicators. Deactivate instead.';
    END IF;
END//

-- Trigger: Prevent deletion of indicators with data
CREATE TRIGGER trg_indicator_before_delete
BEFORE DELETE ON indicators
FOR EACH ROW
BEGIN
    DECLARE v_count INT;
    
    SELECT COUNT(*) INTO v_count FROM economic_data WHERE indicator_id = OLD.indicator_id;
    
    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete indicator with associated data. Deactivate instead.';
    END IF;
END//

-- Trigger: Prevent deletion of active users
CREATE TRIGGER trg_user_before_delete
BEFORE DELETE ON users
FOR EACH ROW
BEGIN
    IF OLD.is_active = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete active user. Deactivate first.';
    END IF;
END//

DELIMITER ;

SELECT 'All triggers created successfully!' AS Status;
