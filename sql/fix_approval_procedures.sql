
USE pe_database;

-- ==============================================================================
-- Add 'cancelled' status to the ENUM
-- ==============================================================================

ALTER TABLE data_update_requests 
MODIFY COLUMN status ENUM('pending', 'approved', 'rejected', 'cancelled') DEFAULT 'pending';

-- ==============================================================================
-- Update sp_get_my_update_requests to handle case-insensitive status
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_my_update_requests;

DELIMITER //

CREATE PROCEDURE sp_get_my_update_requests(
    IN p_user_id INT,
    IN p_status VARCHAR(20),
    IN p_limit INT
)
BEGIN
    SET p_limit = IFNULL(p_limit, 50);
    
    SELECT 
        r.request_id,
        r.data_id,
        i.indicator_name,
        i.indicator_code,
        s.sector_name,
        fy.fiscal_year,
        r.current_value,
        r.proposed_value,
        r.change_reason,
        r.status,
        r.submitted_at,
        ru.username AS reviewed_by_username,
        r.reviewed_at,
        r.review_comment,
        COALESCE(un.unit_symbol, un.unit_name, '') AS unit
    FROM data_update_requests r
    JOIN indicators i ON r.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN fiscal_years fy ON r.fy_id = fy.fy_id
    LEFT JOIN users ru ON r.reviewed_by = ru.user_id
    LEFT JOIN units un ON i.unit_id = un.unit_id
    WHERE r.submitted_by = p_user_id
        AND (p_status IS NULL OR p_status = '' OR LOWER(r.status) = LOWER(p_status))
    ORDER BY r.submitted_at DESC
    LIMIT p_limit;
END //

DELIMITER ;

-- ==============================================================================
-- Update sp_get_pending_update_requests to handle case-insensitive status
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_pending_update_requests;

DELIMITER //

CREATE PROCEDURE sp_get_pending_update_requests(
    IN p_status VARCHAR(20),
    IN p_limit INT
)
BEGIN
    SET p_limit = IFNULL(p_limit, 50);
    
    SELECT 
        r.request_id,
        r.data_id,
        i.indicator_name,
        i.indicator_code,
        s.sector_name,
        fy.fiscal_year,
        r.current_value,
        r.proposed_value,
        r.change_reason,
        r.status,
        r.submitted_at,
        su.username AS submitted_by_name,
        su.first_name AS submitted_by_first,
        su.last_name AS submitted_by_last,
        ru.username AS reviewed_by_name,
        r.reviewed_at,
        r.review_comment,
        COALESCE(un.unit_symbol, un.unit_name, '') AS unit
    FROM data_update_requests r
    JOIN indicators i ON r.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN fiscal_years fy ON r.fy_id = fy.fy_id
    JOIN users su ON r.submitted_by = su.user_id
    LEFT JOIN users ru ON r.reviewed_by = ru.user_id
    LEFT JOIN units un ON i.unit_id = un.unit_id
    WHERE (p_status IS NULL OR p_status = '' OR LOWER(r.status) = LOWER(p_status))
    ORDER BY r.submitted_at DESC
    LIMIT p_limit;
END //

DELIMITER ;

-- ==============================================================================
-- Update sp_review_update_request to handle case-insensitive action
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_review_update_request;

DELIMITER //

CREATE PROCEDURE sp_review_update_request(
    IN p_request_id BIGINT,
    IN p_action VARCHAR(20),
    IN p_review_comment TEXT,
    IN p_admin_user_id INT,
    OUT p_success BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_data_id BIGINT;
    DECLARE v_indicator_id INT;
    DECLARE v_fy_id INT;
    DECLARE v_current_value DECIMAL(20,4);
    DECLARE v_proposed_value DECIMAL(20,4);
    DECLARE v_submitted_by INT;
    DECLARE v_status VARCHAR(20);
    DECLARE v_can_approve TINYINT;
    DECLARE v_change_reason TEXT;
    
    -- Check if admin has approval permission
    SELECT r.can_approve INTO v_can_approve
    FROM users u
    JOIN user_roles r ON u.role_id = r.role_id
    WHERE u.user_id = p_admin_user_id AND u.is_active = TRUE;
    
    IF v_can_approve IS NULL OR v_can_approve = 0 THEN
        SET p_success = FALSE;
        SET p_message = 'You do not have permission to approve requests';
    ELSE
        -- Get request details
        SELECT data_id, indicator_id, fy_id, current_value, proposed_value, status, submitted_by, change_reason
        INTO v_data_id, v_indicator_id, v_fy_id, v_current_value, v_proposed_value, v_status, v_submitted_by, v_change_reason
        FROM data_update_requests
        WHERE request_id = p_request_id;
        
        IF v_data_id IS NULL THEN
            SET p_success = FALSE;
            SET p_message = 'Request not found';
        ELSEIF v_status != 'pending' THEN
            SET p_success = FALSE;
            SET p_message = CONCAT('Request has already been ', v_status);
        ELSE
            IF LOWER(p_action) = 'approve' THEN
                -- Update the request status
                UPDATE data_update_requests 
                SET status = 'approved',
                    reviewed_by = p_admin_user_id,
                    reviewed_at = CURRENT_TIMESTAMP,
                    review_comment = p_review_comment
                WHERE request_id = p_request_id;
                
                -- Update the actual economic data
                UPDATE economic_data 
                SET data_value = v_proposed_value,
                    previous_value = v_current_value,
                    is_revised = TRUE,
                    revision_note = CONCAT('Updated via approval request #', p_request_id)
                WHERE data_id = v_data_id;
                
                -- Log in history
                INSERT INTO data_update_history (
                    data_id, indicator_id, fy_id,
                    old_value, new_value, change_type,
                    change_reason, changed_by, approved_by, request_id
                ) VALUES (
                    v_data_id, v_indicator_id, v_fy_id,
                    v_current_value, v_proposed_value, 'APPROVAL',
                    v_change_reason, v_submitted_by, p_admin_user_id, p_request_id
                );
                
                SET p_success = TRUE;
                SET p_message = 'Request approved successfully. Data has been updated.';
                
            ELSEIF LOWER(p_action) = 'reject' THEN
                -- Update the request status
                UPDATE data_update_requests 
                SET status = 'rejected',
                    reviewed_by = p_admin_user_id,
                    reviewed_at = CURRENT_TIMESTAMP,
                    review_comment = p_review_comment
                WHERE request_id = p_request_id;
                
                SET p_success = TRUE;
                SET p_message = 'Request rejected';
            ELSE
                SET p_success = FALSE;
                SET p_message = 'Invalid action. Use APPROVE or REJECT';
            END IF;
        END IF;
    END IF;
END //

DELIMITER ;

-- ==============================================================================
-- Update sp_cancel_update_request to handle cancelled status
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_cancel_update_request;

DELIMITER //

CREATE PROCEDURE sp_cancel_update_request(
    IN p_request_id BIGINT,
    IN p_user_id INT,
    OUT p_success BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_submitted_by INT;
    DECLARE v_status VARCHAR(20);
    
    -- Get request details
    SELECT submitted_by, status
    INTO v_submitted_by, v_status
    FROM data_update_requests
    WHERE request_id = p_request_id;
    
    IF v_submitted_by IS NULL THEN
        SET p_success = FALSE;
        SET p_message = 'Request not found';
    ELSEIF v_submitted_by != p_user_id THEN
        SET p_success = FALSE;
        SET p_message = 'You can only cancel your own requests';
    ELSEIF v_status != 'pending' THEN
        SET p_success = FALSE;
        SET p_message = CONCAT('Cannot cancel request - status is already ', v_status);
    ELSE
        UPDATE data_update_requests 
        SET status = 'cancelled'
        WHERE request_id = p_request_id;
        
        SET p_success = TRUE;
        SET p_message = 'Request cancelled successfully';
    END IF;
END //

DELIMITER ;

-- ==============================================================================
-- Update sp_submit_data_update_request to check for pending using lowercase
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_submit_data_update_request;

DELIMITER //

CREATE PROCEDURE sp_submit_data_update_request(
    IN p_data_id BIGINT,
    IN p_proposed_value DECIMAL(20,4),
    IN p_change_reason TEXT,
    IN p_user_id INT,
    OUT p_request_id BIGINT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_current_value DECIMAL(20,4);
    DECLARE v_indicator_id INT;
    DECLARE v_fy_id INT;
    DECLARE v_role_id INT;
    DECLARE v_can_edit TINYINT;
    DECLARE v_pending_count INT;
    
    -- Check if user has edit permission
    SELECT u.role_id, r.can_edit INTO v_role_id, v_can_edit
    FROM users u
    JOIN user_roles r ON u.role_id = r.role_id
    WHERE u.user_id = p_user_id AND u.is_active = TRUE;
    
    IF v_can_edit IS NULL OR v_can_edit = 0 THEN
        SET p_request_id = NULL;
        SET p_message = 'You do not have permission to submit data updates';
    ELSE
        -- Get current data values
        SELECT data_value, indicator_id, fy_id 
        INTO v_current_value, v_indicator_id, v_fy_id
        FROM economic_data 
        WHERE data_id = p_data_id;
        
        IF v_indicator_id IS NULL THEN
            SET p_request_id = NULL;
            SET p_message = 'Data record not found';
        ELSE
            -- Check for existing pending request (use lowercase 'pending')
            SELECT COUNT(*) INTO v_pending_count 
            FROM data_update_requests 
            WHERE data_id = p_data_id AND status = 'pending';
            
            IF v_pending_count > 0 THEN
                SET p_request_id = NULL;
                SET p_message = 'A pending update request already exists for this data';
            ELSE
                -- Insert the new request
                INSERT INTO data_update_requests (
                    data_id, indicator_id, fy_id,
                    current_value, proposed_value,
                    change_reason, submitted_by
                ) VALUES (
                    p_data_id, v_indicator_id, v_fy_id,
                    v_current_value, p_proposed_value,
                    p_change_reason, p_user_id
                );
                
                SET p_request_id = LAST_INSERT_ID();
                SET p_message = 'Update request submitted successfully';
            END IF;
        END IF;
    END IF;
END //

DELIMITER ;

SELECT 'Approval System Procedures Updated Successfully!' AS message;
