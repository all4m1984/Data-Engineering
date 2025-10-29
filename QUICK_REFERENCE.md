# 🎯 Quick Reference Card - 10 Minute Demo

## 📂 File Execution Order
1. `01_setup_demo_data.sql` → Creates sample data (1 min)
2. `02_streams_tasks_demo.sql` → Shows Streams & Tasks (3 min)
3. `03_dynamic_tables_demo.sql` → Shows Dynamic Tables (3 min)
4. Compare & discuss benefits/drawbacks (2 min)
5. Q&A (1 min)
6. `04_cleanup.sql` → Clean up (after demo)

---

## ⚡ Key Talking Points

### Streams & Tasks
```
🔴 3 Objects: Stream → Task → Target Table
🔴 Manual wiring and MERGE logic required
🟢 Fine-grained control & flexibility
```

### Dynamic Tables
```
🟢 1 Object: Just write SELECT query
🟢 Automatic refresh & dependency tracking
🔴 Less control over refresh logic
```

---

## 🎬 Demo Commands (Copy-Paste Ready)

### Section 1: Setup
```sql
-- Create database and sample orders
-- File: 01_setup_demo_data.sql
```

### Section 2: Streams & Tasks
```sql
-- Show CDC with Stream
SELECT * FROM orders_stream;

-- Show Task definition
SHOW TASKS;

-- Execute task manually for demo
EXECUTE TASK process_orders_task;

-- Show results
SELECT * FROM orders_summary ORDER BY customer_id;
```

### Section 3: Dynamic Tables
```sql
-- Show dynamic table simplicity
SELECT * FROM orders_summary_dynamic ORDER BY customer_id;

-- Show layered dynamic table
SELECT * FROM high_value_customers ORDER BY total_revenue DESC;

-- Show refresh history
SELECT * FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(
    NAME => 'ORDERS_SUMMARY_DYNAMIC'
)) ORDER BY data_timestamp DESC LIMIT 5;
```

---

## 📊 Benefits Comparison (Print This!)

| Feature | Streams & Tasks | Dynamic Tables |
|---------|----------------|----------------|
| **Setup Complexity** | 🔴 High (3 objects) | 🟢 Low (1 object) |
| **Code Required** | 🔴 More (MERGE logic) | 🟢 Less (SELECT only) |
| **Flexibility** | 🟢 High | 🔴 Medium |
| **Auto Dependencies** | 🔴 No (manual) | 🟢 Yes |
| **Maturity** | 🟢 Mature | 🟡 Newer (2023) |
| **Best For** | Complex pipelines | Simple transformations |

---

## 💡 When to Use What?

### Use **Streams & Tasks** when:
- Complex multi-step logic needed
- Multiple destinations from one source
- Custom error handling required
- Need very specific control

### Use **Dynamic Tables** when:
- Simple to moderate transformations
- Building data marts/aggregations
- Want automatic refresh management
- Building layered transformations (80% of cases!)

---

## 🎤 Opening Statement
*"Today I'll demonstrate two approaches to incremental data transformation in Snowflake: Streams & Tasks versus Dynamic Tables. We'll build the same customer summary using both methods, then compare their benefits and use cases."*

---

## 🎤 Closing Statement
*"In summary: Dynamic Tables are simpler and cover 80% of use cases. Use Streams & Tasks when you need fine-grained control. Both support incremental processing and are production-ready."*

---

## ❓ Expected Questions & Answers

**Q: Can I use both approaches together?**  
A: Yes! Use what fits each specific transformation need.

**Q: Which is cheaper?**  
A: Dynamic Tables are often more cost-effective for simple cases due to automatic optimization. Tasks give you more control over costs.

**Q: What about real-time latency?**  
A: Both can achieve near-real-time (1-minute lag minimum). For sub-second, consider Snowpipe Streaming.

**Q: Can Dynamic Tables replace all my tasks?**  
A: Not necessarily. Complex orchestration, external calls, or custom error handling still need Tasks.

**Q: What happens if my source table schema changes?**  
A: Dynamic Tables handle this more gracefully. Streams & Tasks require manual updates to MERGE logic.

---

## 🔧 Pre-Demo Checklist
- [ ] Snowflake account with COMPUTE_WH warehouse
- [ ] ACCOUNTADMIN or role with CREATE DATABASE privileges
- [ ] Snowflake UI open (for visual confirmation)
- [ ] SQL editor open with all 4 SQL files loaded
- [ ] This quick reference card printed/visible
- [ ] Test run completed successfully

---

## ⚠️ Troubleshooting

**Task doesn't execute:**
```sql
-- Check if task is running
SHOW TASKS;
-- Should show STATE = 'started'

-- If not, resume it
ALTER TASK process_orders_task RESUME;
```

**Dynamic Table not refreshing:**
```sql
-- Manual refresh for demo
ALTER DYNAMIC TABLE orders_summary_dynamic REFRESH;

-- Check status
SHOW DYNAMIC TABLES;
```

**Warehouse suspended:**
```sql
-- Resume warehouse
ALTER WAREHOUSE COMPUTE_WH RESUME;
```

---

## 📞 Emergency Contact
- Snowflake Docs: docs.snowflake.com
- Support: support.snowflake.com

**Good luck with your demo! 🎉**

