/*
===============================================
SNOWFLAKE DEMO: CLEANUP
===============================================
Purpose: Remove all demo objects after presentation
Time: ~30 seconds
*/

USE SCHEMA DEMO_CDC.SALES_DATA;

-- ==========================
-- STEP 1: Suspend and Drop Tasks
-- ==========================
-- Must suspend tasks before dropping
ALTER TASK IF EXISTS process_orders_task SUSPEND;
DROP TASK IF EXISTS process_orders_task;

SELECT '✅ Tasks suspended and dropped' AS STATUS;

-- ==========================
-- STEP 2: Drop Streams
-- ==========================
DROP STREAM IF EXISTS orders_stream;

SELECT '✅ Streams dropped' AS STATUS;

-- ==========================
-- STEP 3: Drop Dynamic Tables
-- ==========================
-- Drop in reverse dependency order (child before parent)
DROP DYNAMIC TABLE IF EXISTS high_value_customers;
DROP DYNAMIC TABLE IF EXISTS orders_summary_dynamic;

SELECT '✅ Dynamic Tables dropped' AS STATUS;

-- ==========================
-- STEP 4: Drop Regular Tables
-- ==========================
DROP TABLE IF EXISTS orders_summary;
DROP TABLE IF EXISTS raw_orders;

SELECT '✅ Regular Tables dropped' AS STATUS;

-- ==========================
-- STEP 5: Drop Schema and Database (Optional)
-- ==========================
-- Uncomment if you want to remove everything completely
-- DROP SCHEMA IF EXISTS DEMO_CDC.SALES_DATA;
-- DROP DATABASE IF EXISTS DEMO_CDC;

-- SELECT '✅ Schema and Database dropped' AS STATUS;

-- ==========================
-- VERIFICATION
-- ==========================
-- Show remaining objects (should be minimal or none)
SHOW STREAMS IN SCHEMA DEMO_CDC.SALES_DATA;
SHOW TASKS IN SCHEMA DEMO_CDC.SALES_DATA;
SHOW DYNAMIC TABLES IN SCHEMA DEMO_CDC.SALES_DATA;
SHOW TABLES IN SCHEMA DEMO_CDC.SALES_DATA;

SELECT '🎉 Cleanup Complete!' AS STATUS;

