-- INFOMAN1 Prelim Lab Exam - Task 4: Sample Data Queries
-- Database: toolshare_prelim

USE toolshare_prelim;

-- 1. Names and categories of all tools in the "Power Tools" category
SELECT tool_name, category
FROM tool
WHERE category = 'Power Tools'
ORDER BY tool_id;

-- 2. All members who joined after January 1, 2025
SELECT member_id, member_name, phone, join_date
FROM member
WHERE join_date > '2025-01-01'
ORDER BY member_id;

-- 3. All borrowing records that are currently on loan (not yet returned)
SELECT borrow_id, member_id, tool_id, borrow_date, return_date
FROM borrowing
WHERE return_date IS NULL
ORDER BY borrow_id;

-- 4. All borrowing records for one specific member ID (member_id = 1, Maria Santos)
SELECT borrow_id, member_id, tool_id, borrow_date, return_date
FROM borrowing
WHERE member_id = 1
ORDER BY borrow_id;

-- 5. All tools purchased before January 1, 2024
SELECT tool_id, tool_name, category, purchase_date, location_code
FROM tool
WHERE purchase_date < '2024-01-01'
ORDER BY tool_id;
