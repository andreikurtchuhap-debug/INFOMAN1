# INFOMAN1 — Week 11 Lab Answers

Name: Andrei Kurt Chu Hap  
Student ID: 3102379  
GitHub repo: https://github.com/andreikurtchuhap-debug/INFOMAN1  
Date submitted: 2026-12-09

## Task 1 — Diagnose the Anomalies

**Approach / explanation:**
Using read-only `SELECT` queries against `student_enrollment`, I inspected how repeating student, course, and department attributes in a single flat table cause update, insert, and delete anomalies. All three issues stem from mixing three separate entities (`student`, `course`, `department`) and the enrollment relationship into one unnormalized table.

**Code / query used:**
```sql
SELECT dept_id, department_name, COUNT(*) AS repeated_rows
FROM student_enrollment WHERE dept_id = 'D01' GROUP BY dept_id, department_name;

SELECT COUNT(*) AS it103_existing_rows
FROM student_enrollment WHERE course_id = 'IT103';

SELECT student_id, student_name, course_id, course_title, dept_id, department_name
FROM student_enrollment WHERE course_id = 'IT102';
```

**Evidence:**
See `week11_output_evidence.txt`:
- **Update anomaly:** `D01` (`Computing Studies`) appears across all **3 rows**, so renaming the department requires updating every matching row consistently or risking split names.
- **Insert anomaly:** `IT103` has `0` rows; storing `IT103` (`Intro to Networks`, `D01`) with no enrolled student is impossible without inserting `NULL` or dummy `student_id`/`grade` values.
- **Delete anomaly:** `IT102` (`Web Development`) exists solely in Ana Cruz's `(101, IT102)` row; deleting that enrollment would permanently erase the fact that `IT102` exists under `D01`.

**Reflection question:**
The delete anomaly is the most surprising in small sample sets because dropping one student's enrollment silently erases an entire course offering; the single structural cause of all three anomalies is bundling unrelated entity facts and many-to-many enrollment facts into one table.

## Task 2 — Reach First Normal Form

**Approach / explanation:**
To achieve 1NF, I created `student_enrollment_1nf` without the comma-separated `enrolled_courses` column, keeping one atomic `(student_id, course_id)` pair per row and adding `PRIMARY KEY (student_id, course_id)`. Every cell now holds a single atomic value and every row is uniquely identified, though partial and transitive redundancies remain.

**Code / query used:**
```sql
CREATE TABLE student_enrollment_1nf (
  student_id INT NOT NULL,
  student_name VARCHAR(100) NOT NULL,
  course_id VARCHAR(10) NOT NULL,
  course_title VARCHAR(100) NOT NULL,
  dept_id VARCHAR(10) NOT NULL,
  department_name VARCHAR(100) NOT NULL,
  grade DECIMAL(4,2) NOT NULL,
  PRIMARY KEY (student_id, course_id)
);
```

**Evidence:**
See `week11_output_evidence.txt`: `SELECT * FROM student_enrollment_1nf ORDER BY student_id, course_id;` returned 3 atomic rows (`(101, IT101)`, `(101, IT102)`, `(102, IT101)`).

**Reflection question:**
Splitting the multi-valued column fixes atomicity, not functional dependency: because Ana Cruz took two courses, her `student_id` appears in two rows and `student_name` still repeats until 2NF separates attributes that depend only on part of the composite key.

## Task 3 — Reach Second Normal Form

**Approach / explanation:**
In `student_enrollment_1nf`, the composite key is `(student_id, course_id)`. Functional dependencies are `student_id -> student_name` (partial), `course_id -> course_title, dept_id, department_name` (partial), and `(student_id, course_id) -> grade` (full). I decomposed these into `students`, `courses_2nf`, and `enrollments_2nf`, and reconstructed the original rows via `INNER JOIN`.

**Code / query used:**
```sql
CREATE TABLE students (
  student_id INT PRIMARY KEY,
  student_name VARCHAR(100) NOT NULL
);
CREATE TABLE courses_2nf (
  course_id VARCHAR(10) PRIMARY KEY,
  course_title VARCHAR(100) NOT NULL,
  dept_id VARCHAR(10) NOT NULL,
  department_name VARCHAR(100) NOT NULL
);
CREATE TABLE enrollments_2nf (
  student_id INT NOT NULL,
  course_id VARCHAR(10) NOT NULL,
  grade DECIMAL(4,2) NOT NULL,
  PRIMARY KEY (student_id, course_id),
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (course_id) REFERENCES courses_2nf(course_id)
);
```

**Evidence:**
See `week11_output_evidence.txt`: the reconstructing `INNER JOIN` returned the exact 3 enrollment rows (`Ana Cruz` `IT101` `1.50`, `Ana Cruz` `IT102` `1.25`, `Ben Lim` `IT101` `1.75`). `grade` stays in `enrollments_2nf` because neither `student_id` alone nor `course_id` alone determines a student's grade in a specific course.

**Reflection question:**
You identify partial dependencies by testing whether each non-key column can be known from just one side of the composite key (`student_id` uniquely determines `student_name` regardless of course), whereas `grade` changes per `(student_id, course_id)` pair and therefore depends on the full key.

## Task 4 — Reach Third Normal Form

**Approach / explanation:**
In `courses_2nf`, `course_id -> dept_id -> department_name` is a transitive dependency between non-key columns. I extracted `departments(dept_id, department_name)` and reduced `courses` to `(course_id, course_title, dept_id)` with a foreign key to `departments`, keeping `enrollments` linked to `students` and `courses`. Decision-path verdicts for all four final tables (`students`, `departments`, `courses`, `enrollments`): no multi-valued attributes (1NF), no partial dependencies (2NF), no transitive dependencies (3NF).

**Code / query used:**
```sql
CREATE TABLE departments (
  dept_id VARCHAR(10) PRIMARY KEY,
  department_name VARCHAR(100) NOT NULL
);
CREATE TABLE courses (
  course_id VARCHAR(10) PRIMARY KEY,
  course_title VARCHAR(100) NOT NULL,
  dept_id VARCHAR(10) NOT NULL,
  FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);
CREATE TABLE enrollments (
  student_id INT NOT NULL,
  course_id VARCHAR(10) NOT NULL,
  grade DECIMAL(4,2) NOT NULL,
  PRIMARY KEY (student_id, course_id),
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (course_id) REFERENCES courses(course_id)
);
SELECT s.student_id, s.student_name, c.course_id, c.course_title, d.dept_id, d.department_name, e.grade
FROM enrollments AS e
INNER JOIN students AS s ON e.student_id = s.student_id
INNER JOIN courses AS c ON e.course_id = c.course_id
INNER JOIN departments AS d ON c.dept_id = d.dept_id
ORDER BY e.student_id, e.course_id;
```

**Evidence:**
See `week11_output_evidence.txt`: the 4-table `JOIN` returns the exact 3 rows with zero lost columns or duplicate rows.

**Reflection question:**
`department_name` is indirectly dependent because it describes `dept_id`, not `course_id` directly (`course_id -> dept_id -> department_name`). Running the four-table `INNER JOIN` on the preserved primary/foreign keys reproduces the exact 3 original tuples and grades, proving a lossless decomposition.

## Task 5 — Reflection

**Approach / explanation:**
Written below in 150–200 words explaining 3NF vs. deliberate denormalization, plus an observed mistake, its symptom, and fix.

**Evidence (150–200 word reflection):**
Normalizing to 3NF should be the default for transactional schemas because it eliminates update, insert, and delete anomalies. Separating `students`, `departments`, `courses`, and `enrollments` in Tasks 3 and 4 means renaming `D01` (`Computing Studies`) updates a single row in `departments`, and inserting `IT103` into `courses` no longer requires a dummy student. However, deliberate denormalization is justified in read-heavy reporting snapshots or historical audit logs—for instance, storing an immutable `snapshot_course_title` or `department_name` inside an archived grade transcript table so past receipts remain unchanged even if a department renames later, or pre-aggregating read replicas where multi-table joins bottleneck dashboards. A real mistake I caught while writing the 3NF migration script was forgetting to add `FOREIGN KEY (dept_id) REFERENCES departments(dept_id)` in the initial `courses` draft and attempting to load `courses` before `departments`. The symptom was an orphaned-reference risk and an `ERROR 1452` foreign-key constraint failure during child insertion. Populating parent tables (`students`, `departments`) before child tables (`courses`, `enrollments`) resolved the error cleanly.

**Reflection question:**
Keep deliberate denormalization for immutable historical snapshots (like printed receipts/transcripts) or read-optimized analytics caches where join latency matters more than write flexibility; a classic symptom of a broken split that dropped a key is either impossible reconstruction (Cartesian multiplication in joins) or lost parent-child links when querying back.

## Self-Check

- [x] All tasks committed with individual, meaningful commit messages
- [x] All files placed inside `week11/`
- [x] This file completed and renamed `answers.md`
- [x] Repository link pasted into Moodle (no files uploaded)
