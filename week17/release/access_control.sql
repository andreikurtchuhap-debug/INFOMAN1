-- =====================================================================
-- INFOMAN1 Week 17 (F5): Sanitized Least-Privilege Release Accounts
-- Replace <LOCAL_APP_PASSWORD> and <LOCAL_REPORT_PASSWORD> locally.
-- Replace target database name (`vetclinic_finals` or `vetclinic_restore_check`)
-- when provisioning after fresh setup or restore rehearsal.
-- =====================================================================

CREATE USER IF NOT EXISTS 'vetclinic_app'@'localhost'
    IDENTIFIED BY '<LOCAL_APP_PASSWORD>';

GRANT SELECT, INSERT, UPDATE, DELETE
    ON vetclinic_finals.*
    TO 'vetclinic_app'@'localhost';

CREATE USER IF NOT EXISTS 'vetclinic_report'@'localhost'
    IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

GRANT SELECT
    ON vetclinic_finals.v_appointment_summary
    TO 'vetclinic_report'@'localhost';

GRANT SELECT
    ON vetclinic_finals.v_vet_workload
    TO 'vetclinic_report'@'localhost';

SHOW GRANTS FOR 'vetclinic_app'@'localhost';
SHOW GRANTS FOR 'vetclinic_report'@'localhost';
