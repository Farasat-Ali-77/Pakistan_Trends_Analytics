
-- Create Database
DROP DATABASE IF EXISTS pe_database;
CREATE DATABASE pe_database CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE pe_database;

-- ============================================================
-- SECTION 1: CORE TABLES (Normalized - 3NF)
-- ============================================================

-- 1.1 User Roles Table (Lookup Table)
CREATE TABLE user_roles (
    role_id INT PRIMARY KEY AUTO_INCREMENT,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    role_description VARCHAR(255),
    can_view BOOLEAN DEFAULT TRUE,
    can_edit BOOLEAN DEFAULT FALSE,
    can_delete BOOLEAN DEFAULT FALSE,
    can_approve BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 1.2 Users Table
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    role_id INT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES user_roles(role_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_users_role (role_id),
    INDEX idx_users_active (is_active)
) ENGINE=InnoDB;

-- 1.3 Economic Sectors Table
CREATE TABLE sectors (
    sector_id INT PRIMARY KEY AUTO_INCREMENT,
    sector_name VARCHAR(100) NOT NULL UNIQUE,
    sector_code VARCHAR(20) NOT NULL UNIQUE,
    sector_description TEXT,
    parent_sector_id INT NULL,
    display_order INT DEFAULT 0,
    icon_class VARCHAR(50),
    color_code VARCHAR(7),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_sector_id) REFERENCES sectors(sector_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_sectors_parent (parent_sector_id),
    INDEX idx_sectors_order (display_order)
) ENGINE=InnoDB;

-- 1.4 Indicator Categories Table
CREATE TABLE indicator_categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    category_code VARCHAR(20) NOT NULL UNIQUE,
    category_description TEXT,
    display_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 1.5 Units of Measurement Table
CREATE TABLE units (
    unit_id INT PRIMARY KEY AUTO_INCREMENT,
    unit_name VARCHAR(50) NOT NULL UNIQUE,
    unit_symbol VARCHAR(20) NOT NULL,
    unit_description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 1.6 Data Sources Table
CREATE TABLE data_sources (
    source_id INT PRIMARY KEY AUTO_INCREMENT,
    source_name VARCHAR(255) NOT NULL,
    source_abbreviation VARCHAR(50),
    source_url VARCHAR(500),
    source_description TEXT,
    is_official BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 1.7 Economic Indicators Table
CREATE TABLE indicators (
    indicator_id INT PRIMARY KEY AUTO_INCREMENT,
    indicator_name VARCHAR(255) NOT NULL,
    indicator_code VARCHAR(50) NOT NULL UNIQUE,
    indicator_description TEXT,
    sector_id INT NOT NULL,
    category_id INT NOT NULL,
    unit_id INT NOT NULL,
    source_id INT,
    frequency ENUM('annual', 'quarterly', 'monthly', 'daily') DEFAULT 'annual',
    aggregation_method ENUM('sum', 'average', 'end_period', 'growth_rate') DEFAULT 'sum',
    decimal_places INT DEFAULT 2,
    is_percentage BOOLEAN DEFAULT FALSE,
    is_currency BOOLEAN DEFAULT FALSE,
    currency_code VARCHAR(3) DEFAULT 'PKR',
    is_active BOOLEAN DEFAULT TRUE,
    display_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (sector_id) REFERENCES sectors(sector_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (category_id) REFERENCES indicator_categories(category_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (unit_id) REFERENCES units(unit_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (source_id) REFERENCES data_sources(source_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_indicators_sector (sector_id),
    INDEX idx_indicators_category (category_id),
    INDEX idx_indicators_active (is_active),
    FULLTEXT INDEX idx_indicators_search (indicator_name, indicator_description)
) ENGINE=InnoDB;

-- 1.8 Fiscal Years Table
CREATE TABLE fiscal_years (
    fy_id INT PRIMARY KEY AUTO_INCREMENT,
    fiscal_year VARCHAR(10) NOT NULL UNIQUE,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    calendar_year INT NOT NULL,
    is_projected BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_fy_year (calendar_year),
    INDEX idx_fy_projected (is_projected)
) ENGINE=InnoDB;

-- 1.9 Economic Data Table (Main Data Table)
CREATE TABLE economic_data (
    data_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    indicator_id INT NOT NULL,
    fy_id INT NOT NULL,
    data_value DECIMAL(20, 4),
    previous_value DECIMAL(20, 4),
    growth_rate DECIMAL(10, 4),
    is_estimated BOOLEAN DEFAULT FALSE,
    is_revised BOOLEAN DEFAULT FALSE,
    revision_note VARCHAR(500),
    source_id INT,
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (indicator_id) REFERENCES indicators(indicator_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (fy_id) REFERENCES fiscal_years(fy_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (source_id) REFERENCES data_sources(source_id) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    UNIQUE KEY uk_indicator_fy (indicator_id, fy_id),
    INDEX idx_data_indicator (indicator_id),
    INDEX idx_data_fy (fy_id),
    INDEX idx_data_value (data_value)
) ENGINE=InnoDB;

-- ============================================================
-- SECTION 2: APPROVAL WORKFLOW TABLES
-- ============================================================

-- 2.1 Approval Status Lookup Table
CREATE TABLE approval_status (
    status_id INT PRIMARY KEY AUTO_INCREMENT,
    status_name VARCHAR(50) NOT NULL UNIQUE,
    status_description VARCHAR(255),
    status_color VARCHAR(7) DEFAULT '#6c757d'
) ENGINE=InnoDB;

-- 2.2 Data Change Requests Table
CREATE TABLE data_change_requests (
    request_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    data_id BIGINT NOT NULL,
    indicator_id INT NOT NULL,
    fy_id INT NOT NULL,
    current_value DECIMAL(20, 4),
    proposed_value DECIMAL(20, 4) NOT NULL,
    change_reason TEXT NOT NULL,
    status_id INT DEFAULT 1,
    requested_by INT NOT NULL,
    reviewed_by INT,
    review_notes TEXT,
    requested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMP NULL,
    FOREIGN KEY (data_id) REFERENCES economic_data(data_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (indicator_id) REFERENCES indicators(indicator_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (fy_id) REFERENCES fiscal_years(fy_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (status_id) REFERENCES approval_status(status_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (requested_by) REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (reviewed_by) REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_requests_status (status_id),
    INDEX idx_requests_requester (requested_by),
    INDEX idx_requests_date (requested_at)
) ENGINE=InnoDB;

-- 2.3 New Data Requests Table (For adding new data entries)
CREATE TABLE new_data_requests (
    request_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    indicator_id INT NOT NULL,
    fy_id INT NOT NULL,
    proposed_value DECIMAL(20, 4) NOT NULL,
    is_estimated BOOLEAN DEFAULT FALSE,
    request_reason TEXT NOT NULL,
    status_id INT DEFAULT 1,
    requested_by INT NOT NULL,
    reviewed_by INT,
    review_notes TEXT,
    requested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMP NULL,
    FOREIGN KEY (indicator_id) REFERENCES indicators(indicator_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (fy_id) REFERENCES fiscal_years(fy_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (status_id) REFERENCES approval_status(status_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (requested_by) REFERENCES users(user_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (reviewed_by) REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_new_requests_status (status_id),
    INDEX idx_new_requests_requester (requested_by)
) ENGINE=InnoDB;

-- ============================================================
-- SECTION 3: AUDIT AND LOGGING TABLES
-- ============================================================

-- 3.1 Audit Log Table
CREATE TABLE audit_log (
    log_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    table_name VARCHAR(100) NOT NULL,
    record_id BIGINT NOT NULL,
    action_type ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    old_values JSON,
    new_values JSON,
    changed_by INT,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45),
    user_agent VARCHAR(500),
    FOREIGN KEY (changed_by) REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_audit_table (table_name),
    INDEX idx_audit_record (record_id),
    INDEX idx_audit_action (action_type),
    INDEX idx_audit_date (changed_at),
    INDEX idx_audit_user (changed_by)
) ENGINE=InnoDB;

-- 3.2 User Activity Log
CREATE TABLE user_activity_log (
    activity_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    activity_type VARCHAR(100) NOT NULL,
    activity_description TEXT,
    page_url VARCHAR(500),
    ip_address VARCHAR(45),
    user_agent VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_activity_user (user_id),
    INDEX idx_activity_type (activity_type),
    INDEX idx_activity_date (created_at)
) ENGINE=InnoDB;

-- 3.3 Login History Table
CREATE TABLE login_history (
    login_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    login_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    logout_time TIMESTAMP NULL,
    ip_address VARCHAR(45),
    user_agent VARCHAR(500),
    login_status ENUM('success', 'failed', 'locked') NOT NULL,
    failure_reason VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_login_user (user_id),
    INDEX idx_login_time (login_time),
    INDEX idx_login_status (login_status)
) ENGINE=InnoDB;

-- ============================================================
-- SECTION 4: DASHBOARD AND REPORTING TABLES
-- ============================================================

-- 4.1 Dashboard Widgets Table
CREATE TABLE dashboard_widgets (
    widget_id INT PRIMARY KEY AUTO_INCREMENT,
    widget_name VARCHAR(100) NOT NULL,
    widget_type ENUM('card', 'chart', 'table', 'map') NOT NULL,
    chart_type VARCHAR(50),
    indicator_ids JSON,
    sector_id INT,
    display_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    config_json JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (sector_id) REFERENCES sectors(sector_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 4.2 Saved Reports Table
CREATE TABLE saved_reports (
    report_id INT PRIMARY KEY AUTO_INCREMENT,
    report_name VARCHAR(255) NOT NULL,
    report_description TEXT,
    user_id INT NOT NULL,
    sector_ids JSON,
    indicator_ids JSON,
    start_year INT,
    end_year INT,
    filters_json JSON,
    is_public BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_reports_user (user_id),
    INDEX idx_reports_public (is_public)
) ENGINE=InnoDB;

-- ============================================================
-- SECTION 5: DJANGO SESSION TABLE (Required for session management)
-- ============================================================

CREATE TABLE django_session (
    session_key VARCHAR(40) PRIMARY KEY,
    session_data LONGTEXT NOT NULL,
    expire_date DATETIME(6) NOT NULL,
    INDEX idx_session_expire (expire_date)
) ENGINE=InnoDB;

-- ============================================================
-- SECTION 6: INSERT DEFAULT DATA
-- ============================================================

-- Insert User Roles
INSERT INTO user_roles (role_name, role_description, can_view, can_edit, can_delete, can_approve) VALUES
('admin', 'System Administrator - Full Access', TRUE, TRUE, TRUE, TRUE),
('data_editor', 'Data Editor - Can propose changes', TRUE, TRUE, FALSE, FALSE),
('viewer', 'Viewer - Read Only Access', TRUE, FALSE, FALSE, FALSE);

-- Insert Approval Status
INSERT INTO approval_status (status_name, status_description, status_color) VALUES
('pending', 'Awaiting Review', '#ffc107'),
('approved', 'Approved and Applied', '#28a745'),
('rejected', 'Rejected by Admin', '#dc3545'),
('cancelled', 'Cancelled by Requester', '#6c757d');

-- Insert Units of Measurement
INSERT INTO units (unit_name, unit_symbol, unit_description) VALUES
('Billion PKR', 'Rs. Bn', 'Pakistan Rupees in Billions'),
('Million PKR', 'Rs. Mn', 'Pakistan Rupees in Millions'),
('Billion USD', '$ Bn', 'US Dollars in Billions'),
('Million USD', '$ Mn', 'US Dollars in Millions'),
('Percentage', '%', 'Percentage Value'),
('Thousand', '000', 'In Thousands'),
('Million', 'Mn', 'In Millions'),
('Number', 'No.', 'Count or Number'),
('Index', 'Idx', 'Index Value'),
('Ratio', 'Ratio', 'Ratio Value'),
('Per Capita', 'Per Cap', 'Per Person'),
('Tons', 'Tons', 'Metric Tons'),
('Million Tons', 'Mn Tons', 'Million Metric Tons'),
('Megawatts', 'MW', 'Power in Megawatts'),
('Kilometers', 'Km', 'Distance in Kilometers');

-- Insert Data Sources
INSERT INTO data_sources (source_name, source_abbreviation, source_url, is_official) VALUES
('Pakistan Bureau of Statistics', 'PBS', 'https://www.pbs.gov.pk/', TRUE),
('State Bank of Pakistan', 'SBP', 'https://www.sbp.org.pk/', TRUE),
('Ministry of Finance', 'MoF', 'https://www.finance.gov.pk/', TRUE),
('Federal Board of Revenue', 'FBR', 'https://www.fbr.gov.pk/', TRUE),
('Pakistan Economic Survey', 'PES', 'https://www.finance.gov.pk/survey_1920.html', TRUE),
('World Bank', 'WB', 'https://data.worldbank.org/', TRUE),
('International Monetary Fund', 'IMF', 'https://www.imf.org/', TRUE),
('Asian Development Bank', 'ADB', 'https://www.adb.org/', TRUE);

-- Insert Economic Sectors
INSERT INTO sectors (sector_name, sector_code, sector_description, parent_sector_id, display_order, icon_class, color_code) VALUES
('Overview', 'OVERVIEW', 'Economic Overview and Key Indicators', NULL, 1, 'fas fa-chart-line', '#2196F3'),
('Growth and Investment', 'GROWTH', 'GDP Growth and Investment Statistics', NULL, 2, 'fas fa-arrow-trend-up', '#4CAF50'),
('Agriculture', 'AGRI', 'Agricultural Sector Performance', NULL, 3, 'fas fa-wheat-awn', '#8BC34A'),
('Manufacturing and Mining', 'MANUF', 'Industrial Production and Mining', NULL, 4, 'fas fa-industry', '#FF9800'),
('Fiscal Development', 'FISCAL', 'Government Revenue and Expenditure', NULL, 5, 'fas fa-landmark', '#9C27B0'),
('Money and Credit', 'MONEY', 'Monetary Policy and Banking', NULL, 6, 'fas fa-coins', '#FFD700'),
('Capital Markets', 'CAPITAL', 'Stock Market and Corporate Sector', NULL, 7, 'fas fa-chart-bar', '#E91E63'),
('Inflation', 'INFLATION', 'Price Indices and Inflation', NULL, 8, 'fas fa-percentage', '#F44336'),
('Trade and Payments', 'TRADE', 'Imports, Exports, and Balance of Payments', NULL, 9, 'fas fa-ship', '#00BCD4'),
('Public Debt', 'DEBT', 'Government Debt Statistics', NULL, 10, 'fas fa-file-invoice-dollar', '#795548'),
('Education', 'EDU', 'Education Sector Statistics', NULL, 11, 'fas fa-graduation-cap', '#3F51B5'),
('Health and Nutrition', 'HEALTH', 'Health Sector Indicators', NULL, 12, 'fas fa-heartbeat', '#E91E63'),
('Population and Employment', 'POP', 'Demographics and Labor Statistics', NULL, 13, 'fas fa-users', '#607D8B'),
('Transport and Communications', 'TRANSPORT', 'Infrastructure and Connectivity', NULL, 14, 'fas fa-road', '#FF5722'),
('Energy', 'ENERGY', 'Power and Energy Sector', NULL, 15, 'fas fa-bolt', '#FFC107'),
('Information Technology', 'IT', 'IT and Telecom Sector', NULL, 16, 'fas fa-laptop-code', '#673AB7'),
('Social Protection', 'SOCIAL', 'Social Safety Nets', NULL, 17, 'fas fa-hand-holding-heart', '#009688'),
('Climate Change', 'CLIMATE', 'Environmental and Climate Indicators', NULL, 18, 'fas fa-leaf', '#4CAF50');

-- Insert Indicator Categories
INSERT INTO indicator_categories (category_name, category_code, category_description, display_order) VALUES
('Key Indicators', 'KEY', 'Primary Economic Indicators', 1),
('Growth Rates', 'GROWTH', 'Annual Growth Rate Indicators', 2),
('Share in GDP', 'GDP_SHARE', 'Sectoral Share in GDP', 3),
('Trade Statistics', 'TRADE', 'Import and Export Data', 4),
('Monetary Indicators', 'MONETARY', 'Money Supply and Banking', 5),
('Fiscal Indicators', 'FISCAL', 'Revenue and Expenditure', 6),
('Price Indices', 'PRICE', 'Inflation and Price Data', 7),
('Employment', 'EMPLOY', 'Labor and Employment Data', 8),
('Social Indicators', 'SOCIAL', 'Social Development Metrics', 9),
('Production', 'PROD', 'Production and Output Data', 10);

-- Insert Fiscal Years (1970-2025)
DELIMITER //
CREATE PROCEDURE insert_fiscal_years()
BEGIN
    DECLARE year_counter INT DEFAULT 1970;
    WHILE year_counter <= 2025 DO
        INSERT INTO fiscal_years (fiscal_year, start_date, end_date, calendar_year, is_projected)
        VALUES (
            CONCAT(year_counter, '-', SUBSTR(year_counter + 1, 3, 2)),
            CONCAT(year_counter, '-07-01'),
            CONCAT(year_counter + 1, '-06-30'),
            year_counter,
            CASE WHEN year_counter >= 2024 THEN TRUE ELSE FALSE END
        );
        SET year_counter = year_counter + 1;
    END WHILE;
END//
DELIMITER ;

CALL insert_fiscal_years();
DROP PROCEDURE insert_fiscal_years;

-- Insert Default Admin User (Password: admin123 - hashed with SHA256)
INSERT INTO users (username, email, password_hash, first_name, last_name, role_id) VALUES
('admin', 'admin@pe-database.pk', SHA2('admin123', 256), 'System', 'Administrator', 1),
('editor', 'editor@pe-database.pk', SHA2('editor123', 256), 'Data', 'Editor', 2),
('viewer', 'viewer@pe-database.pk', SHA2('viewer123', 256), 'Public', 'Viewer', 3);

-- Insert Economic Indicators
INSERT INTO indicators (indicator_name, indicator_code, sector_id, category_id, unit_id, source_id, frequency, is_percentage, display_order) VALUES
-- Overview Indicators
('Gross Domestic Product (GDP)', 'GDP_TOTAL', 1, 1, 1, 3, 'annual', FALSE, 1),
('GDP Growth Rate', 'GDP_GROWTH', 1, 2, 5, 3, 'annual', TRUE, 2),
('GDP Per Capita', 'GDP_PERCAP', 1, 1, 4, 3, 'annual', FALSE, 3),
('Population', 'POPULATION', 1, 1, 7, 1, 'annual', FALSE, 4),
('Inflation Rate (CPI)', 'CPI_INFLATION', 1, 7, 5, 1, 'annual', TRUE, 5),

-- Growth and Investment
('Agriculture Growth', 'AGRI_GROWTH', 2, 2, 5, 3, 'annual', TRUE, 1),
('Industry Growth', 'IND_GROWTH', 2, 2, 5, 3, 'annual', TRUE, 2),
('Services Growth', 'SERV_GROWTH', 2, 2, 5, 3, 'annual', TRUE, 3),
('Total Investment (% of GDP)', 'INVEST_GDP', 2, 3, 5, 3, 'annual', TRUE, 4),
('Fixed Investment', 'FIXED_INVEST', 2, 1, 1, 3, 'annual', FALSE, 5),
('Foreign Direct Investment', 'FDI', 2, 1, 4, 2, 'annual', FALSE, 6),
('Gross Fixed Capital Formation', 'GFCF', 2, 1, 1, 3, 'annual', FALSE, 7),
('National Savings (% of GDP)', 'SAVINGS_GDP', 2, 3, 5, 3, 'annual', TRUE, 8),

-- Agriculture Sector
('Agriculture Share in GDP', 'AGRI_GDP_SHARE', 3, 3, 5, 3, 'annual', TRUE, 1),
('Wheat Production', 'WHEAT_PROD', 3, 10, 13, 1, 'annual', FALSE, 2),
('Rice Production', 'RICE_PROD', 3, 10, 13, 1, 'annual', FALSE, 3),
('Cotton Production', 'COTTON_PROD', 3, 10, 13, 1, 'annual', FALSE, 4),
('Sugarcane Production', 'SUGAR_PROD', 3, 10, 13, 1, 'annual', FALSE, 5),
('Livestock Growth', 'LIVESTOCK_GROWTH', 3, 2, 5, 1, 'annual', TRUE, 6),

-- Manufacturing and Mining
('Manufacturing Share in GDP', 'MANUF_GDP_SHARE', 4, 3, 5, 3, 'annual', TRUE, 1),
('Large Scale Manufacturing Growth', 'LSM_GROWTH', 4, 2, 5, 1, 'annual', TRUE, 2),
('Small Scale Manufacturing Growth', 'SSM_GROWTH', 4, 2, 5, 1, 'annual', TRUE, 3),
('Mining and Quarrying Growth', 'MINING_GROWTH', 4, 2, 5, 1, 'annual', TRUE, 4),
('Construction Growth', 'CONST_GROWTH', 4, 2, 5, 1, 'annual', TRUE, 5),

-- Fiscal Development
('Total Revenue', 'TOTAL_REV', 5, 6, 1, 4, 'annual', FALSE, 1),
('Tax Revenue', 'TAX_REV', 5, 6, 1, 4, 'annual', FALSE, 2),
('Non-Tax Revenue', 'NONTAX_REV', 5, 6, 1, 4, 'annual', FALSE, 3),
('Total Expenditure', 'TOTAL_EXP', 5, 6, 1, 3, 'annual', FALSE, 4),
('Current Expenditure', 'CURR_EXP', 5, 6, 1, 3, 'annual', FALSE, 5),
('Development Expenditure', 'DEV_EXP', 5, 6, 1, 3, 'annual', FALSE, 6),
('Fiscal Deficit (% of GDP)', 'FISCAL_DEF', 5, 6, 5, 3, 'annual', TRUE, 7),
('Primary Balance (% of GDP)', 'PRIM_BAL', 5, 6, 5, 3, 'annual', TRUE, 8),

-- Money and Credit
('Money Supply (M2)', 'M2', 6, 5, 1, 2, 'annual', FALSE, 1),
('M2 Growth', 'M2_GROWTH', 6, 5, 5, 2, 'annual', TRUE, 2),
('Private Sector Credit', 'PRIV_CREDIT', 6, 5, 1, 2, 'annual', FALSE, 3),
('Policy Rate', 'POLICY_RATE', 6, 5, 5, 2, 'annual', TRUE, 4),
('Exchange Rate (PKR/USD)', 'EX_RATE', 6, 5, 10, 2, 'annual', FALSE, 5),
('Foreign Exchange Reserves', 'FX_RESERVES', 6, 5, 3, 2, 'annual', FALSE, 6),

-- Capital Markets
('KSE-100 Index', 'KSE100', 7, 1, 9, 2, 'annual', FALSE, 1),
('Market Capitalization', 'MKT_CAP', 7, 1, 3, 2, 'annual', FALSE, 2),
('Listed Companies', 'LISTED_CO', 7, 1, 8, 2, 'annual', FALSE, 3),

-- Inflation
('Consumer Price Index', 'CPI', 8, 7, 9, 1, 'annual', FALSE, 1),
('Wholesale Price Index', 'WPI', 8, 7, 9, 1, 'annual', FALSE, 2),
('Food Inflation', 'FOOD_INF', 8, 7, 5, 1, 'annual', TRUE, 3),
('Non-Food Inflation', 'NFOOD_INF', 8, 7, 5, 1, 'annual', TRUE, 4),
('Core Inflation', 'CORE_INF', 8, 7, 5, 1, 'annual', TRUE, 5),

-- Trade and Payments
('Total Exports', 'EXPORTS', 9, 4, 3, 2, 'annual', FALSE, 1),
('Total Imports', 'IMPORTS', 9, 4, 3, 2, 'annual', FALSE, 2),
('Trade Balance', 'TRADE_BAL', 9, 4, 3, 2, 'annual', FALSE, 3),
('Current Account Balance', 'CAB', 9, 4, 3, 2, 'annual', FALSE, 4),
('Remittances', 'REMIT', 9, 4, 3, 2, 'annual', FALSE, 5),
('Terms of Trade', 'TOT', 9, 4, 9, 2, 'annual', FALSE, 6),

-- Public Debt
('Total Public Debt', 'TOTAL_DEBT', 10, 1, 1, 3, 'annual', FALSE, 1),
('Domestic Debt', 'DOM_DEBT', 10, 1, 1, 3, 'annual', FALSE, 2),
('External Debt', 'EXT_DEBT', 10, 1, 3, 3, 'annual', FALSE, 3),
('Debt to GDP Ratio', 'DEBT_GDP', 10, 3, 5, 3, 'annual', TRUE, 4),
('Debt Servicing', 'DEBT_SERV', 10, 1, 1, 3, 'annual', FALSE, 5),

-- Education
('Literacy Rate', 'LITERACY', 11, 9, 5, 1, 'annual', TRUE, 1),
('Primary Enrollment', 'PRIM_ENROLL', 11, 9, 7, 1, 'annual', FALSE, 2),
('Secondary Enrollment', 'SEC_ENROLL', 11, 9, 7, 1, 'annual', FALSE, 3),
('Higher Education Enrollment', 'HIGH_ENROLL', 11, 9, 6, 1, 'annual', FALSE, 4),
('Education Expenditure (% of GDP)', 'EDU_EXP_GDP', 11, 9, 5, 3, 'annual', TRUE, 5),

-- Health
('Life Expectancy', 'LIFE_EXP', 12, 9, 8, 1, 'annual', FALSE, 1),
('Infant Mortality Rate', 'INF_MORT', 12, 9, 10, 1, 'annual', FALSE, 2),
('Health Expenditure (% of GDP)', 'HEALTH_EXP_GDP', 12, 9, 5, 3, 'annual', TRUE, 3),
('Hospital Beds (per 1000)', 'HOSP_BEDS', 12, 9, 10, 1, 'annual', FALSE, 4),
('Physicians (per 1000)', 'PHYSICIANS', 12, 9, 10, 1, 'annual', FALSE, 5),

-- Population and Employment
('Population Growth Rate', 'POP_GROWTH', 13, 2, 5, 1, 'annual', TRUE, 1),
('Urban Population (%)', 'URBAN_POP', 13, 9, 5, 1, 'annual', TRUE, 2),
('Labor Force', 'LABOR_FORCE', 13, 8, 7, 1, 'annual', FALSE, 3),
('Employment Rate', 'EMPLOY_RATE', 13, 8, 5, 1, 'annual', TRUE, 4),
('Unemployment Rate', 'UNEMP_RATE', 13, 8, 5, 1, 'annual', TRUE, 5),
('Labor Force Participation Rate', 'LFPR', 13, 8, 5, 1, 'annual', TRUE, 6),

-- Transport
('Road Network', 'ROADS', 14, 1, 15, 1, 'annual', FALSE, 1),
('Railway Track', 'RAILWAY', 14, 1, 15, 1, 'annual', FALSE, 2),
('Registered Vehicles', 'VEHICLES', 14, 1, 7, 1, 'annual', FALSE, 3),
('Air Passengers', 'AIR_PASS', 14, 1, 7, 1, 'annual', FALSE, 4),

-- Energy
('Total Energy Supply', 'ENERGY_SUPPLY', 15, 1, 14, 1, 'annual', FALSE, 1),
('Electricity Generation', 'ELEC_GEN', 15, 10, 14, 1, 'annual', FALSE, 2),
('Per Capita Energy Consumption', 'ENERGY_PERCAP', 15, 1, 8, 1, 'annual', FALSE, 3),
('Oil Imports', 'OIL_IMPORTS', 15, 4, 3, 2, 'annual', FALSE, 4),

-- IT and Telecom
('IT Exports', 'IT_EXPORTS', 16, 4, 3, 2, 'annual', FALSE, 1),
('Mobile Subscribers', 'MOBILE_SUBS', 16, 1, 7, 1, 'annual', FALSE, 2),
('Internet Users', 'INTERNET', 16, 1, 7, 1, 'annual', FALSE, 3),
('Teledensity', 'TELEDENSITY', 16, 1, 5, 1, 'annual', TRUE, 4),

-- Social Protection
('Social Protection Spending', 'SOC_PROT_EXP', 17, 6, 1, 3, 'annual', FALSE, 1),
('BISP Beneficiaries', 'BISP_BENEF', 17, 9, 7, 3, 'annual', FALSE, 2),
('Poverty Rate', 'POVERTY_RATE', 17, 9, 5, 1, 'annual', TRUE, 3),

-- Climate Change
('CO2 Emissions', 'CO2_EMIT', 18, 1, 13, 6, 'annual', FALSE, 1),
('Forest Cover (%)', 'FOREST', 18, 9, 5, 1, 'annual', TRUE, 2),
('Renewable Energy Share', 'RENEW_SHARE', 18, 9, 5, 1, 'annual', TRUE, 3);

SELECT 'Database pe_database created successfully with all tables, indexes, and initial data!' AS Status;
