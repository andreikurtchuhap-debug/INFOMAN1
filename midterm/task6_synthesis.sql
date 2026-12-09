-- =====================================================================
-- Task 6: Schema Evolution & Cross-Week Synthesis (Weeks 7–11)
-- Database: eventhub_midterm
-- Student: Andrei Kurt Chu Hap (3102379)
-- =====================================================================

USE eventhub_midterm;

-- 1. Schema Evolution: add operational venue_status with DEFAULT & CHECK
ALTER TABLE venues
    ADD COLUMN venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    ADD CONSTRAINT chk_venue_status CHECK (venue_status IN ('ACTIVE', 'RENOVATION', 'INACTIVE'));

DESCRIBE venues;

-- 2. Targeted Primary-Key UPDATE: set V-PARK to RENOVATION
UPDATE venues
SET venue_status = 'RENOVATION'
WHERE venue_code = 'V-PARK';

-- 3. Constraint Test: invalid venue_status ('CLOSED') triggers ERROR 3819 (run with mysql --force)
UPDATE venues
SET venue_status = 'CLOSED'
WHERE venue_code = 'V-PARK';

-- Verify V-PARK remained RENOVATION
SELECT venue_code, venue_name, venue_status
FROM venues
ORDER BY venue_code;

-- 4. Integrated Synthesis Report (Joins + Scalar Filter + Grouping + Aggregates + HAVING + Order)
SELECT v.venue_name,
       v.venue_city,
       COUNT(*) AS total_bookings,
       SUM(bs.tickets_booked) AS total_attendees,
       ROUND(AVG(bs.ticket_price), 2) AS avg_ticket_price,
       SUM(bs.tickets_booked * bs.ticket_price) AS total_revenue
FROM venues v
INNER JOIN events e ON v.venue_code = e.venue_code
INNER JOIN bookings b ON e.event_id = b.event_id
INNER JOIN booking_sessions bs ON b.booking_id = bs.booking_id
WHERE v.venue_status = 'ACTIVE'
GROUP BY v.venue_name, v.venue_city
HAVING AVG(bs.ticket_price) > 300.00
ORDER BY total_revenue DESC;
