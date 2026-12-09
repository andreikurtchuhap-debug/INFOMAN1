# INFOMAN1 Week 17 (F5) — Backup & Restore Verification Report

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Date Executed:** `2026-12-09`  
**Source Database:** `vetclinic_f5_source` (synthetic seed + 1 pre-backup atomic booking)  
**Restore Target Database:** `vetclinic_restore_check` (fresh empty target DB)  
**Tools Verified:** MySQL Server `8.0.46`, `mysqldump Ver 8.0.46 for Win64 on x86_64`

---

## 1. Commands Executed (Credentials Omitted / Env-Scoped)
1. **Export:** `mysqldump -h 127.0.0.1 -P 3307 -u root --single-transaction --no-tablespaces vetclinic_f5_source` (stripped hardcoded `DEFINER` clause for host/account portability → saved sanitized copy [`backup_sample.sql`](backup_sample.sql)).
2. **Restore:** `CREATE DATABASE vetclinic_restore_check CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;` followed by importing `backup_sample.sql` into `vetclinic_restore_check`.
3. **Privilege Re-Provisioning:** Provisioned `'vetclinic_app'@'localhost'` (`SELECT, INSERT, UPDATE, DELETE` on `vetclinic_restore_check.*`) and `'vetclinic_report'@'localhost'` (`SELECT` on `v_appointment_summary`, `v_vet_workload`).

---

## 2. Row Counts, View & Constraint Verification ([`evidence/week17_restore_evidence.txt`](evidence/week17_restore_evidence.txt))

| Table / View | Source (`vetclinic_f5_source`) | Restored (`vetclinic_restore_check`) | Verification Status |
|---|---|---|---|
| `owners` | `3` | `3` | EXACT MATCH |
| `pet` | `3` | `3` | EXACT MATCH |
| `veterinarians` | `3` | `3` | EXACT MATCH (`chk_vet_available_slots` verified via `SHOW CREATE TABLE`) |
| `appointments` | `4` (3 seeded + 1 pre-backup tx) | `4` | EXACT MATCH |
| `v_appointment_summary` | `4` rows (`Dr. Elena Ramos` `slots = 4`) | `4` rows (`Dr. Elena Ramos` `slots = 4`) | LIVE VIEW INTACT |

---

## 3. Application Connection to Restored Target (`WEBDEV2` Packaged JAR)
Pointed `WEBDEV2` `target/tasktracker-0.0.1-SNAPSHOT.jar` (`--spring.profiles.active=release`, `spring.jpa.hibernate.ddl-auto=validate`, `APP_SEED_ENABLED=false`) at `jdbc:mysql://127.0.0.1:3307/vetclinic_restore_check` using restricted `vetclinic_app`:
- Booted cleanly with zero schema validation errors and `GET /api/health` returned `{"database":"UP","status":"UP"}` (`200 OK`).
- Post-restore mutations (`Tessa Uy` owner created, appointment `1` patched to `CONFIRMED`, atomic booking `5` committed with `Dr. Elena Ramos` slots `4 → 3`) succeeded and were immediately readable by `vetclinic_report@localhost` via `v_appointment_summary`.
