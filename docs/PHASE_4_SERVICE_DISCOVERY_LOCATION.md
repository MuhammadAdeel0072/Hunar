# Phase 4 — Service Discovery & Location

Branch `fix/hunar-lib-test-stabilization`, on Phase 3 `9aa1229` plus the
uncommitted authentication fixes (preserved). Spark only; no paid maps,
geocoding or billing; no rules deployment; UI preserved.

## Requirement mapping

| Requirement | Status | Evidence |
|---|---|---|
| FR-CUST-002 Saved addresses | Reused | Existing profile/location-picker CRUD unchanged |
| FR-CUST-003 Favourites | Reused | Existing favourites; suspended shown unavailable |
| FR-CUST-004 Browse approved professionals | Completed | Approved-only query + `isDiscoverable` guard in `searchWorkers`; suspended/pending excluded in tests |
| FR-CUST-005 Search & filter | Completed | Keyword over name/categories/services/bio/area; category (incl. Phase 3 secondary categories), available-now, 4★+, under-PKR-1,000 filters combine; Clear filters; honest empty state. Client-side over the bounded approved stream — no per-keystroke Firestore reads, no full-text claim |
| FR-CUST-006 Professional profile | Reused + data | Model now carries categories, experience, bio, services from stored profile |
| FR-CAT live categories in discovery | Completed | Map chips now use live admin `categoriesProvider`; bundled list only as fallback when live list empty (was hardcoded chips) |
| FR-MAP-001 Permission & privacy | Completed | Optional location; service-disabled, denied and denied-forever all keep manual search/pin fallback |
| FR-MAP-002 Service-location selection | Reused + hardened | Existing picker; added location-services-off handling |
| FR-MAP-003 Map discovery | Partial / approval-gated | Existing OSM/CARTO map reused as-is; production maps provider REQUIRES FURTHER OWNER APPROVAL per Spark pilot scope — no paid provider added |
| FR-MAP-004 Distance/radius | Completed | Worker radius enforced; optional customer distance cap; approximate distances from coarsened coordinates |
| FR-MAP-005 Exact-address disclosure | Partial | Discovery coordinates coarsened to ~1 km grid in the model; rules cannot hide fields, so the stored exact `base` GeoPoint on approved worker documents remains readable — public/private document split is a deferred hardening item, not silently claimed fixed |
| FR-MAP-006/007 Live tracking | Deferred — Spark limitation | Unchanged, per pilot exclusions |
| FR-MAP-008 Route guidance | Requires further owner approval | No routing provider added |

## Changes

- `lib/core/models/models.dart` — Worker carries `categories`, `status`,
  `experienceYears`, `bio`, `services`; discovery coordinates coarsened.
- `lib/core/data/providers.dart` — pure `searchWorkers` (eligibility,
  keyword, combined filters, radius/distance, ranking),
  `filterWorkers` delegates to it, pure `locationAccess` decision.
- `lib/features/home/map_search_screen.dart` — live category chips,
  filter chips + clear, service-disabled handling; existing layout kept.
- `lib/features/location/location_picker.dart` — service-disabled handling.
- `test/phase4_discovery_test.dart` — eligibility, multi-category,
  keyword, combined filters, empty, radius/distance, location states,
  privacy/live-category/rules guards.
- No Firestore schema or rules change was genuinely required: approved
  workers are already publicly readable, others owner/admin only,
  deny-by-default preserved. No new indexes (single-field approved
  query + client filtering). `FIRESTORE_SCHEMA.md` unchanged.

## Spark compatibility

Firestore/Auth only, bounded 200-document approved stream, no Functions,
Storage, Blaze, paid maps/geocoding, or background location. Existing
OSM/CARTO tiles and device geocoding reused as-is; production maps
remain an owner decision.

## Deferred

Production maps/routing provider (owner approval), public/private worker
document split for exact-base privacy, live tracking (Spark), portfolio
media (Spark), geohash server-side geo queries (not needed at pilot
scale; client filtering over bounded stream is SDA-consistent).

## Verification

See final report for exact analyze/test counts; chat golden pixel diffs
are environment-flaky and documented separately, goldens not regenerated.
Live Chrome discovery and manual publication of Phase 3 rules remain
owner verification steps.
