DROP TRIGGER IF EXISTS trg_indicator_before_delete;
DELIMITER //
CREATE TRIGGER trg_indicator_before_delete
BEFORE DELETE ON indicators
FOR EACH ROW
BEGIN
    DECLARE v_count INT;
    SELECT COUNT(*) INTO v_count FROM economic_data WHERE indicator_id = OLD.indicator_id;
    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete indicator with associated data.';
    END IF;
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES ('indicators', OLD.indicator_id, 'DELETE',
            JSON_OBJECT('indicator_id', OLD.indicator_id, 'indicator_name', OLD.indicator_name,
                        'indicator_code', OLD.indicator_code, 'sector_id', OLD.sector_id),
            NULL, NOW());
END//
DELIMITER ;
