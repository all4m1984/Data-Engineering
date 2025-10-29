/*
===============================================
SNOWFLAKE DEMO: STREAMS + TASKS Approach
===============================================
Purpose: Use Streams to track changes and Tasks to process them
Time: ~3 minutes
*/

USE SCHEMA DEMO_CDC.SALES_DATA;

-- ==========================
-- STEP 1: Create Stream
-- ==========================
-- Stream captures all DML changes (INSERT, UPDATE, DELETE) on raw_orders
CREATE OR REPLACE STREAM orders_stream 
ON TABLE raw_orders;

-- Check stream (should be empty initially)
SELECT * FROM orders_stream;
SELECT '✅ Stream created - currently empty' AS STATUS;

-- ==========================
-- STEP 2: Create Target Table
-- ==========================
CREATE OR REPLACE TABLE orders_summary (
    customer_id INTEGER,
    total_orders INTEGER,
    total_revenue DECIMAL(10,2),
    last_updated TIMESTAMP_NTZ
);

-- ==========================
-- STEP 3: Create Task to Process Stream
-- ==========================
CREATE OR REPLACE TASK process_orders_task
    WAREHOUSE = COMPUTE_WH
    SCHEDULE = '1 MINUTE'  -- Runs every minute
WHEN
    SYSTEM$STREAM_HAS_DATA('orders_stream')  -- Only runs if stream has data
AS
    MERGE INTO orders_summary t
    USING (
        SELECT 
            customer_id,
            COUNT(*) as total_orders,
            SUM(quantity * unit_price) as total_revenue,
            CURRENT_TIMESTAMP() as last_updated
        FROM orders_stream
        WHERE status = 'completed'
        GROUP BY customer_id
    ) s
    ON t.customer_id = s.customer_id
    WHEN MATCHED THEN 
        UPDATE SET 
            total_orders = t.total_orders + s.total_orders,
            total_revenue = t.total_revenue + s.total_revenue,
            last_updated = s.last_updated
    WHEN NOT MATCHED THEN
        INSERT (customer_id, total_orders, total_revenue, last_updated)
        VALUES (s.customer_id, s.total_orders, s.total_revenue, s.last_updated);

-- ==========================
-- STEP 4: Resume Task (Start it)
-- ==========================
ALTER TASK process_orders_task RESUME;

SELECT '✅ Task created and started!' AS STATUS;

-- ==========================
-- DEMONSTRATION: Insert New Data
-- ==========================
-- Insert new orders to show CDC in action
INSERT INTO raw_orders VALUES
    (6, 101, 'Headphones', 1, 150.00, '2025-10-28 11:00:00', 'completed'),
    (7, 102, 'Webcam', 1, 80.00, '2025-10-28 11:15:00', 'completed'),
    (8, 106, 'Desk Lamp', 2, 45.00, '2025-10-28 11:30:00', 'completed');

-- Check the stream - should show new changes
SELECT '🔍 Stream now contains changes:' AS INFO;
SELECT * FROM orders_stream;

-- Manually execute task for demo (don't wait for schedule)
EXECUTE TASK process_orders_task;

-- View results
SELECT '📊 Summary Table Results:' AS INFO;
SELECT * FROM orders_summary ORDER BY customer_id;

-- ==========================
-- Show Task History
-- ==========================
SELECT '📋 Task Execution History:' AS INFO;
SELECT 
    name,
    state,
    scheduled_time,
    completed_time,
    DATEDIFF('second', scheduled_time, completed_time) as execution_seconds
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(
    TASK_NAME => 'PROCESS_ORDERS_TASK',
    SCHEDULED_TIME_RANGE_START => DATEADD('hour', -1, CURRENT_TIMESTAMP())
))
ORDER BY scheduled_time DESC
LIMIT 5;

-- Stream should now be empty (consumed by task)
SELECT '🔍 Stream after task execution (should be empty):' AS INFO;
SELECT * FROM orders_stream;

