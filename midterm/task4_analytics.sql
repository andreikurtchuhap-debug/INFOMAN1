-- =====================================================================
-- Task 4: Filtering, Scalar Functions & Aggregate Analytics
-- Database: eventhub_midterm
-- Student: Andrei Kurt Chu Hap (3102379)
-- =====================================================================

USE eventhub_midterm;

-- Query 1: Compound logical filtering & explicit operator precedence (Week 7)
SELECT b.booking_id, bs.session_code, b.booking_date, bs.ticket_category, bs.ticket_price
FROM bookings b
JOIN booking_sessions bs ON b.booking_id = bs.booking_id
WHERE b.booking_date BETWEEN '2025-04-10' AND '2025-04-20'
  AND (bs.ticket_category = 'VIP' OR bs.ticket_price > 500.00)
ORDER BY b.booking_id, bs.session_code;

-- Query 2: Text formatting with CONCAT() and elapsed days with DATEDIFF() (Week 7)
SELECT b.booking_id,
       b.booking_date,
       CONCAT(o.organizer_name, ' <', o.organizer_email, '>') AS contact_card,
       DATEDIFF('2025-05-01', b.booking_date) AS days_until_may_1
FROM bookings b
JOIN events e ON b.event_id = e.event_id
JOIN organizers o ON e.organizer_id = o.organizer_id
ORDER BY b.booking_id;

-- Query 3: Pattern matching with LIKE wildcards (Week 8)
SELECT venue_code, venue_name, venue_city, venue_capacity
FROM venues
WHERE venue_city LIKE '%City'
   OR venue_city LIKE 'M%'
ORDER BY venue_code;

-- Query 4: Grouping and aggregate filtering with HAVING (Week 8)
SELECT bs.ticket_category,
       SUM(bs.tickets_booked) AS total_tickets_booked,
       SUM(bs.tickets_booked * bs.ticket_price) AS gross_revenue
FROM booking_sessions bs
GROUP BY bs.ticket_category
HAVING SUM(bs.tickets_booked) >= 5
ORDER BY gross_revenue DESC;
