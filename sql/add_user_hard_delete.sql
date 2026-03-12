
DROP PROCEDURE IF EXISTS sp_hard_delete_user;

DELIMITER $$

CREATE PROCEDURE sp_hard_delete_user(
    IN p_user_id INT,
    IN p_deleted_by INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_username VARCHAR(100);
    DECLARE v_email VARCHAR(255);
    DECLARE v_role_id INT;
    
    -- Check if user exists
    SELECT COUNT(*), username, email, role_id 
    INTO v_exists, v_username, v_email, v_role_id 
    FROM users 
    WHERE user_id = p_user_id
    GROUP BY username, email, role_id;
    
    IF v_exists = 0 THEN
        SET p_result = 'USER_NOT_FOUND';
    ELSE
        -- Delete the user permanently
        DELETE FROM users WHERE user_id = p_user_id;
        SET p_result = 'SUCCESS';
    END IF;
END$$

DELIMITER ;

-- Ensure the trigger logs DELETE operations properly
-- Check existing trigger
DROP TRIGGER IF EXISTS trg_user_before_delete;

DELIMITER $$

CREATE TRIGGER trg_user_before_delete
BEFORE DELETE ON users
FOR EACH ROW
BEGIN
    -- Log the deletion to audit_log
    INSERT INTO audit_log (
        table_name, 
        record_id, 
        action_type, 
        old_values, 
        new_values, 
        changed_by,
        changed_at
    ) VALUES (
        'users',
        OLD.user_id,
        'DELETE',
        JSON_OBJECT(
            'user_id', OLD.user_id,
            'username', OLD.username,
            'email', OLD.email,
            'first_name', OLD.first_name,
            'last_name', OLD.last_name,
            'role_id', OLD.role_id,
            'is_active', OLD.is_active
        ),
        NULL,
        @current_user_id,
        NOW()
    );
END$$

DELIMITER ;
