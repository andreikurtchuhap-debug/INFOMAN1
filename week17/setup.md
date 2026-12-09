# INFOMAN1 Week 17 (F5) — Maintainer & User Setup Guide

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Matching Application Release:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week17` (`target/tasktracker-0.0.1-SNAPSHOT.jar`)

---

## 1. Maintainer Setup (Fresh Clean Database)
1. **Verify Tools:** JDK `17+`, MySQL Server `8.0.46` (InnoDB enabled).
2. **Create Empty Target Database:**
   ```sql
   CREATE DATABASE vetclinic_finals CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
   ```
3. **Install Schema, Seed & Views in Order (see [`release/execution_order.txt`](release/execution_order.txt)):**
   ```powershell
   Get-Content release\schema.sql -Raw | mysql -u root -p -D vetclinic_finals
   Get-Content release\seed.sql -Raw   | mysql -u root -p -D vetclinic_finals
   Get-Content release\views.sql -Raw  | mysql -u root -p -D vetclinic_finals
   ```
4. **Provision Least-Privilege Accounts:** Copy [`release/access_control.sql`](release/access_control.sql) outside Git, replace `<LOCAL_APP_PASSWORD>` and `<LOCAL_REPORT_PASSWORD>` with strong passwords, and execute as DBA.

---

## 2. Configure & Start Packaged `WEBDEV2` Application
Export runtime environment variables locally (never commit passwords):
```powershell
$env:DB_URL = "jdbc:mysql://localhost:3306/vetclinic_finals?useSSL=false&allowPublicKeyRetrieval=true"
$env:DB_USERNAME = "vetclinic_app"
$env:DB_PASSWORD = "<LOCAL_APP_PASSWORD>"
$env:COOKIE_SECURE = "false"   # Set true when behind HTTPS
```
- **Initial One-Time Account Bootstrap:** Set `$env:APP_SEED_ENABLED = "true"`, `$env:APP_SEED_MANAGER_PASSWORD`, `$env:APP_SEED_READER_PASSWORD`, run `java -jar target\tasktracker-0.0.1-SNAPSHOT.jar --spring.profiles.active=release` until `/api/health` returns `200`, then stop.
- **Normal Release Startup (`ddl-auto=validate`, no auto-seeding):**
  ```powershell
  $env:APP_SEED_ENABLED = "false"
  java -jar target\tasktracker-0.0.1-SNAPSHOT.jar --spring.profiles.active=release
  ```
- **Smoke Check:** `curl.exe http://localhost:8080/api/health` → `{"status":"UP","database":"UP"}`.

---

## 3. Backup & Safe New-Target Restore Procedure
*(Maintainer uses dedicated backup/restore credentials via interactive `-p` prompt; freeze schema DDL during backup.)*
1. **Backup Source DB (no `CREATE DATABASE` / `USE` statements):**
   ```bash
   mysqldump -u <maintainer> -p --single-transaction --no-tablespaces vetclinic_finals > backup.sql
   ```
2. **Sanitize View `DEFINER` Portability (if moving hosts/accounts):** Strip `DEFINER=\`...\`@\`...\`` clauses before importing.
3. **Create Empty Target DB & Restore:**
   ```sql
   CREATE DATABASE vetclinic_restore_check CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
   ```
   ```bash
   mysql -u <maintainer> -p -D vetclinic_restore_check < backup.sql
   ```
4. **Re-apply Grants:** Apply [`release/access_control.sql`](release/access_control.sql) scoped to `vetclinic_restore_check`, update `DB_URL` to target `vetclinic_restore_check`, and re-test `/api/health` + CRUD.

---

## 4. End-User Workflows & Limitations
- Open `http://localhost:8080/index.html`, sign in with provisioned clinic account (`clinic_reader` for view/filter/detail only; `clinic_manager` for Owner & Appointment CRUD and atomic booking).
- **Limitations:** Deleting an owner with existing pets is intentionally blocked (`409`); duplicate `(petId, appointmentDate)` bookings roll back (`409`).
