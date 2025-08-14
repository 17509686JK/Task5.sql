
-- Task 5: SQL Joins (Inner, Left, Right, Full)
-- For MySQL
DROP DATABASE IF EXISTS join_lab;
CREATE DATABASE join_lab;
USE join_lab;

-- Customers
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(100)
);

-- Orders
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Sample Data
INSERT INTO customers (customer_id, name, city) VALUES
(1, 'Aarav', 'Chennai'),
(2, 'Diya', 'Bengaluru'),
(3, 'Ishaan', 'Hyderabad'),
(4, 'Meera', 'Pune');   -- note: Meera has no orders initially

INSERT INTO orders (order_id, customer_id, order_date, amount) VALUES
(101, 1, '2025-07-01', 2500.00),
(102, 1, '2025-07-05', 1200.00),
(103, 2, '2025-07-10', 3200.00),
(104, 3, '2025-07-11', 800.00),
(105, 3, '2025-07-15', 1500.00);

-- Indexes to optimize joins
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_customers_city ON customers(city);

-- 1) INNER JOIN: customers with at least one order
SELECT c.customer_id, c.name, c.city, o.order_id, o.amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;

-- 2) LEFT JOIN: all customers, with their orders (NULL if none)
SELECT c.customer_id, c.name, o.order_id, o.amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id, o.order_id;

-- 3) RIGHT JOIN (MySQL supports RIGHT JOIN; SQLite does not)
-- MySQL:
SELECT c.customer_id, c.name, o.order_id, o.amount
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY o.order_id;

-- MySQL emulation:
SELECT c.customer_id, c.name, c.city, o.order_id, o.amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
UNION
SELECT c.customer_id, c.name, c.city, o.order_id, o.amount
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id;

-- 5) CROSS JOIN (Cartesian product)
SELECT c.name, o.order_id
FROM customers c
CROSS JOIN orders o
LIMIT 10;  -- limit to avoid explosion

-- 6) NATURAL JOIN (demo; use cautiously)
-- For demo, add a column named 'city' in orders to show natural join pitfalls.
ALTER TABLE orders ADD COLUMN city VARCHAR(100);
UPDATE orders SET city = 'Chennai' WHERE customer_id = 1;
UPDATE orders SET city = 'Bengaluru' WHERE customer_id = 2;
UPDATE orders SET city = 'Hyderabad' WHERE customer_id = 3;

-- NATURAL JOIN will join on all same-named columns (customer_id and city)
SELECT * FROM customers NATURAL JOIN orders;

-- 7) SELF JOIN (employees -> manager example)
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(100),
    manager_id INT
);
INSERT INTO employees VALUES
(1, 'Rahul', NULL),
(2, 'Neha', 1),
(3, 'Vikram', 1),
(4, 'Sana', 2);

SELECT e.emp_name AS employee, m.emp_name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- 8) Multi-table join
-- Total amount by customer city
SELECT c.city, SUM(o.amount) AS total_amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.city
ORDER BY total_amount DESC;

