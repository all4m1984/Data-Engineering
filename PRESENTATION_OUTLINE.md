# 🎤 Presentation Outline: Snowflake CDC Approaches

**Duration:** 10 minutes  
**Format:** Live demo with code execution  
**Audience:** Data Engineers, Architects, Technical Decision Makers

---

## 📑 Slide/Section Breakdown

### OPENING (30 seconds)

**[Slide 1: Title]**
```
Snowflake Change Data Capture:
Streams & Tasks vs Dynamic Tables
```

**Speaker Notes:**
- "Today we're comparing two ways to handle incremental data transformations"
- "We'll build the same solution twice to see trade-offs"
- "10 minutes, live demo, practical comparison"

---

### SECTION 1: Problem Statement (30 seconds)

**[Slide 2: Business Scenario]**
```
Challenge: Real-Time Customer Analytics

Input: Order transactions (continuous stream)
Output: Customer summaries (total orders, revenue)
Requirement: Keep data fresh (< 1 minute lag)
```

**Speaker Notes:**
- "Classic CDC use case - e-commerce analytics"
- "Raw orders coming in continuously"
- "Need aggregated customer metrics in near real-time"
- "Let's see two solutions"

**[Live Demo: Show Setup]**
```sql
-- Execute: 01_setup_demo_data.sql
SELECT * FROM raw_orders;
```

**Visual:** Show 5 initial orders on screen

---

### SECTION 2: Solution 1 - Streams & Tasks (3 minutes)

**[Slide 3: Streams & Tasks Architecture]**
```
┌─────────┐
│ Orders  │
└────┬────┘
     ↓
┌─────────┐    ┌────────┐    ┌─────────┐
│ Stream  │ → │  Task   │ → │ Summary │
└─────────┘    └────────┘    └─────────┘

Three Objects • Manual Wiring • Full Control
```

**Speaker Notes:**
- "Traditional approach using three components"
- "Stream captures every change"
- "Task processes changes on schedule"
- "Full control but more complexity"

**[Live Demo: Build It]**

**Step 1: Create Stream (30 sec)**
```sql
CREATE STREAM orders_stream ON TABLE raw_orders;
SELECT * FROM orders_stream;  -- Empty initially
```
- "Stream is like a changelog - tracks all DML operations"

**Step 2: Create Task (60 sec)**
```sql
CREATE TASK process_orders_task
    WAREHOUSE = COMPUTE_WH
    SCHEDULE = '1 MINUTE'
WHEN SYSTEM$STREAM_HAS_DATA('orders_stream')
AS
    MERGE INTO orders_summary ...;
```
- "Task runs every minute, but only if stream has data"
- "MERGE statement handles inserts and updates"
- "We write all the transformation logic"

**Step 3: Demonstrate (90 sec)**
```sql
-- Insert new orders
INSERT INTO raw_orders VALUES (...);

-- Check stream (has changes)
SELECT * FROM orders_stream;

-- Execute task
EXECUTE TASK process_orders_task;

-- See results
SELECT * FROM orders_summary;

-- Stream is now empty (consumed)
SELECT * FROM orders_stream;
```

**Key Points to Emphasize:**
- ✅ "Full control over refresh logic"
- ✅ "Can add complex conditions"
- ❌ "Required 3 objects"
- ❌ "Had to write MERGE logic"

---

### SECTION 3: Solution 2 - Dynamic Tables (2.5 minutes)

**[Slide 4: Dynamic Tables Architecture]**
```
┌─────────┐
│ Orders  │
└────┬────┘
     ↓ (automatic)
┌─────────────────┐
│ Dynamic Table   │
└─────────────────┘

One Object • Automatic Refresh • Declarative
```

**Speaker Notes:**
- "Modern approach - simpler and declarative"
- "Just write the query you want"
- "Snowflake handles everything else"

**[Live Demo: Build It]**

**Step 1: Create Dynamic Table (45 sec)**
```sql
CREATE DYNAMIC TABLE orders_summary_dynamic
    TARGET_LAG = '1 MINUTE'
    WAREHOUSE = COMPUTE_WH
AS
    SELECT 
        customer_id,
        COUNT(*) as total_orders,
        SUM(quantity * unit_price) as total_revenue
    FROM raw_orders
    WHERE status = 'completed'
    GROUP BY customer_id;
```
- "Notice: Just a SELECT query!"
- "No stream, no task, no MERGE"
- "TARGET_LAG tells Snowflake: keep this fresh within 1 minute"

**Step 2: Demonstrate (60 sec)**
```sql
-- Insert new orders
INSERT INTO raw_orders VALUES (...);

-- Refresh for demo (normally automatic)
ALTER DYNAMIC TABLE orders_summary_dynamic REFRESH;

-- See results (same as Streams & Tasks!)
SELECT * FROM orders_summary_dynamic;
```

**Step 3: Show Advanced Feature (45 sec)**
```sql
-- Create layered dynamic table
CREATE DYNAMIC TABLE high_value_customers
    TARGET_LAG = '2 MINUTES'
AS
    SELECT ...
    FROM orders_summary_dynamic;  -- Built on another dynamic table!
```
- "Can layer dynamic tables - Snowflake tracks dependencies automatically"

**Key Points to Emphasize:**
- ✅ "One object instead of three"
- ✅ "Simple SELECT syntax"
- ✅ "Automatic dependency tracking"
- ✅ "Snowflake optimizes refresh automatically"
- ❌ "Less control over refresh behavior"

---

### SECTION 4: Comparison & Decision Guide (2 minutes)

**[Slide 5: Feature Comparison]**
```
┌─────────────────────┬────────────┬─────────────┐
│ Feature             │ Streams &  │  Dynamic    │
│                     │   Tasks    │   Tables    │
├─────────────────────┼────────────┼─────────────┤
│ Setup Complexity    │   High     │    Low      │
│ Code Volume         │   More     │    Less     │
│ Control Level       │   High     │   Medium    │
│ Auto Dependencies   │    No      │    Yes      │
│ Learning Curve      │  Steeper   │   Gentle    │
└─────────────────────┴────────────┴─────────────┘
```

**Speaker Notes:**
- "Both achieve same result - different trade-offs"
- Walk through each row briefly

**[Slide 6: When to Use What]**
```
Use STREAMS & TASKS when:
  • Complex conditional logic needed
  • Multiple outputs from one source
  • Custom error handling required
  • Integration with external systems

Use DYNAMIC TABLES when:
  • Simple to moderate transformations  ← 80% of cases!
  • Building data marts/aggregations
  • Rapid prototyping
  • Layered transformations
```

**Speaker Notes:**
- "Dynamic Tables cover 80% of use cases"
- "Use Streams & Tasks for the complex 20%"
- "Not either/or - use both where appropriate"

**[Slide 7: Real-World Examples]**
```
✅ Dynamic Tables:
   • Customer 360 views
   • Sales dashboards
   • Product metrics
   • Time-series rollups

✅ Streams & Tasks:
   • Fraud detection with custom logic
   • Multi-system synchronization
   • Complex data quality pipelines
   • External API integrations
```

---

### SECTION 5: Best Practices (1 minute)

**[Slide 8: Best Practices]**
```
1. Start Simple
   → Default to Dynamic Tables for new projects

2. Monitor Performance
   → Use refresh history queries shown in demo

3. Set Appropriate LAG
   → Don't make TARGET_LAG too aggressive (costs ↑)

4. Layer Thoughtfully
   → Bronze → Silver → Gold pattern with Dynamic Tables

5. Mix Approaches
   → Use both in same pipeline where makes sense
```

**Speaker Notes:**
- Quick runthrough of each point
- "Most important: start with Dynamic Tables"
- "Graduate to Streams & Tasks only when needed"

---

### SECTION 6: Cost Considerations (45 seconds)

**[Slide 9: Cost Comparison]**
```
Both approaches:
  • Pay for warehouse compute time
  • Charged during refresh/execution

Dynamic Tables often cheaper because:
  • Automatic incremental optimization
  • Snowflake manages efficiency
  • No wasted empty task runs

Example (1000 orders/day):
  • Streams & Tasks: ~1 credit/day
  • Dynamic Tables: ~0.5-1 credit/day
  
(Actual costs vary by workload)
```

**Speaker Notes:**
- "Cost similar for simple cases"
- "Dynamic Tables often more efficient"
- "Snowflake optimizes behind scenes"

---

### CLOSING (30 seconds)

**[Slide 10: Key Takeaways]**
```
🎯 Key Takeaways:

1. Same outcome, different approaches
2. Dynamic Tables = simpler (80% of cases)
3. Streams & Tasks = more control (20%)
4. Not mutually exclusive - use both!
5. Start simple, add complexity only when needed

Resources:
  • Demo files: [provide link/repo]
  • Snowflake docs: docs.snowflake.com
```

**Speaker Notes:**
- "Both production-ready approaches"
- "Choose based on specific requirements"
- "Demo files available for you to try"

**[Final Slide: Q&A]**
```
Questions?

Common Queries:
• Can I mix both? → Yes!
• Which is faster? → Similar performance
• Migration path? → Dynamic Tables easier to refactor
```

---

## 🎬 Presentation Tips

### Before You Start
- [ ] Run through demo once to ensure all scripts work
- [ ] Have both SQL editor and Snowflake UI visible
- [ ] Pre-execute setup script if time is very tight
- [ ] Test screen sharing / projector
- [ ] Have quick reference card ready

### During Presentation
- **Pace yourself** - 10 minutes goes fast
- **Don't wait for scheduled tasks** - Use EXECUTE/REFRESH for immediate results
- **Show, don't just tell** - Let the code speak
- **Emphasize simplicity difference** - 3 objects vs 1 is the key message
- **Be ready for questions** - Know FAQ answers

### Common Questions & Answers

**Q: "Which is more mature?"**
- A: Streams & Tasks (older). Dynamic Tables GA in 2023 but production-ready.

**Q: "Can I convert existing tasks to dynamic tables?"**
- A: Yes! Often just take the query from task, wrap in CREATE DYNAMIC TABLE.

**Q: "What about error handling?"**
- A: Streams & Tasks give more control. Dynamic Tables handle errors automatically.

**Q: "Real-time latency?"**
- A: Both achieve near-real-time (1 min minimum). For sub-second, need Snowpipe Streaming.

**Q: "Can tasks call stored procedures?"**
- A: Yes! That's when Streams & Tasks shine - custom logic.

---

## 📊 Optional: Detailed Timing Breakdown

| Section | Time | Cumulative |
|---------|------|------------|
| Opening | 0:30 | 0:30 |
| Problem Statement | 0:30 | 1:00 |
| Streams & Tasks Demo | 3:00 | 4:00 |
| Dynamic Tables Demo | 2:30 | 6:30 |
| Comparison | 2:00 | 8:30 |
| Best Practices | 1:00 | 9:30 |
| Q&A Buffer | 0:30 | 10:00 |

---

## 🎨 Visual Aids Suggestions

If creating PowerPoint/slides:

1. **Architecture Diagrams**
   - Use flowcharts showing data flow
   - Highlight # of objects needed

2. **Code Highlighting**
   - Side-by-side code comparison
   - Highlight differences (MERGE vs SELECT)

3. **Results Screenshots**
   - Before/after data views
   - Task/refresh history tables

4. **Comparison Table**
   - Color-coded (green=better, red=limitation)

---

## 🚀 Ready to Present!

**Remember:**
- ✅ Confidence - both approaches are valid
- ✅ Simplicity - emphasize how Dynamic Tables reduce complexity
- ✅ Practicality - share real use cases
- ✅ Balance - don't bash either approach

**You've got this!** 🎉

---

## 📝 Post-Presentation

After demo:
1. Run `04_cleanup.sql`
2. Share demo files with audience
3. Gather feedback
4. Update scripts based on questions received

Good luck! 🌟

