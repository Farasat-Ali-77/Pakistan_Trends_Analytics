
USE pe_database;

-- ============================================================
-- 1. UPDATE sp_get_activity_log TO SUPPORT MORE FILTERS
-- ============================================================
DROP PROCEDURE IF EXISTS sp_get_activity_log;

DELIMITER //

CREATE PROCEDURE sp_get_activity_log(
    IN p_user_id INT,
    IN p_action_type VARCHAR(50),
    IN p_date_from DATE,
    IN p_date_to DATE,
    IN p_limit INT
)
BEGIN
    DECLARE v_limit INT DEFAULT 100;
    
    IF p_limit IS NOT NULL AND p_limit > 0 THEN
        SET v_limit = p_limit;
    END IF;
    
    SELECT
        al.log_id,
        al.table_name, 
        al.record_id,
        al.action_type, 
        al.old_values,
        al.new_values,
        IFNULL(u.username, 'System') AS username, 
        al.changed_at,
        al.ip_address 
    FROM audit_log al
    LEFT JOIN users u ON al.changed_by = u.user_id 
    WHERE (p_user_id IS NULL OR al.changed_by = p_user_id)
        AND (p_action_type IS NULL OR p_action_type = '' OR al.action_type = p_action_type)
        AND (p_date_from IS NULL OR DATE(al.changed_at) >= p_date_from)
        AND (p_date_to IS NULL OR DATE(al.changed_at) <= p_date_to)
    ORDER BY al.changed_at DESC 
    LIMIT v_limit;
END//

DELIMITER ;

-- ============================================================
-- 2. ADD LOGIN/LOGOUT ACTION TYPES TO AUDIT_LOG ENUM
-- ============================================================
-- First check current ENUM values and add LOGIN, LOGOUT if needed
ALTER TABLE audit_log 
MODIFY COLUMN action_type ENUM('INSERT','UPDATE','DELETE','APPROVE','REJECT','SUBMIT','CANCEL','LOGIN','LOGOUT','REGISTER') NOT NULL;

-- ============================================================
-- 3. CREATE STORED PROCEDURE FOR LOGIN LOGGING
-- ============================================================
DROP PROCEDURE IF EXISTS sp_log_user_login;

DELIMITER //

CREATE PROCEDURE sp_log_user_login(
    IN p_user_id INT,
    IN p_ip_address VARCHAR(45),
    IN p_user_agent VARCHAR(500)
)
BEGIN
    -- Log to audit_log
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by, changed_at, ip_address, user_agent)
    VALUES (
        'users',
        p_user_id,
        'LOGIN',
        NULL,
        JSON_OBJECT('action', 'User logged in'),
        p_user_id,
        NOW(),
        p_ip_address,
        p_user_agent
    );
END//

DELIMITER ;

-- ============================================================
-- 4. CREATE STORED PROCEDURE FOR LOGOUT LOGGING
-- ============================================================
DROP PROCEDURE IF EXISTS sp_log_user_logout;

DELIMITER //

CREATE PROCEDURE sp_log_user_logout(
    IN p_user_id INT,
    IN p_ip_address VARCHAR(45),
    IN p_user_agent VARCHAR(500)
)
BEGIN
    -- Update login_history to set logout time
    UPDATE login_history 
    SET logout_time = NOW() 
    WHERE user_id = p_user_id AND logout_time IS NULL 
    ORDER BY login_time DESC 
    LIMIT 1;
    
    -- Log to audit_log
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by, changed_at, ip_address, user_agent)
    VALUES (
        'users',
        p_user_id,
        'LOGOUT',
        NULL,
        JSON_OBJECT('action', 'User logged out'),
        p_user_id,
        NOW(),
        p_ip_address,
        p_user_agent
    );
END//

DELIMITER ;

-- ============================================================
-- 5. CREATE STORED PROCEDURE FOR REGISTER LOGGING
-- ============================================================
DROP PROCEDURE IF EXISTS sp_log_user_register;

DELIMITER //

CREATE PROCEDURE sp_log_user_register(
    IN p_user_id INT,
    IN p_username VARCHAR(100),
    IN p_ip_address VARCHAR(45),
    IN p_user_agent VARCHAR(500)
)
BEGIN
    -- Log to audit_log
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_by, changed_at, ip_address, user_agent)
    VALUES (
        'users',
        p_user_id,
        'REGISTER',
        NULL,
        JSON_OBJECT('action', 'New user registered', 'username', p_username),
        p_user_id,
        NOW(),
        p_ip_address,
        p_user_agent
    );
END//

DELIMITER ;

-- ============================================================
-- VERIFY
-- ============================================================
SELECT 'Procedures created successfully' AS status;
SHOW PROCEDURE STATUS WHERE Db = 'pe_database' AND Name LIKE 'sp_log_user%';
