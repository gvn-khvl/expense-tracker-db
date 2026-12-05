-- 01_create_tables.sql
-- Creates the expense tracker schema.
-- Run on the expense_tracker database. Parent (lookup) tables first, then transactions.

CREATE TABLE categories (
    category_id  SERIAL PRIMARY KEY,
    name         VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE merchants (
    merchant_id  SERIAL PRIMARY KEY,
    name         VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE payment_methods (
    payment_method_id  SERIAL PRIMARY KEY,
    name               VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE transactions (
    transaction_id     SERIAL PRIMARY KEY,
    transaction_date   DATE NOT NULL,
    description        VARCHAR(200),
    amount             NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    category_id        INT NOT NULL REFERENCES categories(category_id),
    merchant_id        INT NOT NULL REFERENCES merchants(merchant_id),
    payment_method_id  INT NOT NULL REFERENCES payment_methods(payment_method_id)
);
