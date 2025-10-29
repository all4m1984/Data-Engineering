/*
===============================================
SNOWFLAKE DEMO: DYNAMIC TABLES Approach
===============================================
Purpose: Use Dynamic Tables for automatic, declarative transformations
Time: ~2 minutes
*/

USE SCHEMA DEMO_CDC.SALES_DATA;

-- ==========================
-- STEP 1: Create Dynamic Table
-- ==========================
-- Dynamic Tables automatically refresh based on changes to source table
-- No need for separate Stream and Task!

CREATE OR REPLACE DYNAMIC TABLE orders_summary_dynamic
    TARGET_LAG = '1 MINUTE'  -- How fresh the data should be
    WAREHOUSE = COMPUTE_WH
AS
    SELECT 
        customer_id,
        COUNT(*) as total_orders,
        SUM(quantity * unit_price) as total_revenue,
        MAX(order_date) as last_order_date,
        CURRENT_TIMESTAMP() as last_updated
    FROM raw_orders
    WHERE status = 'completed'
    GROUP BY customer_id;

SELECT '✅ Dynamic Table created!' AS STATUS;

-- ==========================
-- STEP 2: View Current Data
-- ==========================
SELECT '📊 Dynamic Table - Initial State:' AS INFO;
SELECT * FROM orders_summary_dynamic ORDER BY customer_id;

-- ==========================
-- STEP 3: Insert New Data
-- ==========================
INSERT INTO raw_orders VALUES
    (9, 103, 'Wireless Mouse', 2, 35.00, '2025-10-28 12:00:00', 'completed'),
    (10, 107, 'Phone Stand', 1, 20.00, '2025-10-28 12:15:00', 'completed'),
    (11, 101, 'Cable Organizer', 3, 15.00, '2025-10-28 12:30:00', 'completed');

-- ==========================
-- STEP 4: Manually Refresh (for demo purposes)
-- ==========================
-- Normally this happens automatically based on TARGET_LAG
-- Manual refresh for immediate demo results
ALTER DYNAMIC TABLE orders_summary_dynamic REFRESH;

SELECT '📊 Dynamic Table - After New Orders:' AS INFO;
SELECT * FROM orders_summary_dynamic ORDER BY customer_id;

-- ==========================
-- STEP 5: Check Dynamic Table Status
-- ==========================
SELECT '🔍 Dynamic Table Refresh History:' AS INFO;
SELECT 
    name,
    scheduling_state,
    target_lag,
    data_timestamp,
    refresh_action,
    refresh_trigger
FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(
    NAME => 'ORDERS_SUMMARY_DYNAMIC'
))
ORDER BY data_timestamp DESC
LIMIT 5;

-- ==========================
-- STEP 6: Show Dynamic Table Graph (Dependencies)
-- ==========================
SELECT '🔗 Dynamic Table Dependencies:' AS INFO;
SELECT * FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_GRAPH_HISTORY(
    NAME => 'ORDERS_SUMMARY_DYNAMIC'
));

-- ==========================
-- Advanced: Layered Dynamic Tables
-- ==========================
-- You can create dynamic tables on top of other dynamic tables!

CREATE OR REPLACE DYNAMIC TABLE high_value_customers
    TARGET_LAG = '2 MINUTES'
    WAREHOUSE = COMPUTE_WH
AS
    SELECT 
        customer_id,
        total_orders,
        total_revenue,
        CASE 
            WHEN total_revenue >= 1000 THEN 'VIP'
            WHEN total_revenue >= 500 THEN 'Premium'
            ELSE 'Standard'
        END as customer_tier,
        last_order_date
    FROM orders_summary_dynamic
    WHERE total_revenue > 100
    ORDER BY total_revenue DESC;

ALTER DYNAMIC TABLE high_value_customers REFRESH;

SELECT '🌟 High Value Customers (Layered Dynamic Table):' AS INFO;
SELECT * FROM high_value_customers ORDER BY total_revenue DESC;

