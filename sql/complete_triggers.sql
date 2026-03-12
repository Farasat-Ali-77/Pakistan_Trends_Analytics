
USE pe_database;

-- ============================================================
-- DATA SOURCES TRIGGERS
-- ============================================================
DROP TRIGGER IF EXISTS trg_data_sources_after_insert;
DROP TRIGGER IF EXISTS trg_data_sources_after_update;
DROP TRIGGER IF EXISTS trg_data_sources_before_delete;

DELIMITER //

CREATE TRIGGER trg_data_sources_after_insert
AFTER INSERT ON data_sources
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'data_sources',
        NEW.source_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'source_id', NEW.source_id,
            'source_name', NEW.source_name,
            'source_abbreviation', NEW.source_abbreviation,
            'is_official', NEW.is_official
        ),
        NOW()
    );
END//

CREATE TRIGGER trg_data_sources_after_update
AFTER UPDATE ON data_sources
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'data_sources',
        NEW.source_id,
        'UPDATE',
        JSON_OBJECT(
            'source_name', OLD.source_name,
            'source_abbreviation', OLD.source_abbreviation,
            'is_official', OLD.is_official
        ),
        JSON_OBJECT(
            'source_name', NEW.source_name,
            'source_abbreviation', NEW.source_abbreviation,
            'is_official', NEW.is_official
        ),
        NOW()
    );
END//

CREATE TRIGGER trg_data_sources_before_delete
BEFORE DELETE ON data_sources
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'data_sources',
        OLD.source_id,
        'DELETE',
        JSON_OBJECT(
            'source_id', OLD.source_id,
            'source_name', OLD.source_name,
            'source_abbreviation', OLD.source_abbreviation
        ),
        NULL,
        NOW()
    );
END//

DELIMITER ;

-- ============================================================
-- INDICATOR CATEGORIES TRIGGERS
-- ============================================================
DROP TRIGGER IF EXISTS trg_categories_after_insert;
DROP TRIGGER IF EXISTS trg_categories_after_update;
DROP TRIGGER IF EXISTS trg_categories_before_delete;

DELIMITER //

CREATE TRIGGER trg_categories_after_insert
AFTER INSERT ON indicator_categories
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'indicator_categories',
        NEW.category_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'category_id', NEW.category_id,
            'category_name', NEW.category_name,
            'category_code', NEW.category_code,
            'is_active', NEW.is_active
        ),
        NOW()
    );
END//

CREATE TRIGGER trg_categories_after_update
AFTER UPDATE ON indicator_categories
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'indicator_categories',
        NEW.category_id,
        'UPDATE',
        JSON_OBJECT(
            'category_name', OLD.category_name,
            'category_code', OLD.category_code,
            'is_active', OLD.is_active
        ),
        JSON_OBJECT(
            'category_name', NEW.category_name,
            'category_code', NEW.category_code,
            'is_active', NEW.is_active
        ),
        NOW()
    );
END//

CREATE TRIGGER trg_categories_before_delete
BEFORE DELETE ON indicator_categories
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'indicator_categories',
        OLD.category_id,
        'DELETE',
        JSON_OBJECT(
            'category_id', OLD.category_id,
            'category_name', OLD.category_name,
            'category_code', OLD.category_code
        ),
        NULL,
        NOW()
    );
END//

DELIMITER ;

-- ============================================================
-- UNITS TRIGGERS
-- ============================================================
DROP TRIGGER IF EXISTS trg_units_after_insert;
DROP TRIGGER IF EXISTS trg_units_after_update;
DROP TRIGGER IF EXISTS trg_units_before_delete;

DELIMITER //

CREATE TRIGGER trg_units_after_insert
AFTER INSERT ON units
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'units',
        NEW.unit_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'unit_id', NEW.unit_id,
            'unit_name', NEW.unit_name,
            'unit_symbol', NEW.unit_symbol
        ),
        NOW()
    );
END//

CREATE TRIGGER trg_units_after_update
AFTER UPDATE ON units
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'units',
        NEW.unit_id,
        'UPDATE',
        JSON_OBJECT(
            'unit_name', OLD.unit_name,
            'unit_symbol', OLD.unit_symbol
        ),
        JSON_OBJECT(
            'unit_name', NEW.unit_name,
            'unit_symbol', NEW.unit_symbol
        ),
        NOW()
    );
END//

CREATE TRIGGER trg_units_before_delete
BEFORE DELETE ON units
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'units',
        OLD.unit_id,
        'DELETE',
        JSON_OBJECT(
            'unit_id', OLD.unit_id,
            'unit_name', OLD.unit_name,
            'unit_symbol', OLD.unit_symbol
        ),
        NULL,
        NOW()
    );
END//

DELIMITER ;

-- ============================================================
-- FISCAL YEARS TRIGGERS
-- ============================================================
DROP TRIGGER IF EXISTS trg_fiscal_years_after_insert;
DROP TRIGGER IF EXISTS trg_fiscal_years_after_update;
DROP TRIGGER IF EXISTS trg_fiscal_years_before_delete;

DELIMITER //

CREATE TRIGGER trg_fiscal_years_after_insert
AFTER INSERT ON fiscal_years
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'fiscal_years',
        NEW.fy_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'fy_id', NEW.fy_id,
            'fiscal_year', NEW.fiscal_year,
            'start_date', NEW.start_date,
            'end_date', NEW.end_date,
            'calendar_year', NEW.calendar_year,
            'is_projected', NEW.is_projected
        ),
        NOW()
    );
END//

CREATE TRIGGER trg_fiscal_years_after_update
AFTER UPDATE ON fiscal_years
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'fiscal_years',
        NEW.fy_id,
        'UPDATE',
        JSON_OBJECT(
            'fiscal_year', OLD.fiscal_year,
            'start_date', OLD.start_date,
            'end_date', OLD.end_date,
            'is_projected', OLD.is_projected
        ),
        JSON_OBJECT(
            'fiscal_year', NEW.fiscal_year,
            'start_date', NEW.start_date,
            'end_date', NEW.end_date,
            'is_projected', NEW.is_projected
        ),
        NOW()
    );
END//

CREATE TRIGGER trg_fiscal_years_before_delete
BEFORE DELETE ON fiscal_years
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'fiscal_years',
        OLD.fy_id,
        'DELETE',
        JSON_OBJECT(
            'fy_id', OLD.fy_id,
            'fiscal_year', OLD.fiscal_year,
            'start_date', OLD.start_date,
            'end_date', OLD.end_date
        ),
        NULL,
        NOW()
    );
END//

DELIMITER ;

-- ============================================================
-- USER ROLES TRIGGERS
-- ============================================================
DROP TRIGGER IF EXISTS trg_user_roles_after_insert;
DROP TRIGGER IF EXISTS trg_user_roles_after_update;
DROP TRIGGER IF EXISTS trg_user_roles_before_delete;

DELIMITER //

CREATE TRIGGER trg_user_roles_after_insert
AFTER INSERT ON user_roles
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'user_roles',
        NEW.role_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'role_id', NEW.role_id,
            'role_name', NEW.role_name,
            'can_view', NEW.can_view,
            'can_edit', NEW.can_edit,
            'can_delete', NEW.can_delete,
            'can_approve', NEW.can_approve
        ),
        NOW()
    );
END//

CREATE TRIGGER trg_user_roles_after_update
AFTER UPDATE ON user_roles
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'user_roles',
        NEW.role_id,
        'UPDATE',
        JSON_OBJECT(
            'role_name', OLD.role_name,
            'can_view', OLD.can_view,
            'can_edit', OLD.can_edit,
            'can_delete', OLD.can_delete,
            'can_approve', OLD.can_approve
        ),
        JSON_OBJECT(
            'role_name', NEW.role_name,
            'can_view', NEW.can_view,
            'can_edit', NEW.can_edit,
            'can_delete', NEW.can_delete,
            'can_approve', NEW.can_approve
        ),
        NOW()
    );
END//

CREATE TRIGGER trg_user_roles_before_delete
BEFORE DELETE ON user_roles
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'user_roles',
        OLD.role_id,
        'DELETE',
        JSON_OBJECT(
            'role_id', OLD.role_id,
            'role_name', OLD.role_name
        ),
        NULL,
        NOW()
    );
END//

DELIMITER ;

-- ============================================================
-- DATA UPDATE REQUESTS TRIGGERS
-- ============================================================
DROP TRIGGER IF EXISTS trg_data_update_requests_after_insert;
DROP TRIGGER IF EXISTS trg_data_update_requests_after_update;

DELIMITER //

CREATE TRIGGER trg_data_update_requests_after_insert
AFTER INSERT ON data_update_requests
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'data_update_requests',
        NEW.request_id,
        'INSERT',
        NULL,
        JSON_OBJECT(
            'request_id', NEW.request_id,
            'data_id', NEW.data_id,
            'submitted_by', NEW.submitted_by,
            'status', NEW.status,
            'proposed_value', NEW.proposed_value
        ),
        NOW()
    );
END//

CREATE TRIGGER trg_data_update_requests_after_update
AFTER UPDATE ON data_update_requests
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, record_id, action_type, old_values, new_values, changed_at)
    VALUES (
        'data_update_requests',
        NEW.request_id,
        'UPDATE',
        JSON_OBJECT(
            'status', OLD.status
        ),
        JSON_OBJECT(
            'status', NEW.status,
            'reviewed_by', NEW.reviewed_by,
            'review_comment', NEW.review_comment
        ),
        NOW()
    );
END//

DELIMITER ;

-- ============================================================
-- VERIFY ALL TRIGGERS
-- ============================================================
SELECT 
    TRIGGER_NAME,
    EVENT_OBJECT_TABLE,
    EVENT_MANIPULATION
FROM INFORMATION_SCHEMA.TRIGGERS 
WHERE EVENT_OBJECT_SCHEMA = 'pe_database'
ORDER BY EVENT_OBJECT_TABLE, EVENT_MANIPULATION;
