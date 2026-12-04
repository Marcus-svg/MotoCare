import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';

/// Paleta semântica do MotoCare inspirada em painéis TFT de motocicletas.
class MotoCarePalette extends ThemeExtension<MotoCarePalette> {
  const MotoCarePalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.accent,
    required this.accentSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.statusOk,
    required this.statusWarning,
    required this.statusOverdue,
    required this.statusUnknown,
  });

  static const MotoCarePalette dark = MotoCarePalette(
    background: Color(0xFF0F1115),
    surface: Color(0xFF1A1D24),
    surfaceElevated: Color(0xFF222631),
    border: Color(0xFF2A2E39),
    accent: Color(0xFFFF5722),
    accentSoft: Color(0x26FF5722),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF64748B),
    statusOk: Color(0xFF22C55E),
    statusWarning: Color(0xFFF59E0B),
    statusOverdue: Color(0xFFEF4444),
    statusUnknown: Color(0xFF94A3B8),
  );

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color accent;
  final Color accentSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color statusOk;
  final Color statusWarning;
  final Color statusOverdue;
  final Color statusUnknown;

  Color colorForStatus(String state) => switch (state) {
    'ok' => statusOk,
    'upcoming' => statusWarning,
    'overdue' => statusOverdue,
    _ => statusUnknown,
  };

  @override
  MotoCarePalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? accent,
    Color? accentSoft,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? statusOk,
    Color? statusWarning,
    Color? statusOverdue,
    Color? statusUnknown,
  }) {
    return MotoCarePalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      statusOk: statusOk ?? this.statusOk,
      statusWarning: statusWarning ?? this.statusWarning,
      statusOverdue: statusOverdue ?? this.statusOverdue,
      statusUnknown: statusUnknown ?? this.statusUnknown,
    );
  }

  @override
  MotoCarePalette lerp(ThemeExtension<MotoCarePalette>? other, double t) {
    if (other is! MotoCarePalette) return this;
    return MotoCarePalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      statusOk: Color.lerp(statusOk, other.statusOk, t)!,
      statusWarning: Color.lerp(statusWarning, other.statusWarning, t)!,
      statusOverdue: Color.lerp(statusOverdue, other.statusOverdue, t)!,
      statusUnknown: Color.lerp(statusUnknown, other.statusUnknown, t)!,
    );
  }
}

extension MotoCareThemeContext on BuildContext {
  MotoCarePalette get tft =>
      Theme.of(this).extension<MotoCarePalette>() ?? MotoCarePalette.dark;
}

/// Estilos tipográficos com suporte a números tabulares para instrumentos e valores.
abstract final class MotoCareText {
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static const TextStyle odometer = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w800,
    height: 1.05,
    letterSpacing: -1.0,
    color: Color(0xFFF8FAFC),
    fontFeatures: tabular,
  );

  static const TextStyle odometerUnit = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.1,
    color: Color(0xFF94A3B8),
  );

  static const TextStyle heroMoney = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -0.5,
    color: Color(0xFFF8FAFC),
    fontFeatures: tabular,
  );

  static const TextStyle kpi = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: Color(0xFFF8FAFC),
    fontFeatures: tabular,
  );

  static const TextStyle tabularBody = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: Color(0xFFF8FAFC),
    fontFeatures: tabular,
  );

  static const TextStyle tabularCaption = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: Color(0xFF94A3B8),
    fontFeatures: tabular,
  );

  static const TextStyle overline = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 1.2,
    color: Color(0xFF94A3B8),
  );
}

/// Tema Dark TFT do MotoCare, mantendo compatibilidade total com `carteira_design_system`.
abstract final class MotoCareTheme {
  static ThemeData dark() {
    const p = MotoCarePalette.dark;

    final scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: p.accent,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFF331B15),
      onPrimaryContainer: const Color(0xFFFFB49E),
      secondary: p.textSecondary,
      onSecondary: p.background,
      secondaryContainer: p.surfaceElevated,
      onSecondaryContainer: p.textPrimary,
      tertiary: const Color(0xFFFF8A50),
      onTertiary: p.background,
      surface: p.surface,
      onSurface: p.textPrimary,
      surfaceContainerLowest: p.background,
      surfaceContainerLow: const Color(0xFF14171D),
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surfaceElevated,
      surfaceContainerHighest: p.surfaceElevated,
      onSurfaceVariant: p.textSecondary,
      outline: p.border,
      outlineVariant: p.border,
      error: p.statusOverdue,
      onError: Colors.white,
      errorContainer: const Color(0xFF3A181B),
      onErrorContainer: const Color(0xFFFCA5A5),
    );

    final textTheme = AppTypography.textTheme.apply(
      bodyColor: p.textPrimary,
      displayColor: p.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      textTheme: textTheme,
      dividerColor: p.border,
      splashFactory: InkSparkle.splashFactory,
      extensions: [
        p,
        AppSemanticColors(
          income: p.statusOk,
          expense: p.statusOverdue,
          transfer: p.textSecondary,
          warning: p.statusWarning,
          muted: p.textSecondary,
        ),
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.titleLarge.copyWith(
          color: p.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.accent, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.statusOverdue),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.statusOverdue, width: 1.8),
        ),
        labelStyle: AppTypography.bodyMedium.copyWith(color: p.textSecondary),
        hintStyle: AppTypography.bodyMedium.copyWith(color: p.textMuted),
        prefixIconColor: p.textSecondary,
        suffixIconColor: p.textSecondary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: p.surfaceElevated,
          disabledForegroundColor: p.textMuted,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide(color: p.border),
          foregroundColor: p.textPrimary,
          textStyle: AppTypography.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          foregroundColor: p.accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppTypography.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
          foregroundColor: p.textSecondary,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.accent,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surfaceElevated,
        selectedColor: p.accentSoft,
        side: BorderSide(color: p.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: AppTypography.bodySmall.copyWith(
          color: p.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.surfaceElevated,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: p.textPrimary,
        ),
        actionTextColor: p.accent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: p.border),
        ),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 56,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        iconColor: p.textSecondary,
        textColor: p.textPrimary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : p.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.accent
              : p.surfaceElevated,
        ),
        trackOutlineColor: WidgetStatePropertyAll(p.border),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: const Color(0xFF475569),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: const Color(0xFF14171D),
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.accentSoft,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? p.accent
                : p.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? p.accent
                : p.textSecondary,
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.accent,
        linearTrackColor: p.surfaceElevated,
      ),
      dividerTheme: DividerThemeData(
        color: p.border,
        space: 1,
        thickness: 1,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: p.border),
        ),
      ),
    );
  }
}
