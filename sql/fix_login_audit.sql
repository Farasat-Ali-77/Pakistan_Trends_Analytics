
USE pe_database;

-- First, ensure the audit_log ENUM includes LOGIN, LOGOUT, REGISTER
ALTER TABLE audit_log 
MODIFY COLUMN action_type ENUM('INSERT','UPDATE','DELETE','APPROVE','REJECT','SUBMIT','CANCEL','LOGIN','LOGOUT','REGISTER') NOT NULL;

DELIMITER //

-- Update sp_log_login to also insert into audit_log
DROP PROCEDURE IF EXISTS sp_log_login//
CREATE PROCEDURE sp_log_login(
    IN p_user_id INT,
    IN p_ip_address VARCHAR(45),
    IN p_user_agent VARCHAR(500),
    IN p_status VARCHAR(20),
    IN p_failure_reason VARCHAR(100)
)
BEGIN
    DECLARE v_username VARCHAR(100);
    
    -- Insert into login_history (original behavior)
    INSERT INTO login_history (user_id, ip_address, user_agent, login_time)
    VALUES (p_user_id, p_ip_address, p_user_agent, NOW());
    
    -- Get username for audit log
    IF p_user_id IS NOT NULL THEN
        SELECT username INTO v_username FROM users WHERE user_id = p_user_id;
    ELSE
        SET v_username = 'Unknown';
    END IF;
    
    -- Also insert into audit_log for admin visibility
    IF p_status = 'success' AND p_user_id IS NOT NULL THEN
        INSERT INTO audit_log (table_name, record_id, action_type, changed_by, new_values)
        VALUES (
            'users',
            p_user_id,
            'LOGIN',
            p_user_id,
            JSON_OBJECT(
                'event', 'User login successful',
                'username', v_username,
                'ip_address', IFNULL(p_ip_address, ''),
                'user_agent', LEFT(IFNULL(p_user_agent, ''), 200)
            )
        );
    END IF;
END//

-- Update sp_log_logout to also insert into audit_log
DROP PROCEDURE IF EXISTS sp_log_logout//
CREATE PROCEDURE sp_log_logout(
    IN p_user_id INT,
    IN p_ip_address VARCHAR(45),
    IN p_user_agent VARCHAR(500)
)
BEGIN
    DECLARE v_username VARCHAR(100);
    
    -- Get username
    SELECT username INTO v_username FROM users WHERE user_id = p_user_id;
    
    -- Update logout_time in login_history (original behavior)
    UPDATE login_history 
    SET logout_time = NOW() 
    WHERE user_id = p_user_id AND logout_time IS NULL 
    ORDER BY login_time DESC 
    LIMIT 1;
    
    -- Insert into user_activity_log (original behavior)
    INSERT INTO user_activity_log 
       (user_id, activity_type, activity_description, ip_address, user_agent)
    VALUES (p_user_id, 'LOGOUT', 'User logged out', p_ip_address, p_user_agent);
    
    -- Also insert into audit_log for admin visibility
    INSERT INTO audit_log (table_name, record_id, action_type, changed_by, new_values)
    VALUES (
        'users',
        p_user_id,
        'LOGOUT',
        p_user_id,
        JSON_OBJECT(
            'event', 'User logged out',
            'username', IFNULL(v_username, 'Unknown'),
            'ip_address', IFNULL(p_ip_address, ''),
            'user_agent', LEFT(IFNULL(p_user_agent, ''), 200)
        )
    );
END//

-- Update sp_register_user to also insert into audit_log
DROP PROCEDURE IF EXISTS sp_register_user//
CREATE PROCEDURE sp_register_user(
    IN p_username VARCHAR(100),
    IN p_email VARCHAR(255),
    IN p_password_hash VARCHAR(255),
    IN p_first_name VARCHAR(100),
    IN p_last_name VARCHAR(100),
    OUT p_result VARCHAR(50),
    OUT p_user_id INT
)
BEGIN
    DECLARE v_viewer_role_id INT;
    
    -- Check if username exists
    IF EXISTS (SELECT 1 FROM users WHERE username = p_username) THEN
        SET p_result = 'USERNAME_EXISTS';
        SET p_user_id = NULL;
    -- Check if email exists  
    ELSEIF EXISTS (SELECT 1 FROM users WHERE email = p_email) THEN
        SET p_result = 'EMAIL_EXISTS';
        SET p_user_id = NULL;
    ELSE
        -- Get viewer role ID
        SELECT role_id INTO v_viewer_role_id FROM roles WHERE role_name = 'Viewer';
        
        -- Insert new user with Viewer role
        INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active, is_verified)
        VALUES (p_username, p_email, p_password_hash, p_first_name, p_last_name, v_viewer_role_id, 1, 0);
        
        SET p_user_id = LAST_INSERT_ID();
        SET p_result = 'SUCCESS';
        
        -- Log registration to audit_log
        INSERT INTO audit_log (table_name, record_id, action_type, changed_by, new_values)
        VALUES (
            'users',
            p_user_id,
            'REGISTER',
            p_user_id,
            JSON_OBJECT(
                'event', 'New user registered',
                'username', p_username,
                'email', p_email,
                'first_name', IFNULL(p_first_name, ''),
                'last_name', IFNULL(p_last_name, '')
            )
        );
    END IF;
END//

DELIMITER ;

-- Verify procedures were updated
SELECT 'sp_log_login, sp_log_logout, sp_register_user updated to log to audit_log' as status;

-- Show current audit log to confirm
SELECT 'Checking audit_log action_type enum:' as info;
SELECT COLUMN_TYPE FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_SCHEMA = 'pe_database' AND TABLE_NAME = 'audit_log' AND COLUMN_NAME = 'action_type';
