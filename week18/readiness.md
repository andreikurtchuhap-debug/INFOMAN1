# Ongoing Assessment 6 — Release-Readiness Audit (`INFOMAN1/week18`)

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Course:** INFOMAN1 (Week 18 Administrative Audit)  
**INFOMAN1 Target Path:** `https://github.com/andreikurtchuhap-debug/INFOMAN1/tree/main/week18`  
**Shared Application Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/finals`

---

## 1. Lecture Readiness Audit

### A. Final Requirement-to-Document & Video Chapter Map
| Final Scope Requirement | INFOMAN1 Artifact | WEBDEV2 `finals` Counterpart | Walkthrough Chapter |
|---|---|---|---|
| Domain Requirements, ERD & 3NF Design | [`lecture.md`](lecture.md) §1, [`release/schema.sql`](release/schema.sql) | `Appointment`, `Pet`, `Owner`, `Veterinarian` JPA models | Chapters 1 & 2 |
| Deterministic Fictional Seed Data | [`release/seed.sql`](release/seed.sql) | `PetDataSeeder.java` (`app.seed.enabled` flag) | Chapter 1 |
| Two-Resource CRUD + Negative Constraint Checks | [`test_matrix.md`](test_matrix.md), [`evidence/week16_integration.txt`](evidence/week16_integration.txt) | `AppointmentController`, `OwnerController`, `app.js` | Chapter 3 |
| Joined Live Reporting Views & Aggregate Check | [`release/views.sql`](release/views.sql), [`lecture.md`](lecture.md) §2 | `v_appointment_summary` + `AppointmentResponseDTO` | Chapter 4 |
| Atomic Workflow, Rollback, Concurrency & Savepoint | [`../week14/transactions.sql`](../week14/transactions.sql), [`lecture.md`](lecture.md) §3 | `AppointmentService.bookAppointmentAtomic()` + `MySqlTransactionIntegrationTests` | Chapter 5 |
| Least Privilege (`vetclinic_app`, `vetclinic_report`, `REVOKE`) | [`release/access_control.sql`](release/access_control.sql), [`evidence/week15_privileges.txt`](evidence/week15_privileges.txt) | `SecurityConfig.java`, `application-release.properties` | Chapter 6 |
| Setup, Sanitized Backup & Empty-Target Restore | [`setup.md`](setup.md), [`release/backup_sample.sql`](release/backup_sample.sql), [`evidence/week17_restore.txt`](evidence/week17_restore.txt) | `docs/week17/setup.md`, `docs/week17/uat.md` | Chapters 7 & 8 |

### B. Individual Ownership & Honest Known-Limitations Declaration
- **Individual Ownership:** `100%` sole author — Andrei Kurt Chu Hap (`3102379`).
- **Honest Known Limitations:**
  - Local setup configures `COOKIE_SECURE=false` over `http://localhost:8080`; HTTPS deployments require `COOKIE_SECURE=true`.
  - Combined narrated unlisted YouTube walkthrough recording (`PENDING_USER_UPLOAD` in [`submission.md`](submission.md)) requires student screen capture and YouTube upload.

---

## 2. Laboratory Readiness Audit

| Audit Criterion | Status | Observed Evidence |
|---|---|---|
| Repository paths, source locations & required files present | VERIFIED | `INFOMAN1` `main/week18/` (`submission.md`, `lecture.md`, `setup.md`, `test_matrix.md`, `readiness.md`, `release/*`, `evidence/*`) + `WEBDEV2` `finals` (`046b3e1`) |
| No committed secrets, root runtime access, or real data | VERIFIED | [`release/access_control.sql`](release/access_control.sql) & [`release/application.properties.example`](release/application.properties.example) use placeholders; evidence files redacted |
| Final SQL bundle & test verification passing | VERIFIED | [`evidence/week18_final_check.txt`](evidence/week18_final_check.txt) (`8.0.46`) + `27/27` `WEBDEV2/finals` tests |
| Unlisted video playback (signed out), audio & readability | PENDING USER | Student must record [`walkthrough_script.md`](walkthrough_script.md), upload as Unlisted on YouTube, verify in incognito/signed-out window, and paste URL into [`submission.md`](submission.md) before Moodle submission |
