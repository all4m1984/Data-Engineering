/*
===============================================
SNOWFLAKE DEMO: SETUP - Sample E-commerce Data
===============================================
Purpose: Create base tables with sample data for demonstrating
         Streams/Tasks vs Dynamic Tables
Time: ~1 minute
*/

-- Step 1: Create database and schema
CREATE OR REPLACE DATABASE DEMO_CDC;
CREATE OR REPLACE SCHEMA DEMO_CDC.SALES_DATA;

USE SCHEMA DEMO_CDC.SALES_DATA;

-- Step 2: Create source table for orders
CREATE OR REPLACE TABLE raw_orders (
    order_id INTEGER,
    customer_id INTEGER,
    product_name VARCHAR(100),
    quantity INTEGER,
    unit_price DECIMAL(10,2),
    order_date TIMESTAMP_NTZ,
    status VARCHAR(20)
);

-- Step 3: Insert initial sample data
INSERT INTO raw_orders VALUES
    (1, 101, 'Laptop', 1, 1200.00, '2025-10-28 09:00:00', 'completed'),
    (2, 102, 'Mouse', 2, 25.00, '2025-10-28 09:15:00', 'completed'),
    (3, 103, 'Keyboard', 1, 75.00, '2025-10-28 09:30:00', 'completed'),
    (4, 104, 'Monitor', 2, 300.00, '2025-10-28 10:00:00', 'completed'),
    (5, 105, 'USB Cable', 5, 10.00, '2025-10-28 10:30:00', 'completed');

-- Step 4: Verify data
SELECT * FROM raw_orders;

SELECT '✅ Setup Complete! Raw orders table created with sample data.' AS STATUS;

