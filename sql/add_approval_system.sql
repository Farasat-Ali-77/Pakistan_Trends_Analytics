
USE pe_database;

-- ==============================================================================
-- TABLE: data_update_requests - Stores pending data update requests
-- ==============================================================================

DROP TABLE IF EXISTS data_update_requests;

CREATE TABLE data_update_requests (
    request_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    data_id BIGINT NOT NULL,
    indicator_id INT NOT NULL,
    fy_id INT NOT NULL,
    current_value DECIMAL(20,4),
    proposed_value DECIMAL(20,4) NOT NULL,
    change_reason TEXT,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    submitted_by INT NOT NULL,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reviewed_by INT NULL,
    reviewed_at TIMESTAMP NULL,
    review_comment TEXT NULL,
    FOREIGN KEY (data_id) REFERENCES economic_data(data_id) ON DELETE CASCADE,
    FOREIGN KEY (indicator_id) REFERENCES indicators(indicator_id),
    FOREIGN KEY (fy_id) REFERENCES fiscal_years(fy_id),
    FOREIGN KEY (submitted_by) REFERENCES users(user_id),
    FOREIGN KEY (reviewed_by) REFERENCES users(user_id),
    INDEX idx_status (status),
    INDEX idx_submitted_by (submitted_by),
    INDEX idx_submitted_at (submitted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ==============================================================================
-- TABLE: data_update_history - Audit trail of all data changes
-- ==============================================================================

DROP TABLE IF EXISTS data_update_history;

CREATE TABLE data_update_history (
    history_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    data_id BIGINT NOT NULL,
    indicator_id INT NOT NULL,
    fy_id INT NOT NULL,
    old_value DECIMAL(20,4),
    new_value DECIMAL(20,4),
    change_type ENUM('create', 'update', 'delete') NOT NULL,
    change_reason TEXT,
    changed_by INT NOT NULL,
    approved_by INT NULL,
    request_id BIGINT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (indicator_id) REFERENCES indicators(indicator_id),
    FOREIGN KEY (fy_id) REFERENCES fiscal_years(fy_id),
    FOREIGN KEY (changed_by) REFERENCES users(user_id),
    FOREIGN KEY (approved_by) REFERENCES users(user_id),
    INDEX idx_data_id (data_id),
    INDEX idx_changed_at (changed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ==============================================================================
-- PROCEDURE: Submit data update request (for data editors)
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
    
    -- Get user role
    SELECT u.role_id, r.can_edit INTO v_role_id, v_can_edit
    FROM users u
    JOIN user_roles r ON u.role_id = r.role_id
    WHERE u.user_id = p_user_id AND u.is_active = TRUE;
    
    -- Check if user can edit
    IF v_can_edit IS NULL OR v_can_edit = 0 THEN
        SET p_request_id = NULL;
        SET p_message = 'You do not have permission to submit data updates';
    ELSE
        -- Get current data info
        SELECT data_value, indicator_id, fy_id 
        INTO v_current_value, v_indicator_id, v_fy_id
        FROM economic_data 
        WHERE data_id = p_data_id;
        
        IF v_indicator_id IS NULL THEN
            SET p_request_id = NULL;
            SET p_message = 'Data record not found';
        ELSE
            -- Check for existing pending request for same data
            SELECT COUNT(*) INTO v_pending_count
            FROM data_update_requests
            WHERE data_id = p_data_id AND status = 'pending';
            
            IF v_pending_count > 0 THEN
                SET p_request_id = NULL;
                SET p_message = 'A pending update request already exists for this data';
            ELSE
                -- Insert the update request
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

-- ==============================================================================
-- PROCEDURE: Get pending update requests (for admin)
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
        fy.calendar_year,
        r.current_value,
        r.proposed_value,
        (r.proposed_value - r.current_value) AS value_change,
        CASE 
            WHEN r.current_value != 0 THEN 
                ROUND(((r.proposed_value - r.current_value) / ABS(r.current_value)) * 100, 2)
            ELSE NULL 
        END AS percent_change,
        r.change_reason,
        r.status,
        u.username AS submitted_by_username,
        CONCAT(u.first_name, ' ', u.last_name) AS submitted_by_name,
        r.submitted_at,
        ru.username AS reviewed_by_username,
        r.reviewed_at,
        r.review_comment,
        COALESCE(un.unit_symbol, un.unit_name, '') AS unit
    FROM data_update_requests r
    JOIN indicators i ON r.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN fiscal_years fy ON r.fy_id = fy.fy_id
    JOIN users u ON r.submitted_by = u.user_id
    LEFT JOIN users ru ON r.reviewed_by = ru.user_id
    LEFT JOIN units un ON i.unit_id = un.unit_id
    WHERE (p_status IS NULL OR p_status = '' OR r.status = p_status)
    ORDER BY 
        CASE r.status 
            WHEN 'pending' THEN 1 
            WHEN 'approved' THEN 2 
            WHEN 'rejected' THEN 3 
        END,
        r.submitted_at DESC
    LIMIT p_limit;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Approve or reject update request (for admin)
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_review_update_request;

DELIMITER //

CREATE PROCEDURE sp_review_update_request(
    IN p_request_id BIGINT,
    IN p_action ENUM('approve', 'reject'),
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
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_message = 'An error occurred while processing the request';
    END;
    
    -- Check if admin can approve
    SELECT r.can_approve INTO v_can_approve
    FROM users u
    JOIN user_roles r ON u.role_id = r.role_id
    WHERE u.user_id = p_admin_user_id AND u.is_active = TRUE;
    
    IF v_can_approve IS NULL OR v_can_approve = 0 THEN
        SET p_success = FALSE;
        SET p_message = 'You do not have permission to approve/reject requests';
    ELSE
        -- Get request details
        SELECT data_id, indicator_id, fy_id, current_value, proposed_value, 
               submitted_by, status, change_reason
        INTO v_data_id, v_indicator_id, v_fy_id, v_current_value, v_proposed_value,
             v_submitted_by, v_status, v_change_reason
        FROM data_update_requests
        WHERE request_id = p_request_id;
        
        IF v_data_id IS NULL THEN
            SET p_success = FALSE;
            SET p_message = 'Update request not found';
        ELSEIF v_status != 'pending' THEN
            SET p_success = FALSE;
            SET p_message = CONCAT('Request has already been ', v_status);
        ELSE
            START TRANSACTION;
            
            IF p_action = 'approve' THEN
                -- Update the actual data
                UPDATE economic_data 
                SET data_value = v_proposed_value,
                    previous_value = v_current_value,
                    is_revised = TRUE,
                    revision_note = CONCAT('Updated via approval #', p_request_id, ': ', IFNULL(v_change_reason, '')),
                    updated_at = CURRENT_TIMESTAMP
                WHERE data_id = v_data_id;
                
                -- Update the request status
                UPDATE data_update_requests
                SET status = 'approved',
                    reviewed_by = p_admin_user_id,
                    reviewed_at = CURRENT_TIMESTAMP,
                    review_comment = p_review_comment
                WHERE request_id = p_request_id;
                
                -- Log to history
                INSERT INTO data_update_history (
                    data_id, indicator_id, fy_id,
                    old_value, new_value, change_type,
                    change_reason, changed_by, approved_by, request_id
                ) VALUES (
                    v_data_id, v_indicator_id, v_fy_id,
                    v_current_value, v_proposed_value, 'update',
                    v_change_reason, v_submitted_by, p_admin_user_id, p_request_id
                );
                
                SET p_message = 'Request approved and data updated successfully';
            ELSE
                -- Reject the request
                UPDATE data_update_requests
                SET status = 'rejected',
                    reviewed_by = p_admin_user_id,
                    reviewed_at = CURRENT_TIMESTAMP,
                    review_comment = p_review_comment
                WHERE request_id = p_request_id;
                
                SET p_message = 'Request rejected';
            END IF;
            
            COMMIT;
            SET p_success = TRUE;
        END IF;
    END IF;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Get update request statistics
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_update_request_stats;

DELIMITER //

CREATE PROCEDURE sp_get_update_request_stats()
BEGIN
    SELECT 
        COUNT(CASE WHEN status = 'pending' THEN 1 END) AS pending_count,
        COUNT(CASE WHEN status = 'approved' THEN 1 END) AS approved_count,
        COUNT(CASE WHEN status = 'rejected' THEN 1 END) AS rejected_count,
        COUNT(*) AS total_count,
        COUNT(CASE WHEN status = 'pending' AND submitted_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR) THEN 1 END) AS pending_today,
        COUNT(CASE WHEN status = 'approved' AND reviewed_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR) THEN 1 END) AS approved_today
    FROM data_update_requests;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Get my submitted requests (for data editors)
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
        AND (p_status IS NULL OR p_status = '' OR r.status = p_status)
    ORDER BY r.submitted_at DESC
    LIMIT p_limit;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Get data for editing with current value
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_data_for_edit;

DELIMITER //

CREATE PROCEDURE sp_get_data_for_edit(
    IN p_data_id BIGINT
)
BEGIN
    SELECT 
        ed.data_id,
        ed.indicator_id,
        i.indicator_name,
        i.indicator_code,
        s.sector_id,
        s.sector_name,
        ed.fy_id,
        fy.fiscal_year,
        fy.calendar_year,
        ed.data_value,
        ed.previous_value,
        ed.growth_rate,
        ed.is_estimated,
        ed.is_revised,
        ed.revision_note,
        COALESCE(u.unit_symbol, u.unit_name, '') AS unit,
        u.unit_name AS unit_full,
        (SELECT COUNT(*) FROM data_update_requests 
         WHERE data_id = p_data_id AND status = 'pending') AS has_pending_request
    FROM economic_data ed
    JOIN indicators i ON ed.indicator_id = i.indicator_id
    JOIN sectors s ON i.sector_id = s.sector_id
    JOIN fiscal_years fy ON ed.fy_id = fy.fy_id
    LEFT JOIN units u ON i.unit_id = u.unit_id
    WHERE ed.data_id = p_data_id;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Get update history for a data point
-- ==============================================================================

DROP PROCEDURE IF EXISTS sp_get_data_update_history;

DELIMITER //

CREATE PROCEDURE sp_get_data_update_history(
    IN p_data_id BIGINT
)
BEGIN
    SELECT 
        h.history_id,
        h.old_value,
        h.new_value,
        h.change_type,
        h.change_reason,
        u1.username AS changed_by,
        u2.username AS approved_by,
        h.changed_at
    FROM data_update_history h
    JOIN users u1 ON h.changed_by = u1.user_id
    LEFT JOIN users u2 ON h.approved_by = u2.user_id
    WHERE h.data_id = p_data_id
    ORDER BY h.changed_at DESC;
END //

DELIMITER ;

-- ==============================================================================
-- PROCEDURE: Cancel pending request (for submitter)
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
    
    SELECT submitted_by, status INTO v_submitted_by, v_status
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
        SET p_message = 'Only pending requests can be cancelled';
    ELSE
        DELETE FROM data_update_requests WHERE request_id = p_request_id;
        SET p_success = TRUE;
        SET p_message = 'Request cancelled successfully';
    END IF;
END //

DELIMITER ;

-- ==============================================================================
-- Verify tables and procedures created
-- ==============================================================================

SELECT 'Approval System Tables and Procedures Created Successfully!' AS Status;

SELECT TABLE_NAME FROM information_schema.TABLES 
WHERE TABLE_SCHEMA = 'pe_database' 
AND TABLE_NAME IN ('data_update_requests', 'data_update_history');

SHOW PROCEDURE STATUS WHERE Db = 'pe_database' 
AND Name LIKE '%update_request%' OR Name LIKE '%data_for_edit%' OR Name LIKE '%data_update_history%';
