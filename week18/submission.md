# INFOMAN1 Week 18 — Final Examination Submission Index

**Student:** Andrei Kurt Chu Hap (`3102379`, BSIT-II)  
**INFOMAN1 Repository & Final Folder:** `https://github.com/andreikurtchuhap-debug/INFOMAN1/tree/main/week18`  
**Shared Final Application Repo & Frozen Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/finals` (commit `046b3e1fa167d7fb808d07f0ccef5762a5a1d55e`)  
**Release Database Schema Target:** MySQL `8.0.46` (`InnoDB`, 11 schema tables matching `ddl-auto=validate`)

---

## 1. Contributor Declaration
- **Sole Contributor:** **Andrei Kurt Chu Hap** (`andreikurt.chuhap@lorma.edu`) authored all relational schemas, SQL seed/view/transaction/privilege scripts, backup/restore rehearsals, verification logs, documentation, and the shared Spring Boot + Vanilla JS Vet Clinic application.

---

## 2. Final Examination Package Index
- **Final Defense & Database Analysis:** [`lecture.md`](lecture.md)
- **Clean Installation, Run & Safe Restore Guide:** [`setup.md`](setup.md)
- **Final Verification Matrix & Evidence Folder:** [`test_matrix.md`](test_matrix.md) | [`evidence/`](evidence/)
- **Release SQL Bundle:** [`release/schema.sql`](release/schema.sql), [`release/seed.sql`](release/seed.sql), [`release/views.sql`](release/views.sql), [`release/access_control.sql`](release/access_control.sql), [`release/application.properties.example`](release/application.properties.example), [`release/backup_sample.sql`](release/backup_sample.sql), [`release/execution_order.txt`](release/execution_order.txt)
- **Ongoing Assessment 6 — Release-Readiness Audit:** [`readiness.md`](readiness.md)
- **Walkthrough Recording Guide (Combined Dual-Course Script):** [`walkthrough_script.md`](walkthrough_script.md)

---

## 3. Unlisted YouTube Walkthrough & Chapter Index
- **Combined Walkthrough Status:** `PENDING_USER_UPLOAD` — record using [`walkthrough_script.md`](walkthrough_script.md) (shared with `WEBDEV2` `finals` walkthrough, keeping database and full-stack chapters clearly indexed), upload as **Unlisted**, test signed-out playback, and paste the `https://youtu.be/...` link + real `[MM:SS]` timestamps before submitting on Moodle.
  - `00:00` — **Ch. 1:** Identity & Final Release Overview (`INFOMAN1/week18` + `WEBDEV2/finals`)
  - `[MM:SS]` — **Ch. 2:** Relational Data Design (ERD, 3NF dependencies, `CHECK`/`UNIQUE`/`FK`, delete guard)
  - `[MM:SS]` — **Ch. 3:** Running Application (`Owners` + `Appointments` CRUD, reload persistence, negative inputs)
  - `[MM:SS]` — **Ch. 4:** Live Views & Reports (`v_appointment_summary`, `v_vet_workload`, base-row update, `COUNT(id)` vs `COUNT(*)`)
  - `[MM:SS]` — **Ch. 5:** Atomic Transactions, Rollback & Savepoint (`PESSIMISTIC_WRITE`, `409`/`ERROR 1062` rollback, `SAVEPOINT`)
  - `[MM:SS]` — **Ch. 6:** Least-Privilege Access Control (`vetclinic_app`, `vetclinic_report`, `ERROR 1142` denials, `REVOKE`/`GRANT`)
  - `[MM:SS]` — **Ch. 7:** Verification, Defects (`DEF-01`, `DEF-02`, Owner delete guard) & Backup/Restore (`vetclinic_restore_check`)
  - `[MM:SS]` — **Ch. 8:** Individual Defense & Known Limitations

---

## 4. Honest Known Limitations
1. Local HTTP configuration uses `COOKIE_SECURE=false`; production HTTPS deployment requires `COOKIE_SECURE=true`.
2. Unlisted YouTube screen recording (`PENDING_USER_UPLOAD`) must be captured and uploaded by the student.
