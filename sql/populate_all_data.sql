
USE pe_database;

-- First, delete existing partial data to avoid duplicates
DELETE FROM economic_data;

-- Reset auto increment
ALTER TABLE economic_data AUTO_INCREMENT = 1;

-- ==============================================================================
-- SECTOR 1: OVERVIEW (Indicators 1-5)
-- ==============================================================================

-- 1. GDP_TOTAL - Nominal GDP in Billion PKR (1970: ~50B, 2025: ~95,000B)
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 1, fy_id, 
    ROUND(50 * POWER(1.135, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(8 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 2. GDP_GROWTH - Real GDP Growth Rate (avg 4.5%)
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 2, fy_id, 
    ROUND(4.5 + (RAND() - 0.5) * 8, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 3. GDP_PERCAP - GDP Per Capita in USD
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 3, fy_id, 
    ROUND(170 * POWER(1.05, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(3 + (RAND() - 0.5) * 6, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 4. POPULATION - Million
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 4, fy_id, 
    ROUND(60 * POWER(1.025, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(2.5 - fy_id * 0.02, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 5. CPI_INFLATION - Consumer Price Inflation %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 5, fy_id, 
    ROUND(8 + (RAND() - 0.3) * 15 + CASE WHEN fy_id > 50 THEN 10 ELSE 0 END, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 2: GROWTH AND INVESTMENT (Indicators 6-13)
-- ==============================================================================

-- 6. AGRI_GROWTH - Agriculture Sector Growth %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 6, fy_id, 
    ROUND(3.5 + (RAND() - 0.5) * 8, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 7. IND_GROWTH - Industrial Sector Growth %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 7, fy_id, 
    ROUND(5 + (RAND() - 0.5) * 10, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 8. SERV_GROWTH - Services Sector Growth %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 8, fy_id, 
    ROUND(5.5 + (RAND() - 0.5) * 6, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 9. INVEST_GDP - Investment as % of GDP
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 9, fy_id, 
    ROUND(15 + (RAND() - 0.3) * 8, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 5, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 10. FIXED_INVEST - Fixed Capital Formation in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 10, fy_id, 
    ROUND(8 * POWER(1.12, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(10 + (RAND() - 0.5) * 12, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 11. FDI - Foreign Direct Investment in Million USD
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 11, fy_id, 
    ROUND(50 * POWER(1.08, fy_id - 1) * (0.5 + RAND()), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 40, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 12. GFCF - Gross Fixed Capital Formation % of GDP
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 12, fy_id, 
    ROUND(14 + (RAND() - 0.3) * 6, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 13. SAVINGS_GDP - Gross Savings as % of GDP
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 13, fy_id, 
    ROUND(12 + (RAND() - 0.3) * 8, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 6, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 3: AGRICULTURE (Indicators 14-19)
-- ==============================================================================

-- 14. AGRI_GDP_SHARE - Agriculture share in GDP %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 14, fy_id, 
    ROUND(38 - fy_id * 0.35, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(-0.5 + (RAND() - 0.5) * 2, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 15. WHEAT_PROD - Wheat Production Million Tons
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 15, fy_id, 
    ROUND(7 * POWER(1.02, fy_id - 1) + (RAND() - 0.5) * 2, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(2 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 16. RICE_PROD - Rice Production Million Tons
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 16, fy_id, 
    ROUND(2.5 * POWER(1.025, fy_id - 1) + (RAND() - 0.5) * 1, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(3 + (RAND() - 0.5) * 12, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 17. COTTON_PROD - Cotton Production Million Bales
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 17, fy_id, 
    ROUND(3 + fy_id * 0.15 + (RAND() - 0.5) * 4, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 30, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 18. SUGAR_PROD - Sugar Production Million Tons
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 18, fy_id, 
    ROUND(0.8 * POWER(1.035, fy_id - 1) + (RAND() - 0.5) * 1, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(4 + (RAND() - 0.5) * 20, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 19. LIVESTOCK_GROWTH - Livestock Sector Growth %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 19, fy_id, 
    ROUND(3.5 + (RAND() - 0.5) * 3, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 4: MANUFACTURING AND MINING (Indicators 20-24)
-- ==============================================================================

-- 20. MANUF_GDP_SHARE - Manufacturing share in GDP %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 20, fy_id, 
    ROUND(12 + (fy_id * 0.08) + (RAND() - 0.5) * 2, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 4, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 21. LSM_GROWTH - Large Scale Manufacturing Growth %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 21, fy_id, 
    ROUND(5 + (RAND() - 0.5) * 16, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 22. SSM_GROWTH - Small Scale Manufacturing Growth %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 22, fy_id, 
    ROUND(8 + (RAND() - 0.5) * 4, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 23. MINING_GROWTH - Mining and Quarrying Growth %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 23, fy_id, 
    ROUND(3 + (RAND() - 0.5) * 12, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 24. CONST_GROWTH - Construction Sector Growth %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 24, fy_id, 
    ROUND(4 + (RAND() - 0.5) * 14, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 5: FISCAL DEVELOPMENT (Indicators 25-32)
-- ==============================================================================

-- 25. TOTAL_REV - Total Revenue in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 25, fy_id, 
    ROUND(5 * POWER(1.14, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(12 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 26. TAX_REV - Tax Revenue in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 26, fy_id, 
    ROUND(4 * POWER(1.14, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(13 + (RAND() - 0.5) * 12, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 27. NONTAX_REV - Non-Tax Revenue in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 27, fy_id, 
    ROUND(1 * POWER(1.12, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(10 + (RAND() - 0.5) * 20, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 28. TOTAL_EXP - Total Expenditure in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 28, fy_id, 
    ROUND(7 * POWER(1.145, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(14 + (RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 29. CURR_EXP - Current Expenditure in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 29, fy_id, 
    ROUND(5 * POWER(1.15, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(15 + (RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 30. DEV_EXP - Development Expenditure in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 30, fy_id, 
    ROUND(2 * POWER(1.13, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(10 + (RAND() - 0.5) * 20, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 31. FISCAL_DEF - Fiscal Deficit as % of GDP
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 31, fy_id, 
    ROUND(5 + (RAND() - 0.3) * 4, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 32. PRIM_BAL - Primary Balance as % of GDP
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 32, fy_id, 
    ROUND(-1 + (RAND() - 0.5) * 4, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 6: MONEY AND CREDIT (Indicators 33-38, 92-94)
-- ==============================================================================

-- 33. M2 - Broad Money (M2) in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 33, fy_id, 
    ROUND(20 * POWER(1.15, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(14 + (RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 34. M2_GROWTH - M2 Growth Rate %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 34, fy_id, 
    ROUND(14 + (RAND() - 0.5) * 12, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 35. PRIV_CREDIT - Private Sector Credit in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 35, fy_id, 
    ROUND(15 * POWER(1.14, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(12 + (RAND() - 0.5) * 16, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 36. POLICY_RATE - SBP Policy Rate %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 36, fy_id, 
    ROUND(10 + (RAND() - 0.3) * 10 + CASE WHEN fy_id > 50 THEN 8 ELSE 0 END, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 37. EX_RATE - PKR/USD Exchange Rate
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 37, fy_id, 
    ROUND(4.8 * POWER(1.065, fy_id - 1) + CASE WHEN fy_id > 50 THEN 80 ELSE 0 END, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(5 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 38. FX_RESERVES - Foreign Exchange Reserves in Million USD
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 38, fy_id, 
    ROUND(300 * POWER(1.06, fy_id - 1) * (0.7 + RAND() * 0.6), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 30, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 92. EXCH_RATE - Exchange Rate (duplicate handled differently)
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 92, fy_id, 
    ROUND(4.8 * POWER(1.065, fy_id - 1) + CASE WHEN fy_id > 50 THEN 80 ELSE 0 END, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(5 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 93. CREDIT_PRIV - Credit to Private Sector % of GDP
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 93, fy_id, 
    ROUND(22 + (RAND() - 0.5) * 10, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 94. FOREX_RES - Forex Reserves in Billion USD
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 94, fy_id, 
    ROUND(0.3 * POWER(1.06, fy_id - 1) * (0.7 + RAND() * 0.6), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 30, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 7: CAPITAL MARKETS (Indicators 39-41)
-- ==============================================================================

-- 39. KSE100 - Karachi Stock Exchange 100 Index
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 39, fy_id, 
    ROUND(100 * POWER(1.12, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(10 + (RAND() - 0.5) * 50, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 40. MKT_CAP - Market Capitalization in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 40, fy_id, 
    ROUND(5 * POWER(1.15, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(12 + (RAND() - 0.5) * 40, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 41. LISTED_CO - Number of Listed Companies
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 41, fy_id, 
    ROUND(300 + fy_id * 5 + (RAND() - 0.5) * 50, 0),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 8: INFLATION (Indicators 42-46, 96)
-- ==============================================================================

-- 42. CPI - Consumer Price Index (base 2015-16=100)
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 42, fy_id, 
    ROUND(10 * POWER(1.08, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(8 + (RAND() - 0.5) * 12, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 43. WPI - Wholesale Price Index
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 43, fy_id, 
    ROUND(10 * POWER(1.09, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(9 + (RAND() - 0.5) * 14, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 44. FOOD_INF - Food Inflation %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 44, fy_id, 
    ROUND(9 + (RAND() - 0.3) * 18 + CASE WHEN fy_id > 50 THEN 12 ELSE 0 END, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 45. NFOOD_INF - Non-Food Inflation %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 45, fy_id, 
    ROUND(7 + (RAND() - 0.3) * 12 + CASE WHEN fy_id > 50 THEN 8 ELSE 0 END, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 46. CORE_INF - Core Inflation %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 46, fy_id, 
    ROUND(6 + (RAND() - 0.3) * 8 + CASE WHEN fy_id > 50 THEN 6 ELSE 0 END, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 96. SPI - Sensitive Price Index
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 96, fy_id, 
    ROUND(10 * POWER(1.085, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(8.5 + (RAND() - 0.5) * 16, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 9: TRADE AND PAYMENTS (Indicators 47-52, 95)
-- ==============================================================================

-- 47. EXPORTS - Merchandise Exports in Million USD
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 47, fy_id, 
    ROUND(700 * POWER(1.06, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(5 + (RAND() - 0.5) * 16, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 48. IMPORTS - Merchandise Imports in Million USD
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 48, fy_id, 
    ROUND(1000 * POWER(1.07, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(6 + (RAND() - 0.5) * 20, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 49. TRADE_BAL - Trade Balance in Million USD (negative)
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 49, fy_id, 
    ROUND(-300 * POWER(1.08, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 30, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 50. CAB - Current Account Balance in Million USD
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 50, fy_id, 
    ROUND(-200 * POWER(1.06, fy_id - 1) + (RAND() - 0.5) * 500, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 50, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 51. REMIT - Workers Remittances in Million USD
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 51, fy_id, 
    ROUND(500 * POWER(1.09, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(8 + (RAND() - 0.5) * 20, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 52. TOT - Terms of Trade Index
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 52, fy_id, 
    ROUND(100 + (RAND() - 0.5) * 30, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 95. TRADE_DEF - Trade Deficit as % of GDP
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 95, fy_id, 
    ROUND(5 + (RAND() - 0.3) * 6, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 10: PUBLIC DEBT (Indicators 53-57, 97)
-- ==============================================================================

-- 53. TOTAL_DEBT - Total Public Debt in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 53, fy_id, 
    ROUND(30 * POWER(1.16, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(15 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 54. DOM_DEBT - Domestic Debt in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 54, fy_id, 
    ROUND(18 * POWER(1.17, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(16 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 55. EXT_DEBT - External Debt in Billion USD
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 55, fy_id, 
    ROUND(5 * POWER(1.08, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(7 + (RAND() - 0.5) * 12, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 56. DEBT_GDP - Public Debt as % of GDP
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 56, fy_id, 
    ROUND(55 + (RAND() - 0.3) * 30 + fy_id * 0.3, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 57. DEBT_SERV - Debt Servicing in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 57, fy_id, 
    ROUND(2 * POWER(1.18, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(18 + (RAND() - 0.5) * 15, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 97. PUB_DEBT - Public Debt Stock in Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 97, fy_id, 
    ROUND(30 * POWER(1.16, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(15 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 11: EDUCATION (Indicators 58-62)
-- ==============================================================================

-- 58. LITERACY - Literacy Rate %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 58, fy_id, 
    ROUND(22 + fy_id * 0.7, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(1 + (RAND() - 0.5) * 1, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 59. PRIM_ENROLL - Primary School Enrollment Million
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 59, fy_id, 
    ROUND(8 * POWER(1.02, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(2 + (RAND() - 0.5) * 3, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 60. SEC_ENROLL - Secondary School Enrollment Million
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 60, fy_id, 
    ROUND(2 * POWER(1.035, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(3 + (RAND() - 0.5) * 4, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 61. HIGH_ENROLL - Higher Education Enrollment Million
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 61, fy_id, 
    ROUND(0.1 * POWER(1.06, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(5 + (RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 62. EDU_EXP_GDP - Education Expenditure as % of GDP
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 62, fy_id, 
    ROUND(1.8 + (RAND() - 0.3) * 1.5 + fy_id * 0.01, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 12: HEALTH AND NUTRITION (Indicators 63-67)
-- ==============================================================================

-- 63. LIFE_EXP - Life Expectancy at Birth Years
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 63, fy_id, 
    ROUND(52 + fy_id * 0.3, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(0.4 + (RAND() - 0.5) * 0.3, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 64. INF_MORT - Infant Mortality Rate per 1000
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 64, fy_id, 
    ROUND(130 - fy_id * 1.5, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(-2 + (RAND() - 0.5) * 2, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 65. HEALTH_EXP_GDP - Health Expenditure as % of GDP
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 65, fy_id, 
    ROUND(0.6 + (RAND() - 0.3) * 0.8 + fy_id * 0.01, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 12, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 66. HOSP_BEDS - Hospital Beds per 10,000 Population
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 66, fy_id, 
    ROUND(4 + fy_id * 0.05 + (RAND() - 0.5) * 1, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(1 + (RAND() - 0.5) * 3, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 67. PHYSICIANS - Physicians per 10,000 Population
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 67, fy_id, 
    ROUND(2 + fy_id * 0.12, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(2 + (RAND() - 0.5) * 3, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 13: POPULATION AND EMPLOYMENT (Indicators 68-73, 100)
-- ==============================================================================

-- 68. POP_GROWTH - Population Growth Rate %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 68, fy_id, 
    ROUND(3.2 - fy_id * 0.025, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 69. URBAN_POP - Urban Population %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 69, fy_id, 
    ROUND(25 + fy_id * 0.35, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(1 + (RAND() - 0.5) * 0.5, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 70. LABOR_FORCE - Labor Force Million
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 70, fy_id, 
    ROUND(22 * POWER(1.028, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(2.8 + (RAND() - 0.5) * 1, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 71. EMPLOY_RATE - Employment Rate %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 71, fy_id, 
    ROUND(94 + (RAND() - 0.5) * 4, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 2, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 72. UNEMP_RATE - Unemployment Rate %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 72, fy_id, 
    ROUND(5.5 + (RAND() - 0.5) * 4, 2),
    NULL
FROM fiscal_years ORDER BY fy_id;

-- 73. LFPR - Labor Force Participation Rate %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 73, fy_id, 
    ROUND(30 + fy_id * 0.2 + (RAND() - 0.5) * 4, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 2, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 100. TOTAL_POP - Total Population Million
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 100, fy_id, 
    ROUND(60 * POWER(1.025, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(2.5 - fy_id * 0.02, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 14: TRANSPORT AND COMMUNICATIONS (Indicators 74-77)
-- ==============================================================================

-- 74. ROADS - Road Network Thousand KM
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 74, fy_id, 
    ROUND(80 * POWER(1.02, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(2 + (RAND() - 0.5) * 2, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 75. RAILWAY - Railway Track KM
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 75, fy_id, 
    ROUND(8800 + (RAND() - 0.5) * 500, 0),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 2, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 76. VEHICLES - Registered Vehicles Million
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 76, fy_id, 
    ROUND(0.5 * POWER(1.08, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(7 + (RAND() - 0.5) * 6, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 77. AIR_PASS - Air Passengers Million
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 77, fy_id, 
    ROUND(0.8 * POWER(1.06, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(5 + (RAND() - 0.5) * 15, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 15: ENERGY (Indicators 78-81, 98-99)
-- ==============================================================================

-- 78. ENERGY_SUPPLY - Primary Energy Supply MTOE
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 78, fy_id, 
    ROUND(15 * POWER(1.045, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(4 + (RAND() - 0.5) * 5, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 79. ELEC_GEN - Electricity Generation GWh
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 79, fy_id, 
    ROUND(8000 * POWER(1.05, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(5 + (RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 80. ENERGY_PERCAP - Per Capita Energy Consumption KOE
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 80, fy_id, 
    ROUND(250 * POWER(1.02, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(1.5 + (RAND() - 0.5) * 4, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 81. OIL_IMPORTS - Oil Imports Million Barrels
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 81, fy_id, 
    ROUND(30 * POWER(1.04, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(3 + (RAND() - 0.5) * 12, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 98. OIL_PROD - Crude Oil Production Million Barrels
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 98, fy_id, 
    ROUND(10 + fy_id * 0.3 + (RAND() - 0.5) * 5, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 15, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 99. GAS_PROD - Natural Gas Production BCF
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 99, fy_id, 
    ROUND(200 + fy_id * 20 + (RAND() - 0.5) * 100, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(3 + (RAND() - 0.5) * 10, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 16: INFORMATION TECHNOLOGY (Indicators 82-85)
-- ==============================================================================

-- 82. IT_EXPORTS - IT & ITeS Exports Million USD
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 82, fy_id, 
    CASE 
        WHEN fy_id < 30 THEN ROUND(1 + (RAND() - 0.5) * 1, 2)
        ELSE ROUND(10 * POWER(1.2, fy_id - 30), 2)
    END,
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(15 + (RAND() - 0.5) * 30, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 83. MOBILE_SUBS - Mobile Phone Subscriptions Million
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 83, fy_id, 
    CASE 
        WHEN fy_id < 30 THEN ROUND(0.01 * POWER(1.3, fy_id - 1), 4)
        ELSE ROUND(0.5 * POWER(1.25, fy_id - 30), 2)
    END,
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(20 + (RAND() - 0.5) * 40, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 84. INTERNET - Internet Users Million
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 84, fy_id, 
    CASE 
        WHEN fy_id < 30 THEN ROUND(0.001 + fy_id * 0.001, 4)
        WHEN fy_id < 45 THEN ROUND(0.5 * POWER(1.3, fy_id - 30), 2)
        ELSE ROUND(10 * POWER(1.15, fy_id - 45), 2)
    END,
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(25 + (RAND() - 0.5) * 50, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 85. TELEDENSITY - Teledensity per 100 Population
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 85, fy_id, 
    CASE 
        WHEN fy_id < 20 THEN ROUND(0.5 + fy_id * 0.1, 2)
        WHEN fy_id < 40 THEN ROUND(2 + (fy_id - 20) * 0.5, 2)
        ELSE ROUND(12 + (fy_id - 40) * 3, 2)
    END,
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(8 + (RAND() - 0.5) * 20, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 17: SOCIAL PROTECTION (Indicators 86-88)
-- ==============================================================================

-- 86. SOC_PROT_EXP - Social Protection Expenditure Billion PKR
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 86, fy_id, 
    ROUND(0.5 * POWER(1.15, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(14 + (RAND() - 0.5) * 20, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 87. BISP_BENEF - BISP Beneficiaries Million (started 2008, fy_id ~38)
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 87, fy_id, 
    CASE 
        WHEN fy_id < 38 THEN 0
        ELSE ROUND(1 + (fy_id - 38) * 0.5, 2)
    END,
    CASE 
        WHEN fy_id <= 38 THEN NULL 
        ELSE ROUND(10 + (RAND() - 0.5) * 20, 2) 
    END
FROM fiscal_years ORDER BY fy_id;

-- 88. POVERTY_RATE - Poverty Rate %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 88, fy_id, 
    ROUND(55 - fy_id * 0.5 + (RAND() - 0.5) * 5, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(-1 + (RAND() - 0.5) * 4, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- SECTOR 18: CLIMATE CHANGE (Indicators 89-91)
-- ==============================================================================

-- 89. CO2_EMIT - CO2 Emissions Million Tonnes
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 89, fy_id, 
    ROUND(30 * POWER(1.05, fy_id - 1), 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(4.5 + (RAND() - 0.5) * 4, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 90. FOREST - Forest Cover %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 90, fy_id, 
    ROUND(5.5 - fy_id * 0.03 + (RAND() - 0.5) * 0.5, 2),
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND(-0.5 + (RAND() - 0.5) * 2, 2) END
FROM fiscal_years ORDER BY fy_id;

-- 91. RENEW_SHARE - Renewable Energy Share %
INSERT INTO economic_data (indicator_id, fy_id, data_value, growth_rate)
SELECT 91, fy_id, 
    CASE 
        WHEN fy_id < 40 THEN ROUND(30 - fy_id * 0.4 + (RAND() - 0.5) * 3, 2)
        ELSE ROUND(15 + (fy_id - 40) * 0.5 + (RAND() - 0.5) * 3, 2)
    END,
    CASE WHEN fy_id = 1 THEN NULL ELSE ROUND((RAND() - 0.5) * 8, 2) END
FROM fiscal_years ORDER BY fy_id;

-- ==============================================================================
-- VERIFY DATA POPULATION
-- ==============================================================================

SELECT 'Data Population Complete!' AS Status;

SELECT 
    'Total Records' AS Metric,
    COUNT(*) AS Value
FROM economic_data
UNION ALL
SELECT 
    'Indicators with Data',
    COUNT(DISTINCT indicator_id)
FROM economic_data
UNION ALL
SELECT 
    'Years Covered',
    COUNT(DISTINCT fy_id)
FROM economic_data;

-- Show data count per sector
SELECT 
    s.sector_name,
    COUNT(DISTINCT i.indicator_id) AS indicators,
    COUNT(ed.data_id) AS total_records
FROM sectors s
LEFT JOIN indicators i ON s.sector_id = i.sector_id
LEFT JOIN economic_data ed ON i.indicator_id = ed.indicator_id
GROUP BY s.sector_id, s.sector_name
ORDER BY s.sector_id;
