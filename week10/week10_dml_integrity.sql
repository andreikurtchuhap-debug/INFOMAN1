-- INFOMAN1 - Week 10: Safe DML & Data Integrity Practical Test
-- Student: Andrei Kurt Chu Hap (3102379)

DROP DATABASE IF EXISTS infoman1_bookstore;
CREATE DATABASE infoman1_bookstore;
USE infoman1_bookstore;

CREATE TABLE products (
  product_id INT PRIMARY KEY AUTO_INCREMENT,
  product_name VARCHAR(100),
  sku VARCHAR(30),
  price DECIMAL(10,2),
  stock_quantity INT,
  status VARCHAR(20)
);

CREATE TABLE sales (
  sale_id INT PRIMARY KEY AUTO_INCREMENT,
  product_id INT,
  sale_date DATE,
  quantity INT,
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE employees (
  employee_id INT PRIMARY KEY,
  employee_name VARCHAR(100) NOT NULL,
  manager_id INT
);

CREATE TABLE colors (
  color_name VARCHAR(30) PRIMARY KEY
);

CREATE TABLE sizes (
  size_name VARCHAR(10) PRIMARY KEY
);

INSERT INTO products (product_name, sku, price, stock_quantity, status) VALUES
  ('Notebook', 'NB-001', 45.00, 100, 'Active'),
  ('Ballpen', 'BP-001', 15.00, 250, 'Active'),
  ('USB Drive', 'USB-001', 350.00, 30, 'Active'),
  ('Ruler', 'RL-001', 25.00, 80, 'Active'),
  ('Eraser', 'ER-001', 10.00, 200, 'Active');

INSERT INTO sales (product_id, sale_date, quantity) VALUES
  (1, '2026-08-10', 5),
  (2, '2026-08-11', 10);

INSERT INTO employees VALUES
  (1, 'Lea Ramos', NULL),
  (2, 'Carlo Reyes', 1),
  (3, 'Dana Cruz', 1);

INSERT INTO colors VALUES ('Red'), ('Blue'), ('Green');
INSERT INTO sizes VALUES ('S'), ('M'), ('L');

-- =====================================================================
-- TASK 1: Safe INSERT
-- =====================================================================
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Scientific Calculator', 'CALC-SCI-001', 850.00, 20, 'Active');

SELECT * FROM products WHERE sku = 'CALC-SCI-001';

INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Compass', 'CMP-001', 120.00, 50, 'Active');

SELECT * FROM products WHERE sku = 'CMP-001';

-- =====================================================================
-- TASK 2: UPDATE & DELETE Without Collateral Damage
-- =====================================================================
-- 2A. Update Scientific Calculator price 850.00 -> 875.00
-- Preview
SELECT product_id, product_name, sku, price FROM products WHERE product_id = 6;
-- Execute
UPDATE products SET price = 875.00 WHERE product_id = 6;
-- Verify
SELECT product_id, product_name, sku, price FROM products WHERE product_id = 6;

-- 2B. Delete Eraser test row
-- Preview
SELECT product_id, product_name, sku FROM products WHERE product_id = 5;
-- Execute
DELETE FROM products WHERE product_id = 5;
-- Verify
SELECT product_id, product_name, sku, price, stock_quantity, status FROM products ORDER BY product_id;

-- =====================================================================
-- TASK 3: Self Join & Cross Join
-- =====================================================================
-- 3A. Self Join (employees + managers)
SELECT
  e.employee_id,
  e.employee_name AS employee,
  m.employee_name AS manager
FROM employees AS e
LEFT JOIN employees AS m
  ON e.manager_id = m.employee_id
ORDER BY e.employee_id;

-- 3B. Cross Join (colors x sizes)
SELECT c.color_name, s.size_name
FROM colors AS c
CROSS JOIN sizes AS s
ORDER BY c.color_name, s.size_name;

SELECT COUNT(*) AS total_combinations
FROM colors AS c
CROSS JOIN sizes AS s;

-- =====================================================================
-- TASK 4: Constraints & Table Evolution
-- =====================================================================
ALTER TABLE employees
  ADD COLUMN contact_number VARCHAR(20);

ALTER TABLE products
  MODIFY COLUMN product_name VARCHAR(100) NOT NULL,
  ADD CONSTRAINT uq_products_sku UNIQUE (sku),
  ADD CONSTRAINT chk_products_price_pos CHECK (price > 0);

-- Valid writes that pass constraints
UPDATE employees
SET contact_number = '09171234567'
WHERE employee_id = 1;

INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Highlighter', 'HL-001', 35.00, 60, 'Active');

SELECT employee_id, employee_name, contact_number FROM employees ORDER BY employee_id;
SELECT product_id, product_name, sku, price FROM products ORDER BY product_id;
DESCRIBE products;
DESCRIBE employees;
