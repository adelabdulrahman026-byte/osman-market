# Project handoff

Account: othman-market-project

This private repository and its project account belong to the project owner. Account credentials and signing passwords are kept outside source. To take over, sign in, add and verify your own email, choose it as primary, update the login password and enable two-factor authentication with recovery codes stored securely. Coordinate removing the current email so verification and build notices are not lost.

## Current Android release

- Version: 1.5.3+10.
- Current build source: `2-0-v153-source.tar.gz`. It extracts the `osman_market` directory. Earlier source archives are retained for comparison.
- `.github/workflows/android.yml` builds customer, merchant and delivery using explicit Dart entrypoints. It uses standard free Ubuntu runners. No paid runner or subscription has been configured.
- Build artifacts expire after 7 days. Preserve downloaded APKs outside Actions before expiry.
- All three artifacts from build 45221339487 were downloaded, their ZIP digests matched, their APK signatures verified and their compiled arm64 programs had distinct hashes. Android emulator startup verification also passed on API29: all three packages installed side by side and their screenshot pixels showed the correct role entry. The AndroidRuntime log contained no crash entries during this startup check.

### Package IDs

| Role | Android package |
| --- | --- |
| Customer | com.osmanmarket.osman_market |
| Merchant | com.osmanmarket.osman_market.merchant |
| Delivery | com.osmanmarket.osman_market.delivery |

Version 1.5.2 had separate Android packages but identical compiled Dart programs. Version 1.5.3 fixes the compile-time checks and uses separate staff entrypoints. Do not distribute an APK based on its label alone. Check program hashes and role startup screenshots after each entrypoint change.

## Stable signing

Version 1.5.3 is the first release signed with the project's persistent release key. The workflow reads the keystore and passwords from four protected Actions secrets, never from source. It fails rather than silently signing with a new debug key when those values are absent.

The verified SHA256 signing-certificate fingerprint for all three 1.5.3 APK files is:

`0a445379fb212771f5ff63ee51b0668f5cb22caa0c1848e3cbd6a9e6de5cfee5`

An encrypted signing-key backup is retained outside the repository. Arrange a private durable handoff before depending on this setup long-term. Keep the existing key for future updates. Do not generate a replacement on each runner.

The earlier APKs used a temporary certificate. Installing 1.5.3 may require uninstalling those versions first. Uninstalling deletes local demo data, including locally saved addresses.

## Demo versus live

These APKs are demos without a configured production Supabase backend. Visual demos, local tests and successful Android builds do not verify production payments, WhatsApp, account provisioning, GPS delivery or push notifications.

For deployment, read the changelog and release checklist inside the source. Existing databases need the ordered migrations, ALTER statements, RPCs and policies. Running only CREATE TABLE IF NOT EXISTS does not upgrade them. Deploy changed server functions with their matching schema and app.

Outstanding production acceptance includes two-device live tracking, permissions and Android process termination; mandatory rating lookup/save and retries; proof-photo access; order/payment authorization and server totals; WhatsApp provider configuration; staff password reset; and cross-device address sync. Existing pickup photos still use the legacy public bucket. New selfie/delivery-proof privacy does not fix that legacy bucket.

The source has later post-build work on atomic loyalty awards and extra regression tests. Those changes are not in the uploaded 1.5.3 source archive or its APKs. The loyalty migration and updated complete-order function must be deployed together, never mixed with the old balance-writing function. No live backend deployment has been performed.
