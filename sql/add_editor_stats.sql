
USE pe_database;

DELIMITER //


DROP PROCEDURE IF EXISTS sp_get_editor_request_stats//

CREATE PROCEDURE sp_get_editor_request_stats(
    IN p_user_id INT
)
BEGIN
    SELECT 
        COUNT(CASE WHEN status = 'pending' THEN 1 END) AS pending_count,
        COUNT(CASE WHEN status = 'approved' THEN 1 END) AS approved_count,
        COUNT(CASE WHEN status = 'rejected' THEN 1 END) AS rejected_count,
        COUNT(*) AS total_submissions,
        COUNT(CASE WHEN status = 'pending' AND submitted_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR) THEN 1 END) AS pending_today,
        COUNT(CASE WHEN status = 'approved' AND reviewed_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR) THEN 1 END) AS approved_today,
        COUNT(CASE WHEN submitted_at >= DATE_SUB(NOW(), INTERVAL 7 DAY) THEN 1 END) AS submissions_this_week
    FROM data_update_requests
    WHERE submitted_by = p_user_id;
END //

DELIMITER ;

-- Verify
SELECT 'sp_get_editor_request_stats created - shows editor-specific stats' as status;
