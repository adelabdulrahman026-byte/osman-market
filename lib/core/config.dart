/// Central configuration for every external integration.
///
/// Nothing here is secret: production keys must be provided at build time via
/// `--dart-define`, e.g.
///
/// ```bash
/// flutter build apk --release \
///   --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=eyJ... \
///   --dart-define=PAYMENT_BASE_URL=https://pay.osmanmarket.com
/// ```
///
/// The app runs fully in **demo mode** when the values are empty, so the UI and
/// every flow can be reviewed before the backend is connected.
class AppConfig {
  AppConfig._();

  // ── Supabase ────────────────────────────────────────────────────────────
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static bool get hasSupabase =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;


  // ── WhatsApp Pilot (OTP delivery) ───────────────────────────────────────
  /// Kept in the Supabase Edge Function in production; the app never needs the
  /// token itself. These values are only used by the local mock.
  static const String whatsappPilotBaseUrl = String.fromEnvironment(
    'WHATSAPP_PILOT_BASE_URL',
    defaultValue: 'https://api.whatsapppilot.com',
  );
  static const String whatsappOtpFunction = String.fromEnvironment(
    'WHATSAPP_OTP_FUNCTION',
    defaultValue: 'whatsapp-otp',
  );
  static const String whatsappVerifyFunction = String.fromEnvironment(
    'WHATSAPP_VERIFY_FUNCTION',
    defaultValue: 'verify-whatsapp-otp',
  );

  // ── Payments (Fawry / cards) ────────────────────────────────────────────
  /// Your own gateway. It is called directly only when Supabase is not
  /// configured; otherwise the Edge Functions call it server-side.
  static const String paymentBaseUrl = String.fromEnvironment(
    'PAYMENT_BASE_URL',
    defaultValue: '',
  );
  static const String paymentPublicKey = String.fromEnvironment(
    'PAYMENT_PUBLIC_KEY',
  );
  static const String fawryMerchantCode = String.fromEnvironment(
    'FAWRY_MERCHANT_CODE',
  );
  static const String paymentAuthorizeFunction = String.fromEnvironment(
    'PAYMENT_AUTHORIZE_FUNCTION',
    defaultValue: 'payment-authorize',
  );
  /// Whether the mobile wallets (Vodafone / Orange / WE / Etisalat Cash) can
  /// actually take a payment.
  ///
  /// They cannot yet: PayMob's account has a card integration only, and a
  /// wallet needs its own integration id before the hosted page will offer
  /// one. Until that id is in the payment function, choosing the wallet must
  /// stop the order with a plain message instead of letting it through
  /// unpaid — the same hole the Osman Pay wallet had. Flip this to true in the
  /// same change that adds PAYMOB_WALLET_INTEGRATION_ID on the server.
  static const bool mobileWalletLive = false;

  static const String paymentCaptureFunction = String.fromEnvironment(
    'PAYMENT_CAPTURE_FUNCTION',
    defaultValue: 'payment-capture',
  );

  /// Cancelling a paid order is a refund, and only the server may do it: the
  /// app asks, the function refunds the card and answers with the amount.
  static const String cancelOrderFunction = String.fromEnvironment(
    'CANCEL_ORDER_FUNCTION',
    defaultValue: 'customer-cancel-order',
  );

  /// Where PayMob sends the browser when a payment attempt ends. The in-app
  /// checkout screen watches for this URL and closes itself when it appears.
  static String get paymentReturnUrl =>
      '$supabaseUrl/functions/v1/payment-return';

  // ── Social sign-up ──────────────────────────────────────────────────────
  /// Filled in only when the store has created its own OAuth apps. Empty means
  /// the sign-up screen explains what is missing instead of showing a button
  /// that cannot work.
  static const String googleClientId =
      String.fromEnvironment('GOOGLE_CLIENT_ID');

  /// The Facebook app that owns this package, and the shop's Web OAuth client
  /// of its Google project. Neither is a secret: the app id is printed in the
  /// manifest of every build and a Web client id is a public identifier.
  static const String facebookAppId = String.fromEnvironment(
    'FACEBOOK_APP_ID',
    defaultValue: '1712440700437146',
  );
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '83133569574-tmoukl6fe98qh5dbk156ag13me4t64ji.apps.googleusercontent.com',
  );

  static bool get googleSignInReady =>
      googleClientId.trim().isNotEmpty ||
      googleServerClientId.trim().endsWith('.apps.googleusercontent.com');
  static bool get facebookSignInReady => facebookAppId.trim().isNotEmpty;

  // ── Demo ────────────────────────────────────────────────────────────────
  static const String demoOtpCode = '1234';
  static const String demoPin = '1234';
  static bool get isDemo => !hasSupabase;

  /// Raster tiles for every map screen. The default is the OpenStreetMap
  /// standard style, drawn as it comes: no colour filter over it.
  static const String mapTileUrl = String.fromEnvironment('MAP_TILE_URL',
      defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png');

  static const String appName = 'عثمان ماركت';
  static const String supportPhone = '01000000000';
  static const String supportWhatsapp = '201000000000';

  /// Free delivery threshold in EGP.
  static const double freeDeliveryAt = 200;
  static const double deliveryFee = 12;

  /// How long an online payment hold stays valid before auto-release.
  static const Duration authorizationHold = Duration(minutes: 20);
}
