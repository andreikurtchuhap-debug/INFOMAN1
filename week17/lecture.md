# INFOMAN1 Week 17 (F5) — Lecture Analysis: Reproducible Database Release

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Shared Application Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week17`  
**MySQL / mysqldump Version:** `8.0.46` (`InnoDB`)

---

## 1. Release Architecture & Schema Ownership
- **Single Schema Agreement (`INFOMAN1` + `WEBDEV2`):** [`release/schema.sql`](release/schema.sql) matches the exact 11-table relational model verified by `spring.jpa.hibernate.ddl-auto=validate` inside `WEBDEV2` `week17` (`application-release.properties`), eliminating dev/release schema drift.
- **Maintainer vs. Runtime Boundary:** Maintainers initialize objects and privileges (`release/schema.sql`, `seed.sql`, `views.sql`, sanitized `access_control.sql`), whereas the packaged application connects strictly as `vetclinic_app@localhost` (`SELECT, INSERT, UPDATE, DELETE` only) without `CREATE`, `ALTER`, `DROP`, or backup admin privileges.

---

## 2. Backup Consistency & Empty-Target Restore Strategy
- **Logical Snapshot Consistency (`--single-transaction`):** Because all Vet Clinic tables use `InnoDB`, running `mysqldump --single-transaction --no-tablespaces` starts an `REPEATABLE READ` snapshot so multi-table exports (`veterinarians` `available_slots = 4`, `pet` `visit_count = 1`, `appointments` count `4`) remain transactionally consistent without global write locks — provided no concurrent `CREATE/ALTER/DROP` DDL runs during export (`schema changes frozen during release`).
- **Source & Target Separation:** The dump deliberately omits `CREATE DATABASE` / `USE vetclinic_f5_source`, allowing restoration strictly into a newly created empty target database (`vetclinic_restore_check`) without overwriting source records.
- **What Dumps Exclude:** Standard application-database dumps export schema, rows, triggers, and views — **never** MySQL server user accounts or `GRANT` privileges. Grants for `vetclinic_app` and `vetclinic_report` on `vetclinic_restore_check` must be re-applied cleanly from the sanitized [`release/access_control.sql`](release/access_control.sql) template.

---

## 3. Schema & Account Portability Decisions
- **View `DEFINER` Portability:** `mysqldump` automatically prefixes exported view definitions with `DEFINER=\`source_admin\`@\`localhost\``. Restoring onto another host or maintainer account where that exact user does not exist causes privilege/definer errors unless handled cleanly. Removing the hardcoded `DEFINER` clause during sanitized export review allows the authorized target maintainer importing [`backup_sample.sql`](backup_sample.sql) to become the view definer without embedding source admin credentials.
- **Secrets Policy:** Connection strings, runtime passwords, and bootstrap user passwords pass purely through environment variables (`DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `APP_SEED_ENABLED`, `APP_SEED_MANAGER_PASSWORD`, `APP_SEED_READER_PASSWORD`) and never enter Git or `backup_sample.sql`.

---

## 4. UAT Finding & Scope Separation
During live UAT against restored `vetclinic_restore_check` ([`uat.md`](uat.md)), verifying post-restore atomic booking (`POST /api/appointments/book`) confirmed `Dr. Elena Ramos`'s slots dropped from `4` (preserved from the source snapshot!) to `3`, and retrying the same `(petId=1, 2026-12-25)` date rolled back via `409 Conflict` (`uk_pet_appointment_date`) while keeping `available_slots = 3`. One minor operational finding during setup: local user provisioning (`APP_SEED_ENABLED=true`) must run once at initial bootstrap and then switch to `APP_SEED_ENABLED=false` for steady-state release restarts so hardcoded dev seeds stay disabled.
