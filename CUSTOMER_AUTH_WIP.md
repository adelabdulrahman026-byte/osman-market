# Customer reference and password authentication work

Customer authentication scope recorded for this work: phone + WhatsApp OTP for signup, set password; phone/password for later login; WhatsApp OTP then new password for recovery; optional Android fingerprint/iPhone Face ID for a remembered session. Staff login unchanged.

## Implemented in working source, not deployed
- Supplied store/mascot/logo artwork cropped as raster assets, native text fields/buttons and adaptive full-height crop. The mascot keeps its aspect ratio; long screens crop the sides. It is not a vector or layered art file.
- Customer login, signup and recovery UI connected to a new customer-auth endpoint. Passwords are never saved by the app. The demo account/password live only in process memory and are explicitly a demo.
- Purpose-bound six-digit WhatsApp challenges, transactional phone rate limit, five-attempt limit, one-time consumption and service-role-only SQL functions. No server debug-code mode.
- Signup creates a new customer auth identity only; reset targets an existing customer and never changes a staff role.
- Optional biometric opening of an already-authenticated remembered session. No saved password, no biometric template read. A valid server session and customer role are checked. Hardware behavior and secure session storage still need device review.

## Required before release/deployment
- This is not in the previously delivered 1.5.3 APKs. Android visual-only preview run 45239965675 was launched at 20:35 Cairo. Security/session changes made after launch are not in that preview.
- Deploy the new SQL and customer-auth function together. Configure the actual WhatsApp provider and template. The generic existing provider request shape is not verified against the user's service.
- Retire or redesign the old verify-whatsapp-otp endpoint. It currently mints a session from legacy OTP; leaving it available would retain a passwordless login route and conflict with the new design. Existing old apps would need a controlled migration, not a silent server switch.
- Existing phone-only accounts use inconsistent phone representations. Audit/deduplicate and migrate to Egyptian E.164 auth phone while preserving local-format profile phone before release. Staff must not be converted.
- Reset must revoke other sessions, test provider delivery failures, expired/used codes, concurrent reset/signup and duplicate identities. A consumed code requires a fresh request after an account-write failure.
- No IP/device rate limiting exists yet. Transactional per-phone limits are not enough against distributed signup abuse.
- Customer native session persistence now uses flutter_secure_storage (Android Keystore/iOS Keychain); web previews keep sessions in memory only. Remember-off removes the saved token and prevents later SDK writes. Old plaintext session key is removed, not imported. Android backup is disabled. Staff session storage is unchanged. Tests use mock storage only, so native encrypted persistence still needs Android build/device verification. Biometrics remain a local UI/session gate, not a per-read cryptographic key unlock. Hardware and enrollment-change behavior remain release blockers.
- Fixed biometric gate loss when rebuilding the saved profile after password login. Gate now checks the persisted preference directly on boot; remember-off clears the preference.
- Android emulator screenshot requested by the user remains outstanding for this new design. Chrome mobile screenshot only so far.

- There is no iOS scaffold in the current project. Face ID requires iOS project setup, usage description, entitlements, signing and real-device validation before any iPhone support claim.
- Pre-login customer-auth endpoint now has verify_jwt=false in local configuration, since signup/reset have no user session. Existing production settings still require paired deployment and review.

## Latest local verification, 20:45 Cairo
- 40 Flutter tests pass; analyzer has info diagnostics only, no errors or warnings.
- SQL fixture also rejects NULL hashes and expired codes. Issuing and consuming use the same phone advisory lock to avoid superseding races inside challenge transactions.
- Screenshot inspections cover the full-height welcome and signup dialogs in Chrome at 412x915. Android evidence is still awaited from run 45239965675.
- iOS scaffold experiment is isolated at /tmp/othman-ios-seed, not integrated into this source. No iOS build or signing performed.

- Signup/recovery widget tests also pass at 320x640 with a simulated 280px keyboard inset; no Flutter overflow exceptions. These are layout tests, not proof of live provider behavior.

## Additional preparation, 20:46 Cairo
- Added supabase/audit_customer_auth_readonly.sql for a future private backend audit. It only reads role counts, normalized phone collisions and profile/auth ID links. It has not run on production and does not merge or alter accounts.
- customer-auth rejects oversized/invalid JSON, uses rejection sampling for uniform six-digit codes, and sets a ten-second provider timeout. TypeScript parse diagnostics: zero. Deno type checking and real provider integration remain unverified.

## Signup flow revision, 21:09 Cairo
- Signup collects name, phone and password before requesting WhatsApp OTP. Recovery collects phone and replacement password before OTP. The password stays only in the dialog memory until confirmation.
- Minimum password length is now 6, maximum 128. Numeric-only passwords are accepted. Short/numeric passwords are weaker; existing OTP phone rate limits and attempt caps remain, but do not protect the separate password-login route. Production Supabase password-login throttling/lockout must be verified before release.
- 42 Flutter tests pass, including numeric password and details-before-OTP regressions. No production deployment.

## Hardening pass, 22:33 Cairo (not deployed)
- verify-whatsapp-otp is retired: returns 410 unless the owner sets LEGACY_OTP_LOGIN_UNTIL (ISO date) for a bounded window for old apps. Even then it refuses non-customer roles. Old apps must update to the phone+password build.
- Reset now calls revoke_customer_sessions (deletes all auth sessions of that user), clears lockout counters, and reports a clear error if revocation fails.
- New customer-login edge function + migration 20261124_customer_auth_hardening.sql: 5 wrong passwords lock the account 15 min, 10 lock 60 min, counters clear on success or after 24h idle. The app now logs in through this function and then setSession. Deploy customer-login, customer-auth and both migrations together.
- Known limit: Supabase's own password endpoint is still reachable directly with the public anon key, so a guesser who bypasses the app is only limited by Supabase's built-in IP rate limits, not this lockout. Closing it needs the Supabase password-verification-attempt hook (plan-dependent, not set up) or an owner decision. Lockout can also be used to annoy a known phone number (temporary lock only; reset via WhatsApp OTP clears it).
- No IP/device limiting on the customer-login or OTP request routes yet.
- Tests: 42 Flutter tests pass, analyzer 123 info only. SQL tests pass (tool/test_customer_login_lockout.cjs, test_customer_auth_codes.cjs). Edge functions are not run against a real Supabase (no Deno, no project access).
