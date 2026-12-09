# INFOMAN1 Week 16 (F4) — Feature-Complete Checkpoint

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Shared Application Repo & Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week16`  
**INFOMAN1 Folder:** `https://github.com/andreikurtchuhap-debug/INFOMAN1/tree/main/week16`  
**MySQL Version & Test Identities:** MySQL `8.0.46` (`InnoDB`), tested with restricted `vetclinic_app@localhost`, `vetclinic_report@localhost`, and disposable verification DB `vetclinic_f4_verify`

---

## 1. Feature-Complete Requirement Checklist
- [x] Persisted two-resource CRUD (`Owners` + `Appointments`) with DTO boundaries and Bean Validation
- [x] Joined live SQL reporting views (`v_appointment_summary`, `v_vet_workload`) verified by hand calculations (`Tessa Uy` 0-row owner fixture + multi-row totals)
- [x] Multi-record atomic booking (`PESSIMISTIC_WRITE` + `@Transactional`) committed and rolled back post-write on `ERROR 1062` / `409`
- [x] Least-privilege MySQL accounts (`vetclinic_app` DML-only, `vetclinic_report` view-only) enforced & verified (`ERROR 1142` denials)
- [x] 13 reproducible tests in [`test_matrix.md`](test_matrix.md) + `EXPLAIN` query plan analysis in [`evidence/week16_verification.txt`](evidence/week16_verification.txt)
- [x] Companion Spring Boot suite verified (`26/26` automated tests + `8/8` browser UAT cases in `WEBDEV2` `week16`)

---

## 2. Remaining Limitations
- Local testing uses `COOKIE_SECURE=false` over `http://localhost:8080`; HTTPS deployment requires `COOKIE_SECURE=true`.
- Standalone release packaging, `mysqldump` backup/restore rehearsal into an empty target DB, and final setup handoff belong to **Week 17 (F5)**.
