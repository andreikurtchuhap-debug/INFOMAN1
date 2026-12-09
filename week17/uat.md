# INFOMAN1 Week 17 (F5) — Release User Acceptance Testing (UAT)

**Tester:** Andrei Kurt Chu Hap (`3102379`)  
**Date:** `2026-12-09`  
**Target Release:** `WEBDEV2` (`week17` packaged `tasktracker-0.0.1-SNAPSHOT.jar`) connected to restored DB `vetclinic_restore_check` as least-privilege `vetclinic_app@localhost` (`ddl-auto=validate`, `app.seed.enabled=false`).  
**Evidence Log:** [`evidence/week17_restore_evidence.txt`](evidence/week17_restore_evidence.txt)

| Case | Scenario | Expected Outcome | Observed Outcome | Status |
|---|---|---|---|---|
| `UAT-1` | **Create & Read (Owners + Health)** | `GET /api/health` → `200 UP`; `clinic_manager` `POST /api/owners` (`Tessa Uy`) → `201` | `GET /api/health` returned `200 UP`; `POST /api/owners` returned `201` (`id=4`) | PASS |
| `UAT-2` | **Update (Appointment PATCH)** | `PATCH /api/appointments/1` `{"status":"CONFIRMED"}` → `200 OK` | Returned `200 OK` with `"status":"CONFIRMED"` persisted in DB | PASS |
| `UAT-3` | **Deliberate Delete Policy** | `DELETE /api/owners/1` (`Maria Santos`, owns `Buddy`) → `409 Conflict` | Returned `409` (`Cannot delete owner ID 1 because they still have registered pets`) | PASS |
| `UAT-4` | **Atomic Workflow & Rollback** | First `POST /api/appointments/book` (`2026-12-25`) → `201`; duplicate → `409` rollback | Booking #5 returned `201`; duplicate returned `409` (`uk_pet_appointment_date`); `Dr. Elena Ramos` slots stayed `3` | PASS |
| `UAT-5` | **Least-Privilege RBAC & Report View** | `clinic_reader` `POST /api/owners` → `403`; `vetclinic_report` `SELECT v_appointment_summary` sees updated data | `clinic_reader` blocked `403`; `vetclinic_report` read all `5` appointments with `slots = 3` and status `CONFIRMED` | PASS |

---

## Fixes & Remaining Limitations
- **Fixes Applied During Handoff:** Stripped `DEFINER` metadata from [`backup_sample.sql`](backup_sample.sql) so cross-account restores succeed without root definer dependency, and ensured `app.seed.enabled=false` is default in `--spring.profiles.active=release`.
- **Remaining Limitations:** Local HTTP setup runs `COOKIE_SECURE=false` (TLS environments must export `COOKIE_SECURE=true`); full narrated screen recording & YouTube upload remain scoped for **Week 18**.
