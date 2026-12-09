# INFOMAN1 — Week 10 Lab Answers

Name: Andrei Kurt Chu Hap  
Student ID: 3102379  
GitHub repo: https://github.com/andreikurtchuhap-debug/INFOMAN1  
Date submitted: 2026-12-09

## Task 1 — Safe INSERT

**Approach / explanation:**
I inserted `Scientific Calculator` (`CALC-SCI-001`, `850.00`, `20`, `Active`) and `Compass` (`CMP-001`, `120.00`, `50`, `Active`) into `products` by explicitly listing `(product_name, sku, price, stock_quantity, status)` and omitting `product_id` so `AUTO_INCREMENT` assigns `6` and `7`. After each `INSERT`, I ran a targeted `SELECT` to verify the stored values. I also tested rejected inserts: passing `'abc'` into `DECIMAL(10,2)` `price` fails immediately with `ERROR 1366 (HY000): Incorrect decimal value`, and after Task 4 adding `UNIQUE (sku)`, inserting duplicate `'NB-001'` fails with `ERROR 1062 (23000): Duplicate entry`.

**Code / query used:**
```sql
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Scientific Calculator', 'CALC-SCI-001', 850.00, 20, 'Active');
SELECT * FROM products WHERE sku = 'CALC-SCI-001';

INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Compass', 'CMP-001', 120.00, 50, 'Active');
SELECT * FROM products WHERE sku = 'CMP-001';

-- Rejected write example (after Task 4 UNIQUE constraint):
INSERT INTO products (product_name, sku, price, stock_quantity, status)
VALUES ('Notebook Copy', 'NB-001', 45.00, 10, 'Active');
```

**Evidence:**
See `week10_output_evidence.txt`:
```text
+------------+-----------------------+--------------+--------+----------------+--------+
| product_id | product_name          | sku          | price  | stock_quantity | status |
+------------+-----------------------+--------------+--------+----------------+--------+
|          6 | Scientific Calculator | CALC-SCI-001 | 850.00 |             20 | Active |
|          7 | Compass               | CMP-001      | 120.00 |             50 | Active |
+------------+-----------------------+--------------+--------+----------------+--------+
ERROR 1366 (HY000): Incorrect decimal value: 'abc' for column 'price' at row 1
ERROR 1062 (23000): Duplicate entry 'NB-001' for key 'products.uq_products_sku'
```

**Reflection question:**
Listing target columns explicitly makes an `INSERT` resilient to column reordering or newly added columns because values map by column name rather than position. Any omitted column receives its `AUTO_INCREMENT` value, explicit `DEFAULT`, or `NULL` (if nullable), and fails loudly if `NOT NULL` has no default.

## Task 2 — UPDATE & DELETE Without Collateral Damage

**Approach / explanation:**
For both the price update (`850.00` to `875.00` on `Scientific Calculator`) and the `Eraser` deletion, I followed the preview-execute-verify pattern: first running `SELECT` with the exact `WHERE` predicate, then running `UPDATE`/`DELETE` keyed on the primary key `product_id` (`6` and `5`), and finally verifying with `SELECT`. Using `product_id` guarantees only one row is affected.

**Code / query used:**
```sql
-- Update Scientific Calculator price
SELECT product_id, product_name, sku, price FROM products WHERE product_id = 6;
UPDATE products SET price = 875.00 WHERE product_id = 6;
SELECT product_id, product_name, sku, price FROM products WHERE product_id = 6;

-- Delete Eraser test row
SELECT product_id, product_name, sku FROM products WHERE product_id = 5;
DELETE FROM products WHERE product_id = 5;
SELECT product_id, product_name, sku, price, stock_quantity, status FROM products ORDER BY product_id;
```

**Evidence:**
See `week10_output_evidence.txt`: `product_id = 6` updated from `850.00` to `875.00` (1 row), and `product_id = 5` (`Eraser`) removed leaving 6 products (`1, 2, 3, 4, 6, 7`).

**Reflection question:**
Without `WHERE`, `UPDATE products SET price = 875.00` would overwrite the price of every product in the catalog to `875.00`, and `DELETE FROM products` would attempt to wipe all rows (failing on rows referenced by `sales` due to FK or deleting unreferenced rows). A stable surrogate identifier (`product_id`) is safer than `product_name` because names can collide, change, or suffer casing/spacing differences.

## Task 3 — Self Join & Cross Join

**Approach / explanation:**
For the employee hierarchy, I joined `employees AS e` to `employees AS m` using `LEFT JOIN` on `e.manager_id = m.employee_id`. Using `LEFT JOIN` preserves top-level manager `Lea Ramos` (`manager_id IS NULL`) with `NULL` as her manager rather than dropping her. For `colors` and `sizes`, I used `CROSS JOIN` to generate all `3 x 3 = 9` color-size SKU combinations.

**Code / query used:**
```sql
SELECT e.employee_id, e.employee_name AS employee, m.employee_name AS manager
FROM employees AS e
LEFT JOIN employees AS m ON e.manager_id = m.employee_id
ORDER BY e.employee_id;

SELECT c.color_name, s.size_name
FROM colors AS c
CROSS JOIN sizes AS s
ORDER BY c.color_name, s.size_name;

SELECT COUNT(*) AS total_combinations FROM colors AS c CROSS JOIN sizes AS s;
```

**Evidence:**
See `week10_output_evidence.txt`:
```text
+-------------+-------------+-----------+
| employee_id | employee    | manager   |
+-------------+-------------+-----------+
|           1 | Lea Ramos   | NULL      |
|           2 | Carlo Reyes | Lea Ramos |
|           3 | Dana Cruz   | Lea Ramos |
+-------------+-------------+-----------+
total_combinations: 9 (Blue/Green/Red x L/M/S)
```

**Reflection question:**
A self join requires two distinct table aliases (`e` and `m`) so SQL can distinguish the employee copy from the manager copy of `employees`, and needs `LEFT JOIN` so employees with `NULL` `manager_id` remain in the result. `CROSS JOIN` is deliberate when generating an intentional Cartesian matrix—such as product variant combinations (colors × sizes)—rather than an accidental omission of an `ON` clause between related tables.

## Task 4 — Constraints & Table Evolution

**Approach / explanation:**
I added `contact_number VARCHAR(20)` to `employees` via `ALTER TABLE`, and altered `products` to enforce `product_name VARCHAR(100) NOT NULL`, `CONSTRAINT uq_products_sku UNIQUE (sku)`, and `CONSTRAINT chk_products_price_pos CHECK (price > 0)`. Note that MySQL `MODIFY COLUMN` requires restating the full column definition (`VARCHAR(100) NOT NULL`), and `CHECK` constraints are actively enforced starting in MySQL 8.0.16+. I tested both valid writes and rejected writes using `mysql -f`.

**Code / query used:**
```sql
ALTER TABLE employees ADD COLUMN contact_number VARCHAR(20);
ALTER TABLE products
  MODIFY COLUMN product_name VARCHAR(100) NOT NULL,
  ADD CONSTRAINT uq_products_sku UNIQUE (sku),
  ADD CONSTRAINT chk_products_price_pos CHECK (price > 0);
```

**Evidence:**
See `week10_output_evidence.txt`:
- Valid writes succeeded: `UPDATE employees SET contact_number = '09171234567' WHERE employee_id = 1;` and `INSERT INTO products (product_name, sku, price, stock_quantity, status) VALUES ('Highlighter', 'HL-001', 35.00, 60, 'Active');`
- Rejected writes verified:
  - `NULL` `product_name`: `ERROR 1048 (23000): Column 'product_name' cannot be null`
  - Duplicate `sku` `'NB-001'`: `ERROR 1062 (23000): Duplicate entry 'NB-001' for key 'products.uq_products_sku'`
  - Zero `price` (`0.00`): `ERROR 3819 (HY000): Check constraint 'chk_products_price_pos' is violated.`
  - Over-length `contact_number` (23 chars): `ERROR 1406 (22001): Data too long for column 'contact_number' at row 1`

**Reflection question:**
Constraints are validated on subsequent writes (and checked when added) rather than magically rewriting bad legacy data; before adding `NOT NULL`, `UNIQUE`, or `CHECK`, you must query and clean or backfill any existing `NULL`, duplicate, or out-of-range rows so the `ALTER TABLE` statement does not fail.

## Task 5 — Reflection

**Approach / explanation:**
Written below in 150–200 words contrasting application-level validation with database-level constraints, including an observed mistake, symptom, and fix.

**Evidence (150–200 word reflection):**
Application-level validation and database-level constraints protect data in complementary ways, but the database must remain the final authority for structural integrity. In Task 4, enforcing `UNIQUE (sku)` and `CHECK (price > 0)` in MySQL guarantees that no duplicate SKU or non-positive price can ever enter `products`, even if an import script, manual SQL session, or second microservice bypasses the web form. Application forms should still validate inputs early to give users clear, friendly feedback before a database round-trip, whereas relational rules—uniqueness, `NOT NULL`, foreign keys, and domain bounds—belong in the schema. A concrete mistake I observed while testing Task 4 was forgetting that MySQL `MODIFY COLUMN` replaces the entire column definition; if you omit `VARCHAR(100)` or an existing attribute while adding `NOT NULL`, MySQL raises a syntax error or silently drops column attributes. The symptom was an immediate DDL failure when testing `MODIFY COLUMN` without restating the full type. Copying the exact type from `DESCRIBE products` fixed the statement, and running negative inserts afterward confirmed all three constraints rejected invalid rows as intended.

**Reflection question:**
Trust the application form for UX formatting, multi-field workflow hints, and friendly error messages, and trust the database constraint as the non-bypassable source of truth for uniqueness, nullability, and referential integrity. A telltale symptom of trusting only the application layer is finding duplicate SKUs, `NULL` names, or negative prices inside the table inserted via batch scripts or concurrent requests.

## Self-Check

- [x] All tasks committed with individual, meaningful commit messages
- [x] All files placed inside `week10/`
- [x] This file completed and renamed `answers.md`
- [x] Repository link pasted into Moodle (no files uploaded)
