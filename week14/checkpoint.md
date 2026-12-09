# INFOMAN1 Week 14 (F2) — Checkpoint & CRUD/Transaction Evidence

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Shared Application Repo & Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week14`  
**INFOMAN1 Folder:** `https://github.com/andreikurtchuhap-debug/INFOMAN1/tree/main/week14`  
**Prerequisite F1 Scripts:** [`../week13/schema.sql`](../week13/schema.sql), [`../week13/seed.sql`](../week13/seed.sql), [`../week13/views.sql`](../week13/views.sql)

---

## 1. Shared Application Paths (`WEBDEV2` branch `week14`)
- **CRUD & Atomic Workflow Controllers/Services:**
  - `src/main/java/com/example/tasktracker/controller/AppointmentController.java` + `service/AppointmentService.java` (`bookAppointmentAtomic`)
  - `src/main/java/com/example/tasktracker/controller/OwnerController.java` + `service/OwnerService.java`
  - `src/main/java/com/example/tasktracker/repository/VeterinarianRepository.java` (`@Lock(LockModeType.PESSIMISTIC_WRITE)` `findByIdForUpdate`)
  - `src/main/resources/static/app.js` (vanilla JS stateful two-resource forms + atomic booking trigger + reload verification)

---

## 2. Two-Resource CRUD & Delete Policy Summary
| Resource | Operations Verified | Delete & Validation Policy |
|---|---|---|
| `Owners` | Create (`POST 201`), List/Detail (`GET 200`/`404`), Update (`PUT 200`), Delete (`DELETE 204`/`409`) | Duplicate email rejected (`409`); deleting an owner who still owns registered pets blocked with `409 Conflict` (`OwnerService.delete`). |
| `Appointments` | Create (`POST 201`), Paginated List/Filter/Detail (`GET`), `PUT`, `PATCH`, `DELETE 204`, Atomic Book (`POST /api/appointments/book`) | Bean Validation (`400`), missing FK (`404`), duplicate `(pet_id, appointment_date)` (`409`), `ROW_COUNT() = 1` / exception rollback. |

---

## 3. SQL & Application Transaction Evidence Summary
Executed [`transactions.sql`](transactions.sql) against disposable `vetclinic_f2_verify` on MySQL `8.0.46` ([`evidence/week14_verification.txt`](evidence/week14_verification.txt)):

| Scenario | Before State | Operation & Actual Result | After State |
|---|---|---|---|
| **A: Atomic Commit** | `vet.slots = 5`, `pet.visits = 0`, `3` appointments | `FOR UPDATE` + decrement vet (`ROW_COUNT = 1`) + increment pet (`ROW_COUNT = 1`) + insert `2026-12-20` + `COMMIT` | `slots = 4`, `visits = 1`, `4` appointments (confirmed in separate connection) |
| **B: Post-Write Failure Rollback** | `slots = 4`, `visits = 1` | Decremented to `slots = 3, visits = 2`, then duplicate insert threw `ERROR 1062 (23000): Duplicate entry '1-2026-12-20'`, then `ROLLBACK` | `slots = 4`, `visits = 1`, `4` appointments (zero partial change) |
| **C: Savepoint Partial vs. Full Rollback** | `slots = 4`, `visits = 1` | Write 1 (`slots = 3`) → `SAVEPOINT after_slot_hold` → Write 2 (`visits = 2`) → `ROLLBACK TO SAVEPOINT` → final `ROLLBACK` | After savepoint rollback: `(3, 1)`; after full `ROLLBACK`: `(4, 1)` |

*(Application-level `@Transactional` + `PESSIMISTIC_WRITE` commit/rollback verification also recorded in `WEBDEV2` `docs/week14/evidence/verification_log.txt` and `MySqlTransactionIntegrationTests`.)*
