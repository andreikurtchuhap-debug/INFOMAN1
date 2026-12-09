-- =====================================================================
-- INFOMAN1 Week 15 (F3): Sanitized Least-Privilege Provisioning Template
-- Database target placeholder: vetclinic_finals (replace if testing in another DB)
-- SECURITY RULE: Replace <LOCAL_APP_PASSWORD> and <LOCAL_REPORT_PASSWORD>
-- locally in an ignored script or admin prompt before running.
-- NEVER commit real passwords to Git. Existing accounts are preserved.
-- =====================================================================

-- 1. Application Runtime Identity (DML only on domain tables; NO DDL / DROP / GRANT)
CREATE USER IF NOT EXISTS 'vetclinic_app'@'localhost'
    IDENTIFIED BY '<LOCAL_APP_PASSWORD>';

GRANT SELECT, INSERT, UPDATE, DELETE
    ON vetclinic_finals.*
    TO 'vetclinic_app'@'localhost';

-- 2. Read-Only Reporting Identity (Approved Join Views ONLY; NO base-table access)
CREATE USER IF NOT EXISTS 'vetclinic_report'@'localhost'
    IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

GRANT SELECT
    ON vetclinic_finals.v_appointment_summary
    TO 'vetclinic_report'@'localhost';

GRANT SELECT
    ON vetclinic_finals.v_vet_workload
    TO 'vetclinic_report'@'localhost';

-- 3. Administrator Grant Verification
SHOW GRANTS FOR 'vetclinic_app'@'localhost';
SHOW GRANTS FOR 'vetclinic_report'@'localhost';

-- =====================================================================
-- Reproducible Privilege Lifecycle Verification Commands (Run per session)
-- =====================================================================
-- As vetclinic_app@localhost / vetclinic_report@localhost:
--   SELECT USER(), CURRENT_USER(), DATABASE();
--   SHOW GRANTS;
--
-- Administrator REVOKE & RESTORE test for reporting view:
--   REVOKE SELECT ON vetclinic_finals.v_appointment_summary FROM 'vetclinic_report'@'localhost';
--   (Reconnect as vetclinic_report@localhost -> verify SELECT denied with ERROR 1142)
--   GRANT SELECT ON vetclinic_finals.v_appointment_summary TO 'vetclinic_report'@'localhost';
--   (Reconnect as vetclinic_report@localhost -> verify SELECT restored)
