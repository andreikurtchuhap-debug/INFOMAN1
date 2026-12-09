# INFOMAN1 Week 17 (F5) — Release Handoff Checkpoint & Week 18 Outline

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Matching Application Repo & Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week17` (`target/tasktracker-0.0.1-SNAPSHOT.jar`)  
**INFOMAN1 Folder:** `https://github.com/andreikurtchuhap-debug/INFOMAN1/tree/main/week17`  
**Schema Agreement Status:** `100%` matched (same 11 tables validated via `ddl-auto=validate` on MySQL `8.0.46`)

---

## 1. Release Readiness & Requirement Matrix
- **Bundle Location:** [`release/schema.sql`](release/schema.sql), [`release/seed.sql`](release/seed.sql), [`release/views.sql`](release/views.sql), [`release/access_control.sql`](release/access_control.sql), [`release/execution_order.txt`](release/execution_order.txt)
- **Setup & Operations Guide:** [`setup.md`](setup.md)
- **Backup & Restore Verification:** [`restore_report.md`](restore_report.md), [`backup_sample.sql`](backup_sample.sql), [`evidence/week17_restore_evidence.txt`](evidence/week17_restore_evidence.txt)
- **Release UAT (`5/5` Passing):** [`uat.md`](uat.md)

| Requirement | Verified Artifact | Status |
|---|---|---|
| Clean reproducible schema + seed + view bundle | `release/*` executed cleanly on empty DBs | PASS |
| Consistent `mysqldump` backup & separate empty restore | `vetclinic_f5_source` → `vetclinic_restore_check` | PASS |
| Least-privilege runtime (`vetclinic_app`) & report (`vetclinic_report`) | `SHOW GRANTS` + live UAT (`403` / `SELECT` view verified) | PASS |
| Two-resource CRUD, delete guard (`409`), atomic commit/rollback (`409`) | `WEBDEV2` packaged JAR against `vetclinic_restore_check` | PASS |

---

## 2. Draft Week 18 Combined Walkthrough Outline (`INFOMAN1` Chapters)
1. **Schema, ERD & 3NF Integrity:** Walk through `release/schema.sql` (`owners`, `pet`, `veterinarians`, `appointments`) and PK/FK/`UNIQUE`/`CHECK` constraints.
2. **Views & Transactions:** Query `v_appointment_summary`, run `transactions.sql` showing `COMMIT`, `ERROR 1062` `ROLLBACK`, and `SAVEPOINT after_slot_hold`.
3. **Least Privilege & Revoke/Restore:** Compare `vetclinic_app@localhost`, `vetclinic_report@localhost`, and `REVOKE SELECT` denial.
4. **Backup & Restore Rehearsal:** Demonstrate `mysqldump --single-transaction` export, empty DB import, re-granting privileges, and starting `WEBDEV2` against the restored database.
