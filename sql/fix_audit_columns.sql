
USE pe_database;

-- First, alter the audit_log table to add new action types
ALTER TABLE audit_log 
MODIFY COLUMN action_type ENUM('INSERT','UPDATE','DELETE','APPROVE','REJECT','SUBMIT','CANCEL') NOT NULL;

DELIMITER //

DROP PROCEDURE IF EXISTS sp_review_update_request//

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
    DECLARE v_indicator_name VARCHAR(255);
    DECLARE v_fiscal_year VARCHAR(10);
    DECLARE v_submitted_by_name VARCHAR(100);
    
    -- Check if user can approve
    SELECT r.can_approve INTO v_can_approve
    FROM users u
    JOIN user_roles r ON u.role_id = r.role_id
    WHERE u.user_id = p_admin_user_id AND u.is_active = TRUE;
    
    IF v_can_approve IS NULL OR v_can_approve = 0 THEN
        SET p_success = FALSE;
        SET p_message = 'You do not have permission to approve requests';
    ELSE
        -- Get request details
        SELECT 
            dur.data_id, dur.indicator_id, dur.fy_id, 
            dur.current_value, dur.proposed_value, dur.status, 
            dur.submitted_by, dur.change_reason,
            i.indicator_name,
            fy.fiscal_year,
            CONCAT(u.first_name, ' ', u.last_name) as submitted_by_name
        INTO 
            v_data_id, v_indicator_id, v_fy_id, 
            v_current_value, v_proposed_value, v_status, 
            v_submitted_by, v_change_reason,
            v_indicator_name,
            v_fiscal_year,
            v_submitted_by_name
        FROM data_update_requests dur
        JOIN indicators i ON dur.indicator_id = i.indicator_id
        JOIN fiscal_years fy ON dur.fy_id = fy.fy_id
        LEFT JOIN users u ON dur.submitted_by = u.user_id
        WHERE dur.request_id = p_request_id;
        
        IF v_data_id IS NULL THEN
            SET p_success = FALSE;
            SET p_message = 'Request not found';
        ELSEIF LOWER(v_status) != 'pending' THEN
            SET p_success = FALSE;
            SET p_message = CONCAT('Request has already been ', v_status);
        ELSE
            IF LOWER(p_action) = 'approve' THEN
                -- Update request status to approved
                UPDATE data_update_requests 
                SET status = 'approved',
                    reviewed_by = p_admin_user_id,
                    reviewed_at = CURRENT_TIMESTAMP,
                    review_comment = p_review_comment
                WHERE request_id = p_request_id;
                
                -- Update the actual data
                UPDATE economic_data
                SET data_value = v_proposed_value,
                    previous_value = v_current_value,
                    is_revised = TRUE,
                    revision_note = CONCAT('Updated via approval request #', p_request_id)
                WHERE data_id = v_data_id;
                
                -- Insert into data update history
                INSERT INTO data_update_history (
                    data_id, indicator_id, fy_id,
                    old_value, new_value, change_type,
                    change_reason, changed_by, approved_by, request_id
                ) VALUES (
                    v_data_id, v_indicator_id, v_fy_id,
                    v_current_value, v_proposed_value, 'approval',
                    v_change_reason, v_submitted_by, p_admin_user_id, p_request_id
                );
                
                -- Add to audit log (using correct column names)
                INSERT INTO audit_log (
                    table_name, record_id, action_type, old_values, new_values, changed_by
                ) VALUES (
                    'data_update_requests',
                    p_request_id,
                    'APPROVE',
                    JSON_OBJECT(
                        'status', 'pending',
                        'data_value', v_current_value,
                        'indicator', v_indicator_name,
                        'fiscal_year', v_fiscal_year,
                        'submitted_by', v_submitted_by_name,
                        'change_reason', v_change_reason
                    ),
                    JSON_OBJECT(
                        'status', 'approved',
                        'data_value', v_proposed_value,
                        'review_comment', p_review_comment
                    ),
                    p_admin_user_id
                );
                
                SET p_success = TRUE;
                SET p_message = 'Request approved successfully. Data has been updated.';
                
            ELSEIF LOWER(p_action) = 'reject' THEN
                -- Update request status to rejected
                UPDATE data_update_requests 
                SET status = 'rejected',
                    reviewed_by = p_admin_user_id,
                    reviewed_at = CURRENT_TIMESTAMP,
                    review_comment = p_review_comment
                WHERE request_id = p_request_id;
                
                -- Add to audit log
                INSERT INTO audit_log (
                    table_name, record_id, action_type, old_values, new_values, changed_by
                ) VALUES (
                    'data_update_requests',
                    p_request_id,
                    'REJECT',
                    JSON_OBJECT(
                        'status', 'pending',
                        'proposed_value', v_proposed_value,
                        'indicator', v_indicator_name,
                        'fiscal_year', v_fiscal_year,
                        'submitted_by', v_submitted_by_name,
                        'change_reason', v_change_reason
                    ),
                    JSON_OBJECT(
                        'status', 'rejected',
                        'review_comment', p_review_comment
                    ),
                    p_admin_user_id
                );
                
                SET p_success = TRUE;
                SET p_message = 'Request rejected';
            ELSE
                SET p_success = FALSE;
                SET p_message = 'Invalid action. Use APPROVE or REJECT';
            END IF;
        END IF;
    END IF;
END//

-- Update sp_submit_data_update_request with correct column names
DROP PROCEDURE IF EXISTS sp_submit_data_update_request//

CREATE PROCEDURE sp_submit_data_update_request(
    IN p_data_id BIGINT,
    IN p_proposed_value DECIMAL(20,4),
    IN p_change_reason TEXT,
    IN p_user_id INT,
    OUT p_request_id BIGINT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_indicator_id INT;
    DECLARE v_fy_id INT;
    DECLARE v_current_value DECIMAL(20,4);
    DECLARE v_pending_count INT;
    DECLARE v_indicator_name VARCHAR(255);
    DECLARE v_fiscal_year VARCHAR(10);
    
    -- Get current data details
    SELECT ed.indicator_id, ed.fy_id, ed.data_value, i.indicator_name, fy.fiscal_year
    INTO v_indicator_id, v_fy_id, v_current_value, v_indicator_name, v_fiscal_year
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    WHERE ed.data_id = p_data_id;
    
    IF v_indicator_id IS NULL THEN
        SET p_request_id = NULL;
        SET p_message = 'Data not found';
    ELSE
        -- Check for existing pending request
        SELECT COUNT(*) INTO v_pending_count
        FROM data_update_requests
        WHERE data_id = p_data_id AND LOWER(status) = 'pending';
        
        IF v_pending_count > 0 THEN
            SET p_request_id = NULL;
            SET p_message = 'A pending update request already exists for this data';
        ELSE
            -- Insert the request
            INSERT INTO data_update_requests (
                data_id, indicator_id, fy_id,
                current_value, proposed_value, change_reason,
                status, submitted_by
            ) VALUES (
                p_data_id, v_indicator_id, v_fy_id,
                v_current_value, p_proposed_value, p_change_reason,
                'pending', p_user_id
            );
            
            SET p_request_id = LAST_INSERT_ID();
            
            -- Add to audit log (using correct column names)
            INSERT INTO audit_log (
                table_name, record_id, action_type, old_values, new_values, changed_by
            ) VALUES (
                'data_update_requests',
                p_request_id,
                'SUBMIT',
                NULL,
                JSON_OBJECT(
                    'data_id', p_data_id,
                    'indicator', v_indicator_name,
                    'fiscal_year', v_fiscal_year,
                    'current_value', v_current_value,
                    'proposed_value', p_proposed_value,
                    'change_reason', p_change_reason
                ),
                p_user_id
            );
            
            SET p_message = 'Update request submitted successfully';
        END IF;
    END IF;
END//

-- Update sp_cancel_update_request with correct column names
DROP PROCEDURE IF EXISTS sp_cancel_update_request//

CREATE PROCEDURE sp_cancel_update_request(
    IN p_request_id BIGINT,
    IN p_user_id INT,
    OUT p_success BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_submitted_by INT;
    DECLARE v_status VARCHAR(20);
    DECLARE v_indicator_name VARCHAR(255);
    DECLARE v_fiscal_year VARCHAR(10);
    DECLARE v_proposed_value DECIMAL(20,4);
    
    SELECT dur.submitted_by, dur.status, dur.proposed_value, i.indicator_name, fy.fiscal_year
    INTO v_submitted_by, v_status, v_proposed_value, v_indicator_name, v_fiscal_year
    FROM data_update_requests dur
    JOIN indicators i ON dur.indicator_id = i.indicator_id
    JOIN fiscal_years fy ON dur.fy_id = fy.fy_id
    WHERE dur.request_id = p_request_id;
    
    IF v_submitted_by IS NULL THEN
        SET p_success = FALSE;
        SET p_message = 'Request not found';
    ELSEIF v_submitted_by != p_user_id THEN
        SET p_success = FALSE;
        SET p_message = 'You can only cancel your own requests';
    ELSEIF LOWER(v_status) != 'pending' THEN
        SET p_success = FALSE;
        SET p_message = 'Only pending requests can be cancelled';
    ELSE
        UPDATE data_update_requests
        SET status = 'cancelled'
        WHERE request_id = p_request_id;
        
        -- Add to audit log (using correct column names)
        INSERT INTO audit_log (
            table_name, record_id, action_type, old_values, new_values, changed_by
        ) VALUES (
            'data_update_requests',
            p_request_id,
            'CANCEL',
            JSON_OBJECT(
                'status', 'pending',
                'proposed_value', v_proposed_value,
                'indicator', v_indicator_name,
                'fiscal_year', v_fiscal_year
            ),
            JSON_OBJECT('status', 'cancelled'),
            p_user_id
        );
        
        SET p_success = TRUE;
        SET p_message = 'Request cancelled successfully';
    END IF;
END//

DELIMITER ;

SELECT 'Procedures updated with correct audit_log column names' as status;
