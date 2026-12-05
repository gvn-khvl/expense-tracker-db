# Personal Expense Tracker Database

A PostgreSQL database that stores six months of personal spending and answers questions about it with SQL.

> **Status:** COMPLETE

## What this project does
I designed a PostgreSQL database to track personal spending. I loaded 425 transactions from a CSV file using a staging table, split the data into 4 tables linked with foreign keys, and wrote 10 SQL queries to find spending patterns like monthly totals, top categories and the biggest purchase each month.

## Tech used
- PostgreSQL 18
- pgAdmin 4
- SQL (JOINs, CTEs, window functions)

## Database design
```mermaid
erDiagram
    categories ||--o{ transactions : "categorizes"
    merchants ||--o{ transactions : "sold at"
    payment_methods ||--o{ transactions : "paid with"

    categories {
        SERIAL category_id PK
        VARCHAR name UK
    }
    merchants {
        SERIAL merchant_id PK
        VARCHAR name UK
    }
    payment_methods {
        SERIAL payment_method_id PK
        VARCHAR name UK
    }
    transactions {
        SERIAL transaction_id PK
        DATE transaction_date
        VARCHAR description
        NUMERIC amount
        INT category_id FK
        INT merchant_id FK
        INT payment_method_id FK
    }
```

| Table | What it stores |
|---|---|
| `categories` | Spending categories (Food, Transport, ...) |
| `merchants` | Where the money was spent |
| `payment_methods` | Cash, E-wallet, Debit card |
| `transactions` | One row per purchase, linked to the 3 tables above with foreign keys |

## Data
`data/transactions_sample.csv` has 425 **fake** transactions (Jun–Nov 2026). No real personal data is in this repo.

### How the data flows
```mermaid
flowchart LR
    A[transactions_sample.csv<br/>425 rows] -->|pgAdmin Import| B[(raw_transactions<br/>staging table)]
    B -->|SELECT DISTINCT| C[(categories)]
    B -->|SELECT DISTINCT| D[(merchants)]
    B -->|SELECT DISTINCT| E[(payment_methods)]
    B -->|INSERT ... SELECT<br/>+ JOIN on names| F[(transactions)]
    C -.->|ids| F
    D -.->|ids| F
    E -.->|ids| F
    F -->|10 SQL queries| G[Reports<br/>03_reports.sql]
```

## How to run
1. Create a database: `CREATE DATABASE expense_tracker;`
2. Run `sql/01_create_tables.sql`
3. Run `sql/02_load_data.sql`
4. Run the queries in `sql/03_reports.sql`

## Questions answered
1. Total spending per month
2. Top 5 categories
3. Top 5 merchants by number of purchases
4. Average transaction per category
5. Biggest purchase each month
6. Month-over-month change per category
7. Running total within each month
8. Spending by day of the week
9. Months above average spending
10. Share of spending per payment method

## Sample result
**Q5 — Biggest purchase each month**

| Month | Date | Description | Merchant | Amount |
|---|---|---|---|---|
| 2026-06 | 2026-06-10 | Electricity bill | PowerGrid Electric | 1,920.75 |
| 2026-07 | 2026-07-18 | New laptop | TechZone | 32,999.00 |
| 2026-08 | 2026-08-03 | Semester books | Book Nook | 4,850.00 |
| 2026-09 | 2026-09-10 | Electricity bill | PowerGrid Electric | 1,740.25 |
| 2026-10 | 2026-10-24 | Birthday dinner | Golden Spoon Diner | 3,200.00 |
| 2026-11 | 2026-11-28 | Winter jacket | StyleHub | 2,750.00 |

The laptop purchase explains why July (65,744.75) was by far the most expensive month.

## What I learned
- How to split repeated data into lookup tables and connect them with **foreign keys**
- Why to load raw data into a **staging table** first, then clean and move it into the real tables
- How to use **JOINs** to turn ids back into readable names
- **Window functions**: `ROW_NUMBER` for "top 1 per group", `LAG` for comparing to the previous month, and `SUM() OVER` for running totals
- My `CREATE TABLE` failed because a column was named `payment_methods_id` in one table and `payment_method_id` in another, so I learned to keep naming consistent

## Next steps
- Write a Python script that loads new monthly CSVs automatically and skips rows already loaded
- Add a simple dashboard to visualize spending
