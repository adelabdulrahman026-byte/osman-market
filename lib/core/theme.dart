import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ─────────────────────────────  Palette  ─────────────────────────────

const kInk = Color(0xFF0A1433);
const kInkSoft = Color(0xFF273455);
const kMuted = Color(0xFF7B89A6);
const kBlue = Color(0xFF1F5EFF);
const kBlue2 = Color(0xFF4C8DFF);
const kBlueDeep = Color(0xFF071B5C);
const kSky = Color(0xFF6FD4FF);
const kMint = Color(0xFF0FBE86);
const kAmber = Color(0xFFFFB020);
const kRose = Color(0xFFFF5470);
const kViolet = Color(0xFF8B5CF6);
const kBg = Color(0xFFF3F6FD);
const kCard = Colors.white;
const kLine = Color(0xFFE7EDF9);

const kHeroGradient = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: [Color(0xFF06154A), Color(0xFF1338B8), Color(0xFF2E6BFF)],
  stops: [0, .55, 1],
);

const kBlueGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF4C8DFF), Color(0xFF1F5EFF)],
);

const kMintGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF3FE0B0), Color(0xFF0FBE86)],
);

const kAmberGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFFD36B), Color(0xFFFFA51F)],
);

const kRoseGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFF8AA0), Color(0xFFFF4D6D)],
);

const kVioletGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFB794FF), Color(0xFF7C4DFF)],
);

/// The bottom bar's own row, matching the SizedBox in the shell's _NavBar.
const double kNavBarHeight = 62;

/// The offers strip that sits above the bar, on the shop front only.
const double kOfferBarHeight = 58;

/// Room to leave at the end of a page that scrolls under the shell's bar, so
/// the last card — or the button that finishes the screen — can be scrolled
/// clear of it and read whole.
///
/// The bar floats over the page (`extendBody: true`), so a page that ends with
/// a small gap has its last few dozen pixels hidden behind the bar and its
/// raised cart disc. This is that gap, measured rather than guessed.
double shellBottomRoom(BuildContext context, {bool offerBar = false}) {
  // Inside the shell the Scaffold reports the whole bottom area as the page's
  // padding, because the bar floats over the page (`extendBody`). That report
  // is larger than what actually covers the page, so trusting it left a band of
  // empty page above the bar — on the home screen, with the offers strip too,
  // about 120 logical pixels of nothing between the last row and the strip.
  //
  // What really covers the page is the bar, the offers strip when it is there,
  // and the device's own safe area. Reserve exactly that, plus a small gap.
  final safe = MediaQuery.viewPaddingOf(context).bottom;
  final bar = kNavBarHeight + 4 + (offerBar ? kOfferBarHeight : 0);
  return bar + safe + 20;
}

const kShadowSoft = <BoxShadow>[
  BoxShadow(color: Color(0x10122B6B), blurRadius: 26, offset: Offset(0, 12)),
];

const kShadowFloat = <BoxShadow>[
  BoxShadow(color: Color(0x24122B6B), blurRadius: 34, offset: Offset(0, 16)),
];

const kShadowBlue = <BoxShadow>[
  BoxShadow(color: Color(0x55215BFF), blurRadius: 26, offset: Offset(0, 12)),
];

// ─────────────────────────────  Theme  ─────────────────────────────

ThemeData buildAppTheme({bool isMerchant = false}) {
  final base = ThemeData(
    fontFamily: 'Cairo',
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: kBlue,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE4EDFF),
      onPrimaryContainer: kBlueDeep,
      secondary: kSky,
      onSecondary: kBlueDeep,
      surface: kCard,
      onSurface: kInk,
      error: kRose,
      onError: Colors.white,
      outline: kLine,
    ),
    scaffoldBackgroundColor: kBg,
  );

  // Every style below is a plain TextStyle, which replaces the family that
  // ThemeData(fontFamily:) put on the default styles, so the family is applied
  // again over the finished text theme. Without this the app silently renders
  // in the system font instead of Tajawal.
  final textTheme = base.textTheme
      .apply(bodyColor: kInk, displayColor: kInk)
      .copyWith(
        displaySmall: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w900,
          height: 1.2,
          letterSpacing: -.5,
        ),
        headlineMedium: const TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w900,
          height: 1.2,
          letterSpacing: -.4,
        ),
        headlineSmall: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w900,
          height: 1.25,
        ),
        titleLarge: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          height: 1.3,
        ),
        titleMedium: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          height: 1.35,
        ),
        bodyMedium: const TextStyle(fontSize: 13.5, height: 1.55),
        bodySmall: const TextStyle(fontSize: 11.5, color: kMuted),
        labelLarge: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      )
      .apply(fontFamily: 'Cairo')
      // copyWith above installs plain TextStyles with no colour, which threw
      // away the colours the first apply set. Without this second pass the
      // text falls back to a light default and renders white on white in
      // dropdowns, dialog titles and sheets.
      .apply(bodyColor: kInk, displayColor: kInk);
  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: kInk,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      // No colour here: the bar's own foregroundColor wins, so a dark bar
      // gets a white title. Cairo is taller than the old face, so the line
      // height is set explicitly or the title clips at the top.
      titleTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 18,
        height: 1.35,
        fontWeight: FontWeight.w900,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(
        fontFamily: 'Cairo',
        color: kMuted,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kBlue, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kRose),
      ),
      prefixIconColor: kMuted,
      suffixIconColor: kMuted,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kBlue,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
        elevation: 0,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: kBlue,
        textStyle:
            const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kInk,
      contentTextStyle: const TextStyle(
        fontFamily: 'Cairo',
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: kLine,
      thickness: 1,
      space: 1,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: kBlue,
      linearTrackColor: Color(0xFFE6EDFB),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white,
      side: const BorderSide(color: kLine),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      labelStyle: const TextStyle(
        fontFamily: 'Cairo',
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: kInk,
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(),
      },
    ),
  );
}

/// The red of a discount tag, and the green of what it saves.
const Color kDiscountRed = Color(0xFFB3261E);
const Color kSavingsGreen = Color(0xFF12874A);
