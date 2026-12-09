# INFOMAN1 — Midterm Practical Assessment: Answer Document

**Name:** Andrei Kurt Chu Hap  
**Student ID:** 3102379  
**Repository URL:** https://github.com/andreikurtchuhap-debug/INFOMAN1  
**Date Submitted:** 2026-12-09

---

## Task 1: Normalization Audit & 3NF Decomposition

### Approach
I inspected `eventhub_seed.sql` (`event_booking_flat` with composite primary key `(booking_id, session_code)`), traced every attribute's determinant, and decomposed the schema step by step: eliminating repeating comma-separated speakers (`1NF`), removing attributes dependent on only half of `(booking_id, session_code)` (`2NF`), and isolating non-key transitive determinants (`organizer_id`, `venue_code`) into dedicated parent entities (`3NF`).

### 1. Data Anomalies in `event_booking_flat`
- **Update Anomaly:** Venue details for `V-METRO` (`Metro Tech Auditorium`, `Quezon City`, `300`) repeat across rows `(101, SESS-A1)`, `(101, SESS-A2)`, and `(103, SESS-A1)`, and organizer details for `organizer_id = 1`, `2`, and `4` repeat similarly. If `V-METRO` increases capacity from `300` to `350`, all three rows must be updated; missing any row creates inconsistent capacity data.
- **Insertion Anomaly:** Because the primary key is `(booking_id, session_code)` and `booking_date`, `event_title`, and `ticket_category` are `NOT NULL`, a new partner venue (such as `V-CAMPUS`, `University Amphitheater`, `Quezon City`, capacity `500`) cannot be registered until an actual booking exists for it.
- **Deletion Anomaly:** Deleting row `(102, SESS-B1)` or `(103, SESS-A1)` erases the only record of that event (`Urban Ecology Seminar` or `AI & Cloud Infrastructure`), and deleting `(105, SESS-D1)` and `(106, SESS-D2)` together permanently deletes all details of venue `V-PARK` (`Greenfield Innovation Center`) and organizer `Digital Health Alliance`.

### 2. Functional Dependencies
- `(booking_id, session_code) -> ticket_category, ticket_price, tickets_booked`
- `booking_id -> booking_date, event_title, organizer_id, organizer_name, organizer_email, venue_code, venue_name, venue_city, venue_capacity`
- `organizer_id -> organizer_name, organizer_email`
- `venue_code -> venue_name, venue_city, venue_capacity`
- `event_id -> event_title, organizer_id, venue_code` (modeling each event cleanly via `event_id`)
- `(booking_id, session_code, speaker_id)` M:N association links sessions and atomic speakers (`speaker_id -> speaker_name`)

### 3. Normalization Progression
- **First Normal Form (1NF):** Removed the multi-valued comma-separated `speaker_list` attribute (e.g., `'Dr. Perez, Engr. Cruz'`) by introducing an atomic `speakers` entity (`speaker_id`, `speaker_name`) and a many-to-many junction table `session_speakers` (`booking_id`, `session_code`, `speaker_id`) where every cell stores one indivisible value.
- **Second Normal Form (2NF):** Removed all partial dependencies on `(booking_id, session_code)`: attributes determined solely by `booking_id` (`booking_date`, event metadata, organizer, and venue) were moved out of `booking_sessions` into `bookings` and `events`, leaving only attributes that depend on the entire composite key `(booking_id, session_code)` (`ticket_category`, `ticket_price`, `tickets_booked`) inside `booking_sessions`.
- **Third Normal Form (3NF):** Removed transitive dependencies where non-key columns determined other non-key columns (`organizer_id -> organizer_name, organizer_email` and `venue_code -> venue_name, venue_city, venue_capacity`) by separating `organizers` and `venues` into independent master tables referenced by foreign keys in `events`.

### 4. Final Relational Schema Notation
```text
organizers(<u>organizer_id</u>, organizer_name, organizer_email)
venues(<u>venue_code</u>, venue_name, venue_city, venue_capacity)
events(<u>event_id</u>, event_title, organizer_id [FK], venue_code [FK])
bookings(<u>booking_id</u>, event_id [FK], booking_date, booking_status, booked_at)
booking_sessions(<u>booking_id</u> [FK], <u>session_code</u>, ticket_category, ticket_price, tickets_booked)
speakers(<u>speaker_id</u>, speaker_name)
session_speakers(<u>booking_id</u> [FK], <u>session_code</u> [FK], <u>speaker_id</u> [FK])
```

### Evidence
- Rows `(101, SESS-A1)`, `(101, SESS-A2)`, and `(103, SESS-A1)` duplicate `V-METRO / Metro Tech Auditorium / Quezon City / 300` while storing comma-separated speakers (`'Dr. Perez, Engr. Cruz'`, `'Dr. Perez, Ms. Lim'`).
- Rows `(105, SESS-D1)` and `(106, SESS-D2)` duplicate `organizer_id = 4 / Digital Health Alliance / care@digitalhealth.ph` and `V-PARK / Greenfield Innovation Center / Pasig / 80`.

### Reflection
Why does the many-to-many relationship between sessions and speakers require a junction table instead of another column?
Adding `speaker_1, speaker_2` columns forces an arbitrary maximum speaker count, leaves wasted `NULL` columns for single-speaker sessions, and makes querying `"all sessions featuring Dr. Perez"` require error-prone `OR` checks across multiple columns. A junction table (`session_speakers`) stores one normalized `(booking_id, session_code, speaker_id)` pair per link, scales to any number of speakers, and allows indexed joins in both directions.

---

## Task 2: DDL Implementation with Constraints

### Approach
I selected exact-fit MySQL 8.0 data types (`INT`, `VARCHAR(20..150)`, `DATE`, `DECIMAL(8,2)` for exact currency amounts, and `TIMESTAMP`), created tables in dependency order (`organizers`, `venues` -> `events` -> `bookings` -> `booking_sessions`; `speakers` -> `session_speakers`), and named every constraint (`pk_*`, `fk_*`, `uq_*`, `chk_*`) including `DEFAULT 'CONFIRMED'` / `DEFAULT CURRENT_TIMESTAMP` on `bookings`, `UNIQUE` on `organizer_email` and `speaker_name`, and `CHECK` constraints for `venue_capacity > 0`, `ticket_price >= 0.00`, and `tickets_booked > 0`.

### Code / Query Used
Full script: [`task2_schema_ddl.sql`](task2_schema_ddl.sql)
```sql
CREATE TABLE booking_sessions (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    ticket_category VARCHAR(50) NOT NULL,
    ticket_price DECIMAL(8,2) NOT NULL,
    tickets_booked INT NOT NULL,
    CONSTRAINT pk_booking_sessions PRIMARY KEY (booking_id, session_code),
    CONSTRAINT fk_sessions_booking FOREIGN KEY (booking_id) REFERENCES bookings (booking_id),
    CONSTRAINT chk_ticket_price CHECK (ticket_price >= 0.00),
    CONSTRAINT chk_tickets_booked CHECK (tickets_booked > 0)
);

CREATE TABLE session_speakers (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    speaker_id INT NOT NULL,
    CONSTRAINT pk_session_speakers PRIMARY KEY (booking_id, session_code, speaker_id),
    CONSTRAINT fk_ss_session FOREIGN KEY (booking_id, session_code) REFERENCES booking_sessions (booking_id, session_code),
    CONSTRAINT fk_ss_speaker FOREIGN KEY (speaker_id) REFERENCES speakers (speaker_id)
);
```

### Evidence: Table Verification (SHOW TABLES / DESCRIBE)
```sql
+----------------------------+
| Tables_in_eventhub_midterm |
+----------------------------+
| booking_sessions           |
| bookings                   |
| event_booking_flat         |
| events                     |
| organizers                 |
| session_speakers           |
| speakers                   |
| venues                     |
+----------------------------+
+-----------------+--------------+------+-----+---------+-------+
| Field           | Type         | Null | Key | Default | Extra |
+-----------------+--------------+------+-----+---------+-------+
| organizer_id    | int          | NO   | PRI | NULL    |       |
| organizer_name  | varchar(100) | NO   |     | NULL    |       |
| organizer_email | varchar(100) | NO   | UNI | NULL    |       |
+-----------------+--------------+------+-----+---------+-------+
+----------------+--------------+------+-----+---------+-------+
| Field          | Type         | Null | Key | Default | Extra |
+----------------+--------------+------+-----+---------+-------+
| venue_code     | varchar(20)  | NO   | PRI | NULL    |       |
| venue_name     | varchar(100) | NO   |     | NULL    |       |
| venue_city     | varchar(50)  | NO   |     | NULL    |       |
| venue_capacity | int          | NO   |     | NULL    |       |
+----------------+--------------+------+-----+---------+-------+
+--------------+--------------+------+-----+---------+-------+
| Field        | Type         | Null | Key | Default | Extra |
+--------------+--------------+------+-----+---------+-------+
| event_id     | int          | NO   | PRI | NULL    |       |
| event_title  | varchar(150) | NO   |     | NULL    |       |
| organizer_id | int          | NO   | MUL | NULL    |       |
| venue_code   | varchar(20)  | NO   | MUL | NULL    |       |
+--------------+--------------+------+-----+---------+-------+
+----------------+-------------+------+-----+-------------------+-------------------+
| Field          | Type        | Null | Key | Default           | Extra             |
+----------------+-------------+------+-----+-------------------+-------------------+
| booking_id     | int         | NO   | PRI | NULL              |                   |
| event_id       | int         | NO   | MUL | NULL              |                   |
| booking_date   | date        | NO   |     | NULL              |                   |
| booking_status | varchar(20) | NO   |     | CONFIRMED         |                   |
| booked_at      | timestamp   | NO   |     | CURRENT_TIMESTAMP | DEFAULT_GENERATED |
+----------------+-------------+------+-----+-------------------+-------------------+
+-----------------+--------------+------+-----+---------+-------+
| Field           | Type         | Null | Key | Default | Extra |
+-----------------+--------------+------+-----+---------+-------+
| booking_id      | int          | NO   | PRI | NULL    |       |
| session_code    | varchar(20)  | NO   | PRI | NULL    |       |
| ticket_category | varchar(50)  | NO   |     | NULL    |       |
| ticket_price    | decimal(8,2) | NO   |     | NULL    |       |
| tickets_booked  | int          | NO   |     | NULL    |       |
+-----------------+--------------+------+-----+---------+-------+
+--------------+--------------+------+-----+---------+----------------+
| Field        | Type         | Null | Key | Default | Extra          |
+--------------+--------------+------+-----+---------+----------------+
| speaker_id   | int          | NO   | PRI | NULL    | auto_increment |
| speaker_name | varchar(100) | NO   | UNI | NULL    |                |
+--------------+--------------+------+-----+---------+----------------+
+--------------+-------------+------+-----+---------+-------+
| Field        | Type        | Null | Key | Default | Extra |
+--------------+-------------+------+-----+---------+-------+
| booking_id   | int         | NO   | PRI | NULL    |       |
| session_code | varchar(20) | NO   | PRI | NULL    |       |
| speaker_id   | int         | NO   | PRI | NULL    |       |
+--------------+-------------+------+-----+---------+-------+
```

### Reflection
Which table in your schema needed a composite primary key, and why?
Both `booking_sessions` (`PRIMARY KEY (booking_id, session_code)`) and `session_speakers` (`PRIMARY KEY (booking_id, session_code, speaker_id)`) required composite primary keys: `session_code` values like `'SESS-A1'` repeat across different bookings (`101` and `103`), and `session_speakers` pairs a booked session `(booking_id, session_code)` with each `speaker_id` so the same speaker cannot be attached twice to the same session.

---

## Task 3: Data Migration & Safe DML Operations

### Approach
I migrated distinct rows from `event_booking_flat` in parent-to-child order using `INSERT INTO ... SELECT DISTINCT`, split the comma-separated `speaker_list` dynamically with MySQL 8 `JSON_TABLE` + `TRIM()` into `speakers` (`7` distinct speakers) and `session_speakers` (`11` junction rows), inserted `'V-CAMPUS'`, and executed both the price-increase `UPDATE` and temporary venue `DELETE` inside the 4-step Safe Change Loop.

### Code / Query Used
Full script: [`task3_dml_operations.sql`](task3_dml_operations.sql)
```sql
INSERT INTO speakers (speaker_name)
SELECT DISTINCT TRIM(jt.speaker_name) AS speaker_name
FROM event_booking_flat f,
JSON_TABLE(
    CONCAT('["', REPLACE(f.speaker_list, ',', '","'), '"]'),
    '$[*]' COLUMNS (speaker_name VARCHAR(100) PATH '$')
) AS jt
WHERE f.speaker_list IS NOT NULL AND TRIM(jt.speaker_name) <> ''
ORDER BY speaker_name;

INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
VALUES ('V-CAMPUS', 'University Amphitheater', 'Quezon City', 500);
```

### Safe Change Loop: 10% Ticket Price Increase
- **Step 1 (Preview Rows):**
  ```sql
  SELECT booking_id, session_code, ticket_category, ticket_price,
         ROUND(ticket_price * 1.10, 2) AS proposed_price
  FROM booking_sessions
  WHERE ticket_price > 400.00
  ORDER BY booking_id, session_code;
  ```
- **Step 2 (Confirm Target Count):**
  ```sql
  SELECT COUNT(*) AS target_update_count FROM booking_sessions WHERE ticket_price > 400.00;
  -- Returned: 4 rows ((101, SESS-A1), (101, SESS-A2), (105, SESS-D1), (106, SESS-D2))
  ```
- **Step 3 (Execute UPDATE):**
  ```sql
  UPDATE booking_sessions
  SET ticket_price = ROUND(ticket_price * 1.10, 2)
  WHERE ticket_price > 400.00;
  ```
- **Step 4 (Verify Changes):**
  ```sql
  +------------+--------------+-----------------+--------------+
  | booking_id | session_code | ticket_category | ticket_price |
  +------------+--------------+-----------------+--------------+
  |        101 | SESS-A1      | Standard        |       550.00 |
  |        101 | SESS-A2      | VIP             |      1320.00 |
  |        102 | SESS-B1      | Standard        |       350.00 |
  |        103 | SESS-A1      | Student         |       250.00 |
  |        104 | SESS-C1      | Standard        |       350.00 |
  |        105 | SESS-D1      | VIP             |      1650.00 |
  |        106 | SESS-D2      | Standard        |       660.00 |
  +------------+--------------+-----------------+--------------+
  ```

### Safe Change Loop: DELETE of `V-TEMP`
- **Step 1 (Preview Rows):**
  ```sql
  SELECT venue_code, venue_name, venue_city, venue_capacity
  FROM venues WHERE venue_code = 'V-TEMP';
  ```
- **Step 2 (Confirm Target Count):**
  `SELECT COUNT(*) AS target_delete_count FROM venues WHERE venue_code = 'V-TEMP';` -> `1`
- **Step 3 (Execute DELETE):**
  ```sql
  DELETE FROM venues WHERE venue_code = 'V-TEMP';
  ```
- **Step 4 (Verify Changes):**
  ```sql
  +------------+------------------------------+-------------+----------------+
  | venue_code | venue_name                   | venue_city  | venue_capacity |
  +------------+------------------------------+-------------+----------------+
  | V-BAY      | Bayview Convention Hall      | Manila      |            150 |
  | V-CAMPUS   | University Amphitheater      | Quezon City |            500 |
  | V-METRO    | Metro Tech Auditorium        | Quezon City |            300 |
  | V-PARK     | Greenfield Innovation Center | Pasig       |             80 |
  +------------+------------------------------+-------------+----------------+
  ```

### Evidence: Constraint Protection Verification
- **Invalid SQL Statement:**
  ```sql
  INSERT INTO booking_sessions (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
  VALUES (101, 'SESS-ERR', 'Standard', -100.00, 1);
  ```
- **MySQL Error Message Received:**
  ```
  ERROR 3819 (HY000) at line 121: Check constraint 'chk_ticket_price' is violated.
  ```

### Reflection
Why is the `DELETE` targeted by primary key rather than by venue name?
Primary keys (`venue_code`) are guaranteed unique and `NOT NULL`, so targeting `WHERE venue_code = 'V-TEMP'` deterministically affects at most one row, avoids accidental multi-row deletion if two venues shared a similar name, and executes via the primary-key index instead of scanning non-unique text columns.

---

## Task 4: Filtering, Functions & Aggregate Analytics

### Approach
Implemented all four queries in [`task4_analytics.sql`](task4_analytics.sql) using explicit parentheses around `AND`/`OR` precedence, scalar formatting (`CONCAT` and `DATEDIFF`), wildcard filtering (`LIKE '%City'` / `LIKE 'M%'`), and `GROUP BY` + `HAVING` aggregate filtering on the post-update ticket prices from Task 3.

### Query 1: Compound Logical Filtering with Precedence
**SQL Query:**
```sql
SELECT b.booking_id, bs.session_code, b.booking_date, bs.ticket_category, bs.ticket_price
FROM bookings b
JOIN booking_sessions bs ON b.booking_id = bs.booking_id
WHERE b.booking_date BETWEEN '2025-04-10' AND '2025-04-20'
  AND (bs.ticket_category = 'VIP' OR bs.ticket_price > 500.00)
ORDER BY b.booking_id, bs.session_code;
```
**Output:**
```
+------------+--------------+--------------+-----------------+--------------+
| booking_id | session_code | booking_date | ticket_category | ticket_price |
+------------+--------------+--------------+-----------------+--------------+
|        101 | SESS-A1      | 2025-04-10   | Standard        |       550.00 |
|        101 | SESS-A2      | 2025-04-10   | VIP             |      1320.00 |
|        105 | SESS-D1      | 2025-04-20   | VIP             |      1650.00 |
+------------+--------------+--------------+-----------------+--------------+
```

### Query 2: Scalar String & Date Functions
**SQL Query:**
```sql
SELECT b.booking_id,
       b.booking_date,
       CONCAT(o.organizer_name, ' <', o.organizer_email, '>') AS contact_card,
       DATEDIFF('2025-05-01', b.booking_date) AS days_until_may_1
FROM bookings b
JOIN events e ON b.event_id = e.event_id
JOIN organizers o ON e.organizer_id = o.organizer_id
ORDER BY b.booking_id;
```
**Output:**
```
+------------+--------------+-------------------------------------------------+------------------+
| booking_id | booking_date | contact_card                                    | days_until_may_1 |
+------------+--------------+-------------------------------------------------+------------------+
|        101 | 2025-04-10   | Tech Forward PH <info@techforward.ph>           |               21 |
|        102 | 2025-04-12   | Green Earth Initiative <contact@greenearth.org> |               19 |
|        103 | 2025-04-15   | Innovate Campus Lab <lead@innovatecampus.edu>   |               16 |
|        104 | 2025-04-18   | Green Earth Initiative <contact@greenearth.org> |               13 |
|        105 | 2025-04-20   | Digital Health Alliance <care@digitalhealth.ph> |               11 |
|        106 | 2025-04-22   | Digital Health Alliance <care@digitalhealth.ph> |                9 |
+------------+--------------+-------------------------------------------------+------------------+
```

### Query 3: Pattern Matching with LIKE Wildcards
**SQL Query:**
```sql
SELECT venue_code, venue_name, venue_city, venue_capacity
FROM venues
WHERE venue_city LIKE '%City'
   OR venue_city LIKE 'M%'
ORDER BY venue_code;
```
**Output:**
```
+------------+-------------------------+-------------+----------------+
| venue_code | venue_name              | venue_city  | venue_capacity |
+------------+-------------------------+-------------+----------------+
| V-BAY      | Bayview Convention Hall | Manila      |            150 |
| V-CAMPUS   | University Amphitheater | Quezon City |            500 |
| V-METRO    | Metro Tech Auditorium   | Quezon City |            300 |
+------------+-------------------------+-------------+----------------+
```

### Query 4: GROUP BY and HAVING Summary
**SQL Query:**
```sql
SELECT bs.ticket_category,
       SUM(bs.tickets_booked) AS total_tickets_booked,
       SUM(bs.tickets_booked * bs.ticket_price) AS gross_revenue
FROM booking_sessions bs
GROUP BY bs.ticket_category
HAVING SUM(bs.tickets_booked) >= 5
ORDER BY gross_revenue DESC;
```
**Output:**
```
+-----------------+----------------------+---------------+
| ticket_category | total_tickets_booked | gross_revenue |
+-----------------+----------------------+---------------+
| Standard        |                   18 |       8960.00 |
| Student         |                   10 |       2500.00 |
+-----------------+----------------------+---------------+
```
*(Note: `VIP` had only `3` total tickets booked and was filtered out by `HAVING SUM(bs.tickets_booked) >= 5`.)*

### Reflection
Why does Query 4 filter with `HAVING` instead of `WHERE`?
`WHERE` filters individual rows before `GROUP BY` creates category groups, so aggregate functions like `SUM(bs.tickets_booked)` cannot be evaluated there. `HAVING` runs after `GROUP BY` and filters the summarized category totals (`>= 5`).

---

## Task 5: Multi-Table Joins & Outer Join Diagnostics

### Approach
Joined the five normalized booking tables (`bookings -> booking_sessions -> events -> venues -> organizers`) strictly along primary/foreign-key paths in [`task5_joins.sql`](task5_joins.sql), used `LEFT JOIN ... WHERE b.booking_id IS NULL` to isolate unbooked `'V-CAMPUS'`, and contrasted `WHERE bs.ticket_category = 'VIP'` vs. placing the predicate inside the `LEFT JOIN` `ON` clause.

### 1. Multi-Table INNER JOIN
**SQL Query:**
```sql
SELECT e.event_title, o.organizer_name, v.venue_name, bs.ticket_category,
       bs.tickets_booked, (bs.tickets_booked * bs.ticket_price) AS total_price
FROM bookings b
INNER JOIN booking_sessions bs ON b.booking_id = bs.booking_id
INNER JOIN events e ON b.event_id = e.event_id
INNER JOIN venues v ON e.venue_code = v.venue_code
INNER JOIN organizers o ON e.organizer_id = o.organizer_id
ORDER BY b.booking_id, bs.session_code;
```
**Output:**
```
+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
| event_title                 | organizer_name          | venue_name                   | ticket_category | tickets_booked | total_price |
+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
| Modern Web & DB Summit      | Tech Forward PH         | Metro Tech Auditorium        | Standard        |              4 |     2200.00 |
| Modern Web & DB Summit      | Tech Forward PH         | Metro Tech Auditorium        | VIP             |              2 |     2640.00 |
| Urban Ecology Seminar       | Green Earth Initiative  | Bayview Convention Hall      | Standard        |              5 |     1750.00 |
| AI & Cloud Infrastructure   | Innovate Campus Lab     | Metro Tech Auditorium        | Student         |             10 |     2500.00 |
| Community Climate Action    | Green Earth Initiative  | Bayview Convention Hall      | Standard        |              3 |     1050.00 |
| Health Informatics 2025     | Digital Health Alliance | Greenfield Innovation Center | VIP             |              1 |     1650.00 |
| Telemedicine Implementation | Digital Health Alliance | Greenfield Innovation Center | Standard        |              6 |     3960.00 |
+-----------------------------+-------------------------+------------------------------+-----------------+----------------+-------------+
```

### 2. Finding Unbooked Venues (LEFT JOIN ... IS NULL)
**SQL Query:**
```sql
SELECT v.venue_code, v.venue_name, v.venue_city, v.venue_capacity
FROM venues v
LEFT JOIN events e ON v.venue_code = e.venue_code
LEFT JOIN bookings b ON e.event_id = b.event_id
WHERE b.booking_id IS NULL
ORDER BY v.venue_code;
```
**Output:**
```
+------------+-------------------------+-------------+----------------+
| venue_code | venue_name              | venue_city  | venue_capacity |
+------------+-------------------------+-------------+----------------+
| V-CAMPUS   | University Amphitheater | Quezon City |            500 |
+------------+-------------------------+-------------+----------------+
```

### 3. The "Silent Inner Join" Trap Comparison
- **Version A (Flawed WHERE filter):**
  ```sql
  SELECT v.venue_code, v.venue_name, bs.booking_id, bs.session_code, bs.ticket_category, bs.ticket_price
  FROM venues v
  LEFT JOIN events e ON v.venue_code = e.venue_code
  LEFT JOIN bookings b ON e.event_id = b.event_id
  LEFT JOIN booking_sessions bs ON b.booking_id = bs.booking_id
  WHERE bs.ticket_category = 'VIP'
  ORDER BY v.venue_code, bs.booking_id;
  ```
  *Result / Behavior:* Returned only 2 rows (`V-METRO` and `V-PARK`); both `V-CAMPUS` (unbooked) and `V-BAY` (no VIP sessions) were dropped.
- **Version B (Correct ON condition):**
  ```sql
  SELECT v.venue_code, v.venue_name, bs.booking_id, bs.session_code, bs.ticket_category, bs.ticket_price
  FROM venues v
  LEFT JOIN events e ON v.venue_code = e.venue_code
  LEFT JOIN bookings b ON e.event_id = b.event_id
  LEFT JOIN booking_sessions bs
         ON b.booking_id = bs.booking_id
        AND bs.ticket_category = 'VIP'
  ORDER BY v.venue_code, bs.booking_id;
  ```
  *Result / Behavior:* Preserved all 4 venues (7 output rows total), displaying actual VIP data for `V-METRO` (`101/SESS-A2`) and `V-PARK` (`105/SESS-D1`) and `NULL` session columns where an event/venue has no VIP session (`V-BAY`, `V-CAMPUS`, and non-VIP events at `V-METRO`/`V-PARK`).
- **Technical Explanation:**
  Because `WHERE` executes *after* the outer join builds intermediate `NULL`-padded rows for unmatched `venues`, testing `bs.ticket_category = 'VIP'` evaluates `NULL = 'VIP'` as `UNKNOWN` (falsy), discarding every preserved outer-join row and silently turning the `LEFT JOIN` into an `INNER JOIN`. Placing `AND bs.ticket_category = 'VIP'` in the `ON` clause restricts which right-hand rows match *during* the join while still keeping every left-hand venue.

### Reflection
Why is `= NULL` the wrong way to find unbooked venues, and what is the correct test?
In SQL three-valued logic, `NULL` represents an unknown value, so `b.booking_id = NULL` evaluates to `UNKNOWN` even when `booking_id` is absent and returns zero rows. The correct predicate is `IS NULL` (`WHERE b.booking_id IS NULL`).

---

## Task 6: Schema Evolution & Cross-Week Synthesis

### Approach
Used `ALTER TABLE` to evolve `venues` with `venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'` and `CHECK (venue_status IN ('ACTIVE', 'RENOVATION', 'INACTIVE'))`, safely moved `'V-PARK'` to `'RENOVATION'` by PK, verified rejection of `'CLOSED'`, and ran the final multi-table revenue report filtering `ACTIVE` venues with `HAVING AVG(bs.ticket_price) > 300.00`.

### 1. ALTER TABLE Statement & Status Constraint
```sql
ALTER TABLE venues
    ADD COLUMN venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    ADD CONSTRAINT chk_venue_status CHECK (venue_status IN ('ACTIVE', 'RENOVATION', 'INACTIVE'));
```

### 2. Targeted Primary-Key UPDATE
```sql
UPDATE venues SET venue_status = 'RENOVATION' WHERE venue_code = 'V-PARK';
```

### 3. Constraint Test (invalid status)
- **Invalid SQL Statement:**
  ```sql
  UPDATE venues SET venue_status = 'CLOSED' WHERE venue_code = 'V-PARK';
  ```
- **MySQL Error Message Received:**
  ```
  ERROR 3819 (HY000) at line 22: Check constraint 'chk_venue_status' is violated.
  ```

### 4. Integrated Synthesis Report Query
**SQL Query:**
```sql
SELECT v.venue_name,
       v.venue_city,
       COUNT(*) AS total_bookings,
       SUM(bs.tickets_booked) AS total_attendees,
       ROUND(AVG(bs.ticket_price), 2) AS avg_ticket_price,
       SUM(bs.tickets_booked * bs.ticket_price) AS total_revenue
FROM venues v
INNER JOIN events e ON v.venue_code = e.venue_code
INNER JOIN bookings b ON e.event_id = b.event_id
INNER JOIN booking_sessions bs ON b.booking_id = bs.booking_id
WHERE v.venue_status = 'ACTIVE'
GROUP BY v.venue_name, v.venue_city
HAVING AVG(bs.ticket_price) > 300.00
ORDER BY total_revenue DESC;
```
**Output:**
```
+-------------------------+-------------+----------------+-----------------+------------------+---------------+
| venue_name              | venue_city  | total_bookings | total_attendees | avg_ticket_price | total_revenue |
+-------------------------+-------------+----------------+-----------------+------------------+---------------+
| Metro Tech Auditorium   | Quezon City |              3 |              16 |           706.67 |       7340.00 |
| Bayview Convention Hall | Manila      |              2 |               8 |           350.00 |       2800.00 |
+-------------------------+-------------+----------------+-----------------+------------------+---------------+
```

### Reflection
Why does adding `NOT NULL DEFAULT 'ACTIVE'` succeed on a table that already holds rows?
Because existing rows in `venues` need a value for the newly added non-null column; specifying `DEFAULT 'ACTIVE'` lets MySQL populate every existing row with `'ACTIVE'` automatically while satisfying both `NOT NULL` and `chk_venue_status`.

---

## Task 7: Self-Review & Reflection

### Self-Audit Checklist
- [x] All three anomalies (update, insert, delete) clearly explained with examples
- [x] Schema systematically normalized from flat table $\rightarrow$ 1NF $\rightarrow$ 2NF $\rightarrow$ 3NF
- [x] Speakers modeled with a junction table
- [x] All primary keys underlined and foreign keys marked in schema notation
- [x] DDL created with `NOT NULL`, `UNIQUE`, `DEFAULT`, and `CHECK` constraints
- [x] 4-step Safe Change Loop followed for the `UPDATE` and the `DELETE`
- [x] Invalid insert correctly triggered and documented MySQL constraint error
- [x] Query 1 properly uses parentheses for `AND` / `OR` operator precedence
- [x] Query 4 properly uses `HAVING` instead of `WHERE` for aggregate filter
- [x] Outer join missing-record query uses `IS NULL` check
- [x] Silent inner join trap clearly explained with both query variations
- [x] `ALTER TABLE` successfully executed and invalid status rejected
- [x] Integrated synthesis report combines joins, aggregation, grouping, and ordering

### Concluding Reflection
1. **What was the most significant challenge when decomposing the unnormalized flat table into 3NF, and how did separating entities improve data integrity?**
   Noticeable subtlety lay in `booking_date`, `event_title`, and repeating `session_code` values (`SESS-A1` appeared in both booking `101` and `103` with different ticket prices and speakers). Recognizing that `booking_date` depended strictly on `booking_id` while ticket price/category/quantity depended on `(booking_id, session_code)` kept `bookings` and `booking_sessions` cleanly in 2NF, and isolating `venues`, `organizers`, `speakers`, and `session_speakers` in 3NF allowed registering `'V-CAMPUS'` without fake bookings, enforcing `UNIQUE(organizer_email)`, and updating `V-PARK`'s operational status in one single row.

2. **What are the practical performance tradeoffs between keeping a single flat table versus querying multiple normalized tables using `JOIN`s in a high-traffic production environment?**
   A single flat table avoids multi-table `JOIN` overhead on read-heavy queries, which can feel faster for small unindexed analytical scans, **but** suffers severe write amplification, inconsistent duplicated updates, inability to enforce independent parent constraints, and locked multi-row updates. Conversely, the 3NF schema makes writes (`UPDATE venues` or `INSERT organizers`) fast, atomic, and anomaly-free via small indexed tables, while read-heavy dashboards can add covering indexes or summary SQL views (`CREATE VIEW`) so normalized integrity does not sacrifice read throughput.
