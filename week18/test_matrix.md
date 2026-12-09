# INFOMAN1 Week 18 — Consolidated Final Verification & Test Matrix

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**INFOMAN1 Folder:** `main/week18` | **WEBDEV2 Branch:** `finals` (`27/27` Maven tests passing)  
**Environment:** JDK 17, MySQL `8.0.46`, `mysqldump Ver 8.0.46`

| Area | Verification Case | Observed Result | Evidence File |
|---|---|---|---|
| **F5 Schema Bundle (`week18/release/`)** | Fresh import of `schema.sql` → `seed.sql` → `views.sql` into `vetclinic_f6_final` | All tables & views created cleanly; `v_appointment_summary` (`3` rows) & `v_vet_workload` (`3` rows) verified | [`evidence/week18_final_check.txt`](evidence/week18_final_check.txt) |
| **F4 Integration Matrix (13 Cases)** | Valid CRUD, empty list, `400`/`ERROR 3819`, `409`/`ERROR 1062`, `404`/`ERROR 1452`, `Tessa Uy` 0-row `LEFT JOIN`, `EXPLAIN`, atomic commit & post-write rollback | All `13/13` cases passed on MySQL `8.0.46` + `WEBDEV2` `week16` (`26/26` automated + `8/8` UAT) | [`evidence/week16_integration.txt`](evidence/week16_integration.txt), [`../week16/test_matrix.md`](../week16/test_matrix.md) |
| **F3 Least-Privilege & `REVOKE`** | `vetclinic_app@localhost` CRUD + `CREATE`/`ALTER` denied; `vetclinic_report@localhost` view read + base `owners`/`appointments` denied + `REVOKE`/`GRANT` cycle | Zero passwords logged; every privilege allow & `ERROR 1142` denial verified | [`evidence/week15_privileges.txt`](evidence/week15_privileges.txt) |
| **F2 `COMMIT`, `ROLLBACK` & `SAVEPOINT`** | Multi-record vet/pet/appointment commit, duplicate `ERROR 1062` full `ROLLBACK`, `SAVEPOINT after_slot_hold` partial `(3,1)` vs full `(4,1)` rollback | Exact pre/post row states confirmed in separate MySQL connection | [`../week14/evidence/week14_verification.txt`](../week14/evidence/week14_verification.txt) |
| **F5 Backup, Restore & App Connection** | `mysqldump` snapshot from `vetclinic_f5_source` restored into empty `vetclinic_restore_check` + `WEBDEV2` packaged JAR `--spring.profiles.active=release` UAT | Counts matched (`3, 3, 3, 4`), `chk_vet_available_slots` intact, `5/5` live app/report UAT checks passed | [`evidence/week17_restore.txt`](evidence/week17_restore.txt) |
| **WEBDEV2 `finals` Full Suite** | `.\mvnw.cmd clean verify` against MySQL `vetclinic_finals_test` | **`Tests run: 27, Failures: 0, Errors: 0, Skipped: 0`** (`BUILD SUCCESS`) | `WEBDEV2/finals` `docs/week18/evidence/finals_verify_summary.txt` |
