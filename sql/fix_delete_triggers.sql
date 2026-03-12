
USE pe_database;

-- ============================================================
-- FIX INDICATOR DELETE TRIGGER
-- ============================================================
DROP TRIGGER IF EXISTS trg_indicator_before_delete;

DELIMITER //

CREATE TRIGGER trg_indicator_before_delete
BEFORE DELETE ON indicators
FOR EACH ROW
BEGIN
    DECLARE v_count INT;
    
    -- Check if indicator has data
    SELECT COUNT(*) INTO v_count FROM economic_data WHERE indicator_id = OLD.indicator_id;
    
    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete indicator with associated data. Deactivate instead.';
    END IF;
    
    -- Log the deletion to audit_log
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'indicators',
        OLD.indicator_id,
        'DELETE',
        JSON_OBJECT(
            'indicator_id', OLD.indicator_id,
            'indicator_name', OLD.indicator_name,
            'indicator_code', OLD.indicator_code,
            'sector_id', OLD.sector_id,
            'is_active', OLD.is_active
        ),
        NULL,
        NOW()
    );
END//

DELIMITER ;

-- ============================================================
-- FIX SECTOR DELETE TRIGGER
-- ============================================================
DROP TRIGGER IF EXISTS trg_sector_before_delete;

DELIMITER //

CREATE TRIGGER trg_sector_before_delete
BEFORE DELETE ON sectors
FOR EACH ROW
BEGIN
    DECLARE v_count INT;
    
    -- Check if sector has indicators
    SELECT COUNT(*) INTO v_count FROM indicators WHERE sector_id = OLD.sector_id;
    
    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete sector with associated indicators. Deactivate instead.';
    END IF;
    
    -- Log the deletion to audit_log
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'sectors',
        OLD.sector_id,
        'DELETE',
        JSON_OBJECT(
            'sector_id', OLD.sector_id,
            'sector_name', OLD.sector_name,
            'sector_code', OLD.sector_code,
            'is_active', OLD.is_active
        ),
        NULL,
        NOW()
    );
END//

DELIMITER ;

-- ============================================================
-- VERIFY TRIGGERS
-- ============================================================
SELECT TRIGGER_NAME, EVENT_OBJECT_TABLE, EVENT_MANIPULATION 
FROM INFORMATION_SCHEMA.TRIGGERS 
WHERE EVENT_OBJECT_SCHEMA = 'pe_database' 
  AND EVENT_OBJECT_TABLE IN ('sectors', 'indicators')
ORDER BY EVENT_OBJECT_TABLE, EVENT_MANIPULATION;
