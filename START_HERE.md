# 🚀 START HERE - Demo Setup Guide

Welcome to your Snowflake CDC demonstration package! This guide will get you ready in 5 minutes.

---

## 📦 What You Have

Your demo package contains everything you need for a **10-minute live demonstration** comparing Snowflake Streams & Tasks vs Dynamic Tables.

---

## ⚡ Quick Start (5 Minutes)

### Step 1: Choose Your Path (30 seconds)

**I'm presenting TODAY and need the essentials:**
→ Go to Step 2 below

**I have time to prepare thoroughly:**
→ Read `README.md` first, then come back here

---

### Step 2: Pre-Demo Preparation (2 minutes)

1. **Open these 3 files in tabs:**
   - `QUICK_REFERENCE.md` ← Keep this visible during demo
   - `01_setup_demo_data.sql` ← Execute first
   - `02_streams_tasks_demo.sql` ← Execute during demo
   - `03_dynamic_tables_demo.sql` ← Execute during demo

2. **Open Snowflake:**
   - Log into your Snowflake account
   - Open a SQL worksheet
   - Ensure you have a warehouse named `COMPUTE_WH` (or plan to change it)

3. **Verify permissions:**
   ```sql
   -- Run this quick check
   USE ROLE ACCOUNTADMIN;
   SHOW WAREHOUSES;
   ```

---

### Step 3: Practice Run (2 minutes)

**Execute in order:**

```sql
-- File 1: Setup (30 seconds)
-- Copy-paste from: 01_setup_demo_data.sql
-- Creates sample order data
```

```sql
-- File 2: Streams & Tasks (60 seconds)
-- Copy-paste from: 02_streams_tasks_demo.sql
-- Demonstrates traditional approach
```

```sql  
-- File 3: Dynamic Tables (30 seconds)
-- Copy-paste from: 03_dynamic_tables_demo.sql
-- Demonstrates modern approach
```

**Did everything work?** ✅ You're ready!

**Hit errors?** → Check `TROUBLESHOOTING.md`

---

### Step 4: Review Talking Points (30 seconds)

Open `QUICK_REFERENCE.md` and scan:
- Opening statement
- Key talking points
- Benefits comparison table

---

### Step 5: You're Ready! (Now)

- Keep `QUICK_REFERENCE.md` visible during presentation
- Execute SQL scripts section-by-section (not all at once)
- Refer to `DEMO_GUIDE.md` for detailed script if needed

---

## 📚 File Guide - When to Use What

### 🎯 ESSENTIAL (Must Read)

| File | Use When | Time |
|------|----------|------|
| `QUICK_REFERENCE.md` | During demo (keep visible) | - |
| `01_setup_demo_data.sql` | First step of demo | 30s |
| `02_streams_tasks_demo.sql` | Showing Streams & Tasks | 3m |
| `03_dynamic_tables_demo.sql` | Showing Dynamic Tables | 2m |
| `04_cleanup.sql` | After demo | 30s |

---

### 📖 HELPFUL (Read If Time)

| File | Use When | Time |
|------|----------|------|
| `README.md` | Understanding overall demo | 5m |
| `DEMO_GUIDE.md` | Detailed demo script | 10m |
| `PRESENTATION_OUTLINE.md` | Building slides/presentation | 15m |

---

### 🔍 REFERENCE (As Needed)

| File | Use When | Time |
|------|----------|------|
| `SIDE_BY_SIDE_COMPARISON.md` | Deep technical comparison | 10m |
| `TROUBLESHOOTING.md` | When things go wrong | - |
| `START_HERE.md` | You're reading it! | 5m |

---

## 🎬 Demo Flow Summary

```
┌─────────────────────────────────────────────────┐
│ 1. SETUP (1 min)                                │
│    → Run: 01_setup_demo_data.sql                │
│    → Show: 5 sample orders                      │
└─────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────┐
│ 2. STREAMS & TASKS (3 min)                      │
│    → Run: 02_streams_tasks_demo.sql             │
│    → Show: Stream → Task → Summary              │
│    → Emphasize: 3 objects, MERGE logic          │
└─────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────┐
│ 3. DYNAMIC TABLES (3 min)                       │
│    → Run: 03_dynamic_tables_demo.sql            │
│    → Show: Simple SELECT query                  │
│    → Emphasize: 1 object, automatic             │
└─────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────┐
│ 4. COMPARISON (2 min)                           │
│    → Reference: QUICK_REFERENCE.md              │
│    → Discuss: Benefits/drawbacks                │
│    → When to use each approach                  │
└─────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────┐
│ 5. Q&A (1 min)                                  │
│    → Reference: FAQ section                     │
│    → Encourage questions                        │
└─────────────────────────────────────────────────┘
```

---

## 🎯 Key Message (Remember This!)

**For Streams & Tasks:**
- 🔴 Complex: 3 objects (Stream + Task + Table)
- 🟢 Powerful: Full control and flexibility

**For Dynamic Tables:**
- 🟢 Simple: 1 object (just write SELECT)
- 🟢 Automatic: Snowflake manages everything

**Bottom Line:**
Use Dynamic Tables for 80% of cases. Use Streams & Tasks for complex 20%.

---

## ⚠️ Common Pitfalls to Avoid

1. **Don't wait for scheduled execution**
   - Use `EXECUTE TASK` and `ALTER DYNAMIC TABLE REFRESH` for immediate demo results

2. **Don't skip showing the stream consumed**
   - Key point: Stream is empty after task runs (show this!)

3. **Don't forget to resume task**
   - Tasks are created suspended - must `ALTER TASK ... RESUME`

4. **Don't make it too technical**
   - Focus on simplicity difference, not implementation details

5. **Don't forget cleanup**
   - Run `04_cleanup.sql` after demo to avoid lingering costs

---

## 🆘 Emergency Contacts

**If Demo Breaks:**
1. Stay calm
2. Open `TROUBLESHOOTING.md`
3. Find your error in the guide
4. Apply fix
5. Continue

**If Completely Stuck:**
- Skip to Dynamic Tables (more reliable, simpler)
- Show code walkthrough instead of live execution
- Focus on conceptual comparison

---

## ✅ Pre-Demo Checklist

Print this and check off before you start:

### Technical Setup
- [ ] Snowflake account accessible
- [ ] SQL worksheet open
- [ ] Warehouse available (COMPUTE_WH or other)
- [ ] ACCOUNTADMIN or similar role
- [ ] All SQL files ready in separate tabs

### Materials Ready
- [ ] `QUICK_REFERENCE.md` open and visible
- [ ] `TROUBLESHOOTING.md` accessible (just in case)
- [ ] Screen sharing / projector tested
- [ ] Timer set for 10 minutes

### Knowledge Check
- [ ] Practiced demo once successfully
- [ ] Know opening statement
- [ ] Understand key differences
- [ ] Reviewed FAQ answers
- [ ] Confident in your delivery

---

## 📊 Expected Outcomes

By the end of your demo, audience will:
- ✅ Understand two approaches to CDC in Snowflake
- ✅ Know when to use Streams & Tasks vs Dynamic Tables
- ✅ See practical code examples of both
- ✅ Have materials to try themselves

---

## 🎓 Bonus: After Your Demo

1. **Share the files** - Audience can try themselves
2. **Gather feedback** - What questions came up?
3. **Clean up** - Run `04_cleanup.sql`
4. **Reflect** - Update scripts if needed

---

## 💬 Opening Line (Memorize This)

> "Today I'll show you two ways to handle real-time data transformations in Snowflake. 
> We'll build the same customer analytics solution twice - once with the traditional 
> Streams & Tasks approach, and once with the newer Dynamic Tables feature. 
> By the end, you'll know exactly when to use each one."

---

## 🎤 Closing Line (Memorize This)

> "In summary: Dynamic Tables cover 80% of transformation needs with simpler code 
> and automatic management. Use Streams & Tasks for the 20% that needs custom control. 
> Both are production-ready, and you can use them together in the same pipeline. 
> Questions?"

---

## 🚀 Ready to Present?

**Yes, let's go!** → Keep `QUICK_REFERENCE.md` open and start with `01_setup_demo_data.sql`

**Need more prep?** → Read `DEMO_GUIDE.md` for full detailed walkthrough

**Want deeper understanding?** → Read `README.md` and `SIDE_BY_SIDE_COMPARISON.md`

---

## 📞 Quick Help

- **Forgot warehouse name?** → `SHOW WAREHOUSES;`
- **Permission errors?** → `USE ROLE ACCOUNTADMIN;`
- **Task not running?** → `ALTER TASK process_orders_task RESUME;`
- **Dynamic table not refreshing?** → `ALTER DYNAMIC TABLE orders_summary_dynamic REFRESH;`
- **Something else?** → Open `TROUBLESHOOTING.md`

---

**You've got this! Good luck! 🎉**

---

*Last updated: October 29, 2025*

