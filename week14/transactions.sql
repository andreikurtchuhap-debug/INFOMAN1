-- =====================================================================
-- INFOMAN1 Week 14 (F2): Transaction Boundaries, Rollback & Savepoint
-- Prerequisites: Run against a clean disposable test database initialized
-- with ../week13/schema.sql and ../week13/seed.sql (e.g., -D vetclinic_f2_verify).
-- Never run destructive cleanup against production data.
-- =====================================================================

-- ---------------------------------------------------------------------
-- SCENARIO A: Successful Multi-Record Atomic Booking (COMMIT)
-- Invariant: Every slot decrement and visit increment has a matching
-- appointment row; veterinarians.available_slots >= 0.
-- ---------------------------------------------------------------------
SELECT id, full_name, available_slots FROM veterinarians WHERE id = 1;
SELECT id, name, visit_count FROM pet WHERE id = 1;

START TRANSACTION;

SELECT id, available_slots FROM veterinarians WHERE id = 1 FOR UPDATE;

UPDATE veterinarians
SET available_slots = available_slots - 1
WHERE id = 1 AND available_slots > 0;
SELECT ROW_COUNT() AS vet_rows_updated;

UPDATE pet
SET visit_count = visit_count + 1
WHERE id = 1;
SELECT ROW_COUNT() AS pet_rows_updated;

INSERT INTO appointments (pet_id, vet_id, appointment_date, reason, status)
VALUES (1, 1, '2026-12-20', 'Annual Wellness Booster', 'SCHEDULED');

COMMIT;

-- Expected after COMMIT: available_slots = 4, visit_count = 1, 4 total appointments
SELECT id, full_name, available_slots FROM veterinarians WHERE id = 1;
SELECT id, name, visit_count FROM pet WHERE id = 1;
SELECT id, pet_id, vet_id, appointment_date, reason, status FROM appointments ORDER BY id;

-- ---------------------------------------------------------------------
-- SCENARIO B: Controlled Post-Write Failure & Full ROLLBACK
-- After decrementing vet slots and incrementing pet visits, attempt a
-- duplicate (pet_id=1, appointment_date='2026-12-20') violating uq_pet_appointment_date.
-- Run client with --force so ROLLBACK executes right after ERROR 1062.
-- ---------------------------------------------------------------------
SELECT id, full_name, available_slots FROM veterinarians WHERE id = 1;
SELECT id, name, visit_count FROM pet WHERE id = 1;

START TRANSACTION;

SELECT id, available_slots FROM veterinarians WHERE id = 1 FOR UPDATE;

UPDATE veterinarians
SET available_slots = available_slots - 1
WHERE id = 1 AND available_slots > 0;

UPDATE pet
SET visit_count = visit_count + 1
WHERE id = 1;

-- Show intermediate dirty values inside open transaction (slots = 3, visit_count = 2)
SELECT id, available_slots FROM veterinarians WHERE id = 1;
SELECT id, visit_count FROM pet WHERE id = 1;

-- Controlled conflict on uq_pet_appointment_date -> triggers ERROR 1062
INSERT INTO appointments (pet_id, vet_id, appointment_date, reason, status)
VALUES (1, 1, '2026-12-20', 'Duplicate Conflict Booking', 'SCHEDULED');

ROLLBACK;

-- Expected after ROLLBACK: slots returned to 4, visits returned to 1
SELECT id, full_name, available_slots FROM veterinarians WHERE id = 1;
SELECT id, name, visit_count FROM pet WHERE id = 1;

-- ---------------------------------------------------------------------
-- SCENARIO C: SAVEPOINT Partial Rollback vs. Full Transaction ROLLBACK
-- Write 1 holds a vet slot -> SAVEPOINT after_slot_hold -> Write 2
-- increments pet visit_count -> ROLLBACK TO SAVEPOINT undoes Write 2 only
-- -> final ROLLBACK restores original pre-transaction values.
-- ---------------------------------------------------------------------
START TRANSACTION;

UPDATE veterinarians
SET available_slots = available_slots - 1
WHERE id = 1 AND available_slots > 0;
SELECT ROW_COUNT() AS slot_hold_rows;

SAVEPOINT after_slot_hold;

-- Second mutation after savepoint
UPDATE pet
SET visit_count = visit_count + 1
WHERE id = 1;

-- Inside transaction before savepoint rollback (slots = 3, visits = 2)
SELECT v.available_slots AS inside_slots_before_sp, p.visit_count AS inside_visits_before_sp
FROM veterinarians v JOIN pet p ON v.id = 1 AND p.id = 1;

ROLLBACK TO SAVEPOINT after_slot_hold;

-- After ROLLBACK TO SAVEPOINT: Write 1 (slots = 3) remains, Write 2 (visits = 1) undone
SELECT v.available_slots AS after_sp_slots, p.visit_count AS after_sp_visits
FROM veterinarians v JOIN pet p ON v.id = 1 AND p.id = 1;

ROLLBACK;

-- After full ROLLBACK: both revert to pre-Scenario-C values (slots = 4, visits = 1)
SELECT v.available_slots AS final_slots, p.visit_count AS final_visits
FROM veterinarians v JOIN pet p ON v.id = 1 AND p.id = 1;
