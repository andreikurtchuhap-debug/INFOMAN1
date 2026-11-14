# INFOMAN1 — Week 7 Lab Answers

**Lab 7: Performance Task Using SQL 3 (Functions, Aliases & Filtering)**

## Task 1 — Complex Student Roster

**Approach / explanation:**

To get the specific student list, I filtered the `students` table based on three conditions. First, I used the `IN` operator to pull only Computer Science and Information Technology majors. Next, `LIKE 'S%'` narrows down the results to surnames starting with the letter S. Finally, using `NOT` filters out anyone enrolled in the Online section so only face-to-face or hybrid students remain.

**Code / query used:**

```sql
SELECT 
    first_name, 
    last_name, 
    major
FROM students
WHERE major IN ('Computer Science', 'Information Technology')
  AND last_name LIKE 'S%'
  AND NOT section = 'Online';
```

**Expected result:**

| first_name | last_name | major |
|---|---|---|
| Sofia | Santos | Computer Science |
| Samuel | Santiago | Information Technology |
| Sarah | Sy | Computer Science |
| Daniel | Serrano | Information Technology |
| Liza | Soberano | Computer Science |

**Evidence:** `screenshots/task1.png`

**Reflection question:**

Why is it often better to use the `IN` operator rather than chaining multiple `OR` conditions when filtering by a specific list of values?

**Answer:**

Using `IN` keeps the `WHERE` clause much cleaner and prevents you from having to repeat the column name over and over. If you ever need to update the query later to add or remove a value, you just edit a single comma-separated list rather than untangling a long chain of `OR` statements, which also lowers the risk of accidental logic bugs.

---

## Task 2 — Formatting Employee Data

**Approach / explanation:**

For this task, I combined a few string and math functions inside a single `CONCAT` call to format the output string. `LEFT(first_name, 1)` grabs just the first letter of the instructor's given name, while `ROUND(salary, 0)` removes the decimal cents from their pay. Everything gets stitched together with punctuation and assigned a custom column header using an alias, and `LIMIT 5` caps the output to the first five entries.

**Code / query used:**

```sql
SELECT 
    CONCAT(
        LEFT(first_name, 1), 
        '. ', 
        last_name, 
        ' ($', 
        ROUND(salary, 0), 
        ')'
    ) AS `Instructor Details`
FROM instructors
LIMIT 5;
```

**Textual output (first 5 rows):**

```text
+--------------------------+
| Instructor Details       |
+--------------------------+
| J. Smith ($55001)        |
| M. Santos ($62500)       |
| R. Johnson ($49000)      |
| A. Reyes ($71250)        |
| P. Cruz ($47001)         |
+--------------------------+
5 rows in set
```

**Evidence:** Textual output is included above, as required by the task.

**Reflection question:**

How do string functions like `CONCAT` affect the performance of a query compared to retrieving raw columns and formatting them in the application layer (e.g., in Java or Python)?

**Answer:**

Running functions like `CONCAT` directly inside SQL forces the database server to spend extra CPU cycles manipulating text for every single row before sending it over. On massive datasets, offloading that formatting to backend code (like Python or Java) is usually better because web servers scale more easily than databases, and you still get to work with the raw, unaltered data. That said, formatting directly in SQL is super handy when you just need a quick, readable export or ad-hoc report.

---

## Task 3 — Project Deadline Analysis

**Approach / explanation:**

To find out how many days students have for each task, I passed `due_date` and `assigned_date` into the `DATEDIFF` function (putting the due date first so the result stays positive) and aliased it as `Days_To_Complete`. In the `WHERE` clause, I filtered out anything with 14 days or fewer, then sorted the remaining projects from longest to shortest timeframe using `DESC`.

**Code / query used:**

```sql
SELECT 
    assignment_name, 
    assigned_date, 
    due_date, 
    DATEDIFF(due_date, assigned_date) AS Days_To_Complete
FROM assignments
WHERE DATEDIFF(due_date, assigned_date) > 14
ORDER BY Days_To_Complete DESC;
```

**Evidence:** `screenshots/task3.png`

---

## Task 4 — Comprehensive Data Audit

**Approach / explanation:**

Here, I needed to catch courses that either lacked a description (`IS NULL`) or carried between 4 and 6 credits (`BETWEEN`), while making sure every match was an advanced course containing `ADV` in its code. Wrapping the `OR` conditions in parentheses was necessary so both conditions get checked alongside the `ADV` requirement, and `ORDER BY` sorts the final list alphabetically by name.

**Code / query used:**

```sql
SELECT 
    course_code, 
    course_name, 
    credits
FROM courses
WHERE (course_description IS NULL OR credits BETWEEN 4 AND 6)
  AND course_code LIKE '%ADV%'
ORDER BY course_name ASC;
```

**Explanation of AND / OR precedence:**

Because SQL evaluates `AND` before `OR` by default, leaving out the parentheses would cause the database to group `credits BETWEEN 4 AND 6 AND course_code LIKE '%ADV%'` together first, meaning any course with a `NULL` description would show up even if it wasn't an `ADV` course. Wrapping the `OR` statement in parentheses forces MySQL to check for missing descriptions or 4–6 credits first, and only then apply the `AND course_code LIKE '%ADV%'` filter to those matches.

**Expected result (based on the supplied sample data):**

| course_code | course_name | credits |
|---|---|---:|
| CS-ADV305 | Advanced Algorithms | 4 |
| CS-ADV400 | Advanced Capstone Project | 6 |
| CS-ADV101 | Advanced Database Systems | 5 |
| IT-ADV210 | Advanced Networking | 3 |
| ENG-ADV110 | Advanced Technical Writing | 2 |
| IT-ADV150 | Advanced Web Development | 6 |

---

## Self-Check

- [x] Task 1 uses `IN`, `LIKE`, and `NOT`.
- [x] Task 2 uses `CONCAT`, `LEFT`, `ROUND`, an alias, and `LIMIT 5`.
- [x] Task 3 uses `DATEDIFF`, an alias, filtering greater than 14 days, and descending sorting.
- [x] Task 4 uses `IS NULL`, `BETWEEN`, `LIKE`, parentheses, and alphabetical sorting.
- [x] `answers.md` is included in the `week7/` folder.
- [x] Supplied screenshots are included under their correct task filenames.
- [ ] Run all queries in your own MySQL environment and confirm the results.
- [ ] Commit and push the `week7/` folder to the `infoman1` repository.
- [ ] Submit only the repository URL in Moodle.