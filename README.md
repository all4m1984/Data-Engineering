# Snowflake CDC Demo: Streams & Tasks vs Dynamic Tables

A complete 10-minute demonstration comparing two approaches to Change Data Capture (CDC) and incremental transformations in Snowflake.

## 🎯 What This Demo Shows

This demo illustrates how to build **real-time customer analytics** using two different Snowflake features:
1. **Streams & Tasks** - Traditional approach with fine-grained control
2. **Dynamic Tables** - Modern, declarative approach with automatic management

## 📁 Files Overview

| File | Purpose | Time | Description |
|------|---------|------|-------------|
| `01_setup_demo_data.sql` | Setup | 1 min | Creates sample e-commerce order data |
| `02_streams_tasks_demo.sql` | Demo Part 1 | 3 min | Demonstrates Streams & Tasks approach |
| `03_dynamic_tables_demo.sql` | Demo Part 2 | 3 min | Demonstrates Dynamic Tables approach |
| `04_cleanup.sql` | Cleanup | 30 sec | Removes all demo objects |
| `DEMO_GUIDE.md` | Full Guide | - | Detailed demo script with talking points |
| `QUICK_REFERENCE.md` | Cheat Sheet | - | Quick reference for presenter |
| `README.md` | This file | - | Overview and instructions |

## 🚀 Quick Start

### Prerequisites
- Snowflake account
- `COMPUTE_WH` warehouse (or update scripts with your warehouse name)
- Role with CREATE DATABASE privileges

### Running the Demo

1. **Open Snowflake SQL Worksheet**

2. **Execute files in order:**
   ```sql
   -- Step 1: Setup (1 minute)
   -- Run: 01_setup_demo_data.sql
   
   -- Step 2: Streams & Tasks (3 minutes)
   -- Run: 02_streams_tasks_demo.sql
   
   -- Step 3: Dynamic Tables (3 minutes)
   -- Run: 03_dynamic_tables_demo.sql
   
   -- Step 4: Discussion (2 minutes)
   -- Reference: DEMO_GUIDE.md
   
   -- Step 5: Q&A (1 minute)
   
   -- Step 6: Cleanup (after demo)
   -- Run: 04_cleanup.sql
   ```

3. **Keep handy while presenting:**
   - `DEMO_GUIDE.md` - Full script
   - `QUICK_REFERENCE.md` - Quick lookup

## 📊 What Gets Built

### Scenario
An e-commerce company wants to track customer purchase summaries in real-time:
- Total orders per customer
- Total revenue per customer
- Customer tier (VIP, Premium, Standard)

### Solution 1: Streams & Tasks
```
raw_orders → orders_stream → process_orders_task → orders_summary
```
- **Stream** captures all changes to `raw_orders`
- **Task** processes stream data every minute
- **Summary** table gets incrementally updated via MERGE

### Solution 2: Dynamic Tables
```
raw_orders → orders_summary_dynamic
                ↓
         high_value_customers (layered)
```
- **Dynamic Table** automatically refreshes based on source changes
- **Layered Dynamic Table** can be built on top
- Snowflake manages entire pipeline automatically

## 🎯 Key Comparison

### Streams & Tasks ⚙️

**Pros:**
- ✅ Fine-grained control over refresh logic
- ✅ Multiple tasks can consume one stream
- ✅ Complex conditional logic support
- ✅ Mature, well-documented feature

**Cons:**
- ❌ More complex setup (3 objects: stream + task + target)
- ❌ Manual dependency management
- ❌ More code (MERGE statements, error handling)
- ❌ Separate monitoring for each component

**Best For:** Complex pipelines requiring custom logic and control

---

### Dynamic Tables 📊

**Pros:**
- ✅ Simple, declarative (just write SELECT)
- ✅ Automatic refresh and optimization
- ✅ Built-in dependency tracking
- ✅ Layered tables (tables on tables)
- ✅ Less code to maintain

**Cons:**
- ❌ Less control over refresh behavior
- ❌ Newer feature (less mature)
- ❌ Minimum TARGET_LAG of 1 minute

**Best For:** Most transformation use cases (80%+), data marts, aggregations

---

## 💡 Decision Guide

| Your Need | Choose |
|-----------|--------|
| Simple aggregations & transformations | Dynamic Tables 🟢 |
| Complex multi-step orchestration | Streams & Tasks |
| Building data marts / cubes | Dynamic Tables 🟢 |
| Need custom error handling | Streams & Tasks |
| Rapid prototyping | Dynamic Tables 🟢 |
| Multiple outputs from same source | Streams & Tasks |
| Layered transformations (staging → mart) | Dynamic Tables 🟢 |

**Rule of Thumb:** Start with Dynamic Tables. Move to Streams & Tasks only when you need specific control.

## 🔧 Technical Details

### Objects Created
- **Database:** `DEMO_CDC`
- **Schema:** `DEMO_CDC.SALES_DATA`
- **Tables:** `raw_orders`, `orders_summary`
- **Stream:** `orders_stream`
- **Task:** `process_orders_task`
- **Dynamic Tables:** `orders_summary_dynamic`, `high_value_customers`

### Data Volume
- **Initial:** 5 orders
- **After demos:** 11 orders
- **Customers:** 7

### Compute Requirements
- Minimal (demo runs on X-Small warehouse)
- Total execution time: < 5 seconds

## 📚 Learning Resources

- [Snowflake Streams Documentation](https://docs.snowflake.com/en/user-guide/streams)
- [Snowflake Tasks Documentation](https://docs.snowflake.com/en/user-guide/tasks-intro)
- [Dynamic Tables Documentation](https://docs.snowflake.com/en/user-guide/dynamic-tables-about)
- [Dynamic Tables Best Practices](https://docs.snowflake.com/en/user-guide/dynamic-tables-best-practices)

## 🎤 Demo Tips

1. **Practice once before presenting** - Ensure all scripts work in your environment
2. **Don't wait for scheduled execution** - Use manual EXECUTE/REFRESH for speed
3. **Have Snowflake UI open** - Visual confirmation helps audience
4. **Emphasize simplicity difference** - 3 objects vs 1 object is key message
5. **Show refresh/task history** - Proves automation works

## ❓ FAQ

**Q: Do I need to modify the scripts?**  
A: Only if your warehouse isn't named `COMPUTE_WH` - do a find/replace.

**Q: Can I use a different database name?**  
A: Yes, change `DEMO_CDC` in all scripts to your preferred name.

**Q: What Snowflake edition do I need?**  
A: Standard edition or higher. Dynamic Tables available on all editions.

**Q: How much will this cost?**  
A: Very minimal - few credits. All operations complete in seconds.

**Q: Can I extend this demo?**  
A: Absolutely! Add more complex transformations, show error scenarios, or demonstrate monitoring tools.

## 🧹 Cleanup

After your demo, run:
```sql
-- File: 04_cleanup.sql
```

This will remove all demo objects cleanly. Optionally drops the entire database.

## 📝 Customization

Feel free to customize:
- Change product names to match your industry
- Add more complex transformations
- Increase data volume for stress testing
- Add error handling scenarios
- Show Snowflake UI visualizations

## 🤝 Contributing

This is a template demo. Adapt it to your specific use case and audience!

---

## 📄 License

Free to use and modify for educational and demonstration purposes.

---

**Ready to present?** 🎉  
Open `QUICK_REFERENCE.md` and let's go!

