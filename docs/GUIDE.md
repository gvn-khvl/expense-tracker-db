# Project Guide: Personal Expense Tracker

Your step-by-step checklist. Tick each box as you go.

## Done so far
- [x] Created the `expense_tracker` database in pgAdmin
- [x] Created 4 tables: `categories`, `merchants`, `payment_methods`, `transactions`
- [ ] **Step 0:** make sure the column is called `payment_method_id` (singular) in both tables:
  ```sql
  ALTER TABLE payment_methods RENAME COLUMN payment_methods_id TO payment_method_id;
  ALTER TABLE transactions    RENAME COLUMN payment_methods_id TO payment_method_id;
  ```
  Then check: Tables → payment_methods → Columns, and Tables → transactions → Columns.
  If you get *"column does not exist"*, it's already singular. That's fine.

## Step 4: Load the data (`sql/02_load_data.sql`)
Open the file in pgAdmin's Query Tool: click the folder icon, then pick the file. Work through the TODOs one at a time.

**Why a staging table?** The CSV has *names* ("Food", "Cash"). Your `transactions` table needs *ids*.
So you load the CSV as-is into `raw_transactions` first, then use SQL to turn names into ids.
Real data pipelines do the same thing: *land the raw data first, clean it second*.

```
transactions_sample.csv
        │  (Import)
        ▼
raw_transactions ──SELECT DISTINCT──► categories / merchants / payment_methods
        │                                      │
        └──────── JOIN on name ◄───────────────┘
                     │
                     ▼
               transactions
```

**Importing the CSV in pgAdmin:**
1. After creating `raw_transactions`, refresh Tables.
2. Right-click `raw_transactions` → **Import/Export Data…**
3. Choose **Import**. For the filename, browse to `expense-tracker-db\data\transactions_sample.csv`.
4. Format: **csv**. In the **Options** tab, turn **Header** ON and set Delimiter to `,`
5. Click OK. A message at the bottom right says whether it worked.

**You're done when:** `transactions` has **425** rows, and you have 8 categories, 27 merchants and 3 payment methods.

## Step 5: Report queries (`sql/03_reports.sql`)
Most questions need JOINs to show names instead of ids. Here's the pattern:
```sql
SELECT c.name AS category, SUM(t.amount) AS total
FROM transactions t
JOIN categories c ON t.category_id = c.category_id
GROUP BY c.name
ORDER BY total DESC;
```
Order of difficulty: Q1–Q4 and Q8 (GROUP BY) → Q9–Q10 (CTEs, subqueries) → Q5–Q7 (window functions).

Stuck for 30+ minutes on one question? Ask Claude for a **hint** (not the answer) for that question number.

## Step 6: Finish and publish
- [x] Schema diagram: it's in the README as a Mermaid diagram, which GitHub draws automatically
- [ ] Fill in the TODOs in `README.md`
- [ ] First commit: `git add .` then `git commit -m "Expense tracker database"`
- [ ] Create a new **public** repo on GitHub called `expense-tracker-db`, then push (GitHub shows you the commands)

## Level up (after Week 7: Python)
Write `load.py` that loads new monthly CSVs automatically and skips rows that are already in the database.
