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
    fontFamily: 'Tajawal',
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
      .apply(fontFamily: 'Tajawal');
  return base.copyWith(
    textTheme: textTheme,
    // Dialog titles were rendering in white on the white dialog surface: the
    // text theme's plain TextStyles carry no colour and the dialog falls back
    // to a light default. Every AlertDialog title in the app was invisible.
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      titleTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        color: kInk,
        fontSize: 18,
        fontWeight: FontWeight.w900,
      ),
      contentTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        color: kInkSoft,
        fontSize: 13,
        height: 1.5,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: kInk,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontFamily: 'Tajawal',
        color: kInk,
        fontSize: 18,
        fontWeight: FontWeight.w900,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(
        fontFamily: 'Tajawal',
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
          fontFamily: 'Tajawal',
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
        elevation: 0,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: kBlue,
        textStyle: const TextStyle(
            fontFamily: 'Tajawal', fontWeight: FontWeight.w800),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kInk,
      contentTextStyle: const TextStyle(
        fontFamily: 'Tajawal',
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
        fontFamily: 'Tajawal',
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
