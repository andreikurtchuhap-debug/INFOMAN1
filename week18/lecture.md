# INFOMAN1 Week 18 — Final Defense: Design, SQL, Transactions, Security & Recovery

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**INFOMAN1 Deliverables:** `INFOMAN1/main/week18` | **Shared App Branch:** `WEBDEV2/finals`  
**Walkthrough Coordination:** Chapter timestamps map 1-to-1 to [`walkthrough_script.md`](walkthrough_script.md).

---

## 1. Relational Design & Normalization Defense (Ch. 2)
- **Domain Entities & Relationships:** `owners` (1) → `pet` (0..N), `pet` (1) → `appointments` (0..N), `veterinarians` (1) → `appointments` (0..N), plus 1:1 `user_profiles` ↔ `app_users` (`release/schema.sql`). No synthetic M:N bridge is invented where each appointment is owned by one pet and one attending veterinarian.
- **Dependencies & Anomaly Prevention:** `owners.id -> full_name, email, phone` and `veterinarians.id -> license_number, full_name, specialization, available_slots`. Storing foreign keys (`owner_id`, `pet_id`, `vet_id`) rather than duplicating owner contact strings or vet licenses across every booking eliminates Update Anomalies (one phone edit in `owners`) and Insertion Anomalies (registering Dr. Nina Velasco before she has appointments).
- **Integrity & Delete Guardrails:** `uq_owners_email`, `uq_pet_microchip`, `uq_veterinarians_license`, `uq_pet_appointment_date`, `CHECK (available_slots >= 0)`, `CHECK (visit_count >= 0)`, and FK delete rejection in `OwnerService.delete()` (`409 Conflict` when an owner still owns pets, preserving historical pet/appointment records).

---

## 2. Live Views & Report Interpretation (Ch. 4)
- **Joined Reporting Views (`release/views.sql`):** `v_appointment_summary` joins `appointments`, `pet`, `owners`, and `veterinarians`; `v_vet_workload` aggregates `COUNT(a.id)` per vet using `LEFT JOIN`.
- **Live Query Behavior & Aggregate Precision:** In Week 13 verification, updating `appointments.id = 1` immediately updated `v_appointment_summary` without recreating the view. In Week 16 verification (`evidence/week16_integration.txt`), testing an unmatched owner (`Tessa Uy`, `0` pets) alongside seeded owners proved `COUNT(a.id)` reports `0` appointments whereas `COUNT(*)` emits `1` (`NULL`-padded outer-join row), and placing `a.status = 'SCHEDULED'` inside `ON` preserved empty-status owners (`Carlo Mendoza`, `Liza Gomez`, `Tessa Uy`).
- **`EXPLAIN` Diagnostic:** On 3 seeded rows, `appointments` uses `ALL` + `Using filesort` while `pet`, `veterinarians`, and `owners` resolve via `eq_ref` `PRIMARY`; at higher scale, `(status, appointment_date)` is the targeted candidate index, weighed against write overhead.

---

## 3. ACID Transactions, Concurrency & Savepoint Distinction (Ch. 5)
- **Multi-Record Boundary (`AppointmentService.bookAppointmentAtomic` in `WEBDEV2/finals`):**
  1. Acquires row lock via `VeterinarianRepository.findByIdForUpdate()` (`@Lock(LockModeType.PESSIMISTIC_WRITE)` → `SELECT ... FOR UPDATE`), preventing two concurrent bookings from overselling `available_slots = 1`.
  2. Decrements `veterinarians.available_slots` (`saveAndFlush`), increments `pet.visit_count` (`saveAndFlush`), and inserts `appointments` (`saveAndFlush`).
  3. On conflict (`uq_pet_appointment_date` → `ERROR 1062` / `409 Conflict`), Spring rolls back all three writes so neither vet slots nor pet visits leak out of sync (verified in both `WEBDEV2` `MySqlTransactionIntegrationTests` and `INFOMAN1` `week14/transactions.sql`).
- **`SAVEPOINT` vs. Full `ROLLBACK` (`week14/transactions.sql` Scenario C):** `ROLLBACK TO SAVEPOINT after_slot_hold` undid Write 2 (`pet.visit_count`) while keeping Write 1 (`available_slots = 3`) inside the still-open transaction; final `ROLLBACK` reverted both to `(4, 1)`.

---

## 4. Access Control & Recovery Architecture (Ch. 6 & Ch. 7)
- **Separated Database Accounts (`release/access_control.sql`):**
  - `vetclinic_app@localhost`: `SELECT, INSERT, UPDATE, DELETE` only on target schema (`CREATE`/`ALTER` denied with `ERROR 1142`; runtime boots `WEBDEV2` under `ddl-auto=validate`).
  - `vetclinic_report@localhost`: `SELECT` solely on `v_appointment_summary` and `v_vet_workload` (`SQL SECURITY DEFINER`), blocked (`ERROR 1142`) from reading `owners` directly or modifying `appointments`, with `REVOKE SELECT` / `GRANT SELECT` tested across fresh connections (`evidence/week15_privileges.txt`).
- **Backup & Restore Verification (`evidence/week17_restore.txt`):** `mysqldump --single-transaction --no-tablespaces` snapped `vetclinic_f5_source`, normalized view `DEFINER` metadata (`release/backup_sample.sql`), restored cleanly into empty `vetclinic_restore_check` (`3` owners, `3` pets, `3` vets, `4` appointments), re-applied least-privilege grants, and passed `5/5` live API/view UAT scenarios through the packaged JAR.

---

## 5. Individual Contribution & Root-Cause Diagnosis (Ch. 8)
- Sole developer (`100%`) across both repositories.
- Diagnosed and repaired cross-layer owner delete policy (moving from raw MySQL FK `ERROR 1451` failure to explicit `OwnerService.delete()` `409 Conflict` JSON without touching FK enforcement), CSS Grid mobile overflow (`DEF-01` in `WEBDEV2/styles.css`), stale logout banners (`DEF-02` in `WEBDEV2/app.js`), and cross-host `mysqldump` `DEFINER` view portability in `INFOMAN1/week17`.
