-- =====================================================================
-- INFOMAN1 Week 16 (F4): Feature-Complete Verification, Reports & EXPLAIN
-- Prerequisites: Execute against a clean disposable test database
-- initialized from ../week13/schema.sql, seed.sql, and views.sql.
-- Never run failure experiments against live production data.
-- =====================================================================

-- 1. Hand-Verifiable LEFT JOIN Fixture & Zero-Row vs Multi-Row Aggregate Check
-- Add an owner with zero pets so LEFT JOIN preserves unmatched parent as 0 (not 1)
INSERT INTO owners (full_name, email, phone)
VALUES ('Tessa Uy', 'tessa.uy@example.com', '09175550199');

SELECT
    o.id AS owner_id,
    o.full_name,
    COUNT(DISTINCT p.id) AS registered_pets,
    COUNT(a.id) AS total_appointments,
    COUNT(*) AS joined_row_slots
FROM owners o
LEFT JOIN pet p ON p.owner_id = o.id
LEFT JOIN appointments a ON a.pet_id = p.id
GROUP BY o.id, o.full_name
ORDER BY o.id;

-- Filter child status inside ON clause so Tessa Uy (zero appointments) & Carlo Mendoza (CONFIRMED only) still appear
SELECT
    o.id AS owner_id,
    o.full_name,
    COUNT(a.id) AS scheduled_appointments
FROM owners o
LEFT JOIN pet p ON p.owner_id = o.id
LEFT JOIN appointments a
       ON a.pet_id = p.id
      AND a.status = 'SCHEDULED'
GROUP BY o.id, o.full_name
ORDER BY o.id;

-- 2. Verify Live Join View Output
SELECT appointment_id, pet_name, owner_name, vet_name, appointment_date, status, vet_available_slots
FROM v_appointment_summary
ORDER BY appointment_id;

-- 3. EXPLAIN Plan Inspection for Primary Reporting Join + Filter
EXPLAIN
SELECT a.id, a.appointment_date, a.status, p.name AS pet_name, o.full_name AS owner_name, v.full_name AS vet_name
FROM appointments a
INNER JOIN pet p ON a.pet_id = p.id
LEFT JOIN owners o ON p.owner_id = o.id
INNER JOIN veterinarians v ON a.vet_id = v.id
WHERE a.status = 'SCHEDULED'
ORDER BY a.appointment_date ASC;

-- 4. Constraint Integrity Tests (Run with mysql --force to record errors)
-- 4a. Duplicate UNIQUE email (ERROR 1062)
INSERT INTO owners (full_name, email, phone)
VALUES ('Duplicate Maria', 'maria.santos@example.com', '09171110000');

-- 4b. Invalid Foreign Key pet_id = 9999 (ERROR 1452)
INSERT INTO appointments (pet_id, vet_id, appointment_date, reason, status)
VALUES (9999, 1, '2026-12-29', 'Ghost Pet FK Test', 'SCHEDULED');

-- 4c. Violated CHECK available_slots = -5 (ERROR 3819)
INSERT INTO veterinarians (license_number, full_name, specialization, available_slots)
VALUES ('VET-ERR', 'Dr. Negative Test', 'Surgery', -5);

-- 5. Post-Write Failure Transaction Rollback Check
SELECT id, available_slots FROM veterinarians WHERE id = 1;
SELECT id, visit_count FROM pet WHERE id = 1;

START TRANSACTION;
UPDATE veterinarians SET available_slots = available_slots - 1 WHERE id = 1 AND available_slots > 0;
UPDATE pet SET visit_count = visit_count + 1 WHERE id = 1;
-- Duplicate (pet_id=1, appointment_date='2026-11-20') violates uq_pet_appointment_date -> ERROR 1062
INSERT INTO appointments (pet_id, vet_id, appointment_date, reason, status)
VALUES (1, 1, '2026-11-20', 'Seed Conflict Rollback Test', 'SCHEDULED');
ROLLBACK;

-- Confirm parent rows retained exact pre-transaction state (slots = 5, visit_count = 0)
SELECT id, available_slots FROM veterinarians WHERE id = 1;
SELECT id, visit_count FROM pet WHERE id = 1;
