-- =====================================================================
-- INFOMAN1 Week 13 (F1): Reproducible Vet Clinic Relational Schema
-- Engine: MySQL 8.0+ (InnoDB + Enforced CHECK Constraints)
-- Import into an empty target DB, e.g.:
--   CREATE DATABASE vetclinic_finals CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
--   mysql -u root -p -D vetclinic_finals < schema.sql
-- =====================================================================

-- 1. Owners (Parent Table)
CREATE TABLE IF NOT EXISTS owners (
    id BIGINT NOT NULL AUTO_INCREMENT,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(120) NOT NULL,
    phone VARCHAR(25) DEFAULT NULL,
    CONSTRAINT pk_owners PRIMARY KEY (id),
    CONSTRAINT uq_owners_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 2. Pets (Child of Owners)
CREATE TABLE IF NOT EXISTS pet (
    id BIGINT NOT NULL AUTO_INCREMENT,
    microchip_number VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    species VARCHAR(255) NOT NULL,
    breed VARCHAR(255) DEFAULT NULL,
    visit_count INT NOT NULL DEFAULT 0,
    owner_id BIGINT DEFAULT NULL,
    CONSTRAINT pk_pet PRIMARY KEY (id),
    CONSTRAINT uq_pet_microchip UNIQUE (microchip_number),
    CONSTRAINT chk_pet_visit_count CHECK (visit_count >= 0),
    CONSTRAINT fk_pet_owner FOREIGN KEY (owner_id) REFERENCES owners (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 3. Veterinarians (Parent Table)
CREATE TABLE IF NOT EXISTS veterinarians (
    id BIGINT NOT NULL AUTO_INCREMENT,
    license_number VARCHAR(30) NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    specialization VARCHAR(80) NOT NULL,
    available_slots INT NOT NULL DEFAULT 5,
    CONSTRAINT pk_veterinarians PRIMARY KEY (id),
    CONSTRAINT uq_veterinarians_license UNIQUE (license_number),
    CONSTRAINT chk_vet_available_slots CHECK (available_slots >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 4. Appointments (Child referencing both Pet and Veterinarian)
CREATE TABLE IF NOT EXISTS appointments (
    id BIGINT NOT NULL AUTO_INCREMENT,
    pet_id BIGINT NOT NULL,
    vet_id BIGINT NOT NULL,
    appointment_date DATE NOT NULL,
    reason VARCHAR(255) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'SCHEDULED',
    CONSTRAINT pk_appointments PRIMARY KEY (id),
    CONSTRAINT uq_pet_appointment_date UNIQUE (pet_id, appointment_date),
    CONSTRAINT fk_appointments_pet FOREIGN KEY (pet_id) REFERENCES pet (id),
    CONSTRAINT fk_appointments_vet FOREIGN KEY (vet_id) REFERENCES veterinarians (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 5. Application User Profiles & Security Accounts (Shared 1:1 with WEBDEV2)
CREATE TABLE IF NOT EXISTS user_profiles (
    id BIGINT NOT NULL AUTO_INCREMENT,
    bio VARCHAR(255) DEFAULT NULL,
    phone VARCHAR(30) DEFAULT NULL,
    CONSTRAINT pk_user_profiles PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS app_users (
    id BIGINT NOT NULL AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(120) NOT NULL,
    role VARCHAR(30) NOT NULL,
    enabled BIT(1) NOT NULL DEFAULT b'1',
    created_at DATETIME(6) DEFAULT NULL,
    profile_id BIGINT DEFAULT NULL,
    CONSTRAINT pk_app_users PRIMARY KEY (id),
    CONSTRAINT uq_app_users_username UNIQUE (username),
    CONSTRAINT uq_app_users_profile UNIQUE (profile_id),
    CONSTRAINT fk_app_users_profile FOREIGN KEY (profile_id) REFERENCES user_profiles (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
