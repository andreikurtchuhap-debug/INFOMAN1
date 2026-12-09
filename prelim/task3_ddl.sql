-- INFOMAN1 Prelim Lab Exam - Task 3: MySQL DDL Implementation
-- Scenario: Neighborhood Tool Library (toolshare_prelim)

DROP DATABASE IF EXISTS toolshare_prelim;
CREATE DATABASE toolshare_prelim;
USE toolshare_prelim;

-- 1. Parent table: storage_location
CREATE TABLE storage_location (
    location_code VARCHAR(10) PRIMARY KEY,
    description VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 2. Parent table: member
CREATE TABLE member (
    member_id INT PRIMARY KEY,
    member_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NULL,
    join_date DATE NOT NULL
) ENGINE=InnoDB;

-- 3. Child table: tool (total participation in storage_location -> location_code NOT NULL)
CREATE TABLE tool (
    tool_id INT PRIMARY KEY,
    tool_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    purchase_date DATE NOT NULL,
    location_code VARCHAR(10) NOT NULL,
    CONSTRAINT fk_tool_location
        FOREIGN KEY (location_code) REFERENCES storage_location (location_code)
) ENGINE=InnoDB;

-- 4. Parent table: certification
CREATE TABLE certification (
    cert_id INT PRIMARY KEY,
    cert_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 5. Junction table: tool_requirement (M:N tool <-> certification)
CREATE TABLE tool_requirement (
    tool_id INT NOT NULL,
    cert_id INT NOT NULL,
    PRIMARY KEY (tool_id, cert_id),
    CONSTRAINT fk_tr_tool
        FOREIGN KEY (tool_id) REFERENCES tool (tool_id),
    CONSTRAINT fk_tr_cert
        FOREIGN KEY (cert_id) REFERENCES certification (cert_id)
) ENGINE=InnoDB;

-- 6. Junction table: member_certification (M:N member <-> certification + completion_date)
CREATE TABLE member_certification (
    member_id INT NOT NULL,
    cert_id INT NOT NULL,
    completion_date DATE NOT NULL,
    PRIMARY KEY (member_id, cert_id),
    CONSTRAINT fk_mc_member
        FOREIGN KEY (member_id) REFERENCES member (member_id),
    CONSTRAINT fk_mc_cert
        FOREIGN KEY (cert_id) REFERENCES certification (cert_id)
) ENGINE=InnoDB;

-- 7. Transaction / associative table: borrowing (M:N member <-> tool)
CREATE TABLE borrowing (
    borrow_id INT PRIMARY KEY,
    member_id INT NOT NULL,
    tool_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    return_date DATE NULL,
    CONSTRAINT fk_borrowing_member
        FOREIGN KEY (member_id) REFERENCES member (member_id),
    CONSTRAINT fk_borrowing_tool
        FOREIGN KEY (tool_id) REFERENCES tool (tool_id)
) ENGINE=InnoDB;

SHOW TABLES;
DESCRIBE storage_location;
DESCRIBE member;
DESCRIBE tool;
DESCRIBE certification;
DESCRIBE tool_requirement;
DESCRIBE member_certification;
DESCRIBE borrowing;
