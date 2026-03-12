
USE pe_database;

-- =====================================================
-- LOOKUP DATA
-- =====================================================

-- User Roles
INSERT IGNORE INTO user_roles (role_name, role_description, can_view, can_edit, can_delete, can_approve) VALUES
('Admin', 'Full system access with all permissions', TRUE, TRUE, TRUE, TRUE),
('Data Editor', 'Can view and propose data changes for approval', TRUE, TRUE, FALSE, FALSE),
('Viewer', 'Read-only access to public data', TRUE, FALSE, FALSE, FALSE);

-- Default Admin User (password: admin123)
INSERT IGNORE INTO users (username, password_hash, email, first_name, last_name, role_id, is_active) VALUES
('admin', SHA2('admin123', 256), 'admin@finance.gov.pk', 'System', 'Administrator', 1, TRUE),
('editor1', SHA2('editor123', 256), 'editor@finance.gov.pk', 'Data', 'Editor', 2, TRUE),
('viewer1', SHA2('viewer123', 256), 'viewer@finance.gov.pk', 'Public', 'User', 3, TRUE);

-- Units of Measurement
INSERT IGNORE INTO units (unit_name, unit_symbol, unit_description) VALUES
('Pakistani Rupee Billion', 'PKR Bn', 'Value in billion Pakistani Rupees'),
('Pakistani Rupee Million', 'PKR Mn', 'Value in million Pakistani Rupees'),
('Pakistani Rupee Trillion', 'PKR Tn', 'Value in trillion Pakistani Rupees'),
('US Dollar Billion', 'USD Bn', 'Value in billion US Dollars'),
('US Dollar Million', 'USD Mn', 'Value in million US Dollars'),
('Percentage', '%', 'Percentage value'),
('Percentage of GDP', '% GDP', 'Percentage of Gross Domestic Product'),
('Million Metric Tons', 'MMT', 'Volume in million metric tons'),
('Thousand Metric Tons', 'TMT', 'Volume in thousand metric tons'),
('Million Bales', 'M Bales', 'Cotton production in million bales'),
('Index Points', 'Index', 'Index value'),
('Number', 'Nos.', 'Count or number'),
('Million', 'M', 'Million units'),
('Billion', 'Bn', 'Billion units');

-- Data Sources
INSERT IGNORE INTO data_sources (source_name, source_abbreviation, source_url, source_description) VALUES
('Pakistan Bureau of Statistics', 'PBS', 'https://www.pbs.gov.pk', 'Official statistical agency of Pakistan'),
('State Bank of Pakistan', 'SBP', 'https://www.sbp.org.pk', 'Central bank of Pakistan'),
('Ministry of Finance', 'MoF', 'https://www.finance.gov.pk', 'Federal Ministry of Finance'),
('Federal Board of Revenue', 'FBR', 'https://www.fbr.gov.pk', 'Revenue collection authority'),
('Pakistan Economic Survey', 'PES', 'https://www.finance.gov.pk/survey_2324.html', 'Annual economic review publication'),
('World Bank', 'WB', 'https://data.worldbank.org', 'World Bank Open Data'),
('International Monetary Fund', 'IMF', 'https://www.imf.org', 'IMF Data Portal'),
('Asian Development Bank', 'ADB', 'https://www.adb.org', 'ADB Statistics'),
('Trade Development Authority', 'TDAP', 'https://www.tdap.gov.pk', 'Export promotion agency');

-- Indicator Categories
INSERT IGNORE INTO indicator_categories (category_name, category_description) VALUES
('Production', 'Output and production metrics'),
('Growth', 'Growth rates and changes'),
('Employment', 'Labor and employment statistics'),
('Prices', 'Price indices and inflation'),
('Trade', 'Import and export metrics'),
('Revenue', 'Government revenue collection'),
('Expenditure', 'Government spending'),
('Debt', 'Public and external debt'),
('Investment', 'Capital formation and investment'),
('Balance of Payments', 'External account transactions'),
('Monetary', 'Money supply and banking'),
('Exchange Rate', 'Currency exchange rates'),
('Social', 'Social development indicators');

-- Approval Status Types
INSERT IGNORE INTO approval_status (status_name, status_description) VALUES
('Pending', 'Awaiting review'),
('Approved', 'Change approved and applied'),
('Rejected', 'Change rejected'),
('Cancelled', 'Request cancelled by user');

-- =====================================================
-- ECONOMIC SECTORS
-- =====================================================

INSERT IGNORE INTO sectors (sector_name, sector_code, sector_description, icon_class, color_code, display_order) VALUES
('Real Sector', 'REAL', 'GDP, growth rates, and production data', 'fas fa-chart-line', '#1a5f2a', 1),
('Fiscal Sector', 'FISCAL', 'Government revenue, expenditure and budget data', 'fas fa-coins', '#d4a017', 2),
('Monetary Sector', 'MONETARY', 'Money supply, credit and banking statistics', 'fas fa-university', '#0066cc', 3),
('External Sector', 'EXTERNAL', 'Trade, balance of payments and forex reserves', 'fas fa-globe', '#cc3300', 4),
('Social Sector', 'SOCIAL', 'Education, health and poverty indicators', 'fas fa-users', '#6600cc', 5),
('Agriculture', 'AGRI', 'Crop production and livestock data', 'fas fa-seedling', '#228b22', 6),
('Industry', 'INDUSTRY', 'Manufacturing and industrial output', 'fas fa-industry', '#4a4a4a', 7),
('Energy', 'ENERGY', 'Power generation and consumption', 'fas fa-bolt', '#ff6600', 8),
('Infrastructure', 'INFRA', 'Transport and communication statistics', 'fas fa-road', '#666699', 9),
('Debt', 'DEBT', 'Public and external debt statistics', 'fas fa-file-invoice-dollar', '#990000', 10);

-- =====================================================
-- FISCAL YEARS (1970-2025)
-- =====================================================

-- Generate fiscal years from 1970 to 2025
INSERT IGNORE INTO fiscal_years (year_start, year_end, fiscal_year_label, is_current) VALUES
(1970, 1971, '1970-71', FALSE),
(1971, 1972, '1971-72', FALSE),
(1972, 1973, '1972-73', FALSE),
(1973, 1974, '1973-74', FALSE),
(1974, 1975, '1974-75', FALSE),
(1975, 1976, '1975-76', FALSE),
(1976, 1977, '1976-77', FALSE),
(1977, 1978, '1977-78', FALSE),
(1978, 1979, '1978-79', FALSE),
(1979, 1980, '1979-80', FALSE),
(1980, 1981, '1980-81', FALSE),
(1981, 1982, '1981-82', FALSE),
(1982, 1983, '1982-83', FALSE),
(1983, 1984, '1983-84', FALSE),
(1984, 1985, '1984-85', FALSE),
(1985, 1986, '1985-86', FALSE),
(1986, 1987, '1986-87', FALSE),
(1987, 1988, '1987-88', FALSE),
(1988, 1989, '1988-89', FALSE),
(1989, 1990, '1989-90', FALSE),
(1990, 1991, '1990-91', FALSE),
(1991, 1992, '1991-92', FALSE),
(1992, 1993, '1992-93', FALSE),
(1993, 1994, '1993-94', FALSE),
(1994, 1995, '1994-95', FALSE),
(1995, 1996, '1995-96', FALSE),
(1996, 1997, '1996-97', FALSE),
(1997, 1998, '1997-98', FALSE),
(1998, 1999, '1998-99', FALSE),
(1999, 2000, '1999-00', FALSE),
(2000, 2001, '2000-01', FALSE),
(2001, 2002, '2001-02', FALSE),
(2002, 2003, '2002-03', FALSE),
(2003, 2004, '2003-04', FALSE),
(2004, 2005, '2004-05', FALSE),
(2005, 2006, '2005-06', FALSE),
(2006, 2007, '2006-07', FALSE),
(2007, 2008, '2007-08', FALSE),
(2008, 2009, '2008-09', FALSE),
(2009, 2010, '2009-10', FALSE),
(2010, 2011, '2010-11', FALSE),
(2011, 2012, '2011-12', FALSE),
(2012, 2013, '2012-13', FALSE),
(2013, 2014, '2013-14', FALSE),
(2014, 2015, '2014-15', FALSE),
(2015, 2016, '2015-16', FALSE),
(2016, 2017, '2016-17', FALSE),
(2017, 2018, '2017-18', FALSE),
(2018, 2019, '2018-19', FALSE),
(2019, 2020, '2019-20', FALSE),
(2020, 2021, '2020-21', FALSE),
(2021, 2022, '2021-22', FALSE),
(2022, 2023, '2022-23', FALSE),
(2023, 2024, '2023-24', FALSE),
(2024, 2025, '2024-25', TRUE);

-- =====================================================
-- INDICATORS
-- =====================================================

-- Real Sector Indicators
INSERT IGNORE INTO indicators (indicator_name, indicator_code, sector_id, category_id, unit_id, source_id, indicator_description, frequency, is_percentage) VALUES
('GDP at Current Prices', 'GDP_CURRENT', 1, 1, 1, 5, 'Gross Domestic Product at current market prices', 'annual', FALSE),
('GDP at Constant Prices (Base 2015-16)', 'GDP_CONSTANT', 1, 1, 1, 5, 'Real GDP at 2015-16 base year prices', 'annual', FALSE),
('GDP Growth Rate', 'GDP_GROWTH', 1, 2, 6, 5, 'Annual percentage change in real GDP', 'annual', TRUE),
('Per Capita Income (USD)', 'PCI_USD', 1, 1, 5, 5, 'GDP per capita in US Dollars', 'annual', FALSE),
('Per Capita Income (PKR)', 'PCI_PKR', 1, 1, 1, 5, 'GDP per capita in Pakistani Rupees', 'annual', FALSE),
('Agriculture Sector Growth', 'AGRI_GROWTH', 1, 2, 6, 5, 'Growth rate of agriculture sector', 'annual', TRUE),
('Industry Sector Growth', 'IND_GROWTH', 1, 2, 6, 5, 'Growth rate of industrial sector', 'annual', TRUE),
('Services Sector Growth', 'SVC_GROWTH', 1, 2, 6, 5, 'Growth rate of services sector', 'annual', TRUE),
('Agriculture Share in GDP', 'AGRI_SHARE', 1, 1, 6, 5, 'Percentage contribution of agriculture to GDP', 'annual', TRUE),
('Industry Share in GDP', 'IND_SHARE', 1, 1, 6, 5, 'Percentage contribution of industry to GDP', 'annual', TRUE),
('Services Share in GDP', 'SVC_SHARE', 1, 1, 6, 5, 'Percentage contribution of services to GDP', 'annual', TRUE);

-- Fiscal Sector Indicators
INSERT IGNORE INTO indicators (indicator_name, indicator_code, sector_id, category_id, unit_id, source_id, indicator_description, frequency, is_percentage) VALUES
('Total Revenue', 'TOTAL_REV', 2, 6, 1, 4, 'Total government revenue collection', 'annual', FALSE),
('Tax Revenue', 'TAX_REV', 2, 6, 1, 4, 'Revenue from taxation', 'annual', FALSE),
('Non-Tax Revenue', 'NONTAX_REV', 2, 6, 1, 4, 'Revenue from non-tax sources', 'annual', FALSE),
('FBR Tax Collection', 'FBR_TAX', 2, 6, 1, 4, 'Federal Board of Revenue tax collection', 'annual', FALSE),
('Total Expenditure', 'TOTAL_EXP', 2, 7, 1, 3, 'Total government expenditure', 'annual', FALSE),
('Current Expenditure', 'CURR_EXP', 2, 7, 1, 3, 'Recurring government expenses', 'annual', FALSE),
('Development Expenditure', 'DEV_EXP', 2, 7, 1, 3, 'Public Sector Development Programme spending', 'annual', FALSE),
('Fiscal Deficit', 'FISCAL_DEF', 2, 7, 1, 3, 'Budget deficit (revenue minus expenditure)', 'annual', FALSE),
('Fiscal Deficit (% of GDP)', 'FISCAL_DEF_GDP', 2, 7, 7, 3, 'Budget deficit as percentage of GDP', 'annual', TRUE),
('Primary Balance', 'PRIMARY_BAL', 2, 7, 1, 3, 'Fiscal balance excluding interest payments', 'annual', FALSE);

-- External Sector Indicators
INSERT IGNORE INTO indicators (indicator_name, indicator_code, sector_id, category_id, unit_id, source_id, indicator_description, frequency, is_percentage) VALUES
('Total Exports', 'EXPORTS', 4, 5, 4, 2, 'Total merchandise exports', 'annual', FALSE),
('Total Imports', 'IMPORTS', 4, 5, 4, 2, 'Total merchandise imports', 'annual', FALSE),
('Trade Balance', 'TRADE_BAL', 4, 5, 4, 2, 'Exports minus imports', 'annual', FALSE),
('Current Account Balance', 'CAB', 4, 10, 4, 2, 'Current account surplus/deficit', 'annual', FALSE),
('Current Account (% of GDP)', 'CAB_GDP', 4, 10, 7, 2, 'Current account as percentage of GDP', 'annual', TRUE),
('Foreign Exchange Reserves', 'FOREX', 4, 10, 4, 2, 'Foreign currency reserves held by SBP', 'annual', FALSE),
('Workers Remittances', 'REMIT', 4, 10, 4, 2, 'Inward remittances from overseas Pakistanis', 'annual', FALSE),
('Exchange Rate (PKR/USD)', 'EXCH_RATE', 4, 12, 11, 2, 'Average exchange rate PKR per USD', 'annual', FALSE),
('Foreign Direct Investment', 'FDI', 4, 9, 4, 2, 'Net foreign direct investment inflows', 'annual', FALSE);

-- Monetary Sector Indicators
INSERT IGNORE INTO indicators (indicator_name, indicator_code, sector_id, category_id, unit_id, source_id, indicator_description, frequency, is_percentage) VALUES
('Money Supply (M2)', 'M2', 3, 11, 1, 2, 'Broad money supply', 'annual', FALSE),
('Reserve Money (M0)', 'M0', 3, 11, 1, 2, 'Reserve money or monetary base', 'annual', FALSE),
('Private Sector Credit', 'PSC', 3, 11, 1, 2, 'Credit to private sector', 'annual', FALSE),
('Policy Rate', 'POLICY_RATE', 3, 11, 6, 2, 'SBP benchmark interest rate', 'annual', TRUE),
('CPI Inflation', 'CPI', 3, 4, 6, 1, 'Consumer Price Index inflation rate', 'annual', TRUE),
('Core Inflation', 'CORE_INF', 3, 4, 6, 1, 'Inflation excluding food and energy', 'annual', TRUE),
('Food Inflation', 'FOOD_INF', 3, 4, 6, 1, 'Food price inflation rate', 'annual', TRUE);

-- Debt Indicators
INSERT IGNORE INTO indicators (indicator_name, indicator_code, sector_id, category_id, unit_id, source_id, indicator_description, frequency, is_percentage) VALUES
('Total Public Debt', 'PUB_DEBT', 10, 8, 1, 3, 'Total government debt (domestic + external)', 'annual', FALSE),
('Domestic Debt', 'DOM_DEBT', 10, 8, 1, 3, 'Government domestic debt', 'annual', FALSE),
('External Debt', 'EXT_DEBT', 10, 8, 4, 3, 'Total external debt and liabilities', 'annual', FALSE),
('Public Debt (% of GDP)', 'PUB_DEBT_GDP', 10, 8, 7, 3, 'Total public debt as percentage of GDP', 'annual', TRUE),
('External Debt (% of GDP)', 'EXT_DEBT_GDP', 10, 8, 7, 3, 'External debt as percentage of GDP', 'annual', TRUE),
('Debt Servicing', 'DEBT_SERV', 10, 8, 1, 3, 'Interest and principal payments', 'annual', FALSE);

-- Agriculture Indicators  
INSERT IGNORE INTO indicators (indicator_name, indicator_code, sector_id, category_id, unit_id, source_id, indicator_description, frequency, is_percentage) VALUES
('Wheat Production', 'WHEAT_PROD', 6, 1, 8, 1, 'Annual wheat production', 'annual', FALSE),
('Rice Production', 'RICE_PROD', 6, 1, 8, 1, 'Annual rice production', 'annual', FALSE),
('Cotton Production', 'COTTON_PROD', 6, 1, 10, 1, 'Annual cotton production in bales', 'annual', FALSE),
('Sugarcane Production', 'SUGAR_PROD', 6, 1, 8, 1, 'Annual sugarcane production', 'annual', FALSE),
('Maize Production', 'MAIZE_PROD', 6, 1, 8, 1, 'Annual maize production', 'annual', FALSE);

-- Social Sector Indicators
INSERT IGNORE INTO indicators (indicator_name, indicator_code, sector_id, category_id, unit_id, source_id, indicator_description, frequency, is_percentage) VALUES
('Population (Million)', 'POPULATION', 5, 13, 13, 1, 'Total population of Pakistan', 'annual', FALSE),
('Population Growth Rate', 'POP_GROWTH', 5, 2, 6, 1, 'Annual population growth rate', 'annual', TRUE),
('Literacy Rate', 'LITERACY', 5, 13, 6, 1, 'Adult literacy rate', 'annual', TRUE),
('Poverty Rate', 'POVERTY', 5, 13, 6, 1, 'Population below poverty line', 'annual', TRUE),
('Unemployment Rate', 'UNEMP', 5, 3, 6, 1, 'Labor force unemployment rate', 'annual', TRUE),
('Human Development Index', 'HDI', 5, 13, 11, 6, 'UNDP Human Development Index', 'annual', FALSE);

-- =====================================================
-- SAMPLE ECONOMIC DATA (Recent Years 2015-2025)
-- =====================================================

-- Get fiscal year IDs for reference
SET @fy2015 = (SELECT fiscal_year_id FROM fiscal_years WHERE year_start = 2015);
SET @fy2016 = (SELECT fiscal_year_id FROM fiscal_years WHERE year_start = 2016);
SET @fy2017 = (SELECT fiscal_year_id FROM fiscal_years WHERE year_start = 2017);
SET @fy2018 = (SELECT fiscal_year_id FROM fiscal_years WHERE year_start = 2018);
SET @fy2019 = (SELECT fiscal_year_id FROM fiscal_years WHERE year_start = 2019);
SET @fy2020 = (SELECT fiscal_year_id FROM fiscal_years WHERE year_start = 2020);
SET @fy2021 = (SELECT fiscal_year_id FROM fiscal_years WHERE year_start = 2021);
SET @fy2022 = (SELECT fiscal_year_id FROM fiscal_years WHERE year_start = 2022);
SET @fy2023 = (SELECT fiscal_year_id FROM fiscal_years WHERE year_start = 2023);
SET @fy2024 = (SELECT fiscal_year_id FROM fiscal_years WHERE year_start = 2024);

-- GDP at Current Prices (PKR Billion)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_CURRENT'), @fy2015, 31976, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_CURRENT'), @fy2016, 34396, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_CURRENT'), @fy2017, 37521, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_CURRENT'), @fy2018, 41533, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_CURRENT'), @fy2019, 47006, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_CURRENT'), @fy2020, 47538, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_CURRENT'), @fy2021, 55487, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_CURRENT'), @fy2022, 72887, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_CURRENT'), @fy2023, 85826, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_CURRENT'), @fy2024, 100028, 5);

-- GDP Growth Rate (%)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_GROWTH'), @fy2015, 4.06, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_GROWTH'), @fy2016, 4.56, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_GROWTH'), @fy2017, 5.22, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_GROWTH'), @fy2018, 5.53, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_GROWTH'), @fy2019, 2.08, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_GROWTH'), @fy2020, -0.47, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_GROWTH'), @fy2021, 5.74, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_GROWTH'), @fy2022, 6.18, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_GROWTH'), @fy2023, -0.17, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'GDP_GROWTH'), @fy2024, 2.38, 5);

-- Per Capita Income (USD)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PCI_USD'), @fy2015, 1512, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PCI_USD'), @fy2016, 1629, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PCI_USD'), @fy2017, 1662, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PCI_USD'), @fy2018, 1757, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PCI_USD'), @fy2019, 1527, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PCI_USD'), @fy2020, 1361, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PCI_USD'), @fy2021, 1543, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PCI_USD'), @fy2022, 1798, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PCI_USD'), @fy2023, 1568, 5),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PCI_USD'), @fy2024, 1680, 5);

-- CPI Inflation (%)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'CPI'), @fy2015, 4.5, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'CPI'), @fy2016, 2.9, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'CPI'), @fy2017, 4.2, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'CPI'), @fy2018, 3.9, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'CPI'), @fy2019, 6.8, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'CPI'), @fy2020, 10.7, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'CPI'), @fy2021, 8.9, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'CPI'), @fy2022, 12.2, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'CPI'), @fy2023, 29.2, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'CPI'), @fy2024, 24.5, 1);

-- Exports (USD Billion)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXPORTS'), @fy2015, 23.7, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXPORTS'), @fy2016, 20.8, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXPORTS'), @fy2017, 21.9, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXPORTS'), @fy2018, 24.8, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXPORTS'), @fy2019, 23.8, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXPORTS'), @fy2020, 22.5, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXPORTS'), @fy2021, 25.6, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXPORTS'), @fy2022, 31.8, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXPORTS'), @fy2023, 27.7, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXPORTS'), @fy2024, 30.6, 2);

-- Imports (USD Billion)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'IMPORTS'), @fy2015, 44.0, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'IMPORTS'), @fy2016, 41.1, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'IMPORTS'), @fy2017, 48.5, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'IMPORTS'), @fy2018, 56.6, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'IMPORTS'), @fy2019, 51.9, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'IMPORTS'), @fy2020, 43.6, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'IMPORTS'), @fy2021, 56.1, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'IMPORTS'), @fy2022, 72.4, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'IMPORTS'), @fy2023, 55.3, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'IMPORTS'), @fy2024, 54.7, 2);

-- Remittances (USD Billion)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'REMIT'), @fy2015, 18.7, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'REMIT'), @fy2016, 19.9, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'REMIT'), @fy2017, 19.4, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'REMIT'), @fy2018, 19.9, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'REMIT'), @fy2019, 21.8, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'REMIT'), @fy2020, 23.1, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'REMIT'), @fy2021, 29.4, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'REMIT'), @fy2022, 31.3, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'REMIT'), @fy2023, 27.0, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'REMIT'), @fy2024, 30.3, 2);

-- Forex Reserves (USD Billion)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FOREX'), @fy2015, 18.7, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FOREX'), @fy2016, 23.1, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FOREX'), @fy2017, 21.4, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FOREX'), @fy2018, 16.4, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FOREX'), @fy2019, 14.5, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FOREX'), @fy2020, 18.9, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FOREX'), @fy2021, 24.4, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FOREX'), @fy2022, 14.9, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FOREX'), @fy2023, 8.2, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FOREX'), @fy2024, 13.5, 2);

-- Exchange Rate (PKR/USD)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXCH_RATE'), @fy2015, 101.3, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXCH_RATE'), @fy2016, 104.2, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXCH_RATE'), @fy2017, 104.8, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXCH_RATE'), @fy2018, 110.4, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXCH_RATE'), @fy2019, 141.5, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXCH_RATE'), @fy2020, 161.8, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXCH_RATE'), @fy2021, 162.9, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXCH_RATE'), @fy2022, 190.1, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXCH_RATE'), @fy2023, 260.5, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'EXCH_RATE'), @fy2024, 278.5, 2);

-- FBR Tax Collection (PKR Billion)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FBR_TAX'), @fy2015, 2589, 4),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FBR_TAX'), @fy2016, 3104, 4),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FBR_TAX'), @fy2017, 3368, 4),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FBR_TAX'), @fy2018, 3844, 4),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FBR_TAX'), @fy2019, 3829, 4),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FBR_TAX'), @fy2020, 3997, 4),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FBR_TAX'), @fy2021, 4745, 4),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FBR_TAX'), @fy2022, 6149, 4),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FBR_TAX'), @fy2023, 7164, 4),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FBR_TAX'), @fy2024, 9311, 4);

-- Fiscal Deficit (% of GDP)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FISCAL_DEF_GDP'), @fy2015, 5.3, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FISCAL_DEF_GDP'), @fy2016, 4.6, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FISCAL_DEF_GDP'), @fy2017, 5.8, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FISCAL_DEF_GDP'), @fy2018, 6.6, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FISCAL_DEF_GDP'), @fy2019, 9.1, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FISCAL_DEF_GDP'), @fy2020, 8.1, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FISCAL_DEF_GDP'), @fy2021, 6.1, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FISCAL_DEF_GDP'), @fy2022, 7.9, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FISCAL_DEF_GDP'), @fy2023, 7.5, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'FISCAL_DEF_GDP'), @fy2024, 5.8, 3);

-- Public Debt (% of GDP)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PUB_DEBT_GDP'), @fy2015, 63.8, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PUB_DEBT_GDP'), @fy2016, 67.6, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PUB_DEBT_GDP'), @fy2017, 67.0, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PUB_DEBT_GDP'), @fy2018, 72.5, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PUB_DEBT_GDP'), @fy2019, 83.5, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PUB_DEBT_GDP'), @fy2020, 87.6, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PUB_DEBT_GDP'), @fy2021, 74.0, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PUB_DEBT_GDP'), @fy2022, 78.3, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PUB_DEBT_GDP'), @fy2023, 74.3, 3),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'PUB_DEBT_GDP'), @fy2024, 67.2, 3);

-- Policy Rate (%)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POLICY_RATE'), @fy2015, 7.0, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POLICY_RATE'), @fy2016, 5.75, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POLICY_RATE'), @fy2017, 5.75, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POLICY_RATE'), @fy2018, 6.0, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POLICY_RATE'), @fy2019, 12.25, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POLICY_RATE'), @fy2020, 7.0, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POLICY_RATE'), @fy2021, 7.0, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POLICY_RATE'), @fy2022, 13.75, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POLICY_RATE'), @fy2023, 21.0, 2),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POLICY_RATE'), @fy2024, 22.0, 2);

-- Population (Million)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POPULATION'), @fy2015, 196.2, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POPULATION'), @fy2016, 200.2, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POPULATION'), @fy2017, 204.2, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POPULATION'), @fy2018, 208.4, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POPULATION'), @fy2019, 212.7, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POPULATION'), @fy2020, 217.2, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POPULATION'), @fy2021, 221.7, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POPULATION'), @fy2022, 226.4, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POPULATION'), @fy2023, 231.1, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'POPULATION'), @fy2024, 235.8, 1);

-- Wheat Production (MMT)
INSERT IGNORE INTO economic_data (indicator_id, fiscal_year_id, data_value, source_id) VALUES
((SELECT indicator_id FROM indicators WHERE indicator_code = 'WHEAT_PROD'), @fy2015, 25.5, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'WHEAT_PROD'), @fy2016, 25.6, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'WHEAT_PROD'), @fy2017, 26.7, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'WHEAT_PROD'), @fy2018, 25.5, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'WHEAT_PROD'), @fy2019, 24.3, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'WHEAT_PROD'), @fy2020, 25.2, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'WHEAT_PROD'), @fy2021, 27.3, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'WHEAT_PROD'), @fy2022, 26.4, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'WHEAT_PROD'), @fy2023, 27.6, 1),
((SELECT indicator_id FROM indicators WHERE indicator_code = 'WHEAT_PROD'), @fy2024, 28.5, 1);

-- =====================================================
-- UPDATE GROWTH RATES FOR ALL DATA
-- =====================================================

-- Call stored procedure to calculate growth rates
-- This will be handled by the trigger or can be run separately

-- Update dashboard widget preferences
INSERT IGNORE INTO dashboard_widgets (widget_name, widget_type, widget_config, display_order, is_active) VALUES
('GDP Overview', 'chart', '{"indicator_code": "GDP_CURRENT", "chart_type": "line"}', 1, TRUE),
('Key Indicators', 'stats', '{"indicators": ["GDP_GROWTH", "CPI", "EXCH_RATE", "FOREX"]}', 2, TRUE),
('Trade Balance', 'chart', '{"indicator_codes": ["EXPORTS", "IMPORTS"], "chart_type": "bar"}', 3, TRUE),
('Sector Breakdown', 'pie', '{"sector_shares": true}', 4, TRUE),
('Recent Activity', 'table', '{"type": "recent_data", "limit": 10}', 5, TRUE);

-- Grant initial permissions message
SELECT 'Sample data loaded successfully!' AS Message;
SELECT CONCAT('Admin login: admin / admin123') AS Credentials;
SELECT CONCAT('Total Records: ', COUNT(*)) AS DataCount FROM economic_data;
