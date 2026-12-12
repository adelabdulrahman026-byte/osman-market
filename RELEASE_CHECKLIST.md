# v1.5.3 release checks

## Before starting the three Android builds

- Obtain the signing-password use approval. Do not generate replacement keys on each runner.
- Create a persistent signing key with a fixed alias. Store its encoded bytes only in the private repository signing secret, not in source.
- Set ANDROID_KEYSTORE_BASE64, ANDROID_STORE_PASSWORD, ANDROID_KEY_PASSWORD and ANDROID_KEY_ALIAS in repository Actions secrets. Retain an encrypted backup outside source.
- Upload the reviewed source archive under the workflow's expected source filename. Verify the resulting commit, workflow revision and source version1.5.3+10.
- Do not enable a paid runner or paid plan.

## When the build finishes

- All three jobs must succeed. Download each ZIP, compare its SHA256 with the artifact digest and inspect its APK.
- Verify APK signature and compare the certificate fingerprint across all three outputs and future builds.
- Check version1.5.3+10, minimum Android version, ABIs, labels and separate customer/merchant/delivery package IDs.
- Keep demo and live claims separate. A demo build has no production backend keys and is not evidence of a working live integration.
- Installing over the previous temporary signing key may require uninstalling the old app. Warn that this deletes local demo data. A new stable key cannot retroactively match the old runner certificate.

## Backend and device acceptance still required

- Apply base schema and all migrations in their full dependency order. Existing databases need ALTERs, updated RPCs and policies; create-if-not-exists is not an upgrade strategy.
- Deploy changed functions with the matching app. Validate customer, merchant, assigned driver and unrelated-user permissions.
- Test mandatory rating on fresh app entry, resume, offline lookup, retry, cross-device completion and successful save. No-star submission must not dismiss it.
- Verify tracking with two real devices, location denied/revoked, GPS off, network loss, reassignment, completion, logout and Android foreground notification. OS process death may stop updates.
- Check that the current-delivery trail never exceeds60 points and is removed on completion/reassignment/stop. No permanent route history is intended.
- Test private selfie and delivery-proof uploads, camera denial, file validation, access controls and cleanup. Legacy pickup photographs remain in a public bucket and require separate privacy work.
- Audit legacy direct order/payment writes and move trusted totals/state transitions server-side before production use. Current code is not production-approved.
- Verify staff account rollback, vehicle privacy, password reset and profile/name access. Staff passwords have no forced-change flow yet.
- Verify WhatsApp delivery against the user's actual provider contract. Existing provider request fields remain configuration-dependent.
- Atomic loyalty awarding is implemented in the later local source migration and complete-order function, but is not deployed or included in the uploaded APK source snapshot. Deploy both together. Mixing the new trigger with the old balance-writing function can double-award points. Full live concurrency tests remain required.
- Saved addresses currently persist on one device only; cross-device address sync is not implemented.

## Version1.5.2 startup incident

The old three APKs had different Android package IDs, labels and icons, but exactly the same compiled arm64 Dart program. A minimal AOT reproduction returned false from non-constant bool.fromEnvironment and true from the constant form with the same compiler define. v1.5.3 uses explicit staff entrypoints and fixes both original checks to constant evaluation. Release web UI and independent widget-entrypoint tests are correct. The three downloaded Android outputs passed distinct libapp.so hash checks on all three ABIs, manifest checks and valid stable certificate checks. Emulator screenshots were inspected for all three APKs after installing them side by side on Android API29: customer welcome, merchant password login and captain password login. The captured AndroidRuntime error log contains no crash entries. This is startup-only evidence, not live backend or real-device acceptance. Do not describe web screenshots as APK-install tests.
