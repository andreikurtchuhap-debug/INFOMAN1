# INFOMAN1 Week 15 (F3) — Checkpoint & Privilege Verification

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Shared Application Repo & Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week15`  
**INFOMAN1 Folder:** `https://github.com/andreikurtchuhap-debug/INFOMAN1/tree/main/week15`  
**Prior SQL Dependencies:** [`../week13/schema.sql`](../week13/schema.sql), [`../week13/seed.sql`](../week13/seed.sql), [`../week13/views.sql`](../week13/views.sql)

---

## 1. Runtime Configuration & Ownership
- **Environment Variable Names (Secrets Excluded From Git):** `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `APP_SEED_MANAGER_PASSWORD`, `APP_SEED_READER_PASSWORD`, `COOKIE_SECURE`
- **Provisioning Template:** [`access_control.sql`](access_control.sql) uses `<LOCAL_APP_PASSWORD>` and `<LOCAL_REPORT_PASSWORD>` placeholders with `CREATE USER IF NOT EXISTS` so existing accounts are never overwritten.
- **Schema Ownership:** Maintainer executes `schema.sql`, `seed.sql`, `views.sql`, and `access_control.sql`; runtime application connects as `vetclinic_app@localhost` (`SELECT, INSERT, UPDATE, DELETE` only) without `root`.

---

## 2. Verification Matrix (Allowed, Denied, Revoked, Restored)
Executed across separate sessions against disposable `vetclinic_f3_verify` on MySQL `8.0.46` using `MYSQL_PWD` in memory (`week15/evidence/week15_verification.txt` contains zero passwords):

| Session Identity | Action Tested | Expected | Actual Result |
|---|---|---|---|
| `vetclinic_app@localhost` | `SELECT USER(), CURRENT_USER(), DATABASE()` + `SHOW GRANTS` | Matches `'vetclinic_app'@'localhost'`, DML only | PASS (`SELECT, INSERT, UPDATE, DELETE` on `vetclinic_f3_verify.*`) |
| `vetclinic_app@localhost` | `INSERT` + `SELECT` + `UPDATE` + `DELETE` on `owners` | Full CRUD succeeds (`remaining_owners = 3`) | PASS (inserted row `4`, updated phone, deleted back to `3`) |
| `vetclinic_app@localhost` | `CREATE TABLE` & `ALTER TABLE owners` | Denied (`ERROR 1142`) | DENIED (`ERROR 1142 (42000): CREATE/ALTER command denied`) |
| `vetclinic_report@localhost` | `SELECT` on `v_appointment_summary` | Returns joined report (`3` rows) | PASS (`3` rows returned) |
| `vetclinic_report@localhost` | `SELECT` on `owners` & `UPDATE` on `appointments` | Both denied (`ERROR 1142`) | DENIED (`SELECT` denied on `owners`, `UPDATE` denied on `appointments`) |
| `vetclinic_report@localhost` (post-`REVOKE`) | Reconnect & `SELECT` on `v_appointment_summary` | View access denied (`ERROR 1142`) | DENIED (`ERROR 1142 (42000): SELECT command denied`) |
| `vetclinic_report@localhost` (post-restore) | Reconnect after `GRANT SELECT` restore | View query works again (`3` rows) | PASS (`3` rows returned) |
