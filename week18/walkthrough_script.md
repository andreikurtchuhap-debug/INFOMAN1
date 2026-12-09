# INFOMAN1 Week 18 — Recorded Defense Walkthrough Script (Combined Dual-Course)

Use this checklist alongside `WEBDEV2` `docs/week18/walkthrough_script.md` so one clean **Unlisted** YouTube video satisfies both courses without exposing passwords or session cookies.

### Recording Checklist
1. **Identity & Release (`00:00`):** Introduce **Andrei Kurt Chu Hap** (`3102379`), show [`submission.md`](submission.md), `INFOMAN1/tree/main/week18`, and `WEBDEV2/tree/finals`.
2. **Data Design & Normalization:** Show [`release/schema.sql`](release/schema.sql) and `week13/lecture.md` ERD; explain `owners -> pet -> appointments <- veterinarians`, FKs, `CHECK` constraints, and why `OwnerService.delete()` blocks deleting owners who own pets (`409`).
3. **Running Application (`WEBDEV2/finals`):** Sign in to `http://localhost:8080/index.html` as `clinic_manager`; demonstrate Create/Read/Update/Delete across `Owners` and `Appointments`, reload browser & inspect MySQL rows, and trigger `400` invalid input + `409` delete guard.
4. **Report & Live Views:** Run `SHOW CREATE VIEW v_appointment_summary\G` and `SELECT * FROM v_appointment_summary;`, update a base appointment row, re-query to prove live reflection, and show `Tessa Uy` `COUNT(a.id) = 0` vs `COUNT(*) = 1`.
5. **Transactions & Savepoint:** Execute `POST /api/appointments/book`, show `Dr. Elena Ramos` `available_slots` decrement & `pet.visit_count` increment in MySQL, trigger duplicate conflict `409`/`ERROR 1062` proving rollback, then walk through [`../week14/transactions.sql`](../week14/transactions.sql) `SAVEPOINT after_slot_hold` partial vs. full `ROLLBACK`.
6. **Least Privilege & Revoke/Restore:** Open separate sessions as `vetclinic_app@localhost` (`SELECT USER(), CURRENT_USER()`, DML succeeds, `CREATE TABLE` denied `ERROR 1142`) and `vetclinic_report@localhost` (`SELECT v_appointment_summary` succeeds, `SELECT owners` denied `ERROR 1142`, admin `REVOKE`/`GRANT` cycle). Never show passwords!
7. **Verification, Defects & Restore Recovery:** Show `.\mvnw.cmd clean verify` (`27/27`), explain `OwnerService` `409` delete guard + `DEF-01`/`DEF-02`, walk through `mysqldump --single-transaction` backup → `vetclinic_restore_check` import → `GET /api/health` `UP` on restored DB.
8. **Individual Defense & Limitations:** State sole contribution, security/DTO tradeoffs, and honest HTTP cookie limitation (`COOKIE_SECURE=false`).

Upload as **Unlisted**, test playback in a **signed-out/incognito** browser, and update [`submission.md`](submission.md) timestamps before Moodle submission.
