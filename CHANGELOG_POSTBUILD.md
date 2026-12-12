# Work after the uploaded 1.5.3 APK source snapshot

These changes are local working source only. They are not in build 45221339487 or its APKs. No live backend deployment was performed.

- Added independent merchant and captain entrypoint regression tests. Total 32 Flutter tests pass.
- Added an atomic delivered-order loyalty ledger and trigger. Deploy 20261123_loyalty_atomic.sql together with the matching delivery/complete-order function. Mixing this trigger with the old balance-writing function can double-award. Existing total/10 rounding is preserved; the merchant-configurable loyalty rules remain future work. No backfill.
- Added isolated PostgreSQL-compatible regression tests for tracking trail bounds/deletion, authorization and ratings, plus loyalty replay and additive awards. This fixture is not a full Supabase deployment or true multi-session concurrency test.
- Added offline APK release gate for signing certificate, package/label/version, all 3 ABIs and distinct compiled programs. The 1.5.3 outputs pass. This tool does not prove Android startup or live integration behavior.
- Updated merchant/captain build scripts to select explicit entrypoints and their own package environment. The old shell/PowerShell helper selected only a Dart flag and could reuse the customer package. Shell argument forwarding was tested with a stub compiler; no extra Android build was launched. PowerShell execution has not been tested here.
- Updated release/handoff docs and corrected merchant password-login documentation.
- Hardened pickup camera capture against denied/cancelled/failed camera use and widget disposal. Removed a post-disposal state update in completion. These paths need an Android camera/device check.
- Defensive tracker parsing keeps the newest 60 valid points if an oversized response arrives. The server already caps the stored trail at 60. Added coverage for first/last retained points.

- Added six synthetic release-gate tests. They reject duplicate role programs, wrong certificates, wrong packages/versions and missing ABIs. All six pass.
- Added policy fixture checks for name-only profile editing and merchant-only chassis visibility. All pass in the isolated engine. Live Supabase integration remains required.
- Added a customer-main entrypoint regression test alongside merchant/captain tests. All 32 Flutter tests pass.

## Android startup acceptance for the uploaded APKs

Build45229748632 installed all three1.5.3APKs side by side on an API29 x86_64 emulator. Screenshot pixels were inspected: customer welcome, merchant password login, captain password login. AndroidRuntime capture had no crash entries. This evidence closes the identical-customer-entry incident only. It does not verify server integration, payment, GPS, background operation, camera behavior or a real handset.

Do not deploy the atomic loyalty trigger while legacy customer-direct status/total writes remain possible. Server-authorized order state and trusted totals are a deployment dependency, in addition to deploying the matching complete-order function. The current snapshot is not production-approved.
