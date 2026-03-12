
DROP PROCEDURE IF EXISTS sp_get_activity_log;

CREATE PROCEDURE sp_get_activity_log(
    IN p_user_id INT,
    IN p_days INT,
    IN p_limit INT
)
BEGIN
    DECLARE days_val INT DEFAULT 30;
    
    SET days_val = IFNULL(p_days, 30);
    
    -- Cannot use variable in LIMIT directly, use prepared statement approach
    SET @sql = CONCAT(
        'SELECT
            al.log_id,
            al.table_name,
            al.record_id,
            al.action_type,
            al.old_values,
            al.new_values,
            IFNULL(u.username, ''System'') AS username,
            al.changed_at,
            al.ip_address
        FROM audit_log al
        LEFT JOIN users u ON al.changed_by = u.user_id
        WHERE (', IFNULL(p_user_id, 'NULL'), ' IS NULL OR al.changed_by = ', IFNULL(p_user_id, 'NULL'), ')
            AND al.changed_at >= DATE_SUB(CURRENT_TIMESTAMP, INTERVAL ', days_val, ' DAY)
        ORDER BY al.changed_at DESC
        LIMIT ', IFNULL(p_limit, 100)
    );
    
    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END;
