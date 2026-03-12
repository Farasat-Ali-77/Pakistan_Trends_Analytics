DROP TRIGGER IF EXISTS trg_sector_before_delete;
DELIMITER //
CREATE TRIGGER trg_sector_before_delete
BEFORE DELETE ON sectors
FOR EACH ROW
BEGIN
    DECLARE v_count INT;
    SELECT COUNT(*) INTO v_count FROM indicators WHERE sector_id = OLD.sector_id;
    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete sector with associated indicators.';
    END IF;
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES ('sectors', OLD.sector_id, 'DELETE',
            JSON_OBJECT('sector_id', OLD.sector_id, 'sector_name', OLD.sector_name,
                        'sector_code', OLD.sector_code, 'is_active', OLD.is_active),
            NULL, NOW());
END//
DELIMITER ;
