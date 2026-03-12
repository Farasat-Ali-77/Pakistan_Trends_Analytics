
USE pe_database;

-- Drop the problematic triggers and recreate with safer logic
DROP TRIGGER IF EXISTS trg_economic_data_before_update;
DROP TRIGGER IF EXISTS trg_economic_data_update_next;

DELIMITER //

-- Before Update: Calculate growth rate without reading from same table
CREATE TRIGGER trg_economic_data_before_update
BEFORE UPDATE ON economic_data
FOR EACH ROW
BEGIN
    -- Only recalculate if previous_value is already set or data_value changed
    IF OLD.data_value != NEW.data_value THEN
        -- If previous_value is already set (from OLD value), use it to calculate growth
        IF NEW.previous_value IS NOT NULL AND NEW.previous_value != 0 THEN
            SET NEW.growth_rate = ((NEW.data_value - NEW.previous_value) / NEW.previous_value) * 100;
        END IF;
    END IF;
END//

DELIMITER ;

-- Test the approval again
SELECT 'Triggers updated - before_update no longer reads from same table' as status;
