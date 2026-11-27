import 'package:flutter/material.dart';

/// Tema central do App Saúde.
///
/// Todas as telas devem buscar cores, espaçamentos e raios aqui, em vez de
/// escrever valores soltos (ex.: Color(0xFF...), EdgeInsets.all(13)).
class AppTheme {
  // ---------------------------------------------------------------------------
  // Paleta da marca (verde do logotipo) e Saúde Pública
  // Obs.: o nome "primaryTeal" foi mantido para não quebrar as telas que já o
  // usam; o valor agora segue o verde do logotipo.
  // ---------------------------------------------------------------------------
  static const Color primaryTeal = Color(0xFF0E6B38);
  static const Color primaryTealLight = Color(0xFFE3F3E9);
  static const Color primaryTealDark = Color(0xFF084D28);

  static const Color secondaryBlue = Color(0xFF0277BD);
  static const Color secondaryBlueLight = Color(0xFFE1F2FB);

  // Cores de gravidade / estratificação (UBS verde, UPA laranja, Emergência vermelho)
  static const Color emergencyRed = Color(0xFFC62828);
  static const Color emergencyRedLight = Color(0xFFFDECEC);

  static const Color urgencyAmber = Color(0xFFD84315);
  static const Color urgencyAmberLight = Color(0xFFFFF1E8);

  static const Color basicCareGreen = Color(0xFF2E7D32);
  static const Color basicCareGreenLight = Color(0xFFE8F5E9);

  // Superfícies e textos
  static const Color backgroundGrey = Color(0xFFF4F6F5);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color outline = Color(0xFFE3E7E5);
  static const Color textDark = Color(0xFF1B2421);
  static const Color textMuted = Color(0xFF5B6662);

  // ---------------------------------------------------------------------------
  // Espaçamentos (escala de 4) e raios
  // ---------------------------------------------------------------------------
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  /// Sombra suave padrão para cartões que "flutuam" sobre o fundo.
  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  // ---------------------------------------------------------------------------
  // Tipografia
  // ---------------------------------------------------------------------------
  static const TextTheme _textTheme = TextTheme(
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: textDark, height: 1.2),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: textDark),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textDark),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textDark),
    bodyLarge: TextStyle(fontSize: 16, color: textDark, height: 1.4),
    bodyMedium: TextStyle(fontSize: 14, color: textDark, height: 1.4),
    bodySmall: TextStyle(fontSize: 12, color: textMuted, height: 1.35),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
  );

  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: primaryTeal,
      primary: primaryTeal,
      secondary: secondaryBlue,
      error: emergencyRed,
      surface: surfaceWhite,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: backgroundGrey,
      textTheme: _textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryTeal,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.15,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: const BorderSide(color: outline),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryTeal,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFD5DBD8),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryTeal,
          side: const BorderSide(color: primaryTeal, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryTeal,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceWhite,
        selectedColor: primaryTealLight,
        checkmarkColor: primaryTealDark,
        side: const BorderSide(color: outline),
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusXl)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: textMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: primaryTeal, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        height: 68,
        indicatorColor: primaryTealLight,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? primaryTealDark : textMuted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primaryTealDark : textMuted,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusXl)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: primaryTeal),
      dividerTheme: const DividerThemeData(
        color: outline,
        thickness: 1,
        space: 24,
      ),
    );
  }
}
