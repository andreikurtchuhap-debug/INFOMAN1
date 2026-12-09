-- =====================================================================
-- INFOMAN1 Week 13 (F1): Join Views for Live Business Reporting
-- Views query live underlying tables; they are not copied snapshots.
-- =====================================================================

CREATE OR REPLACE VIEW v_appointment_summary AS
SELECT
    a.id AS appointment_id,
    a.appointment_date,
    a.status,
    a.reason,
    p.id AS pet_id,
    p.microchip_number,
    p.name AS pet_name,
    p.species,
    o.id AS owner_id,
    o.full_name AS owner_name,
    o.email AS owner_email,
    v.id AS vet_id,
    v.full_name AS vet_name,
    v.specialization,
    v.available_slots AS vet_available_slots
FROM appointments a
INNER JOIN pet p ON a.pet_id = p.id
LEFT JOIN owners o ON p.owner_id = o.id
INNER JOIN veterinarians v ON a.vet_id = v.id;

CREATE OR REPLACE VIEW v_vet_workload AS
SELECT
    v.id AS vet_id,
    v.license_number,
    v.full_name AS vet_name,
    v.available_slots,
    COUNT(a.id) AS total_appointments
FROM veterinarians v
LEFT JOIN appointments a ON v.id = a.vet_id
GROUP BY v.id, v.license_number, v.full_name, v.available_slots;
