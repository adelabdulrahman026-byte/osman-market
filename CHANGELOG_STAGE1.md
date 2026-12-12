# Stage 1 — Product photos, barcode scanning, real Excel import

Date: 2026-11-22. Builds on Stage 0 (v1.0.1+2 → v1.1.0+3).

## Schema (supabase/schema.sql)
- products: new `barcode` column (the code scanned at verification; the old
  `subtitle` stays as a free-text secondary description) and new
  `image_url` column (public photo URL).
- New public Storage bucket `product-images` with RLS: anyone can read,
  only signed-in merchants can insert/update. (Run the new section on the
  existing DB — see Stage 0 note about ALTERs on live databases.)

## App models & display (customer)
- models.dart: Product gains `imageUrl` and `barcode` (both optional,
  backward compatible with demo data).
- widgets/ui.dart: `ProductArt` now renders the product photo whenever
  `imageUrl` is set — automatically everywhere ProductArt is used (home
  grid, categories, product page, cart, favorites). Falls back to the emoji
  art while loading and on error. New shared `ProductImage` widget.
- widgets/product_image_{stub,io,source}.dart (new): conditional import so
  local-file photos work on mobile without breaking the web build.
- data/server_catalog.dart: productFromRow maps image_url/barcode.

## Merchant app
- New lib/merchant/scan_page.dart: full-screen camera barcode scanner
  (mobile_scanner), torch + camera switch, pops with the scanned code.
- merchant_products_page.dart (rewritten):
  - Photo picker per product (image_picker, compressed to 1024px) with
    preview; upload to Supabase Storage in live mode (demo mode keeps the
    local path so photos still show).
  - Barcode field with camera scan button.
  - Real .xlsx bulk import via the excel package (CSV still accepted).
    Clear Arabic error when the sheet has no recognizable header.
  - "تحميل قالب الإكسيل الجاهز" — generates a ready .xlsx template (header
    row: name, code, price, unit, emoji, shop, image_url, category_id + 2
    example products) and saves it wherever the merchant chooses.
  - Product rows now show the photo thumbnail and the barcode.
- merchant/state.dart: uploadProductImage() (Storage upload → public URL,
  loud failure), productsFromFile() (xlsx/csv by extension),
  productsFromXlsx(), buildProductsTemplate(), demo-mode product store now
  persists barcode/image_url; CSV parser now feeds barcode instead of
  subtitle.
- merchant_order_detail_page.dart:
  - Per-line camera scan button; the scanned code must match the line's
    expected code (barcode → subtitle → id) or a clear mismatch snackbar
    names both codes.
  - Typed entry now verifies against the expected code (before, any submit
    toggled the checkmark regardless of what was typed).
  - Confirm is GATED: the merchant cannot confirm an order until every
    product line is verified, with a live "x من y" counter. This is the
    "اسكان قبل ما الاوردر يطلع" requirement wired into the confirm step.
  - confirm errors (e.g. payment capture failure) are now shown.
- AndroidManifest: CAMERA + READ_MEDIA_IMAGES permissions.
- pubspec: image_picker ^1.1.2, mobile_scanner ^6.0.2 (excel was already
  declared but unused — now actually used).

## Edge functions
- my-products: returns image_url + barcode.
- upsert-products: accepts barcode + image_url (barcode falls back to the
  old subtitle field so old clients keep working).

## Verification & notes
- No Flutter SDK here: read-through review + balance checks on all touched
  files. On a dev machine: flutter pub get && flutter analyze && flutter test.
- mobile_scanner ^6.0.2 needs Android minSdk 21+ (project is 23 ✓) and
  camera permission at runtime; first scan prompts for it.
- iOS (when generated) will need NSCameraUsageDescription +
  NSPhotoLibraryUsageDescription strings in Info.plist — flag for Stage 5.
- The scan-verify gate is on the merchant confirm step; the separate
  pre-dispatch scan for the delivery app stays Stage 3.
