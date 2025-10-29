# Side-by-Side Code Comparison

## 📊 Same Outcome, Two Approaches

Both approaches create a customer summary showing total orders and revenue. Here's how the code differs:

---

## Approach 1: Streams & Tasks (Traditional)

### Step 1: Create Stream (Track Changes)
```sql
CREATE OR REPLACE STREAM orders_stream 
ON TABLE raw_orders;
```

### Step 2: Create Target Table
```sql
CREATE OR REPLACE TABLE orders_summary (
    customer_id INTEGER,
    total_orders INTEGER,
    total_revenue DECIMAL(10,2),
    last_updated TIMESTAMP_NTZ
);
```

### Step 3: Create Task (Process Changes)
```sql
CREATE OR REPLACE TASK process_orders_task
    WAREHOUSE = COMPUTE_WH
    SCHEDULE = '1 MINUTE'
WHEN
    SYSTEM$STREAM_HAS_DATA('orders_stream')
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
```

### Step 4: Start Task
```sql
ALTER TASK process_orders_task RESUME;
```

**Total:** 4 objects, ~30 lines of code

---

## Approach 2: Dynamic Tables (Modern)

### One Step: Create Dynamic Table
```sql
CREATE OR REPLACE DYNAMIC TABLE orders_summary_dynamic
    TARGET_LAG = '1 MINUTE'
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
```

**Total:** 1 object, ~10 lines of code

---

## 📊 Visual Architecture

### Streams & Tasks Flow
```
┌─────────────┐
│ raw_orders  │ ← Source table
└──────┬──────┘
       │
       ↓
┌──────────────┐
│orders_stream │ ← Captures changes (INSERT/UPDATE/DELETE)
└──────┬───────┘
       │
       ↓
┌─────────────────────┐
│process_orders_task  │ ← Scheduled job (runs every 1 min)
└──────┬──────────────┘
       │
       ↓
┌────────────────┐
│orders_summary  │ ← Target table (updated via MERGE)
└────────────────┘
```

**Management:**
- ❌ You manage scheduling
- ❌ You write MERGE logic
- ❌ You monitor stream offset
- ❌ You handle dependencies

---

### Dynamic Tables Flow
```
┌─────────────┐
│ raw_orders  │ ← Source table
└──────┬──────┘
       │
       ↓ (automatic refresh)
┌─────────────────────────┐
│orders_summary_dynamic   │ ← Dynamic table (self-managing)
└─────────────────────────┘
```

**Management:**
- ✅ Snowflake manages scheduling
- ✅ Snowflake handles incremental updates
- ✅ Snowflake monitors freshness
- ✅ Snowflake tracks dependencies

---

## 🎯 Key Differences

| Aspect | Streams & Tasks | Dynamic Tables |
|--------|----------------|----------------|
| **Objects** | 3 (Stream + Task + Table) | 1 (Dynamic Table) |
| **Code Lines** | ~30 lines | ~10 lines |
| **Complexity** | Medium-High | Low |
| **MERGE Logic** | Manual | Automatic |
| **Scheduling** | Manual (SCHEDULE) | Automatic (TARGET_LAG) |
| **Monitoring** | Multiple queries | Single query |
| **Dependencies** | Manual wiring | Auto-discovered |
| **Schema Changes** | Manual updates | Auto-handled |

---

## 💰 Cost Comparison Example

### Scenario: 
- 1000 new orders per day
- Process every 1 minute
- X-Small warehouse

### Streams & Tasks:
```
Cost = 1440 task executions/day × ~2 seconds each
     = ~48 minutes warehouse time/day
     ≈ 1 credit/day (X-Small)
```

### Dynamic Tables:
```
Cost = Automatic incremental refresh
     = Optimized by Snowflake
     ≈ 0.5-1 credit/day (typically more efficient)
```

*Note: Actual costs vary. Dynamic Tables often more efficient due to built-in optimization.*

---

## 🔄 Layering Example

### With Streams & Tasks (Complex)
```sql
-- Stream 1
CREATE STREAM orders_stream ON TABLE raw_orders;

-- Task 1
CREATE TASK task1 AS MERGE INTO orders_summary ...;

-- Stream 2
CREATE STREAM summary_stream ON TABLE orders_summary;

-- Task 2 (depends on Task 1)
CREATE TASK task2 
    AFTER task1
AS MERGE INTO high_value_customers ...;

ALTER TASK task1 RESUME;
ALTER TASK task2 RESUME;
```
**Total:** 4 objects, complex dependency management

---

### With Dynamic Tables (Simple)
```sql
-- Layer 1
CREATE DYNAMIC TABLE orders_summary_dynamic
    TARGET_LAG = '1 MINUTE'
    WAREHOUSE = COMPUTE_WH
AS
    SELECT ...
    FROM raw_orders;

-- Layer 2 (automatically depends on Layer 1)
CREATE DYNAMIC TABLE high_value_customers
    TARGET_LAG = '2 MINUTES'
    WAREHOUSE = COMPUTE_WH
AS
    SELECT ...
    FROM orders_summary_dynamic;  -- Snowflake tracks this dependency!
```
**Total:** 2 objects, automatic dependency tracking

---

## 🎓 When Each Approach Shines

### Use Streams & Tasks When:

1. **Complex Conditional Logic**
```sql
-- Example: Different processing based on order value
CREATE TASK process_orders AS
IF EXISTS (SELECT 1 FROM orders_stream WHERE order_value > 10000) THEN
    -- Send to fraud detection
    INSERT INTO fraud_check_queue ...;
ELSE
    -- Standard processing
    MERGE INTO orders_summary ...;
END IF;
```

2. **Multiple Destinations**
```sql
-- One stream feeds multiple tasks
CREATE TASK task_summary AS MERGE INTO orders_summary ...;
CREATE TASK task_audit AS INSERT INTO audit_log ...;
CREATE TASK task_alert AS INSERT INTO alert_queue ...;
```

3. **External Integrations**
```sql
-- Call external API or webhook
CREATE TASK notify_external AS
CALL SYSTEM$SEND_EMAIL(...);
```

---

### Use Dynamic Tables When:

1. **Simple Transformations**
```sql
-- Just transform and aggregate
CREATE DYNAMIC TABLE customer_metrics AS
    SELECT customer_id, COUNT(*), SUM(revenue)
    FROM orders
    GROUP BY customer_id;
```

2. **Data Mart Pipelines**
```sql
-- Bronze → Silver → Gold pattern
CREATE DYNAMIC TABLE silver_orders AS SELECT ... FROM bronze_raw;
CREATE DYNAMIC TABLE gold_metrics AS SELECT ... FROM silver_orders;
```

3. **Rapid Development**
```sql
-- No need to think about streams, tasks, merges
-- Just write the query!
CREATE DYNAMIC TABLE my_view AS SELECT ...;
```

---

## 📈 Real-World Use Cases

### E-Commerce: Order Analytics

**Streams & Tasks:** ✅ Good if you need:
- Send high-value orders to fraud detection
- Notify warehouse system via API
- Complex inventory adjustments

**Dynamic Tables:** ✅ Better for:
- Customer order summaries
- Product sales metrics
- Daily/hourly sales dashboards

---

### IoT: Sensor Data

**Streams & Tasks:** ✅ Good if you need:
- Alert on anomaly detection
- Write to multiple systems
- Custom data quality checks

**Dynamic Tables:** ✅ Better for:
- Aggregated sensor readings
- Device health metrics
- Time-series rollups

---

### Finance: Transaction Processing

**Streams & Tasks:** ✅ Good if you need:
- Fraud detection logic
- Regulatory reporting (multiple outputs)
- Complex reconciliation

**Dynamic Tables:** ✅ Better for:
- Account balances
- Daily transaction summaries
- Customer portfolio metrics

---

## 🎯 Migration Path

### Moving from Streams & Tasks → Dynamic Tables

**Before (Streams & Tasks):**
```sql
CREATE STREAM my_stream ON TABLE source;

CREATE TASK my_task AS
    MERGE INTO target t
    USING (SELECT ... FROM my_stream) s
    ON t.id = s.id
    WHEN MATCHED THEN UPDATE SET ...
    WHEN NOT MATCHED THEN INSERT ...;
```

**After (Dynamic Tables):**
```sql
CREATE DYNAMIC TABLE target AS
    SELECT ... FROM source;
```

**That's it!** 🎉

---

## 🔍 Monitoring Comparison

### Check Freshness - Streams & Tasks
```sql
-- Check stream
SELECT SYSTEM$STREAM_HAS_DATA('orders_stream');

-- Check task status
SHOW TASKS LIKE 'process_orders_task';

-- Check task history
SELECT * FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(...));

-- Check stream offset
DESCRIBE STREAM orders_stream;
```

---

### Check Freshness - Dynamic Tables
```sql
-- Check status (one query!)
SELECT * FROM TABLE(
    INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(
        NAME => 'ORDERS_SUMMARY_DYNAMIC'
    )
);

-- That's it!
```

---

## 🏆 Bottom Line

| Metric | Winner |
|--------|--------|
| Simplicity | 🥇 Dynamic Tables |
| Development Speed | 🥇 Dynamic Tables |
| Code Maintenance | 🥇 Dynamic Tables |
| Flexibility | 🥇 Streams & Tasks |
| Custom Logic | 🥇 Streams & Tasks |
| Learning Curve | 🥇 Dynamic Tables |
| Enterprise Complexity | 🥇 Streams & Tasks |

**Recommendation:** 
- Use **Dynamic Tables** for 80% of transformation needs
- Use **Streams & Tasks** for the 20% requiring custom control

**Best Practice:**
Mix both! Use Dynamic Tables for standard transformations, and Streams & Tasks for complex orchestration.

---

*Happy transforming!* 🚀

