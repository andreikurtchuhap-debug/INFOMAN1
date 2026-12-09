-- =====================================================================
-- Task 5: Multi-Table Joins & Outer Join Diagnostics (Week 9)
-- Database: eventhub_midterm
-- Student: Andrei Kurt Chu Hap (3102379)
-- =====================================================================

USE eventhub_midterm;

-- 1. Lossless Multi-Table INNER JOIN across Bookings -> Booking Sessions -> Events -> Venues -> Organizers
SELECT e.event_title,
       o.organizer_name,
       v.venue_name,
       bs.ticket_category,
       bs.tickets_booked,
       (bs.tickets_booked * bs.ticket_price) AS total_price
FROM bookings b
INNER JOIN booking_sessions bs ON b.booking_id = bs.booking_id
INNER JOIN events e ON b.event_id = e.event_id
INNER JOIN venues v ON e.venue_code = v.venue_code
INNER JOIN organizers o ON e.organizer_id = o.organizer_id
ORDER BY b.booking_id, bs.session_code;

-- 2. Outer Join Missing-Record Diagnostic (Preserve Venues, Filter IS NULL)
SELECT v.venue_code,
       v.venue_name,
       v.venue_city,
       v.venue_capacity
FROM venues v
LEFT JOIN events e ON v.venue_code = e.venue_code
LEFT JOIN bookings b ON e.event_id = b.event_id
WHERE b.booking_id IS NULL
ORDER BY v.venue_code;

-- 3A. The "Silent Inner Join" Trap — Flawed WHERE filter drops unbooked venues
SELECT v.venue_code,
       v.venue_name,
       bs.booking_id,
       bs.session_code,
       bs.ticket_category,
       bs.ticket_price
FROM venues v
LEFT JOIN events e ON v.venue_code = e.venue_code
LEFT JOIN bookings b ON e.event_id = b.event_id
LEFT JOIN booking_sessions bs ON b.booking_id = bs.booking_id
WHERE bs.ticket_category = 'VIP'
ORDER BY v.venue_code, bs.booking_id;

-- 3B. Correct Left Join — Filter placed in ON clause preserves all venues
SELECT v.venue_code,
       v.venue_name,
       bs.booking_id,
       bs.session_code,
       bs.ticket_category,
       bs.ticket_price
FROM venues v
LEFT JOIN events e ON v.venue_code = e.venue_code
LEFT JOIN bookings b ON e.event_id = b.event_id
LEFT JOIN booking_sessions bs
       ON b.booking_id = bs.booking_id
      AND bs.ticket_category = 'VIP'
ORDER BY v.venue_code, bs.booking_id;
