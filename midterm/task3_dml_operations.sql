-- =====================================================================
-- Task 3: Data Migration & Safe DML Operations (4-Step Safe Change Loop)
-- Database: eventhub_midterm
-- Student: Andrei Kurt Chu Hap (3102379)
-- =====================================================================

USE eventhub_midterm;

-- 1. Migrate distinct Organizers from flat table
INSERT INTO organizers (organizer_id, organizer_name, organizer_email)
SELECT DISTINCT organizer_id, organizer_name, organizer_email
FROM event_booking_flat
ORDER BY organizer_id;

-- 2. Migrate distinct Venues from flat table
INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
SELECT DISTINCT venue_code, venue_name, venue_city, venue_capacity
FROM event_booking_flat
ORDER BY venue_code;

-- 3. Migrate distinct Events from flat table
INSERT INTO events (event_id, event_title, organizer_id, venue_code)
SELECT DISTINCT booking_id, event_title, organizer_id, venue_code
FROM event_booking_flat
ORDER BY booking_id;

-- 4. Migrate distinct Bookings from flat table (uses DEFAULT booking_status & booked_at)
INSERT INTO bookings (booking_id, event_id, booking_date)
SELECT DISTINCT booking_id, booking_id, booking_date
FROM event_booking_flat
ORDER BY booking_id;

-- 5. Migrate Booking Sessions (composite PK)
INSERT INTO booking_sessions (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
SELECT booking_id, session_code, ticket_category, ticket_price, tickets_booked
FROM event_booking_flat
ORDER BY booking_id, session_code;

-- 6. Split comma-separated speaker_list into atomic Speakers using MySQL 8 JSON_TABLE
INSERT INTO speakers (speaker_name)
SELECT DISTINCT TRIM(jt.speaker_name) AS speaker_name
FROM event_booking_flat f,
JSON_TABLE(
    CONCAT('["', REPLACE(f.speaker_list, ',', '","'), '"]'),
    '$[*]' COLUMNS (speaker_name VARCHAR(100) PATH '$')
) AS jt
WHERE f.speaker_list IS NOT NULL AND TRIM(jt.speaker_name) <> ''
ORDER BY speaker_name;

-- 7. Populate session_speakers M:N junction table
INSERT INTO session_speakers (booking_id, session_code, speaker_id)
SELECT DISTINCT f.booking_id, f.session_code, s.speaker_id
FROM event_booking_flat f
JOIN JSON_TABLE(
    CONCAT('["', REPLACE(f.speaker_list, ',', '","'), '"]'),
    '$[*]' COLUMNS (speaker_name VARCHAR(100) PATH '$')
) AS jt ON TRIM(jt.speaker_name) <> ''
JOIN speakers s ON s.speaker_name = TRIM(jt.speaker_name)
ORDER BY f.booking_id, f.session_code, s.speaker_id;

-- 8. Add new idle partner venue V-CAMPUS
INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
VALUES ('V-CAMPUS', 'University Amphitheater', 'Quezon City', 500);

-- =====================================================================
-- Safe Change Loop A: 10% Ticket Price Increase for tickets > 400.00
-- =====================================================================

-- Step 1: Preview target rows
SELECT booking_id, session_code, ticket_category, ticket_price,
       ROUND(ticket_price * 1.10, 2) AS proposed_price
FROM booking_sessions
WHERE ticket_price > 400.00
ORDER BY booking_id, session_code;

-- Step 2: Confirm target row count
SELECT COUNT(*) AS target_update_count
FROM booking_sessions
WHERE ticket_price > 400.00;

-- Step 3: Execute targeted UPDATE (4 rows: 101/A1, 101/A2, 105/D1, 106/D2)
UPDATE booking_sessions
SET ticket_price = ROUND(ticket_price * 1.10, 2)
WHERE ticket_price > 400.00;

-- Step 4: Verify updated prices
SELECT booking_id, session_code, ticket_category, ticket_price
FROM booking_sessions
ORDER BY booking_id, session_code;

-- =====================================================================
-- Safe Change Loop B: Insert & Safe DELETE of temporary venue V-TEMP
-- =====================================================================

INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
VALUES ('V-TEMP', 'Temporary Staging Tent', 'Makati', 40);

-- Step 1: Preview target row
SELECT venue_code, venue_name, venue_city, venue_capacity
FROM venues
WHERE venue_code = 'V-TEMP';

-- Step 2: Confirm target count
SELECT COUNT(*) AS target_delete_count
FROM venues
WHERE venue_code = 'V-TEMP';

-- Step 3: Execute targeted DELETE by PRIMARY KEY
DELETE FROM venues
WHERE venue_code = 'V-TEMP';

-- Step 4: Verify deletion
SELECT venue_code, venue_name, venue_city, venue_capacity
FROM venues
ORDER BY venue_code;

-- =====================================================================
-- Constraint Protection Test (Intentional CHECK Violation)
-- Note: Executed with mysql --force to record ERROR 3819 cleanly
-- =====================================================================
INSERT INTO booking_sessions (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
VALUES (101, 'SESS-ERR', 'Standard', -100.00, 1);
