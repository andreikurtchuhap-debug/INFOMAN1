# INFOMAN1 Week 14 (F2) — Lecture Analysis: CRUD & Reliable Transactions

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Shared Application Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week14`  
**MySQL Server Version:** `8.0.46` (InnoDB)

---

## 1. Business Invariant & Transaction Boundary
**Workflow:** Atomic Clinic Appointment Booking (`POST /api/appointments/book` in `WEBDEV2` `AppointmentService.bookAppointmentAtomic()` and SQL [`transactions.sql`](transactions.sql)).

- **Core Business Invariant:**
  1. `veterinarians.available_slots >= 0` (never drops negative under concurrent bookings).
  2. Every veterinarian slot decrement (`available_slots - 1`) and pet visit increment (`pet.visit_count + 1`) corresponds to one committed `appointments` row; a failed appointment insert must leave both parent counters unchanged.
  3. One pet cannot hold two appointments on the same `appointment_date` (`uq_pet_appointment_date`).
- **Exact Boundary:**
  - **Start:** `@Transactional` opens a single database transaction when the Spring proxy invokes `bookAppointmentAtomic()`.
  - **Mutations:** Lock `veterinarians` row (`SELECT ... FOR UPDATE`), decrement `available_slots` (verifying `> 0`), increment `pet.visit_count`, and insert into `appointments`.
  - **Success (`COMMIT`):** All three writes become durable together when the method returns normally.
  - **Failure (`ROLLBACK`):** Any runtime/data exception (e.g., `uq_pet_appointment_date` `ERROR 1062`) rolls back the entire transaction so zero partial changes remain.

---

## 2. ACID Properties in This Implementation
- **Atomicity:** InnoDB + Spring `@Transactional` ensure `veterinarians`, `pet`, and `appointments` commit as one unit (`Scenario A`: slots `5 → 4`, visits `0 → 1`, appointment `4` created) or revert completely on duplicate conflict (`Scenario B`: after intermediate `slots = 3, visits = 2`, `ROLLBACK` restores `slots = 4, visits = 1`).
- **Consistency:** Both database constraints (`chk_vet_available_slots`, `uq_pet_appointment_date`, foreign keys) and service checks guarantee every committed state obeys domain rules.
- **Isolation:** `LockModeType.PESSIMISTIC_WRITE` (`SELECT ... FOR UPDATE` on `veterinarians.id`) serializes concurrent booking attempts for the same vet so two requests cannot both observe `available_slots = 1` and oversell.
- **Durability:** Once committed, separate database connections immediately observe the persisted state (`evidence/week14_verification.txt` separate-connection check confirms `available_slots = 4`, `visit_count = 1`, `4` rows in `v_appointment_summary`), surviving application restarts.

---

## 3. Full `ROLLBACK` vs. `ROLLBACK TO SAVEPOINT`
Verified directly in [`transactions.sql`](transactions.sql) Scenario C (`evidence/week14_verification.txt`):
1. Inside an open transaction starting at `(slots = 4, visits = 1)`:
   - Write 1 decrements `veterinarians.available_slots` (`4 → 3`).
   - `SAVEPOINT after_slot_hold;` marks a mid-transaction recovery point.
   - Write 2 increments `pet.visit_count` (`1 → 2`).
2. Executing `ROLLBACK TO SAVEPOINT after_slot_hold;` undoes **only Write 2** (`visits` returns to `1`), while **Write 1 (`slots = 3`) remains active inside the open transaction** — it does **not** commit or terminate the transaction.
3. Executing a final `ROLLBACK;` ends the transaction and reverts **all remaining work including Write 1** back to `(slots = 4, visits = 1)`.

---

## 4. Concurrency Control, Proxy Traps & Safe CRUD Policy
- **Concurrency Race Prevented:** Without row locking, two clerks reading `SELECT available_slots FROM veterinarians WHERE id = 1` under autocommit or plain `READ COMMITTED` could both see `1` remaining slot and both decrement. Using `VeterinarianRepository.findByIdForUpdate()` (`SELECT ... FOR UPDATE`) holds an exclusive row lock only for the brief duration of `bookAppointmentAtomic()`, never across user think-time.
- **Spring `@Transactional` Proxy Pitfalls Avoided:**
  - `bookAppointmentAtomic()` is `public` on `AppointmentService` and invoked directly from `AppointmentController` through the Spring AOP proxy (avoiding self-invocation bypass).
  - Unchecked `DataIntegrityViolationException` / `ResourceNotFoundException` propagate cleanly out of the service method to `GlobalExceptionHandler` (`409` / `404`), never caught and swallowed inside the transaction.
- **Safe Two-Resource CRUD & Delete Policy (`WEBDEV2` `week14`):**
  - Both `Appointments` and `Owners` enforce parameter binding via JPA/JPQL (`@Param`) and lookup-by-PK (`findById`) before updates/deletes.
  - `OwnerService.delete(id)` checks `petRepository.existsByOwnerId(id)` and raises `409 Conflict` rather than cascade-deleting historical pet records or disabling FK checks.
