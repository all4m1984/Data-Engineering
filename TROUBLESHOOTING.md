# 🔧 Troubleshooting Guide

Quick solutions for common issues during the demo.

---

## ⚠️ Common Issues & Solutions

### Issue 1: Task Won't Start / Shows as "Suspended"

**Symptoms:**
```sql
SHOW TASKS;
-- STATE shows 'suspended'
```

**Solution:**
```sql
-- Resume the task
ALTER TASK process_orders_task RESUME;

-- Verify it's running
SHOW TASKS LIKE 'process_orders_task';
-- STATE should now be 'started'
```

**Why This Happens:**
- Tasks are created in suspended state by default
- Must explicitly resume them

---

### Issue 2: "Insufficient Privileges" Error

**Symptoms:**
```
SQL compilation error: Insufficient privileges to operate on database 'DEMO_CDC'
```

**Solutions:**

**Option A: Use ACCOUNTADMIN role**
```sql
USE ROLE ACCOUNTADMIN;
-- Then run scripts
```

**Option B: Grant required privileges**
```sql
-- If you have a custom role
GRANT CREATE DATABASE ON ACCOUNT TO ROLE <your_role>;
GRANT CREATE SCHEMA ON DATABASE DEMO_CDC TO ROLE <your_role>;
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE <your_role>;
```

---

### Issue 3: Warehouse Doesn't Exist / Suspended

**Symptoms:**
```
Object does not exist or not authorized: 'COMPUTE_WH'
```

**Solutions:**

**Check available warehouses:**
```sql
SHOW WAREHOUSES;
```

**Option A: Create COMPUTE_WH**
```sql
CREATE WAREHOUSE IF NOT EXISTS COMPUTE_WH 
    WITH WAREHOUSE_SIZE = 'X-SMALL' 
    AUTO_SUSPEND = 60 
    AUTO_RESUME = TRUE;
```

**Option B: Use existing warehouse**
```sql
-- Replace COMPUTE_WH with your warehouse name in all scripts
-- Find/Replace: COMPUTE_WH → YOUR_WAREHOUSE_NAME
```

**Resume suspended warehouse:**
```sql
ALTER WAREHOUSE COMPUTE_WH RESUME;
```

---

### Issue 4: Stream Shows No Data

**Symptoms:**
```sql
SELECT * FROM orders_stream;
-- Returns empty result even after INSERT
```

**Diagnosis:**
```sql
-- Check if stream exists
SHOW STREAMS;

-- Check stream metadata
DESCRIBE STREAM orders_stream;
```

**Solutions:**

**Solution 1: Stream was already consumed**
```sql
-- If task already ran, stream is empty (expected behavior)
-- Insert more data to see it again
INSERT INTO raw_orders VALUES (99, 999, 'Test', 1, 100, CURRENT_TIMESTAMP(), 'completed');

-- Check again
SELECT * FROM orders_stream;
```

**Solution 2: Recreate stream**
```sql
DROP STREAM IF EXISTS orders_stream;
CREATE STREAM orders_stream ON TABLE raw_orders;

-- Insert data
INSERT INTO raw_orders VALUES (99, 999, 'Test', 1, 100, CURRENT_TIMESTAMP(), 'completed');

-- Should see data now
SELECT * FROM orders_stream;
```

---

### Issue 5: Dynamic Table Won't Refresh

**Symptoms:**
```sql
SELECT * FROM orders_summary_dynamic;
-- Shows old data even after source changes
```

**Solutions:**

**Manual refresh for demo:**
```sql
-- Force immediate refresh
ALTER DYNAMIC TABLE orders_summary_dynamic REFRESH;
```

**Check dynamic table status:**
```sql
SHOW DYNAMIC TABLES LIKE 'orders_summary_dynamic';
-- Look at SCHEDULING_STATE column
```

**Check refresh history:**
```sql
SELECT 
    name,
    state,
    refresh_action,
    refresh_trigger,
    data_timestamp
FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(
    NAME => 'ORDERS_SUMMARY_DYNAMIC'
))
ORDER BY data_timestamp DESC
LIMIT 5;
```

**If refresh failed:**
```sql
-- Recreate the dynamic table
DROP DYNAMIC TABLE IF EXISTS orders_summary_dynamic;

CREATE DYNAMIC TABLE orders_summary_dynamic
    TARGET_LAG = '1 MINUTE'
    WAREHOUSE = COMPUTE_WH
AS
    SELECT 
        customer_id,
        COUNT(*) as total_orders,
        SUM(quantity * unit_price) as total_revenue,
        MAX(order_date) as last_order_date
    FROM raw_orders
    WHERE status = 'completed'
    GROUP BY customer_id;

ALTER DYNAMIC TABLE orders_summary_dynamic REFRESH;
```

---

### Issue 6: Task Execution Fails

**Symptoms:**
```sql
-- Task history shows 'FAILED' state
SELECT * FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(...));
```

**Diagnosis:**
```sql
-- Check error message
SELECT 
    name,
    state,
    error_code,
    error_message
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(
    TASK_NAME => 'PROCESS_ORDERS_TASK',
    SCHEDULED_TIME_RANGE_START => DATEADD('hour', -1, CURRENT_TIMESTAMP())
))
WHERE state = 'FAILED'
ORDER BY scheduled_time DESC;
```

**Common Causes & Solutions:**

**Cause 1: Target table doesn't exist**
```sql
-- Create the target table
CREATE OR REPLACE TABLE orders_summary (
    customer_id INTEGER,
    total_orders INTEGER,
    total_revenue DECIMAL(10,2),
    last_updated TIMESTAMP_NTZ
);
```

**Cause 2: SQL syntax error in task**
```sql
-- Drop and recreate task with correct syntax
DROP TASK IF EXISTS process_orders_task;
-- Then run the CREATE TASK statement again
```

---

### Issue 7: "Database Already Exists" Error

**Symptoms:**
```
SQL compilation error: Database 'DEMO_CDC' already exists
```

**Solutions:**

**Option A: Use existing database**
```sql
-- Just use it instead of creating
USE DATABASE DEMO_CDC;
USE SCHEMA SALES_DATA;

-- Proceed with rest of demo
```

**Option B: Drop and recreate (if safe)**
```sql
-- WARNING: This deletes all data in DEMO_CDC!
DROP DATABASE IF EXISTS DEMO_CDC;

-- Then run setup script again
```

**Option C: Use different name**
```sql
-- Find/replace in scripts: DEMO_CDC → DEMO_CDC_V2
CREATE DATABASE DEMO_CDC_V2;
```

---

### Issue 8: Results Don't Show New Data

**Symptoms:**
- Inserted new orders but summary tables don't update

**Checklist:**

**For Streams & Tasks:**
```sql
-- 1. Check if stream has data
SELECT * FROM orders_stream;
-- Should see your new inserts

-- 2. Check task state
SHOW TASKS;
-- Should be 'started'

-- 3. Manually execute task
EXECUTE TASK process_orders_task;

-- 4. Check results
SELECT * FROM orders_summary;

-- 5. Check task history for errors
SELECT * FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(...));
```

**For Dynamic Tables:**
```sql
-- 1. Check source table has new data
SELECT * FROM raw_orders ORDER BY order_id DESC LIMIT 5;

-- 2. Manually refresh
ALTER DYNAMIC TABLE orders_summary_dynamic REFRESH;

-- 3. Check results
SELECT * FROM orders_summary_dynamic;

-- 4. Check for refresh errors
SHOW DYNAMIC TABLES LIKE 'orders_summary_dynamic';
```

---

### Issue 9: Performance is Slow

**Symptoms:**
- Queries or refreshes taking too long

**Solutions:**

**Check warehouse size:**
```sql
SHOW WAREHOUSES;
-- If using X-SMALL, consider upgrading for demo
```

**Temporarily increase warehouse:**
```sql
ALTER WAREHOUSE COMPUTE_WH SET WAREHOUSE_SIZE = 'SMALL';

-- After demo, scale back down
ALTER WAREHOUSE COMPUTE_WH SET WAREHOUSE_SIZE = 'X-SMALL';
```

**Ensure warehouse auto-resume:**
```sql
ALTER WAREHOUSE COMPUTE_WH SET AUTO_RESUME = TRUE;
```

---

### Issue 10: Can't Drop Objects

**Symptoms:**
```
SQL execution error: Cannot drop stream ORDERS_STREAM as it's being used by task
```

**Solution - Drop in correct order:**
```sql
-- 1. First, suspend and drop tasks
ALTER TASK process_orders_task SUSPEND;
DROP TASK process_orders_task;

-- 2. Then drop streams
DROP STREAM orders_stream;

-- 3. Then drop dynamic tables (children first)
DROP DYNAMIC TABLE high_value_customers;  -- Child
DROP DYNAMIC TABLE orders_summary_dynamic;  -- Parent

-- 4. Finally drop regular tables
DROP TABLE orders_summary;
DROP TABLE raw_orders;
```

---

## 🚨 Emergency Demo Recovery

If demo goes completely sideways and you need to reset:

### Nuclear Option: Complete Reset
```sql
-- Stop everything
ALTER TASK IF EXISTS process_orders_task SUSPEND;

-- Drop everything (ignore errors)
DROP TASK IF EXISTS process_orders_task;
DROP STREAM IF EXISTS orders_stream;
DROP DYNAMIC TABLE IF EXISTS high_value_customers;
DROP DYNAMIC TABLE IF EXISTS orders_summary_dynamic;
DROP TABLE IF EXISTS orders_summary;
DROP TABLE IF EXISTS raw_orders;
DROP SCHEMA IF EXISTS DEMO_CDC.SALES_DATA;
DROP DATABASE IF EXISTS DEMO_CDC;

-- Wait 5 seconds
-- Then re-run: 01_setup_demo_data.sql
-- Start demo fresh
```

---

## 🔍 Diagnostic Queries

Keep these handy during demo:

### Check All Demo Objects
```sql
-- Tables
SHOW TABLES IN SCHEMA DEMO_CDC.SALES_DATA;

-- Streams
SHOW STREAMS IN SCHEMA DEMO_CDC.SALES_DATA;

-- Tasks
SHOW TASKS IN SCHEMA DEMO_CDC.SALES_DATA;

-- Dynamic Tables
SHOW DYNAMIC TABLES IN SCHEMA DEMO_CDC.SALES_DATA;
```

### Check Current Role & Warehouse
```sql
SELECT CURRENT_ROLE(), CURRENT_WAREHOUSE(), CURRENT_DATABASE(), CURRENT_SCHEMA();
```

### Check Warehouse Status
```sql
SHOW WAREHOUSES LIKE 'COMPUTE_WH';
```

### Monitor Resource Usage
```sql
-- Query history (last 10 minutes)
SELECT 
    query_text,
    execution_status,
    error_message,
    total_elapsed_time/1000 as seconds
FROM TABLE(INFORMATION_SCHEMA.QUERY_HISTORY(
    END_TIME_RANGE_START => DATEADD('minute', -10, CURRENT_TIMESTAMP())
))
WHERE execution_status != 'SUCCESS'
ORDER BY start_time DESC
LIMIT 10;
```

---

## 📞 Pre-Demo Validation Script

Run this before starting your demo to catch issues early:

```sql
-- === PRE-DEMO VALIDATION ===

-- 1. Check role
SELECT 'Current Role: ' || CURRENT_ROLE() as check_1;

-- 2. Check warehouse exists and is running
SHOW WAREHOUSES LIKE 'COMPUTE_WH';
ALTER WAREHOUSE COMPUTE_WH RESUME IF SUSPENDED;

-- 3. Check database doesn't already exist (or is clean)
SHOW DATABASES LIKE 'DEMO_CDC';
-- If exists, decide: keep or drop?

-- 4. Try creating a test table
CREATE OR REPLACE DATABASE DEMO_TEST;
CREATE TABLE DEMO_TEST.PUBLIC.test (id INT);
INSERT INTO DEMO_TEST.PUBLIC.test VALUES (1);
SELECT * FROM DEMO_TEST.PUBLIC.test;
DROP DATABASE DEMO_TEST;

-- If all above work, you're good to go!
SELECT '✅ Pre-demo validation PASSED' as status;
```

---

## 💡 Pro Tips

1. **Run scripts in sections** - Don't execute entire file at once. Run section by section so you can explain.

2. **Keep Snowflake UI open** - Visual confirmation helps if SQL results are confusing.

3. **Have this troubleshooting guide open** - On second monitor or phone.

4. **Test in advance** - Run through entire demo once before presenting.

5. **Know your account limits** - Some trial accounts have limitations on task scheduling.

6. **Time buffer** - If something breaks, skip to Dynamic Tables (simpler, more reliable).

7. **Have backup plan** - Screenshots of expected results if live demo fails completely.

---

## 🆘 When All Else Fails

**Fallback Strategy:**
1. Show the SQL scripts (don't execute live)
2. Walk through code logic
3. Explain what *would* happen
4. Show pre-captured screenshots of results
5. Focus on conceptual comparison rather than live demo

**Remember:** Even senior engineers have demos break. How you handle it matters more than the failure itself.

---

## 📋 Post-Demo Checklist

After successful demo:
- [ ] Run cleanup script (`04_cleanup.sql`)
- [ ] Suspend/scale down warehouse to save costs
- [ ] Document any issues encountered for next time
- [ ] Update scripts if you discovered improvements

---

**Stay calm and demo on!** 🚀

