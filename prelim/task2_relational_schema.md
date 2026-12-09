# Task 2 — Relational Schema (`toolshare_prelim`)

**Student:** Andrei Kurt Chu Hap (3102379)

## M:N Resolution Summary
1. **Member borrows Tool (M:N)** → resolved via `borrowing` with surrogate PK `borrow_id` (allowing repeated borrowing across different dates), foreign keys `member_id` and `tool_id`, and relationship attributes `borrow_date` and `return_date` (`NULL` while on loan).
2. **Tool requires Certification (M:N)** → resolved via junction table `tool_requirement` with composite PK `(tool_id, cert_id)`.
3. **Member completes Certification (M:N)** → resolved via junction table `member_certification` with composite PK `(member_id, cert_id)` and relationship attribute `completion_date`.
4. **Storage Location stores Tool (1:N, mandatory Tool participation)** → resolved via `location_code [FK]` (`NOT NULL`) inside `tool`.

## Relational Schema Notation

- `storage_location` (<u>location_code</u>, description)
- `member` (<u>member_id</u>, member_name, phone, join_date)
- `tool` (<u>tool_id</u>, tool_name, category, purchase_date, location_code [FK])
- `certification` (<u>cert_id</u>, cert_name)
- `tool_requirement` (<u>tool_id [FK]</u>, <u>cert_id [FK]</u>)
- `member_certification` (<u>member_id [FK]</u>, <u>cert_id [FK]</u>, completion_date)
- `borrowing` (<u>borrow_id</u>, member_id [FK], tool_id [FK], borrow_date, return_date)
