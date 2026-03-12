
USE pe_database;

-- ==============================================================================
-- SECTOR 19: REAL SECTOR (Indicators 101-106)
-- ==============================================================================

INSERT INTO indicators (indicator_id, indicator_name, indicator_code, indicator_description, sector_id, category_id, unit_id, is_active) VALUES
(101, 'Real GDP', 'REAL_GDP', 'Gross Domestic Product at constant prices', 19, 1, 1, 1),
(102, 'Real GDP Growth', 'REAL_GDP_GR', 'Annual growth rate of real GDP', 19, 2, 5, 1),
(103, 'Agriculture Value Added', 'AGRI_VA', 'Value added by agriculture sector', 19, 1, 1, 1),
(104, 'Industry Value Added', 'IND_VA', 'Value added by industrial sector', 19, 1, 1, 1),
(105, 'Services Value Added', 'SERV_VA', 'Value added by services sector', 19, 1, 1, 1),
(106, 'Private Consumption', 'PRIV_CONS', 'Private final consumption expenditure', 19, 1, 1, 1);

-- Data for Real Sector indicators
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 101, fy_id, 
    ROUND(40 * POWER(1.045, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(4.5 + (RAND() - 0.5) * 6, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 102, fy_id, 
    ROUND(4.5 + (RAND() - 0.5) * 6, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 103, fy_id, 
    ROUND(15 * POWER(1.035, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(3.5 + (RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 104, fy_id, 
    ROUND(10 * POWER(1.05, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(5 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 105, fy_id, 
    ROUND(15 * POWER(1.055, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(5.5 + (RAND() - 0.5) * 6, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 106, fy_id, 
    ROUND(35 * POWER(1.12, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(10 + (RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 20: MONETARY SECTOR (Indicators 107-112)
-- ==============================================================================

INSERT INTO indicators (indicator_id, indicator_name, indicator_code, indicator_description, sector_id, category_id, unit_id, is_active) VALUES
(107, 'Reserve Money (M0)', 'M0', 'Currency in circulation plus bank reserves', 20, 1, 1, 1),
(108, 'Narrow Money (M1)', 'M1', 'Currency plus demand deposits', 20, 1, 1, 1),
(109, 'Currency in Circulation', 'CIC', 'Total currency in circulation', 20, 1, 1, 1),
(110, 'Bank Deposits', 'BANK_DEP', 'Total deposits in scheduled banks', 20, 1, 1, 1),
(111, 'Bank Credit', 'BANK_CREDIT', 'Total credit by scheduled banks', 20, 1, 1, 1),
(112, 'SBP Total Assets', 'SBP_ASSETS', 'Total assets of State Bank of Pakistan', 20, 1, 1, 1);

-- Data for Monetary Sector indicators
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 107, fy_id, 
    ROUND(8 * POWER(1.14, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(13 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 108, fy_id, 
    ROUND(12 * POWER(1.13, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(12 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 109, fy_id, 
    ROUND(5 * POWER(1.12, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(11 + (RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 110, fy_id, 
    ROUND(18 * POWER(1.145, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(14 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 111, fy_id, 
    ROUND(12 * POWER(1.14, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(13 + (RAND() - 0.5) * 14, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 112, fy_id, 
    ROUND(10 * POWER(1.15, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(14 + (RAND() - 0.5) * 12, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 21: EXTERNAL SECTOR (Indicators 113-118)
-- ==============================================================================

INSERT INTO indicators (indicator_id, indicator_name, indicator_code, indicator_description, sector_id, category_id, unit_id, is_active) VALUES
(113, 'Balance of Payments', 'BOP', 'Overall balance of payments', 21, 1, 4, 1),
(114, 'Financial Account', 'FIN_ACC', 'Net financial account balance', 21, 1, 4, 1),
(115, 'Capital Account', 'CAP_ACC', 'Net capital account balance', 21, 1, 4, 1),
(116, 'External Liabilities', 'EXT_LIAB', 'Total external liabilities', 21, 1, 4, 1),
(117, 'External Assets', 'EXT_ASSETS', 'Total external assets', 21, 1, 4, 1),
(118, 'Net International Investment Position', 'NET_IIP', 'Net IIP of Pakistan', 21, 1, 4, 1);

-- Data for External Sector indicators
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 113, fy_id, 
    ROUND(-100 * POWER(1.04, fy_id - 1) + (RAND() - 0.5) * 400, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 60, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 114, fy_id, 
    ROUND(200 * POWER(1.05, fy_id - 1) * (0.5 + RAND()), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 50, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 115, fy_id, 
    ROUND(50 + (RAND() - 0.5) * 100, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 40, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 116, fy_id, 
    ROUND(8 * POWER(1.08, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(7 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 117, fy_id, 
    ROUND(2 * POWER(1.06, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(5 + (RAND() - 0.5) * 20, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 118, fy_id, 
    ROUND(-6 * POWER(1.07, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 15, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 22: INDUSTRY (Indicators 119-124)
-- ==============================================================================

INSERT INTO indicators (indicator_id, indicator_name, indicator_code, indicator_description, sector_id, category_id, unit_id, is_active) VALUES
(119, 'Industry Share in GDP', 'IND_GDP_SH', 'Industrial sector share in GDP', 22, 2, 5, 1),
(120, 'Textile Production Index', 'TEXTILE', 'Index of textile production', 22, 1, 1, 1),
(121, 'Cement Production', 'CEMENT', 'Annual cement production', 22, 1, 1, 1),
(122, 'Steel Production', 'STEEL', 'Annual steel production', 22, 1, 1, 1),
(123, 'Fertilizer Production', 'FERTILIZER', 'Annual fertilizer production', 22, 1, 1, 1),
(124, 'Automobile Production', 'AUTO_PROD', 'Annual automobile production', 22, 1, 1, 1);

-- Data for Industry indicators
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 119, fy_id, 
    ROUND(20 + fy_id * 0.1 + (RAND() - 0.5) * 3, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 4, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 120, fy_id, 
    ROUND(50 * POWER(1.03, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(3 + (RAND() - 0.5) * 12, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 121, fy_id, 
    ROUND(2 * POWER(1.06, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(5 + (RAND() - 0.5) * 15, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 122, fy_id, 
    ROUND(0.3 * POWER(1.05, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(4 + (RAND() - 0.5) * 20, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 123, fy_id, 
    ROUND(0.5 * POWER(1.04, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(3 + (RAND() - 0.5) * 12, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 124, fy_id, 
    CASE 
        WHEN fy_id < 15 THEN ROUND(5 + fy_id * 2, 2)
        ELSE ROUND(30 * POWER(1.08, fy_id - 15), 2)
    END,
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(6 + (RAND() - 0.5) * 25, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 23: INFRASTRUCTURE (Indicators 125-130)
-- ==============================================================================

INSERT INTO indicators (indicator_id, indicator_name, indicator_code, indicator_description, sector_id, category_id, unit_id, is_active) VALUES
(125, 'National Highways', 'HIGHWAYS', 'Total national highway network', 23, 1, 1, 1),
(126, 'Port Handling Capacity', 'PORTS_CAP', 'Annual port cargo handling capacity', 23, 1, 1, 1),
(127, 'Number of Airports', 'AIRPORTS', 'Total operational airports', 23, 1, 1, 1),
(128, 'Power Generation Capacity', 'POWER_CAP', 'Installed power generation capacity', 23, 1, 1, 1),
(129, 'Access to Safe Water', 'WATER_ACC', 'Population with access to safe water', 23, 2, 5, 1),
(130, 'Access to Sanitation', 'SANITATION', 'Population with access to sanitation', 23, 2, 5, 1);

-- Data for Infrastructure indicators
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 125, fy_id, 
    ROUND(5000 + fy_id * 200 + (RAND() - 0.5) * 500, 0),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(2 + (RAND() - 0.5) * 3, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 126, fy_id, 
    ROUND(10 * POWER(1.04, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(4 + (RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 127, fy_id, 
    ROUND(20 + fy_id * 0.5 + (RAND() - 0.5) * 5, 0),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 6, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 128, fy_id, 
    ROUND(1500 * POWER(1.05, fy_id - 1), 0),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(5 + (RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 129, fy_id, 
    ROUND(35 + fy_id * 0.8, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(1.5 + (RAND() - 0.5) * 2, 2) END
FROM fiscal_years ORDER BY fy_id;

INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 130, fy_id, 
    ROUND(20 + fy_id * 0.9, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(2 + (RAND() - 0.5) * 2, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- VERIFY DATA POPULATION
-- ==============================================================================

SELECT 'Additional Sectors Data Population Complete!' AS Status;

SELECT 
    s.sector_name,
    COUNT(DISTINCT i.indicator_id) AS indicators,
    COUNT(ed.data_id) AS total_records
FROM sectors s
LEFT JOIN indicators i ON s.sector_id = i.sector_id
LEFT JOIN economic_data ed ON i.indicator_id = ed.indicator_id
WHERE s.sector_id IN (19, 20, 21, 22, 23)
GROUP BY s.sector_id, s.sector_name
ORDER BY s.sector_id;

SELECT 'Total records in database:' AS Info, COUNT(*) AS Count FROM economic_data;
SELECT 'Total indicators in database:' AS Info, COUNT(*) AS Count FROM indicators;
