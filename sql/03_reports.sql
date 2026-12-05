-- 03_reports.sql
-- 10 questions about my spending. Write a query under each one.
-- Tip: you'll need JOINs to turn ids back into names (see docs/GUIDE.md).


-- Q1. How much did I spend in total each month?
-- Hint: DATE_TRUNC('month', transaction_date) or TO_CHAR(transaction_date, 'YYYY-MM'), then GROUP BY.
SELECT TO_CHAR(transaction_date, 'YYYY-MM') AS month,
       SUM(amount) AS total_spent
FROM transactions
GROUP BY month
ORDER BY month;


-- Q2. What are my top 5 categories by total amount spent?
-- Hint: JOIN categories, GROUP BY, ORDER BY ... DESC, LIMIT 5.
SELECT c.name AS category,
       SUM(t.amount) AS total_spent
FROM transactions t
JOIN categories c ON t.category_id = c.category_id
GROUP BY c.name
ORDER BY total_spent DESC
LIMIT 5;


-- Q3. Which 5 merchants do I buy from most often (number of transactions)?
SELECT m.name AS merchant,
       COUNT(*) AS num_purchases
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
GROUP BY m.name
ORDER BY num_purchases DESC
LIMIT 5;


-- Q4. What is the average transaction amount in each category?
-- Hint: ROUND(AVG(amount), 2) makes it readable.
SELECT c.name AS category,
       ROUND(AVG(t.amount), 2) AS avg_amount
FROM transactions t
JOIN categories c ON t.category_id = c.category_id
GROUP BY c.name
ORDER BY avg_amount DESC;


-- Q5. What was my single biggest purchase in each month?
-- Hint: ROW_NUMBER() OVER (PARTITION BY month ORDER BY amount DESC), then keep row number 1.
WITH ranked AS (
    SELECT TO_CHAR(t.transaction_date, 'YYYY-MM') AS month,
           t.transaction_date,
           t.description,
           m.name AS merchant,
           t.amount,
           ROW_NUMBER() OVER (
               PARTITION BY TO_CHAR(t.transaction_date, 'YYYY-MM')
               ORDER BY t.amount DESC
           ) AS rn
    FROM transactions t
    JOIN merchants m ON t.merchant_id = m.merchant_id
)
SELECT month, transaction_date, description, merchant, amount
FROM ranked
WHERE rn = 1
ORDER BY month;


-- Q6. How did spending in each category change from one month to the next?
-- Hint: first total per category per month (a CTE), then LAG(total) OVER (PARTITION BY category ORDER BY month).
WITH monthly AS (
    SELECT c.name AS category,
           TO_CHAR(t.transaction_date, 'YYYY-MM') AS month,
           SUM(t.amount) AS total
    FROM transactions t
    JOIN categories c ON t.category_id = c.category_id
    GROUP BY c.name, month
)
SELECT category,
       month,
       total,
       LAG(total) OVER (PARTITION BY category ORDER BY month) AS prev_month,
       total - LAG(total) OVER (PARTITION BY category ORDER BY month) AS change
FROM monthly
ORDER BY category, month;


-- Q7. Show a running total of my spending within each month, day by day.
-- Hint: SUM(amount) OVER (PARTITION BY month ORDER BY transaction_date).
WITH daily AS (
    SELECT transaction_date,
           SUM(amount) AS day_total
    FROM transactions
    GROUP BY transaction_date
)
SELECT transaction_date,
       day_total,
       SUM(day_total) OVER (
           PARTITION BY TO_CHAR(transaction_date, 'YYYY-MM')
           ORDER BY transaction_date
       ) AS running_total
FROM daily
ORDER BY transaction_date;


-- Q8. On which day of the week do I spend the most?
-- Hint: TO_CHAR(transaction_date, 'Day') or EXTRACT(DOW FROM transaction_date).
SELECT TO_CHAR(transaction_date, 'FMDay') AS day_of_week,
       COUNT(*) AS num_purchases,
       SUM(amount) AS total_spent
FROM transactions
GROUP BY day_of_week, EXTRACT(ISODOW FROM transaction_date)
ORDER BY total_spent DESC;


-- Q9. Which months were above my average monthly spending?
-- Hint: CTE with monthly totals, then compare each month to (SELECT AVG(...) FROM that CTE).
WITH monthly AS (
    SELECT TO_CHAR(transaction_date, 'YYYY-MM') AS month,
           SUM(amount) AS total
    FROM transactions
    GROUP BY month
)
SELECT month, total
FROM monthly
WHERE total > (SELECT AVG(total) FROM monthly)
ORDER BY month;


-- Q10. What share (%) of my total spending went through each payment method?
-- Hint: 100.0 * SUM(amount) / (SELECT SUM(amount) FROM transactions), or SUM(...) OVER ().
SELECT p.name AS payment_method,
       SUM(t.amount) AS total_spent,
       ROUND(100.0 * SUM(t.amount) / (SELECT SUM(amount) FROM transactions), 1) AS pct
FROM transactions t
JOIN payment_methods p ON t.payment_method_id = p.payment_method_id
GROUP BY p.name
ORDER BY pct DESC;
