# INFOMAN1 — Prelim Lab Exam Answers (`toolshare_prelim`)

**Name:** Andrei Kurt Chu Hap  
**Student ID:** 3102379  
**Section:** BSIT-II  
**Repository:** https://github.com/andreikurtchuhap-debug/INFOMAN1/tree/main/prelim  
**Date:** 2026-12-09

---

## Task 1 — Conceptual ERD (`task1_conceptual_erd.drawio` / `task1_conceptual_erd.png`)

- **Entities & Keys:**
  - `Member`: `<u>member_id</u>`, `member_name`, `phone`, `join_date`
  - `Tool`: `<u>tool_id</u>`, `tool_name`, `category`, `purchase_date`
  - `Certification`: `<u>cert_id</u>`, `cert_name`
  - `Storage Location`: `<u>location_code</u>`, `description`
- **Relationships & Crow's Foot Cardinalities (M:N preserved conceptually):**
  - `Member` **borrows** `Tool` (`0..N` : `0..N`) with relationship attributes `borrow_date`, `return_date` (`NULL` while on loan).
  - `Tool` **requires** `Certification` (`0..N` : `0..N`).
  - `Member` **completes** `Certification` (`0..N` : `0..N`) with relationship attribute `completion_date`.
  - `Storage Location` **stores** `Tool` (`1..1` mandatory on Tool side : `0..N` optional-many on Storage Location side).
- **Attribute Notes:** All entity attributes in the specification are simple single-valued attributes (`phone` is stored as a single `VARCHAR(20)` string; `borrow_date`, `return_date`, and `completion_date` are relationship attributes attached to their respective M:N associations).

---

## Task 2 — Logical ERD & Relational Schema (`task2_logical_erd.drawio` / `.png` & `task2_relational_schema.md`)

All M:N relationships are resolved into associative/junction tables (`borrowing`, `tool_requirement`, `member_certification`), and the mandatory 1:N `stores` relationship places `location_code [FK]` (`NOT NULL`) inside `tool`:

- `storage_location` (<u>location_code</u>, description)
- `member` (<u>member_id</u>, member_name, phone, join_date)
- `tool` (<u>tool_id</u>, tool_name, category, purchase_date, location_code [FK])
- `certification` (<u>cert_id</u>, cert_name)
- `tool_requirement` (<u>tool_id [FK]</u>, <u>cert_id [FK]</u>)
- `member_certification` (<u>member_id [FK]</u>, <u>cert_id [FK]</u>, completion_date)
- `borrowing` (<u>borrow_id</u>, member_id [FK], tool_id [FK], borrow_date, return_date)

---

## Task 3 — MySQL DDL Implementation (`task3_ddl.sql` & `task3_describe_output.txt`)

- **Database:** `toolshare_prelim` (`ENGINE=InnoDB`, parent tables created before child/junction tables).
- **Justifications for Non-Obvious Data Types & Constraints:**
  1. **`phone VARCHAR(20) NULL` (not `INT`):** Phone numbers like `'09171234567'` begin with a leading zero and may contain `+`, `-`, or spaces; storing them in an integer column strips leading zeros and wastes arithmetic semantics.
  2. **`location_code VARCHAR(10)` (not `INT`) and `NOT NULL` in `tool`:** Storage codes (`'A3'`, `'B1'`, `'C2'`) are alphanumeric rack/shelf identifiers rather than numeric counters, and `NOT NULL` on `tool.location_code` enforces total participation (every tool must belong to exactly one storage location).
  3. **`return_date DATE NULL` in `borrowing`:** `NULL` explicitly models an open loan ("currently on loan") rather than using a magic sentinel date like `'9999-12-31'`.
- **Verification:** `SHOW TABLES;` and `DESCRIBE` on all 7 tables are saved in `task3_describe_output.txt`.

---

## Task 4 — Sample Data Queries (`task4_queries.sql` & `task4_output.txt`)

All 5 single-table `SELECT ... WHERE` queries ran against `toolshare_prelim` loaded from `toolshare_sample_data.sql`:

1. **Power Tools (`SELECT tool_name, category FROM tool WHERE category = 'Power Tools'`):** 3 rows (`Cordless Drill`, `Circular Saw`, `Angle Grinder`).
2. **Members Joined After 2025-01-01 (`WHERE join_date > '2025-01-01'`):** 4 rows (`2` Jose Rizal `2025-02-10`, `3` Ana Reyes `2025-06-01`, `5` Liza Gomez `2025-01-15`, `6` Kevin Lim `2025-08-05`).
3. **Currently On Loan (`WHERE return_date IS NULL`):** 2 rows (`borrow_id` `2` and `3`).
4. **Borrowing Records for `member_id = 1` (`WHERE member_id = 1`):** 2 rows (`borrow_id` `1` returned `2025-09-10`, `borrow_id` `2` `NULL`).
5. **Tools Purchased Before 2024-01-01 (`WHERE purchase_date < '2024-01-01'`):** 3 rows (`Cordless Drill` `2023-05-10`, `Circular Saw` `2023-08-22`, `Garden Shovel` `2023-12-01`).

---

## Task 5 — Debug a Cross-Week Mismatch

### Why the Broken Query Fails
Running:
```sql
SELECT borrow_date, return_date FROM borrowing WHERE member_name = 'Maria Santos';
```
fails in MySQL with:
```text
ERROR 1054 (42S22): Unknown column 'member_name' in 'where clause'
```
- **Week 3 Relational Schema Decision:** During normalization/M:N resolution, `member_name` belongs exclusively to the `member` table (`member(member_id, member_name, ...)`). Duplicating `member_name` into `borrowing` would create update anomalies and violate normalization.
- **Week 4 DDL Decision:** `borrowing` only stores the foreign key `member_id INT NOT NULL` referencing `member(member_id)`—it does not define a `member_name` column.

### Corrected Single-Table Queries (Using Only Single-Table `SELECT ... WHERE`)
Step 1 — Look up Maria Santos's `member_id` in `member`:
```sql
SELECT member_id, member_name
FROM member
WHERE member_name = 'Maria Santos';
-- Output: member_id = 1
```
Step 2 — Filter `borrowing` using `member_id = 1`:
```sql
SELECT borrow_id, member_id, tool_id, borrow_date, return_date
FROM borrowing
WHERE member_id = 1
ORDER BY borrow_id;
-- Output: borrow_id 1 (2025-09-01 to 2025-09-10), borrow_id 2 (2025-09-12, NULL)
```

### Week 5 Concepts Illustrated
- **Foreign-key traversal across normalized tables:** Single-table queries can only filter on columns physically present in that table; looking up a referenced parent attribute (`member_name`) requires first resolving the foreign key (`member_id = 1`) or later using a multi-table `JOIN` (Week 9).
- **Exact column naming & string literals vs. numeric keys:** Filtering on `member_name = 'Maria Santos'` matches a `VARCHAR`, whereas filtering `borrowing` uses the integer FK `member_id = 1`.

---

## Task 6 — Video Walkthrough Checklist (Student Recording)

- [ ] Show `task1_conceptual_erd.drawio` / `.png` and explain entities, keys, M:N retention, and total participation of `Tool` in `Storage Location`.
- [ ] Show `task2_logical_erd.drawio` / `.png` and `task2_relational_schema.md`, explaining junction tables (`borrowing`, `tool_requirement`, `member_certification`) and why `borrowing` uses `borrow_id`.
- [ ] Run `USE toolshare_prelim; SHOW TABLES;` and `DESCRIBE` on all 7 tables, justifying `VARCHAR` for `phone`/`location_code`, `NOT NULL` for `tool.location_code`, and `NULL` for `return_date`.
- [ ] Execute all 5 queries in `task4_queries.sql` showing live non-empty outputs.
- [ ] Demonstrate the broken `WHERE member_name = 'Maria Santos'` error (`ERROR 1054`) and the two corrected single-table queries.
- [ ] Upload recording as an **unlisted YouTube video** and submit with `https://github.com/andreikurtchuhap-debug/INFOMAN1` in Moodle.
