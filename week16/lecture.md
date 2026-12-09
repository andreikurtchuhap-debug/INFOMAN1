# INFOMAN1 Week 16 (F4) — Lecture Analysis: Verified Database Integration

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Shared Application Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week16`  
**MySQL Server Version:** `8.0.46` (`InnoDB`)

---

## 1. Three Meaningful Test Choices & Rationale
1. **Non-`@Transactional` Proxy-Boundary Rollback Integration Test (`MySqlTransactionIntegrationTests` in `WEBDEV2` + Scenario 5 in [`verification.sql`](verification.sql)):**
   Wrapping a test method in `@Transactional` would roll back the entire test connection at method exit, hiding a broken service transaction boundary. Invoking `AppointmentService.bookAppointmentAtomic()` from a non-`@Transactional` test forces real commits on the MySQL connection pool and proves that a duplicate `uq_pet_appointment_date` violation after decrementing `available_slots` and incrementing `pet.visit_count` rolls back both parent writes in MySQL.
2. **Real MySQL Constraint Matrix vs. In-Memory H2 (`verification.sql`):**
   Testing duplicate email (`uq_owners_email` → `ERROR 1062`), nonexistent `pet_id` (`fk_appointments_pet` → `ERROR 1452`), and negative `available_slots` (`chk_vet_available_slots` → `ERROR 3819`) directly against InnoDB 8.0.46 catches dialect differences that H2 would mask.
3. **Zero-Row vs. Multi-Row Outer Join Total Verification (`verification.sql` §1):**
   Adding unmatched owner `Tessa Uy` (0 pets) alongside seeded owners confirms `COUNT(a.id)` reports `0` rather than `1` (`COUNT(*)`), preventing inflated dashboard totals.

---

## 2. Independent Report Verification (`COUNT(a.id)` vs `COUNT(*)`, `ON` vs `WHERE`)
In [`verification.sql`](verification.sql), with 3 seeded bookings (`Buddy` `SCHEDULED`, `Mochi` `CONFIRMED`, `Bruno` `COMPLETED`) plus synthetic empty owner `Tessa Uy`:
- Hand expectation: `Maria Santos` (`1` pet, `1` appointment, `1` scheduled); `Carlo Mendoza` (`1` pet, `1` appointment, `0` scheduled); `Liza Gomez` (`1` pet, `1` appointment, `0` scheduled); `Tessa Uy` (`0` pets, `0` appointments, `0` scheduled).
- Actual output ([`evidence/week16_verification.txt`](evidence/week16_verification.txt)):
  - `COUNT(*)` reported `1` `joined_row_slots` for `Tessa Uy` because the preserved `LEFT JOIN` emits one `NULL`-padded row, whereas `COUNT(a.id)` and `COUNT(DISTINCT p.id)` correctly reported `0`.
  - Filtering `AND a.status = 'SCHEDULED'` inside the `ON` clause kept all 4 owners in the report instead of silently dropping `Carlo Mendoza`, `Liza Gomez`, and `Tessa Uy`.

---

## 3. Cross-Layer Defect Diagnosis
During F2–F4 owner CRUD testing, attempting `DELETE /api/owners/1` (for `Maria Santos`, who owns `Buddy`) traced across layers:
- **Browser / API Symptom:** Sending a delete request against a parent row with existing child rows in `pet` triggers MySQL `ERROR 1451` FK constraint violation unless caught cleanly before returning an unhandled error.
- **Root Cause & Responsible Fix Layer:** Rather than dropping the FK (`fk_pet_owner`) or returning an uncaught exception, `OwnerService.delete(id)` explicitly checks `petRepository.existsByOwnerId(id)` inside the transaction and throws `DataIntegrityViolationException`, mapped by `GlobalExceptionHandler` to structured `409 Conflict` JSON (`Cannot delete owner ID 1 because they still have registered pets`).
- **Retest:** Both `UAT-06` in `WEBDEV2` and API error verification confirmed `409 Conflict` with owner row `1` and `Buddy` preserved.

---

## 4. `EXPLAIN` Query Plan & Index Tradeoff
Observed `EXPLAIN` output on `appointments` joined to `pet`, `owners`, and `veterinarians` filtered by `WHERE a.status = 'SCHEDULED' ORDER BY a.appointment_date ASC` ([`evidence/week16_verification.txt`](evidence/week16_verification.txt) lines 24–31):
- `a` (`appointments`): `type = ALL`, `possible_keys = uq_pet_appointment_date, fk_appointments_vet`, `key = NULL`, `rows = 3`, `filtered = 33.33`, `Extra = Using where; Using filesort`.
- `p`, `v`, `o`: each joined via `type = eq_ref`, `key = PRIMARY`, `rows = 1`.
- **Interpretation & Candidate Index Tradeoff:** Because `appointments` contains only 3 rows, MySQL's optimizer intentionally chooses a full table scan (`ALL`) over secondary index lookups, which is faster at tiny scale. At higher volume (e.g., `100,000+` appointments queried by `AppointmentController`), a composite index `idx_appointments_status_date (status, appointment_date)` would allow an indexed `ref` lookup on `status` sorted natively by `appointment_date` without `Using filesort`. The tradeoff is slightly higher write amplification and B-tree maintenance cost on every appointment `INSERT`, `UPDATE(status)`, and `DELETE`, so premature indexing is avoided on small dev tables.
