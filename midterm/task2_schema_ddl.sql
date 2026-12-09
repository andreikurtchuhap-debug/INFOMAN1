-- =====================================================================
-- Task 2: 3NF DDL Implementation with Constraints
-- Database: eventhub_midterm
-- Student: Andrei Kurt Chu Hap (3102379)
-- =====================================================================

USE eventhub_midterm;

DROP TABLE IF EXISTS session_speakers;
DROP TABLE IF EXISTS speakers;
DROP TABLE IF EXISTS booking_sessions;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS venues;
DROP TABLE IF EXISTS organizers;

-- 1. Organizers (3NF entity eliminating organizer transitive dependencies)
CREATE TABLE organizers (
    organizer_id INT NOT NULL,
    organizer_name VARCHAR(100) NOT NULL,
    organizer_email VARCHAR(100) NOT NULL,
    CONSTRAINT pk_organizers PRIMARY KEY (organizer_id),
    CONSTRAINT uq_organizers_email UNIQUE (organizer_email)
);

-- 2. Venues (3NF entity eliminating venue transitive dependencies)
CREATE TABLE venues (
    venue_code VARCHAR(20) NOT NULL,
    venue_name VARCHAR(100) NOT NULL,
    venue_city VARCHAR(50) NOT NULL,
    venue_capacity INT NOT NULL,
    CONSTRAINT pk_venues PRIMARY KEY (venue_code),
    CONSTRAINT chk_venue_capacity CHECK (venue_capacity > 0)
);

-- 3. Events (links each event to its organizer and venue via foreign keys)
CREATE TABLE events (
    event_id INT NOT NULL,
    event_title VARCHAR(150) NOT NULL,
    organizer_id INT NOT NULL,
    venue_code VARCHAR(20) NOT NULL,
    CONSTRAINT pk_events PRIMARY KEY (event_id),
    CONSTRAINT fk_events_organizer FOREIGN KEY (organizer_id) REFERENCES organizers (organizer_id),
    CONSTRAINT fk_events_venue FOREIGN KEY (venue_code) REFERENCES venues (venue_code)
);

-- 4. Bookings (2NF decomposition: attributes depending solely on booking_id)
CREATE TABLE bookings (
    booking_id INT NOT NULL,
    event_id INT NOT NULL,
    booking_date DATE NOT NULL,
    booking_status VARCHAR(20) NOT NULL DEFAULT 'CONFIRMED',
    booked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_bookings PRIMARY KEY (booking_id),
    CONSTRAINT fk_bookings_event FOREIGN KEY (event_id) REFERENCES events (event_id)
);

-- 5. Booking Sessions (composite primary key (booking_id, session_code))
CREATE TABLE booking_sessions (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    ticket_category VARCHAR(50) NOT NULL,
    ticket_price DECIMAL(8,2) NOT NULL,
    tickets_booked INT NOT NULL,
    CONSTRAINT pk_booking_sessions PRIMARY KEY (booking_id, session_code),
    CONSTRAINT fk_sessions_booking FOREIGN KEY (booking_id) REFERENCES bookings (booking_id),
    CONSTRAINT chk_ticket_price CHECK (ticket_price >= 0.00),
    CONSTRAINT chk_tickets_booked CHECK (tickets_booked > 0)
);

-- 6. Speakers (1NF atomic speaker catalog)
CREATE TABLE speakers (
    speaker_id INT NOT NULL AUTO_INCREMENT,
    speaker_name VARCHAR(100) NOT NULL,
    CONSTRAINT pk_speakers PRIMARY KEY (speaker_id),
    CONSTRAINT uq_speakers_name UNIQUE (speaker_name)
);

-- 7. Session Speakers (many-to-many junction table with composite PK)
CREATE TABLE session_speakers (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    speaker_id INT NOT NULL,
    CONSTRAINT pk_session_speakers PRIMARY KEY (booking_id, session_code, speaker_id),
    CONSTRAINT fk_ss_session FOREIGN KEY (booking_id, session_code) REFERENCES booking_sessions (booking_id, session_code),
    CONSTRAINT fk_ss_speaker FOREIGN KEY (speaker_id) REFERENCES speakers (speaker_id)
);

-- Schema verification
SHOW TABLES;
DESCRIBE organizers;
DESCRIBE venues;
DESCRIBE events;
DESCRIBE bookings;
DESCRIBE booking_sessions;
DESCRIBE speakers;
DESCRIBE session_speakers;
