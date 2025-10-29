# Snowflake CDC Demo Guide: Streams & Tasks vs Dynamic Tables

## 🎯 Demo Overview
**Total Time:** 10 minutes  
**Objective:** Compare two approaches to incremental data transformation in Snowflake

---

## 📋 Demo Flow (10 Minutes)

### **Minute 0-1: Setup & Context** ⏱️ 1 min
**Script:** "Today I'll show you two ways to handle incremental data transformations in Snowflake: the traditional Streams & Tasks approach versus the newer Dynamic Tables feature."

**Action:**
```sql
-- Run: 01_setup_demo_data.sql
```

**Talking Points:**
- We have a simple e-commerce scenario with order data
- Goal: Create real-time customer summary with total orders and revenue
- Let's see how each approach handles this

---

### **Minute 1-4: Streams & Tasks Demo** ⏱️ 3 min

**Script:** "First, the traditional approach using Streams and Tasks."

**Actions:**
```sql
-- Run: 02_streams_tasks_demo.sql (in sections)
```

**Key Points to Highlight:**

1. **Stream Creation** (30 sec)
   - "Streams capture CDC - every INSERT, UPDATE, DELETE"
   - Show empty stream initially

2. **Task Creation** (45 sec)
   - "Tasks are scheduled jobs that process stream data"
   - Point out: WHEN clause (conditional execution)
   - Show MERGE logic for incremental updates

3. **Live Demo** (90 sec)
   - Insert new orders
   - Show stream populated with changes
   - Execute task manually (for demo speed)
   - Show results in summary table
   - **Important:** Show stream is now empty (consumed)

4. **Task History** (15 sec)
   - Quick view of task execution history

---

### **Minute 4-7: Dynamic Tables Demo** ⏱️ 3 min

**Script:** "Now, let's see how Dynamic Tables simplify this entire process."

**Actions:**
```sql
-- Run: 03_dynamic_tables_demo.sql
```

**Key Points to Highlight:**

1. **Single Declaration** (45 sec)
   - "Notice: No separate stream, no task, no MERGE logic"
   - Just write a SELECT statement!
   - TARGET_LAG defines data freshness

2. **Automatic Updates** (60 sec)
   - Insert new orders
   - Refresh dynamic table
   - Show updated results automatically

3. **Advanced Feature: Layered Tables** (75 sec)
   - Show `high_value_customers` dynamic table
   - Built on top of another dynamic table
   - Snowflake manages the entire dependency graph

---

### **Minute 7-9: Comparison & Discussion** ⏱️ 2 min

#### **When to Use STREAMS & TASKS** ✅

**Benefits:**
- ✅ **Fine-grained control** - Complex logic, custom error handling
- ✅ **Multiple destinations** - One stream can feed multiple tasks
- ✅ **Conditional logic** - Different processing based on conditions
- ✅ **Cross-database operations** - More flexibility
- ✅ **Mature feature** - Available longer, well-documented

**Drawbacks:**
- ❌ **Complex setup** - Multiple objects to manage (stream + task + target)
- ❌ **Manual dependency management** - You wire everything together
- ❌ **More code** - MERGE statements, error handling
- ❌ **Monitoring overhead** - Track streams, tasks separately
- ❌ **Schema evolution** - Manual handling of source changes

---

#### **When to Use DYNAMIC TABLES** ✅

**Benefits:**
- ✅ **Simple & declarative** - Just write SQL SELECT
- ✅ **Automatic refresh** - Snowflake handles scheduling
- ✅ **Dependency management** - Snowflake tracks DAG automatically
- ✅ **Less code** - No MERGE, no task management
- ✅ **Schema evolution** - Easier to handle source changes
- ✅ **Incremental processing** - Automatic optimization

**Drawbacks:**
- ❌ **Less control** - Can't customize refresh logic easily
- ❌ **Newer feature** - Less mature (GA in 2023)
- ❌ **Target LAG limitations** - Minimum 1 minute
- ❌ **Single output** - One dynamic table per query
- ❌ **Cost transparency** - Harder to predict compute usage initially

---

### **Minute 9-10: Recommendations & Q&A** ⏱️ 1 min

**Decision Matrix:**

| Scenario | Recommended Approach |
|----------|---------------------|
| Simple transformations & aggregations | **Dynamic Tables** 🏆 |
| Complex multi-step pipelines | **Streams & Tasks** |
| Rapid prototyping | **Dynamic Tables** 🏆 |
| Need fine-grained control | **Streams & Tasks** |
| Building data marts/cubes | **Dynamic Tables** 🏆 |
| Custom error handling required | **Streams & Tasks** |
| Layered transformations | **Dynamic Tables** 🏆 |

**Final Recommendation:**
> "Start with Dynamic Tables for 80% of use cases. They're simpler, faster to develop, and self-managing. Use Streams & Tasks when you need specific control or complex orchestration."

---

## 🔧 Technical Notes

### Cost Considerations
- **Streams:** Minimal storage cost for change tracking
- **Tasks:** Pay per execution (warehouse time)
- **Dynamic Tables:** Pay for compute during refresh (can be more efficient due to incremental processing)

### Performance Tips
- **Streams & Tasks:** Use SYSTEM$STREAM_HAS_DATA to avoid unnecessary runs
- **Dynamic Tables:** Set appropriate TARGET_LAG (don't make it too aggressive)
- Both approaches support incremental processing (not full table scans)

### Monitoring
- **Streams & Tasks:** Use TASK_HISTORY(), check stream offset
- **Dynamic Tables:** Use DYNAMIC_TABLE_REFRESH_HISTORY(), DYNAMIC_TABLE_GRAPH_HISTORY()

---

## 🎬 Demo Tips

1. **Have both Snowflake UI and SQL open**
   - SQL for running commands
   - UI for showing visual task graph (if time permits)

2. **Pre-run the setup** if demo time is tight
   - Have 01_setup_demo_data.sql already executed

3. **Don't wait for scheduled tasks**
   - Use EXECUTE TASK and ALTER DYNAMIC TABLE REFRESH for immediate results

4. **Show task/refresh history**
   - Proves it ran automatically in real scenarios

5. **Prepare for common questions:**
   - "Can I mix both approaches?" - Yes! Use what fits each use case
   - "What about real-time?" - Both can be near-real-time (1-minute lag)
   - "Cost comparison?" - Dynamic Tables often cheaper for simple cases

---

## 📊 Expected Results

After running all scripts, you should have:
- `raw_orders`: 11 rows (5 initial + 6 from demos)
- `orders_summary`: Customer aggregates (Streams & Tasks approach)
- `orders_summary_dynamic`: Customer aggregates (Dynamic Tables approach)
- `high_value_customers`: Filtered, tiered customers (layered Dynamic Table)

Both summary tables should show similar results, demonstrating both approaches work - with different trade-offs!

---

## 🧹 Cleanup

```sql
-- Run: 04_cleanup.sql (after demo)
```

---

## 📚 Additional Resources

- [Snowflake Streams Documentation](https://docs.snowflake.com/en/user-guide/streams)
- [Snowflake Tasks Documentation](https://docs.snowflake.com/en/user-guide/tasks-intro)
- [Dynamic Tables Documentation](https://docs.snowflake.com/en/user-guide/dynamic-tables-about)
- [Dynamic Tables Best Practices](https://docs.snowflake.com/en/user-guide/dynamic-tables-best-practices)

