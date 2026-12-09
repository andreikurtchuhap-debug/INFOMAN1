-- INFOMAN1 - Week 11: Database Normalization
-- Student: Andrei Kurt Chu Hap (3102379)

DROP DATABASE IF EXISTS infoman1_normalization;
CREATE DATABASE infoman1_normalization;
USE infoman1_normalization;

CREATE TABLE student_enrollment (
  student_id INT,
  student_name VARCHAR(100),
  enrolled_courses VARCHAR(200),
  course_id VARCHAR(10),
  course_title VARCHAR(100),
  dept_id VARCHAR(10),
  department_name VARCHAR(100),
  grade DECIMAL(4,2)
);

INSERT INTO student_enrollment VALUES
  (101, 'Ana Cruz', 'IT101, IT102', 'IT101', 'Database Systems', 'D01', 'Computing Studies', 1.50),
  (102, 'Ben Lim', 'IT101', 'IT101', 'Database Systems', 'D01', 'Computing Studies', 1.75),
  (101, 'Ana Cruz', 'IT101, IT102', 'IT102', 'Web Development', 'D01', 'Computing Studies', 1.25);

-- =====================================================================
-- TASK 1: Diagnose the Anomalies (SELECT only)
-- =====================================================================
-- 1A. Update anomaly: D01 -> 'Computing Studies' repeated across multiple rows
SELECT dept_id, department_name, COUNT(*) AS repeated_rows
FROM student_enrollment
WHERE dept_id = 'D01'
GROUP BY dept_id, department_name;

-- 1B. Insert anomaly: IT103 cannot be stored cleanly without a student enrollment
SELECT COUNT(*) AS it103_existing_rows
FROM student_enrollment
WHERE course_id = 'IT103';

-- 1C. Delete anomaly: IT102 exists solely in Ana Cruz's enrollment row
SELECT student_id, student_name, course_id, course_title, dept_id, department_name
FROM student_enrollment
WHERE course_id = 'IT102';

-- =====================================================================
-- TASK 2: Reach First Normal Form (1NF)
-- =====================================================================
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

INSERT INTO student_enrollment_1nf (student_id, student_name, course_id, course_title, dept_id, department_name, grade)
SELECT student_id, student_name, course_id, course_title, dept_id, department_name, grade
FROM student_enrollment;

SELECT * FROM student_enrollment_1nf ORDER BY student_id, course_id;

-- =====================================================================
-- TASK 3: Reach Second Normal Form (2NF)
-- =====================================================================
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

INSERT INTO students (student_id, student_name)
SELECT DISTINCT student_id, student_name
FROM student_enrollment_1nf;

INSERT INTO courses_2nf (course_id, course_title, dept_id, department_name)
SELECT DISTINCT course_id, course_title, dept_id, department_name
FROM student_enrollment_1nf;

INSERT INTO enrollments_2nf (student_id, course_id, grade)
SELECT student_id, course_id, grade
FROM student_enrollment_1nf;

-- Reconstruct wide report from 2NF tables
SELECT
  s.student_id,
  s.student_name,
  c.course_id,
  c.course_title,
  c.dept_id,
  c.department_name,
  e.grade
FROM enrollments_2nf AS e
INNER JOIN students AS s ON e.student_id = s.student_id
INNER JOIN courses_2nf AS c ON e.course_id = c.course_id
ORDER BY e.student_id, e.course_id;

-- =====================================================================
-- TASK 4: Reach Third Normal Form (3NF)
-- =====================================================================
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

INSERT INTO departments (dept_id, department_name)
SELECT DISTINCT dept_id, department_name
FROM courses_2nf;

INSERT INTO courses (course_id, course_title, dept_id)
SELECT course_id, course_title, dept_id
FROM courses_2nf;

INSERT INTO enrollments (student_id, course_id, grade)
SELECT student_id, course_id, grade
FROM enrollments_2nf;

-- 4-table JOIN verifying lossless 3NF reconstruction
SELECT
  s.student_id,
  s.student_name,
  c.course_id,
  c.course_title,
  d.dept_id,
  d.department_name,
  e.grade
FROM enrollments AS e
INNER JOIN students AS s ON e.student_id = s.student_id
INNER JOIN courses AS c ON e.course_id = c.course_id
INNER JOIN departments AS d ON c.dept_id = d.dept_id
ORDER BY e.student_id, e.course_id;
