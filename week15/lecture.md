# INFOMAN1 Week 15 (F3) — Lecture Analysis: Database Accounts & Least Privilege

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Shared Application Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week15`  
**MySQL Server Version:** `8.0.46` (`localhost`, port `3307`)

---

## 1. End Users vs. Database Identities
An application end user (`clinic_manager`, `clinic_reader` authenticated via `app_users` BCrypt hashes in `WEBDEV2`) is **not** a MySQL account:
- **Application authorization** (`SecurityFilterChain` + `@PreAuthorize("hasRole('MANAGER')")` in Spring Boot) decides which authenticated HTTP caller may read or mutate domain resources.
- **Database authorization** (MySQL `GRANT` privileges per `'username'@'host'`) restricts what SQL statements the backend JDBC pool or an analyst client may execute inside MySQL itself.
- Disabling a UI delete button provides neither backend authorization nor database safety; both layers enforce independent boundaries.

---

## 2. Permission Matrix & Least-Privilege Rationale

| Object | Maintainer (`root`@localhost) | Runtime (`vetclinic_app`@localhost) | Reporting (`vetclinic_report`@localhost) |
|---|---|---|---|
| `owners`, `pet`, `veterinarians`, `appointments`, `app_users`, `user_profiles` | Full DBA (`CREATE`, `ALTER`, `DROP`, `GRANT`, DML) | `SELECT, INSERT, UPDATE, DELETE` only | **None** (`ERROR 1142` on `SELECT`/`UPDATE`) |
| `v_appointment_summary`, `v_vet_workload` (Views) | `CREATE VIEW`, `DROP`, `SELECT` | `SELECT` (inherited via `db.*`) | **`SELECT` only** |
| Global / Other Databases | Administrative | `USAGE` only (`*.*`) | `USAGE` only (`*.*`) |

- **Host Restriction (`'...'@'localhost'`):** Restricting both accounts to `@'localhost'` instead of `@'%'` prevents remote password-guessing or credential reuse from off-host network interfaces (`SELECT USER(), CURRENT_USER()` confirms exact match `'vetclinic_app'@'localhost'`).
- **Schema Maintainer Separation:** DDL (`CREATE`, `ALTER`, `DROP`) belongs strictly to the maintainer during setup/migrations (`../week13/schema.sql`), never to the Spring Boot runtime pool (`vetclinic_app` receives zero DDL rights).

---

## 3. View Security Context (`SQL SECURITY DEFINER`) & `GRANT` / `REVOKE` Behavior
Inspecting `SHOW CREATE VIEW v_appointment_summary\G` ([`evidence/week15_verification.txt`](evidence/week15_verification.txt)) shows:
```sql
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_appointment_summary` AS ...
```
- Because `SQL SECURITY DEFINER` evaluates underlying base-table access under the definer's context while checking the caller's permission against the view itself, `vetclinic_report@localhost` can query approved columns via `v_appointment_summary` even though direct queries against `owners` or `appointments` fail with `ERROR 1142 (42000): SELECT command denied` and `UPDATE command denied`. Switching to `SQL SECURITY INVOKER` would block `vetclinic_report` unless underlying base-table `SELECT` grants were also added.
- **Effective `REVOKE`:** Executing `REVOKE SELECT ON vetclinic_f3_verify.v_appointment_summary FROM 'vetclinic_report'@'localhost';` immediately removed view access (verified by opening a fresh client connection, inspecting `SHOW GRANTS`, and observing `ERROR 1142 (42000): SELECT command denied to user 'vetclinic_report'@'localhost' for table 'v_appointment_summary'`). Because `vetclinic_report` held no wildcard (`db.*`) grant, revoking the view grant did not leave residual read access.

---

## 4. Privilege & Configuration Diagnosis
- **Symptom:** Running Spring Boot with `spring.jpa.hibernate.ddl-auto=update` while connecting as restricted `vetclinic_app@localhost` fails schema synchronization if Hibernate attempts `ALTER TABLE` / `CREATE TABLE` (`ERROR 1142 (42000): CREATE/ALTER command denied to user 'vetclinic_app'@'localhost'`).
- **Root Cause:** Granting `ALL PRIVILEGES` or `root` credentials just to satisfy auto-DDL violates least privilege and exposes schema destruction to the application tier.
- **Resolution:** Schema installation and DDL changes are owned cleanly by maintainer-executed [`../week13/schema.sql`](../week13/schema.sql), while runtime execution uses `--spring.profiles.active=release` with `spring.jpa.hibernate.ddl-auto=validate` (`WEBDEV2` `application-release.properties`), externalizing `DB_URL`, `DB_USERNAME`, and `DB_PASSWORD` via environment variables with zero passwords committed to Git or frontend bundles.
