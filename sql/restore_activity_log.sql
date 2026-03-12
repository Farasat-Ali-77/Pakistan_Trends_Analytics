DROP PROCEDURE IF EXISTS sp_get_activity_log;
DELIMITER $$
CREATE PROCEDURE sp_get_activity_log(IN p_user_id INT, IN p_days INT, IN p_limit INT) 
BEGIN 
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
        AND al.changed_at >= DATE_SUB(CURRENT_TIMESTAMP, INTERVAL IFNULL(p_days, 30) DAY) 
    ORDER BY al.changed_at DESC 
    LIMIT 100; 
END$$
DELIMITER ;
