# INFOMAN1 Week 18 — Final Clean Installation, Run & Restore Guide

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Matching Application Release:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/finals` (`target/tasktracker-0.0.1-SNAPSHOT.jar`)

---

## 1. Clean Database & Application Installation (Zero Secrets in Git)
1. **Requirements:** JDK `17+`, MySQL Server `8.0.46` (`InnoDB`), Maven Wrapper (`.\mvnw.cmd` / `./mvnw`).
2. **Create Empty Database (as DBA):**
   ```sql
   CREATE DATABASE vetclinic_finals CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
   ```
3. **Run [`release/execution_order.txt`](release/execution_order.txt):**
   ```powershell
   Get-Content release\schema.sql -Raw | mysql -u root -p -D vetclinic_finals
   Get-Content release\seed.sql -Raw   | mysql -u root -p -D vetclinic_finals
   Get-Content release\views.sql -Raw  | mysql -u root -p -D vetclinic_finals
   ```
4. **Provision Least-Privilege Accounts:** Copy [`release/access_control.sql`](release/access_control.sql) outside Git, replace `<LOCAL_APP_PASSWORD>` and `<LOCAL_REPORT_PASSWORD>`, and execute as DBA.
5. **Build Standalone JAR (from `WEBDEV2` `finals` checkout):**
   ```powershell
   .\mvnw.cmd clean verify
   ```
6. **Configure Environment Variables (see [`release/application.properties.example`](release/application.properties.example)) & Launch Release:**
   ```powershell
   $env:DB_URL = "jdbc:mysql://localhost:3306/vetclinic_finals?useSSL=false&allowPublicKeyRetrieval=true"
   $env:DB_USERNAME = "vetclinic_app"
   $env:DB_PASSWORD = "<LOCAL_APP_PASSWORD>"
   $env:COOKIE_SECURE = "false"
   ```
   - Initial one-time clinic user provisioning: run once with `APP_SEED_ENABLED=true`, `APP_SEED_MANAGER_PASSWORD`, and `APP_SEED_READER_PASSWORD`, then stop.
   - Standard release run (`ddl-auto=validate`, `app.seed.enabled=false`):
     ```powershell
     $env:APP_SEED_ENABLED = "false"
     java -jar target\tasktracker-0.0.1-SNAPSHOT.jar --spring.profiles.active=release
     ```
7. **Smoke Test:** `curl.exe http://localhost:8080/api/health` → `{"status":"UP","database":"UP"}` and browse `http://localhost:8080/index.html`.

---

## 2. Backup & Empty-Target Restore Steps (Week 17 Refined)
1. **Consistent Snapshot Export (freeze DDL during backup):**
   ```bash
   mysqldump -u <maintainer> -p --single-transaction --no-tablespaces vetclinic_finals > backup.sql
   ```
2. **Strip Hardcoded `DEFINER` Clauses (or use [`release/backup_sample.sql`](release/backup_sample.sql) reference pattern):** Ensures target maintainer import does not fail on missing source admin usernames.
3. **Create Empty Target & Restore:**
   ```sql
   CREATE DATABASE vetclinic_restore_check CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
   ```
   ```bash
   mysql -u <maintainer> -p -D vetclinic_restore_check < backup.sql
   ```
4. **Re-apply Grants & Point App to Target:** Grant `vetclinic_app@localhost` and `vetclinic_report@localhost` on `vetclinic_restore_check`, point `DB_URL` at `vetclinic_restore_check`, boot with `--spring.profiles.active=release`, and verify `v_appointment_summary` + `/api/health`.
