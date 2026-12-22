import 'package:material_ui/material_ui.dart';

abstract final class GlowStage {
  static const stage = Color(0xFF111311);
  static const onStage = Color(0xFFF2F4F2);
  static const onStage2 = Color(0xFFB9C2BC);
  static const guideOk = Color(0xFF7FD6A4);
  static const guideWarn = Color(0xFFF6CF8C);
  static const guideError = Color(0xFFFFB4AB);
  static const stageThumbPlaceholder = Color(0xFF1B1D1B);
  static const thumbPlaceholder = stageThumbPlaceholder;
}

abstract final class GlowSpace {
  static const s4 = 4.0, s8 = 8.0, s12 = 12.0, s16 = 16.0, s24 = 24.0, s32 = 32.0;
}

abstract final class GlowRadius {
  static const m = 12.0, l = 20.0;
}

abstract final class GlowSize {
  static const trackWidth = 52.0, trackHeight = 32.0;
  static const staticSpinner = 0.75;
  static const icon = 24.0, target = 48.0, gap = GlowSpace.s8;
  static const preferredRating = 56.0, ratingHeight = 64.0, chip = 40.0;
  static const border = 1.0, pressScale = 0.98, noteThreshold = 0.8;
  static const primary = 56.0, field = 56.0, nav = 64.0;
  static const brandLarge = 48.0, illustration = 160.0;
  static const pinKey = 72.0, shutter = 72.0, spinner = 20.0;
  static const ringMin = 160.0, ringMax = 184.0, ringStroke = 10.0;
  static const arcMax = 360.0, arcRise = 112.0, arcEnd = 24.0, arcStroke = 4.0, node = 28.0;
  static const focus = 2.0, focusGap = 2.0;
  static const pressedAlpha = 0.10, disabledAlpha = 0.38;
  static const sheetFraction = 0.90;
}

abstract final class GlowWindow {
  static const medium = 600.0, expanded = 840.0;
  static const prose = 560.0, mediumPane = 640.0, dashboard = 720.0;
}

enum InkRole {
  bg,
  surface,
  surfaceAlt,
  outline,
  outlineStrong,
  scrim,
  text,
  text2,
  text3,
  accent,
  onAccent,
  accentContainer,
  onAccentContainer,
  error,
  errorContainer,
  onErrorContainer,
  warning,
  warningContainer,
  emergency,
  onEmergency,
  dawnContainer,
  onDawn,
  dawnStrong,
  duskContainer,
  onDusk,
  duskStrong,
}

const _pairs = <InkRole, (int, int)>{
  InkRole.bg: (0xFFF6F8F5, 0xFF101713),
  InkRole.surface: (0xFFFFFFFF, 0xFF19231D),
  InkRole.surfaceAlt: (0xFFEDF2EE, 0xFF202D25),
  InkRole.outline: (0xFFD5E0D7, 0xFF2F4136),
  InkRole.outlineStrong: (0xFF6B7E72, 0xFF7C9484),
  InkRole.scrim: (0x66000000, 0x99000000),
  InkRole.text: (0xFF17251E, 0xFFEDF5EF),
  InkRole.text2: (0xFF46594D, 0xFFA9BCAF),
  InkRole.text3: (0xFF5B6E62, 0xFF93A89A),
  InkRole.accent: (0xFF246B50, 0xFF9CD9B5),
  InkRole.onAccent: (0xFFFFFFFF, 0xFF102B20),
  InkRole.accentContainer: (0xFFDCEEE3, 0xFF1F3B2D),
  InkRole.onAccentContainer: (0xFF103826, 0xFFC4EED6),
  InkRole.error: (0xFFA12626, 0xFFFFB4AB),
  InkRole.errorContainer: (0xFFFBE4E1, 0xFF3E1F1D),
  InkRole.onErrorContainer: (0xFF7A1717, 0xFFFFB4AB),
  InkRole.warning: (0xFF805400, 0xFFF6CF8C),
  InkRole.warningContainer: (0xFFFAEBC8, 0xFF3A2D12),
  InkRole.emergency: (0xFF9B1C1C, 0xFFFFB4AB),
  InkRole.onEmergency: (0xFFFFFFFF, 0xFF3B0B0B),
  InkRole.dawnContainer: (0xFFFBEED5, 0xFF3A2E14),
  InkRole.onDawn: (0xFF4B3300, 0xFFF6DCA0),
  InkRole.dawnStrong: (0xFF9A5B00, 0xFFF0B455),
  InkRole.duskContainer: (0xFFE4E9F3, 0xFF1F2842),
  InkRole.onDusk: (0xFF1D2B47, 0xFFCAD5F3),
  InkRole.duskStrong: (0xFF4C5F94, 0xFF9DB2F0),
};

@immutable
final class GlowColors extends ThemeExtension<GlowColors> {
  GlowColors._(Map<InkRole, Color> values) : _values = Map.unmodifiable(values);
  final Map<InkRole, Color> _values;
  Color operator [](InkRole role) => _values[role]!;
  static GlowColors _make(bool darkMode) => GlowColors._({
    for (final e in _pairs.entries) e.key: Color(darkMode ? e.value.$2 : e.value.$1),
  });
  static final light = _make(false);
  static final dark = _make(true);

  Color get bg => this[InkRole.bg];
  Color get surface => this[InkRole.surface];
  Color get surfaceAlt => this[InkRole.surfaceAlt];
  Color get outline => this[InkRole.outline];
  Color get outlineStrong => this[InkRole.outlineStrong];
  Color get scrim => this[InkRole.scrim];
  Color get text => this[InkRole.text];
  Color get text2 => this[InkRole.text2];
  Color get text3 => this[InkRole.text3];
  Color get accent => this[InkRole.accent];
  Color get onAccent => this[InkRole.onAccent];
  Color get accentContainer => this[InkRole.accentContainer];
  Color get onAccentContainer => this[InkRole.onAccentContainer];
  Color get error => this[InkRole.error];
  Color get errorContainer => this[InkRole.errorContainer];
  Color get onErrorContainer => this[InkRole.onErrorContainer];
  Color get warning => this[InkRole.warning];
  Color get warningContainer => this[InkRole.warningContainer];
  Color get emergency => this[InkRole.emergency];
  Color get onEmergency => this[InkRole.onEmergency];
  Color get dawnContainer => this[InkRole.dawnContainer];
  Color get onDawn => this[InkRole.onDawn];
  Color get dawnStrong => this[InkRole.dawnStrong];
  Color get duskContainer => this[InkRole.duskContainer];
  Color get onDusk => this[InkRole.onDusk];
  Color get duskStrong => this[InkRole.duskStrong];

  @override
  GlowColors copyWith({Map<InkRole, Color> changes = const {}}) =>
      GlowColors._({..._values, ...changes});

  @override
  GlowColors lerp(covariant GlowColors? other, double t) {
    if (other == null) return this;
    return GlowColors._({for (final k in InkRole.values) k: Color.lerp(this[k], other[k], t)!});
  }
}

enum TypeRole {
  display,
  headline,
  stepTitle,
  title,
  titleSmall,
  body,
  bodySmall,
  label,
  caption,
  numeral,
  code,
}

@immutable
final class GlowType extends ThemeExtension<GlowType> {
  static const String? displayFamily = null;
  GlowType._(Map<TypeRole, TextStyle> data) : _data = Map.unmodifiable(data);
  final Map<TypeRole, TextStyle> _data;
  TextStyle operator [](TypeRole role) => _data[role]!;

  factory GlowType.system(GlowColors c) {
    TextStyle role(
      double size,
      double line,
      FontWeight weight,
      double tracking, {
      String? family,
      bool digits = false,
    }) => TextStyle(
      color: c.text,
      fontFamily: family,
      fontSize: size,
      height: line / size,
      fontWeight: weight,
      letterSpacing: tracking,
      fontFeatures: digits ? const [FontFeature.tabularFigures()] : null,
    );
    return GlowType._({
      TypeRole.display: role(32, 40, FontWeight.w600, -0.4, family: displayFamily),
      TypeRole.headline: role(24, 32, FontWeight.w600, -0.2, family: displayFamily),
      TypeRole.stepTitle: role(28, 36, FontWeight.w600, -0.2, family: displayFamily),
      TypeRole.title: role(20, 28, FontWeight.w600, 0),
      TypeRole.titleSmall: role(16, 24, FontWeight.w600, 0.1),
      TypeRole.body: role(16, 24, FontWeight.w400, 0),
      TypeRole.bodySmall: role(14, 20, FontWeight.w400, 0.1),
      TypeRole.label: role(14, 20, FontWeight.w500, 0.1),
      TypeRole.caption: role(12, 16, FontWeight.w500, 0.2),
      TypeRole.numeral: role(56, 64, FontWeight.w500, -0.5, digits: true),
      TypeRole.code: role(20, 28, FontWeight.w500, 1, family: 'monospace'),
    });
  }

  TextStyle tabular(TypeRole role) =>
      this[role].copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  TextTheme get material => TextTheme(
    displaySmall: this[TypeRole.display],
    headlineSmall: this[TypeRole.headline],
    headlineMedium: this[TypeRole.stepTitle],
    titleLarge: this[TypeRole.title],
    titleSmall: this[TypeRole.titleSmall],
    bodyLarge: this[TypeRole.body],
    bodyMedium: this[TypeRole.bodySmall],
    labelLarge: this[TypeRole.label],
    bodySmall: this[TypeRole.caption],
    displayLarge: this[TypeRole.numeral],
  );

  @override
  GlowType copyWith({Map<TypeRole, TextStyle> changes = const {}}) =>
      GlowType._({..._data, ...changes});

  @override
  GlowType lerp(covariant GlowType? other, double t) {
    if (other == null) return this;
    return GlowType._({
      for (final k in TypeRole.values) k: TextStyle.lerp(this[k], other[k], t)!,
    });
  }
}

extension GlowContext on BuildContext {
  GlowColors get ink => Theme.of(this).extension<GlowColors>()!;
  GlowType get type => Theme.of(this).extension<GlowType>()!;
  GlowMotion get motion => GlowMotion.of(this);
}

@immutable
final class GlowMotion {
  const GlowMotion({required this.reduce, required this.ceremoniesEnabled});
  final bool reduce;
  final bool ceremoniesEnabled;
  bool get ceremonies => ceremoniesEnabled && !reduce;

  static GlowMotion of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MotionScope>()!.motion;
  Duration duration(int ms) => reduce ? Duration.zero : Duration(milliseconds: ms);
  Duration get instant => Duration.zero;
  Duration get press => micro;
  Duration get release => micro;
  Duration get micro => duration(100);
  Duration get fast => duration(150);
  Duration get standard => duration(200);
  Duration get emphasized => duration(250);
  Duration get ceremonyS => ceremonies ? duration(400) : instant;
  Duration get ceremonyM => ceremonies ? duration(700) : instant;
  Duration get ceremonyL => ceremonies ? duration(1100) : instant;
  Duration get sheetEnter => duration(240);
  Duration get sheetExit => standard;
  static const cStandard = Cubic(0.2, 0, 0, 1);
  static const cEnter = Cubic(0.05, 0.7, 0.1, 1);
  static const cExit = Cubic(0.3, 0, 0.8, 0.15);
  static const cCeremony = Cubic(0.16, 1, 0.3, 1);
  static const cLinear = Curves.linear;
  static const sDrag = SpringDescription(mass: 1, stiffness: 420, damping: 34);
}

class MotionScope extends InheritedWidget {
  const MotionScope({super.key, required this.motion, required super.child});
  final GlowMotion motion;
  @override
  bool updateShouldNotify(MotionScope old) =>
      motion.reduce != old.motion.reduce ||
      motion.ceremoniesEnabled != old.motion.ceremoniesEnabled;
}

abstract final class GlowTheme {
  static final light = build(Brightness.light);
  static final dark = build(Brightness.dark);

  static final stage = build(
    Brightness.dark,
    palette: GlowColors.dark.copyWith(
      changes: const {
        InkRole.bg: GlowStage.stage,
        InkRole.surface: GlowStage.stage,
        InkRole.surfaceAlt: GlowStage.stageThumbPlaceholder,
        InkRole.text: GlowStage.onStage,
        InkRole.text2: GlowStage.onStage2,
        InkRole.text3: GlowStage.onStage2,
        InkRole.accent: GlowStage.onStage,
        InkRole.onAccent: GlowStage.stage,
        InkRole.outlineStrong: GlowStage.onStage2,
        InkRole.accentContainer: GlowStage.onStage2,
        InkRole.onAccentContainer: GlowStage.stage,
      },
    ),
  );

  static ThemeData build(Brightness brightness, {GlowColors? palette}) {
    final darkMode = brightness == Brightness.dark;
    final c = palette ?? (darkMode ? GlowColors.dark : GlowColors.light);
    final type = GlowType.system(c);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: c.onAccent,
      primaryContainer: c.accentContainer,
      onPrimaryContainer: c.onAccentContainer,
      secondary: c.accent,
      onSecondary: c.onAccent,
      secondaryContainer: c.accentContainer,
      onSecondaryContainer: c.onAccentContainer,
      surface: c.surface,
      onSurface: c.text,
      onSurfaceVariant: c.text2,
      surfaceContainer: c.surfaceAlt,
      surfaceContainerLowest: c.bg,
      surfaceContainerLow: c.surface,
      surfaceContainerHigh: c.surfaceAlt,
      surfaceContainerHighest: c.surfaceAlt,
      inverseSurface: c.text,
      onInverseSurface: c.bg,
      inversePrimary: darkMode ? GlowColors.light.accent : GlowColors.dark.accent,
      surfaceTint: Colors.transparent,
      outline: c.outlineStrong,
      outlineVariant: c.outline,
      scrim: c.scrim,
      error: c.error,
      onError: darkMode ? c.errorContainer : c.surface,
      errorContainer: c.errorContainer,
      onErrorContainer: c.onErrorContainer,
    );
    final small = RoundedRectangleBorder(borderRadius: BorderRadius.circular(GlowRadius.m));
    final large = RoundedRectangleBorder(borderRadius: BorderRadius.circular(GlowRadius.l));
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: [c, type],
      textTheme: type.material,
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      dividerColor: c.outline,
      focusColor: c.accent.withValues(alpha: .16),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accent.withValues(alpha: .24),
        selectionHandleColor: c.accent,
      ),
      shadowColor: Colors.transparent,
      splashFactory: NoSplash.splashFactory,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      applyElevationOverlayColor: false,
      iconTheme: IconThemeData(size: GlowSize.icon, color: c.text),
      appBarTheme: AppBarThemeData(
        backgroundColor: c.bg,
        foregroundColor: c.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          minimumSize: const Size.square(GlowSize.target),
          shape: small,
          elevation: 0,
          textStyle: type[TypeRole.label],
        ),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: large,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        shape: large,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBarrierColor: c.scrim,
        elevation: 0,
        modalElevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(GlowRadius.l)),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.surfaceAlt,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(GlowRadius.m),
          borderSide: BorderSide(color: c.accent, width: GlowSize.focus),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(GlowRadius.m),
          borderSide: BorderSide(color: c.outlineStrong),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.accentContainer,
        elevation: 0,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.accentContainer,
        elevation: 0,
      ),
    );
  }
}
