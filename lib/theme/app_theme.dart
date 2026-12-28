import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'macos_theme.dart';

/// Design tokens for the Time Trak UI. Read them with `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceHover;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color textSubtle;
  final Color glass;
  final Color glassBorder;

  /// Translucent card fill that lets the backdrop glow through.
  final Color glassFill;

  /// Light edge along the top of glass surfaces (the iOS "sheen").
  final Color glassHighlight;
  final Color shadow;

  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceHover,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.textSubtle,
    required this.glass,
    required this.glassBorder,
    required this.glassFill,
    required this.glassHighlight,
    required this.shadow,
  });

  // Signal colours, the same in both modes. Green is tracked work, amber is a
  // break, vermilion is the "now" hand and anything destructive.
  static const primary = Color(0xFF1C8560);
  static const violet = Color(0xFF75689B);
  static const cyan = Color(0xFF3E7CA8);
  static const success = primary;
  static const warning = Color(0xFFD08A1E);
  static const danger = Color(0xFFD8402F);
  static const now = danger;
  static const info = cyan;
  static const pink = Color(0xFFB0654C);
  static const idle = Color(0xFF8A928D);

  /// Categorical colours for charts, in a fixed order.
  static const chart = [
    Color(0xFF1C8560),
    Color(0xFFD08A1E),
    Color(0xFF3E7CA8),
    Color(0xFFB0654C),
    Color(0xFF75689B),
    Color(0xFF8E9A3B),
    Color(0xFF4FA3A0),
    Color(0xFF9C5A7B),
  ];

  static Color chartAt(int i) => chart[i % chart.length];

  static const dark = AppColors(
    background: Color(0xFF101312),
    surface: Color(0xFF181C1A),
    surfaceAlt: Color(0xFF212624),
    surfaceHover: Color(0xFF2A302D),
    border: Color(0xFF2F3633),
    text: Color(0xFFEDF0EC),
    textMuted: Color(0xFFA5AEA8),
    textSubtle: Color(0xFF7C8680),
    glass: Color(0xFF181C1A),
    glassBorder: Color(0xFF2F3633),
    glassFill: Color(0xFF181C1A),
    glassHighlight: Color(0x00000000),
    shadow: Color(0x00000000),
  );

  static const light = AppColors(
    background: Color(0xFFF1F3EF),
    surface: Color(0xFFFDFDFB),
    surfaceAlt: Color(0xFFEBEEE8),
    surfaceHover: Color(0xFFE1E5DD),
    border: Color(0xFFD5DAD1),
    text: Color(0xFF161A18),
    textMuted: Color(0xFF555E58),
    textSubtle: Color(0xFF757E78),
    glass: Color(0xFFFDFDFB),
    glassBorder: Color(0xFFD5DAD1),
    glassFill: Color(0xFFFDFDFB),
    glassHighlight: Color(0x00FFFFFF),
    shadow: Color(0x00000000),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceAlt: l(surfaceAlt, other.surfaceAlt),
      surfaceHover: l(surfaceHover, other.surfaceHover),
      border: l(border, other.border),
      text: l(text, other.text),
      textMuted: l(textMuted, other.textMuted),
      textSubtle: l(textSubtle, other.textSubtle),
      glass: l(glass, other.glass),
      glassBorder: l(glassBorder, other.glassBorder),
      glassFill: l(glassFill, other.glassFill),
      glassHighlight: l(glassHighlight, other.glassHighlight),
      shadow: l(shadow, other.shadow),
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

abstract final class AppRadius {
  static const sm = 4.0;
  static const md = 6.0;
  static const lg = 8.0;
  static const xl = 12.0;
}

extension BarlowWeight on TextStyle {
  /// The real cut of this weight. google_fonts picks the font file when a
  /// style is made, so `copyWith(fontWeight:)` would only smear the old one.
  TextStyle weight(FontWeight w) =>
      GoogleFonts.barlow(textStyle: this, fontWeight: w);
}

abstract final class AppTheme {
  static ThemeData get dark => _build(Brightness.dark, AppColors.dark);
  static ThemeData get light => _build(Brightness.light, AppColors.light);

  /// Large condensed numerals for clocks and totals.
  static TextStyle figures({required double size, Color? color}) =>
      GoogleFonts.barlowCondensed(
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.05,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextTheme _text(Color body, Color muted) {
    final base = GoogleFonts.barlowTextTheme();
    TextStyle? display(TextStyle? s) => GoogleFonts.barlowSemiCondensed(
      textStyle: s,
      fontWeight: FontWeight.w600,
      color: body,
      letterSpacing: -0.2,
    );
    return base
        .copyWith(
          displayLarge: display(
            base.displayLarge?.copyWith(fontSize: 44, height: 1.1),
          ),
          displayMedium: display(
            base.displayMedium?.copyWith(fontSize: 30, height: 1.15),
          ),
          displaySmall: display(
            base.displaySmall?.copyWith(fontSize: 24, height: 1.2),
          ),
          headlineLarge: display(base.headlineLarge?.copyWith(fontSize: 28)),
          headlineMedium: display(base.headlineMedium?.copyWith(fontSize: 22)),
          headlineSmall: display(base.headlineSmall?.copyWith(fontSize: 19)),
          titleLarge: base.titleLarge
              ?.weight(FontWeight.w600)
              .copyWith(fontSize: 17, letterSpacing: -0.2),
          titleMedium: base.titleMedium
              ?.weight(FontWeight.w600)
              .copyWith(fontSize: 16),
          titleSmall: base.titleSmall
              ?.weight(FontWeight.w600)
              .copyWith(fontSize: 15),
          bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 1.45),
          bodyMedium: base.bodyMedium?.copyWith(fontSize: 14.5, height: 1.4),
          bodySmall: base.bodySmall?.copyWith(fontSize: 13, color: muted),
          labelLarge: base.labelLarge
              ?.weight(FontWeight.w600)
              .copyWith(fontSize: 14),
          labelMedium: base.labelMedium
              ?.weight(FontWeight.w600)
              .copyWith(fontSize: 13, letterSpacing: 0.2),
          labelSmall: base.labelSmall
              ?.weight(FontWeight.w600)
              .copyWith(fontSize: 12, letterSpacing: 0),
        )
        .apply(bodyColor: body, displayColor: body);
  }

  static ThemeData _build(Brightness brightness, AppColors c) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primary.withValues(alpha: 0.18),
      onPrimaryContainer: isDark ? const Color(0xFF8FD3B6) : AppColors.primary,
      secondary: AppColors.violet,
      onSecondary: Colors.white,
      tertiary: AppColors.cyan,
      onTertiary: Colors.black,
      error: AppColors.danger,
      onError: Colors.white,
      surface: c.surface,
      onSurface: c.text,
      onSurfaceVariant: c.textMuted,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceAlt,
      surfaceContainerHighest: c.surfaceHover,
      outline: c.border,
      outlineVariant: c.border,
      shadow: c.shadow,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    final text = _text(c.text, c.textMuted);

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: c.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      textTheme: text,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: c.textMuted, size: 20),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        foregroundColor: c.text,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: c.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.text,
          side: BorderSide(color: c.border),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? const Color(0xFF6CC5A0) : AppColors.primary,
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: c.textMuted, shape: shape),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceAlt,
        hintStyle: text.bodyMedium?.copyWith(color: c.textSubtle),
        labelStyle: text.bodyMedium?.copyWith(color: c.textMuted),
        prefixIconColor: c.textMuted,
        suffixIconColor: c.textMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.danger),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceAlt,
        selectedColor: AppColors.primary.withValues(alpha: 0.2),
        side: BorderSide(color: c.border),
        labelStyle: text.labelMedium?.copyWith(color: c.text),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.text,
        unselectedLabelColor: c.textMuted,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        overlayColor: WidgetStatePropertyAll(
          AppColors.primary.withValues(alpha: 0.08),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(color: c.border),
        ),
        titleTextStyle: text.headlineSmall,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surfaceAlt,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: c.border),
        ),
        textStyle: text.bodyMedium,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(c.surfaceAlt),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(color: c.border),
            ),
          ),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF39413D) : const Color(0xFF161A18),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: text.bodySmall?.copyWith(color: Colors.white),
        waitDuration: const Duration(milliseconds: 400),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? const Color(0xFF39413D)
            : const Color(0xFF161A18),
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : c.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.primary
              : c.surfaceHover,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.primary,
        inactiveTrackColor: c.surfaceHover,
        thumbColor: Colors.white,
        overlayColor: AppColors.primary.withValues(alpha: 0.15),
        trackHeight: 5,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: c.surfaceHover,
        circularTrackColor: Colors.transparent,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textMuted,
        textColor: c.text,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStatePropertyAll(text.labelSmall),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? AppColors.primary
                : c.textMuted,
          ),
        ),
        height: 68,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(c.textSubtle.withValues(alpha: 0.4)),
        radius: const Radius.circular(8),
        thickness: const WidgetStatePropertyAll(6),
      ),
      extensions: [
        c,
        // Older widgets still read these.
        MacOSThemeColors(sidebarColor: c.surface, separatorColor: c.border),
      ],
    );
  }
}

/// Appearance preferences, persisted across launches: light / dark /
/// system theme, and whether decorative motion (3D tilt, spinning and
/// drifting effects) is reduced.
class ThemeController extends ChangeNotifier {
  static const _key = 'theme_mode';
  static const _motionKey = 'reduced_motion';
  ThemeMode _mode = ThemeMode.dark;
  bool _reducedMotion = false;

  /// Set once the user picks a theme, so the slower restore cannot undo it.
  bool _chosen = false;

  ThemeMode get mode => _mode;
  bool get reducedMotion => _reducedMotion;

  ThemeController() {
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      final mode = _chosen
          ? null
          : ThemeMode.values.where((m) => m.name == saved).firstOrNull;
      final reduced = prefs.getBool(_motionKey) ?? false;
      if ((mode != null && mode != _mode) || reduced != _reducedMotion) {
        _mode = mode ?? _mode;
        _reducedMotion = reduced;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode && _chosen) return;
    _chosen = true;
    _mode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, mode.name);
    } catch (_) {}
  }

  Future<void> setReducedMotion(bool value) async {
    if (value == _reducedMotion) return;
    _reducedMotion = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_motionKey, value);
    } catch (_) {}
  }

  /// Flips between light and dark, resolving "system" first.
  void toggle(Brightness current) =>
      setMode(current == Brightness.dark ? ThemeMode.light : ThemeMode.dark);

  /// `MaterialApp.builder`: applies the reduced-motion choice app-wide by
  /// setting the same flag the OS "reduce motion" setting sets.
  Widget applyMotion(BuildContext context, Widget? child) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        disableAnimations: media.disableAnimations || _reducedMotion,
      ),
      child: child ?? const SizedBox.shrink(),
    );
  }
}
