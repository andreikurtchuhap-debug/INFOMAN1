# INFOMAN1 Week 13 (F1) — Lecture Analysis & Database Foundation

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Course Track:** Dual-course (`INFOMAN1` + `WEBDEV2`)  
**Shared Application Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week13`  
**MySQL Server Version:** `8.0.46` (InnoDB)

---

## 1. Checkable Domain Requirements (Vet Clinic Capstone)
1. **`REQ-01` (Paginated Read):** An authorized operator can list paginated clinic appointments sorted by ID/date and filter them by status (`SCHEDULED`, `CONFIRMED`, `COMPLETED`).
2. **`REQ-02` (Joined Detail Lookup):** Selecting an appointment by ID returns resolved pet name, owner relation, veterinarian name, date, reason, and status (`404` JSON if absent).
3. **`REQ-03` (Owner Integrity):** Registering a pet owner enforces `NOT NULL` full name, `NOT NULL` valid format email, and `UNIQUE` email (`409` duplicate rejected).
4. **`REQ-04` (Referential Consistency):** Every appointment must link to an existing `pet(id)` and existing `veterinarians(id)`; orphan foreign keys are rejected by InnoDB (`ERROR 1452`).
5. **`REQ-05` (Slot Scheduling Rule):** Every appointment pair `(pet_id, appointment_date)` is unique (`uq_pet_appointment_date`), and veterinarian `available_slots` and pet `visit_count` cannot drop below `0` (`CHECK`).
6. **`REQ-06` (Live Reporting View):** Managers can inspect `v_appointment_summary` and `v_vet_workload` reflecting live base-table mutations without duplicating table storage.

---

## 2. Honest Baseline Audit (Continuing into F1)
| Component | Status (Post-W11) | Location / Verification | Repair / Continuation Plan |
|---|---|---|---|
| `owners`, `pet`, `appointments` entities & CRUD API | Working | `WEBDEV2` `model/*`, `controller/*` | Keep schemas aligned with explicit `schema.sql` (`CHECK` + FK names). |
| `veterinarians` domain table & read API | Added in W13 | `WEBDEV2` `VetController` + `schema.sql` | Seed 3 veterinarians with `available_slots = 5` and expose `/api/vets`. |
| Reconstructible SQL scripts (`schema`, `seed`, `views`) | Missing in W11 -> Fixed | `INFOMAN1/week13/` (`schema.sql`, `seed.sql`, `views.sql`) | Schema changes owned cleanly by SQL scripts; Hibernate validates/updates against matching columns. |
| Browser vanilla JS read portal | Missing in W11 -> Added in W13 | `WEBDEV2/src/main/resources/static/` | Load `/api/appointments` and `/api/vets` using safe `.textContent` rendering. |

---

## 3. Relational ERD, Functional Dependencies & Anomaly Prevention

```mermaid
erDiagram
    OWNERS ||--o{ PET : "owns (0..N)"
    PET ||--o{ APPOINTMENTS : "schedules (0..N)"
    VETERINARIANS ||--o{ APPOINTMENTS : "attends (0..N)"
    USER_PROFILES ||--o| APP_USERS : "extends (0..1)"

    OWNERS {
        bigint id PK
        varchar full_name "NOT NULL"
        varchar email "NOT NULL, UNIQUE"
        varchar phone "NULL"
    }
    PET {
        bigint id PK
        varchar microchip_number "NOT NULL, UNIQUE"
        varchar name "NOT NULL"
        varchar species "NOT NULL"
        varchar breed "NULL"
        int visit_count "NOT NULL, CHECK >= 0"
        bigint owner_id FK "NULL allowed"
    }
    VETERINARIANS {
        bigint id PK
        varchar license_number "NOT NULL, UNIQUE"
        varchar full_name "NOT NULL"
        varchar specialization "NOT NULL"
        int available_slots "NOT NULL, CHECK >= 0"
    }
    APPOINTMENTS {
        bigint id PK
        bigint pet_id FK "NOT NULL"
        bigint vet_id FK "NOT NULL"
        date appointment_date "NOT NULL"
        varchar reason "NOT NULL"
        varchar status "NOT NULL DEFAULT SCHEDULED"
    }
```

- **Nullability & Cardinality Decisions:**
  - `pet.owner_id` allows `NULL` initially for stray/legacy pet intakes before owner assignment, whereas `appointments.pet_id` and `appointments.vet_id` are `NOT NULL` because an appointment cannot exist without both a patient and a clinician.
  - No artificial M:N bridge table is invented because each appointment belongs to one specific pet and one attending veterinarian (`1:N` on both parent sides), keeping normalization faithful to actual business rules.
- **Functional Dependency & Prevented Anomaly:**
  - `owners.id -> owners.full_name, owners.email, owners.phone` and `veterinarians.id -> license_number, full_name, specialization, available_slots`.
  - Storing only `pet.owner_id` (FK) and `appointments.vet_id` (FK) instead of repeating owner emails or vet licenses across every appointment row prevents **Update Anomalies** (changing Maria Santos's phone updates one row in `owners`) and **Insertion Anomalies** (`VET-103` Dr. Nina Velasco can be registered in `veterinarians` before receiving any appointments). Foreign-key repetition (`pet_id`, `vet_id`) across `appointments` is expected relational linkage, not a normalization violation.
- **FK vs. Domain Rule Boundary:** Foreign keys guarantee referenced `pet(id)` and `veterinarians(id)` exist, whereas domain invariants like `available_slots >= 0` require row-level `CHECK` constraints plus application locking (`FOR UPDATE` in F2).

---

## 4. Views vs. Stored Tables (`views.sql`)
- **Live Definition, Not Snapshot:** `v_appointment_summary` joins `appointments`, `pet`, `owners`, and `veterinarians` dynamically at query time (`SELECT ...`). Updating `appointments.id = 1` in base tables immediately changed `v_appointment_summary` output (`status = 'CONFIRMED'`, `reason = 'Annual Vaccination + Deworming'`) without recreating the view (see [`evidence/week13_verification.txt`](evidence/week13_verification.txt)).
- **Update Limitations:** Multi-table join views like `v_appointment_summary` and grouped views like `v_vet_workload` (`GROUP BY`) are intended for read-only reporting; application writes (`INSERT`/`UPDATE`/`DELETE`) always target base tables (`owners`, `pet`, `appointments`). In `v_vet_workload`, row-level filtering before aggregation belongs in `WHERE`, while aggregate thresholds (`COUNT(a.id) >= 1`) require `HAVING`.
- **Security Note:** Views follow MySQL `SQL SECURITY DEFINER` / `INVOKER` privilege evaluation; least-privilege database user separation is enforced in F3 (Week 15).

---

## 5. End-to-End Read Trace & Credential Protection
1. **Browser → Controller → MySQL → Browser:**
   - User opens `http://localhost:8080/index.html` (`app.js`) → calls `fetch("/api/appointments?page=0&size=20&sort=id,asc")`.
   - `AppointmentController` delegates to `AppointmentService.findAll()` (`@Transactional(readOnly = true)`), which calls `AppointmentRepository.findAll(pageable)` over Spring Data JPA → Hibernate → **MySQL Connector/J (JDBC)** → MySQL `8.0.46` (`vetclinic_finals`).
   - Within the read transaction (`spring.jpa.open-in-view=false`), `toDTO(Appointment)` copies scalar fields (`petName`, `vetName`, etc.) into `Page<AppointmentResponseDTO>` so no lazy Hibernate proxies leak into JSON serialization.
   - `app.js` parses JSON and renders cells exclusively via DOM `.textContent`.
2. **Keeping Secrets Out of Git:**
   - `application.properties` reads `${DB_URL}`, `${DB_USERNAME}`, and `${DB_PASSWORD}` from local OS environment variables (`application.properties.example` holds only placeholders). Never place database credentials in frontend JS (`app.js`) — the browser speaks HTTP/JSON only to Spring Boot.
   - **Connection Troubleshooting Order:** MySQL service running → TCP port reachable (`3306`/`3307`) → database exists → username/host grants accepted → tables/views exist → JPQL/SQL column mapping matches schema. During setup verification, starting `mysql.exe` on an unconfigured port quickly separated "MySQL daemon not listening on `3307`" (`connection refused`) from SQL/authentication issues before running DDL.
