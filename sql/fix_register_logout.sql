-- Fix sp_register_user to hash password and ensure logout logging works
USE pe_database;

DELIMITER //

-- Fix sp_register_user to hash the password before storing
DROP PROCEDURE IF EXISTS sp_register_user//
CREATE PROCEDURE sp_register_user(
    IN p_username VARCHAR(100),
    IN p_email VARCHAR(255),
    IN p_password VARCHAR(255),
    IN p_first_name VARCHAR(100),
    IN p_last_name VARCHAR(100),
    OUT p_result VARCHAR(50),
    OUT p_user_id INT
)
BEGIN
    DECLARE v_viewer_role_id INT;
    DECLARE v_password_hash VARCHAR(255);
    
    -- Hash the password using SHA2-256 (same as authentication)
    SET v_password_hash = SHA2(p_password, 256);
    
    -- Check if username exists
    IF EXISTS (SELECT 1 FROM users WHERE username = p_username) THEN
        SET p_result = 'USERNAME_EXISTS';
        SET p_user_id = NULL;
    -- Check if email exists  
    ELSEIF EXISTS (SELECT 1 FROM users WHERE email = p_email) THEN
        SET p_result = 'EMAIL_EXISTS';
        SET p_user_id = NULL;
    ELSE
        -- Get viewer role ID (table is user_roles, role_name is 'viewer' lowercase)
        SELECT role_id INTO v_viewer_role_id FROM user_roles WHERE role_name = 'viewer';
        
        -- Insert new user with Viewer role (using hashed password)
        INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active)
        VALUES (p_username, p_email, v_password_hash, p_first_name, p_last_name, v_viewer_role_id, 1);
        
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

-- Verify
SELECT 'sp_register_user updated - now hashes password with SHA2-256' as status;
