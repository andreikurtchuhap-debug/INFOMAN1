# INFOMAN1 Week 16 (F4) — Defects, Root Causes & Regression Retests

**Student:** Andrei Kurt Chu Hap (`3102379`)  
**Shared Application Branch:** `https://github.com/andreikurtchuhap-debug/WEBDEV2/tree/week16`

| ID | Symptom & Layer | Reproduction Steps | Expected vs. Actual Behavior | Root Cause & Code Fix | Regression Retest |
|---|---|---|---|---|---|
| `DEF-01` | Mobile viewport (`375x812`) horizontal overflow (UI CSS Grid) | Open `http://localhost:8080/index.html` at `375x812` and sign in as `clinic_manager`. | Expected `.card` <= `360px` with `.table-wrap` scrolling internally; actual `.card` stretched to `553px`, clipping controls. | CSS Grid tracks default to `min-width: auto`. Fixed in `WEBDEV2` `styles.css` (`min-width: 0; max-width: 100%;`). | PASS (`UAT-08` retest: `main 360px`, `.card 328px`, `0px` page overflow + `26/26` Maven pass) |
| `DEF-02` | Stale `409 Conflict` banner persisted across Sign Out / Sign In (JS state) | Delete Owner `#1` (`Maria Santos`), observe `409` banner, click `Sign Out`, then sign in as `clinic_reader`. | Expected clean status banners for the new session; actual `#owners-status` `409` banner remained visible. | `handleLogout()` cleared `state.currentUser` without resetting DOM error banners or `#detail-panel`. Fixed in `WEBDEV2` `app.js`. | PASS (`UAT-07` retest: all banners & detail panel cleared on Sign Out + `26/26` Maven pass) |

*(Additional parent-child integrity verification note: deleting an owner with registered pets (`Maria Santos`) was guarded proactively in `OwnerService.delete()` rather than relying on an unhandled MySQL `ERROR 1451`, returning clean `409 Conflict` JSON.)*
