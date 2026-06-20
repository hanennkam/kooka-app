// lib/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── KOOKA! Brand Colours (ikut storyboard proposal) ─────────────────────────
class KookaColors {
  KookaColors._();

  // Primary — Teal family
  static const Color tealDark   = Color(0xFF0F5C4A);
  static const Color teal       = Color(0xFF1A8A70);
  static const Color tealMid    = Color(0xFF2DB896);
  static const Color tealLight  = Color(0xFFE1F5EE);

  // Accent — Orange family
  static const Color orange     = Color(0xFFE85D26);
  static const Color orangeMid  = Color(0xFFF4783D);
  static const Color orangeLight= Color(0xFFFFF0EA);

  // Warning — Amber
  static const Color amber      = Color(0xFFF5A623);
  static const Color amberLight = Color(0xFFFFF8E6);

  // Semantic
  static const Color success    = Color(0xFF27AE60);
  static const Color successBg  = Color(0xFFEAFAF1);
  static const Color error      = Color(0xFFE74C3C);
  static const Color errorBg    = Color(0xFFFDEDEC);

  // Neutrals
  static const Color charcoal   = Color(0xFF2C2C2A);
  static const Color gray       = Color(0xFF888780);
  static const Color grayLight  = Color(0xFFF1EFE8);
  static const Color offWhite   = Color(0xFFF8FDF9);
  static const Color white      = Color(0xFFFFFFFF);
}

// ─── KOOKA! Text Styles (Poppins sepanjang app) ───────────────────────────────
class KookaText {
  KookaText._();

  static TextStyle poppins({
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w400,
    Color color = KookaColors.charcoal,
    double? letterSpacing,
    double? height,
  }) =>
      GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  // ── Shorthand styles ikut storyboard (sizes bumped up for readability) ───

  // App bar title
  static TextStyle get appBarTitle => poppins(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: KookaColors.white,
      );

  // Dashboard greeting "Hai, Ahmad Suhaib!"
  static TextStyle get greeting => poppins(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        color: KookaColors.tealDark,
      );

  // Module tile label
  static TextStyle get tileLabel => poppins(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: KookaColors.white,
      );

  // Module tile subtitle
  static TextStyle get tileSub => poppins(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: KookaColors.white.withOpacity(0.85),
      );

  // Question text (Scene 4/8)
  static TextStyle get question => poppins(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: KookaColors.charcoal,
        height: 1.4,
      );

  // Answer button
  static TextStyle get answer => poppins(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: KookaColors.charcoal,
      );

  // Subject label e.g. "LITERASI — BAHASA MALAYSIA"
  static TextStyle get subjectLabel => poppins(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: KookaColors.teal,
        letterSpacing: 1.0,
      );

  // Body / narration text
  static TextStyle get body => poppins(
        fontSize: 19,
        fontWeight: FontWeight.w500,
        color: KookaColors.charcoal,
        height: 1.6,
      );

  // Caption / metadata
  static TextStyle get caption => poppins(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: KookaColors.gray,
      );
}

// ─── Module tile gradients (ikut storyboard 2×2 grid) ────────────────────────
class KookaGradients {
  KookaGradients._();

  // Module 1 — Quiz (Teal)
  static const LinearGradient quiz = LinearGradient(
    colors: [KookaColors.tealDark, KookaColors.tealMid],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Module 2 — Story (Orange)
  static const LinearGradient story = LinearGradient(
    colors: [KookaColors.orange, KookaColors.orangeMid],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Module 3 — Creative (Deep Red)
  static const LinearGradient creative = LinearGradient(
    colors: [Color(0xFFC0392B), Color(0xFFE74C3C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Module 4 — Dashboard (Dark slate)
  static const LinearGradient dashboard = LinearGradient(
    colors: [Color(0xFF2C3E50), Color(0xFF3D566E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Header gradient (teal — used on all screens)
  static const LinearGradient header = LinearGradient(
    colors: [KookaColors.tealDark, KookaColors.teal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ─── Global ThemeData ─────────────────────────────────────────────────────────
class KookaTheme {
  KookaTheme._();

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: KookaColors.teal,
          primary: KookaColors.teal,
          secondary: KookaColors.orange,
          background: KookaColors.offWhite,
          surface: KookaColors.white,
        ),
        scaffoldBackgroundColor: KookaColors.offWhite,
        textTheme: GoogleFonts.poppinsTextTheme(),

        // AppBar — teal gradient (applied per-screen via flexibleSpace)
        appBarTheme: AppBarTheme(
          backgroundColor: KookaColors.teal,
          foregroundColor: KookaColors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: KookaText.appBarTitle,
          iconTheme: const IconThemeData(color: KookaColors.white),
        ),

        // ElevatedButton — orange pill
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: KookaColors.orange,
            foregroundColor: KookaColors.white,
            elevation: 0,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 36),
            textStyle: KookaText.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        // OutlinedButton — teal border
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: KookaColors.teal,
            side: const BorderSide(color: KookaColors.teal, width: 2),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
            textStyle: KookaText.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Card
        cardTheme: CardThemeData(
          color: KookaColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: EdgeInsets.zero,
        ),
      );
}