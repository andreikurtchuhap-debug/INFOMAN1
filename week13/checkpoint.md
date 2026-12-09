# INFOMAN1 Week 13 (F1) — Checkpoint Verification

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Shared Application Repo & Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week13` (Spring Boot application at repository root)  
**INFOMAN1 Folder:** `https://github.com/andreikurtchuhap-debug/INFOMAN1/tree/main/week13`  
**MySQL Server Version:** `8.0.46` (`InnoDB`, verified via `SELECT VERSION()`)

---

## 1. Execution Order & Configuration
Run in parent-before-child sequence on a newly created database (no destructive `DROP DATABASE` statements inside tracked scripts):
1. `CREATE DATABASE vetclinic_finals CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;`
2. [`schema.sql`](schema.sql) — creates `owners`, `pet`, `veterinarians`, `appointments`, `user_profiles`, `app_users`
3. [`seed.sql`](seed.sql) — inserts 3 owners, 3 pets, 3 veterinarians, and 3 appointments
4. [`views.sql`](views.sql) — creates `v_appointment_summary` and `v_vet_workload`

- **Required Application Environment Variables:** `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` (no secrets committed in Git).

---

## 2. Requirement-to-Evidence Verification Matrix
All checks below executed against disposable test DB `vetclinic_f1_verify` on MySQL `8.0.46` ([`evidence/week13_verification.txt`](evidence/week13_verification.txt)):

| Requirement | Database / App Artifact | Verification Check | Actual Outcome |
|---|---|---|---|
| `REQ-01` Paginated Read | `appointments` + `AppointmentController` | Seeded rows + `WEBDEV2` MockMvc/live GET | PASS (`3` seeded rows + `Page` JSON) |
| `REQ-02` Joined Detail | `appointments` JOIN `pet`/`owners`/`vets` | `SELECT * FROM v_appointment_summary` | PASS (all 3 joined rows returned) |
| `REQ-03` Unique Owner Email | `owners.uq_owners_email` | Duplicate insert `'maria.santos@example.com'` | REJECTED: `ERROR 1062 (23000): Duplicate entry ...` |
| `REQ-04` Valid FK Links | `appointments.fk_appointments_pet` | Insert appointment with nonexistent `pet_id = 9999` | REJECTED: `ERROR 1452 (23000): Cannot add or update a child row...` |
| `REQ-05` Domain Check Rules | `veterinarians.chk_vet_available_slots` | Insert veterinarian with `available_slots = -2` | REJECTED: `ERROR 3819 (HY000): Check constraint 'chk_vet_available_slots' is violated.` |
| `REQ-06` Live Join Views | `v_appointment_summary`, `v_vet_workload` | `UPDATE appointments SET status='CONFIRMED' WHERE id=1` | PASS (view reflected change immediately without recreate) |

---

## 3. Known Issues & Change Log
- **Change Log (`F1`):** Extracted explicit parent-before-child `schema.sql`, deterministic `seed.sql`, and two reporting views (`v_appointment_summary`, `v_vet_workload`), and proved InnoDB constraint rejection for `UNIQUE`, `FK`, and `CHECK`.
- **Known Scope Limits:** Week 13 covers read-focused foundation and schema verification; browser two-resource mutations (`Owners` + `Appointments`), atomic slot locking (`FOR UPDATE`), and security role enforcement arrive in **Weeks 14–15 (`F2`–`F3`)**.
