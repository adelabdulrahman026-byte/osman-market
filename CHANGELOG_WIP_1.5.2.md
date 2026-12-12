# v1.5.2 working snapshot

Not a final release. Staff password login and role checks; customer-only order actions; merchant product/category photo and stock editing; shared image placeholders.

Existing Supabase databases must apply supabase/migrations/20261123_catalog_photos.sql. New and changed edge functions require deployment; this snapshot does not prove live backend operation.

Current work still needs visual and behavior verification, category photo rendering across customer screens, dashboard filters and UI finishing. Maps, tracking, WhatsApp receipts, ratings and staff provisioning are later work. In-app VoIP is out of scope for now per the user's update; keep chat and ordinary phone calls.

## Verified increment
- Merchant statistics now have 1/2/3/7/30/365-day filters, delivered order value, active/cancelled/waiting counts, average delivered order value, best sellers and out-of-stock count. These aggregate locally loaded orders, not an audited server accounting system. The merchant orders function now requests the last 366 days including completed/cancelled orders. Supabase row limits remain a limitation for large histories.
- Customer category tiles and merchant catalog use uploaded images or neutral photo placeholders. Product edit scrolls to the form and supports cancel.
- Photo upload failures block product save rather than silently discarding the image. Explicit image MIME types and price/stock validation added.
- Fixed bottom snackbar blocking checkout after switching tabs. All 10 existing tests passed. Analyzer: zero errors/warnings, 50 informational notices at this snapshot.
- Merchant login, stats and product form were visually checked at 412x915. New login motion and character art are still being verified.

## Login character preview
CustomPainter vector characters added for customer (phone), merchant (shop) and driver (motorbike), with entrance, bobbing and decorative background motion. No animation dependency or downloaded asset. Animations finish after arrival and honor the reduced-animation accessibility flag. All three final login screens visually checked at 412x915. All 10 tests passed, analyzer has zero errors/warnings and 51 informational notices. These are style previews pending user feedback.

## Latest requests
Stock now appears in each merchant product row. Dashboard has explicit top/medium/zero-or-low groups and all period chips wrap so the year option stays visible. Group definitions are shown: top third of products above one sold unit, remaining above-one products medium, zero/one low. These cutoffs are a provisional presentation choice pending feedback. No expiry-date feature.

Next required design revision: use the supplied real Othman mascot/logo in headers and animated login graphics, retaining launcher logos. Role-character previews predate that final request.

## Mascot and low-stock WIP
- Supplied real mascot asset replaces login vector characters and generic brand marks; mascot has entrance/tilt/bob motion. Background made transparent. Android launcher PNGs updated for each role, but adaptive launcher cropping remains unverified on device.
- Merchant-defined low_stock_threshold field (default 5 only when blank), stored in product model, edge payload and SQL migration. Warning dialog uses existing showAlert notification and acknowledge explicitly cancels it. Same quantity/threshold pair acknowledged once per device; changed quantities warn again. Android sound looping/cancellation still requires device verification.
- Customer/driver loyalty expansion queued for a later chunk: configurable EGP-per-point, personal QR, in-store scan award, WhatsApp and in-app award notice. Not implemented here.

## Low-stock verification
Added regression tests for demo catalog save/refresh preserving other products and threshold values, plus warning acknowledgement persistence. All 12 tests pass. Fixed a previously broken demo persistence path that saved product changes but never reloaded them after restart. Warning dialog visually inspected at 412x915. This verifies in-app presentation and acknowledgement state, not Android audio behavior.

## Order/checkout increment, not yet visually checked
Per-zone delivery fee is editable by the merchant and used at checkout. Product VAT percent and explicit price-includes-VAT switch added (0% default); final summary shows tax and the amount added to total. Snapshot fields added to orders/order lines and substitution tax recomputation updated. Apply the expanded migration and deploy changed functions before live tests. Tax treatment is merchant-configured, not legal/tax advice. Merchant accept/reject now explicitly cancels looping order notification. VAT payment behavior and backend substitution functions are not live-tested.

Checkout VAT/zone-fee example visually checked at 412x915 (100 + 14 added VAT + 18 delivery = 132). Merchant order details inspected; fixed collapsing header exception, added missing reject action with confirmation and fixed status controls reading stale initial order state. Both accept and reject retain error reporting. Fourteen tests now cover checkout inclusive/exclusive VAT and selected-zone delivery totals. Android audio and live backend remain unverified.

Legacy set-me endpoints now fail closed if their invite secret is not configured, preventing default self-promotion. This source fix requires deployment; no live roles were changed. Order snapshots now take priority over current catalog prices, with a regression test. All 15 tests pass, analyzer zero errors/warnings55infos before packaging.

## Map increment after v1.5.2 build upload
Polygon zone data/model, merchant draw-on-map editor, per-zone fee/time/name, undo/drawing controls, and point-in-polygon matching are WIP locally. Inactive zones no longer resolve and a failed outside-zone GPS match clears the old zone. These edits are NOT in the already-uploaded v1.5.2 build. Map renderer uses flutter_map with configurable tile URL and attribution. OSM tile use must obey https://operations.osmfoundation.org/policies/tiles/; no automated tile scraping or offline downloads. Production tile hosting/provider and device/network verification remain needed. Polygon tests added. Live deployment not done.
Map inspected once with actual tiles/polygon at 412x915. Attribution changed from collapsed info control to always-visible text. Zone edit now opens the map editor. Demo save/refresh/delete persistence test added; 17 tests pass. Updated attribution pixels still need inspection. This does not prove the configured live database accepts polygons until migration/deployment is applied.
