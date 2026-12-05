-- 02_load_data.sql
-- Loads data/transactions_sample.csv into the expense tracker tables.
-- Pattern: CSV -> staging table (raw_transactions) -> lookup tables -> transactions

-- STEP 1: empty the tables and reset the ids
TRUNCATE transactions, categories, merchants, payment_methods RESTART IDENTITY;

-- STEP 2: staging table that matches the CSV columns
CREATE TABLE raw_transactions (
    transaction_date  DATE,
    description       VARCHAR(200),
    merchant          VARCHAR(100),
    category          VARCHAR(50),
    amount            NUMERIC(10,2),
    payment_method    VARCHAR(30)
);

-- STEP 3: load the CSV
-- Done in pgAdmin: right-click raw_transactions -> Import/Export Data
-- (Import, Format: csv, Header: ON, Delimiter: ,)

-- STEP 4: fill the lookup tables with unique values
INSERT INTO categories (name)
SELECT DISTINCT category FROM raw_transactions;

INSERT INTO merchants (name)
SELECT DISTINCT merchant FROM raw_transactions;

INSERT INTO payment_methods (name)
SELECT DISTINCT payment_method FROM raw_transactions;

-- STEP 5: fill transactions, swapping names for ids with JOINs
INSERT INTO transactions (transaction_date, description, amount,
                          category_id, merchant_id, payment_method_id)
SELECT r.transaction_date,
       r.description,
       r.amount,
       c.category_id,
       m.merchant_id,
       p.payment_method_id
FROM raw_transactions r
JOIN categories      c ON c.name = r.category
JOIN merchants       m ON m.name = r.merchant
JOIN payment_methods p ON p.name = r.payment_method;

-- STEP 6: check the load (both should show 425 rows and 230039.75)
SELECT COUNT(*), SUM(amount) FROM transactions;
SELECT COUNT(*), SUM(amount) FROM raw_transactions;