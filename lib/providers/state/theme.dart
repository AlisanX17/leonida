part of '../state.dart';

typedef DynamicColorSeeds = ({
  Color? lightSeed,
  Color? darkSeed,
  Color accentColor,
});

extension DynamicColorSeedsExt on DynamicColorSeeds {
  Color seedOf(Brightness brightness) =>
      switch (brightness) {
        Brightness.light => lightSeed,
        Brightness.dark => darkSeed,
      } ??
      accentColor;
}

@Riverpod(keepAlive: true)
class DynamicColor extends _$DynamicColor {
  @override
  DynamicColorSeeds build() {
    return (
      lightSeed: null,
      darkSeed: null,
      accentColor: const Color(defaultPrimaryColor),
    );
  }

  void seed({Color? lightSeed, Color? darkSeed, required Color accentColor}) {
    state = (
      lightSeed: lightSeed,
      darkSeed: darkSeed,
      accentColor: accentColor,
    );
  }
}

@riverpod
/// Leonida's two themes: Barbie (light) and Matte (dark).
final _barbie =
    seededColorScheme(
      seedColor: const Color(0xFFE0218A),
      brightness: Brightness.light,
      style: ColorStyle.vivid,
    ).copyWith(
      primary: const Color(0xFFD6187F),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFFFD1E8),
      onPrimaryContainer: const Color(0xFF5A0033),
      primaryFixed: const Color(0xFFFFD1E8),
      secondary: const Color(0xFFB83D8E),
      secondaryContainer: const Color(0xFFFFDDF0),
      onSecondaryContainer: const Color(0xFF5A0033),
      tertiary: const Color(0xFF8E4FD1),
      tertiaryContainer: const Color(0xFFEEDCFF),
      onTertiaryContainer: const Color(0xFF35105E),
      surface: const Color(0xFFFFF0F7),
      surfaceBright: const Color(0xFFFFFAFC),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFFFF8FB),
      surfaceContainer: const Color(0xFFFFE6F2),
      surfaceContainerHigh: const Color(0xFFFFDBEC),
      surfaceContainerHighest: const Color(0xFFFFD0E6),
      onSurface: const Color(0xFF3D0A25),
      onSurfaceVariant: const Color(0xFF8A3E66),
      outline: const Color(0xFFB96A94),
      outlineVariant: const Color(0xFFF5BFDA),
      inverseSurface: const Color(0xFF3D0A25),
      onInverseSurface: const Color(0xFFFFF0F7),
      inversePrimary: const Color(0xFFFF9ECF),
    );

final _matte =
    seededColorScheme(
      seedColor: const Color(0xFF8E8E93),
      brightness: Brightness.dark,
      style: ColorStyle.vivid,
    ).copyWith(
      primary: const Color(0xFFF2F2F2),
      onPrimary: const Color(0xFF0C0C0D),
      primaryContainer: const Color(0xFF2C2C2E),
      onPrimaryContainer: const Color(0xFFFFFFFF),
      primaryFixed: const Color(0xFFF2F2F2),
      secondary: const Color(0xFFBDBDC2),
      secondaryContainer: const Color(0xFF262628),
      onSecondaryContainer: const Color(0xFFF5F5F7),
      tertiary: const Color(0xFFD1D1D6),
      tertiaryContainer: const Color(0xFF303033),
      onTertiaryContainer: const Color(0xFFFFFFFF),
      surface: const Color(0xFF0C0C0D),
      surfaceBright: const Color(0xFF2C2C2E),
      surfaceContainerLowest: const Color(0xFF080809),
      surfaceContainerLow: const Color(0xFF131314),
      surfaceContainer: const Color(0xFF18181A),
      surfaceContainerHigh: const Color(0xFF202022),
      surfaceContainerHighest: const Color(0xFF2A2A2D),
      onSurface: const Color(0xFFF5F5F7),
      onSurfaceVariant: const Color(0xFFA1A1A6),
      outline: const Color(0xFF636366),
      outlineVariant: const Color(0xFF2C2C2E),
      inverseSurface: const Color(0xFFF5F5F7),
      onInverseSurface: const Color(0xFF0C0C0D),
      inversePrimary: const Color(0xFF48484A),
    );

ColorScheme genColorScheme(
  Ref ref,
  Brightness brightness, {
  Color? color,
  bool ignoreConfig = false,
  bool? pureBlack,
}) => brightness == Brightness.light ? _barbie : _matte;

@riverpod
({int light, int dark}) pageColors(Ref ref) {
  int of(Brightness brightness) => SurfaceLevel.page
      .colorOf(ref.watch(genColorSchemeProvider(brightness)))
      .toARGB32();
  return (light: of(Brightness.light), dark: of(Brightness.dark));
}

typedef WindowBlurRequest = ({bool enabled, Brightness brightness, Color tint});

@riverpod
WindowBlurRequest windowBlurRequest(Ref ref) {
  final enabled = ref.watch(
    themeSettingProvider.select((state) => state.sidebarBlur),
  );
  final brightness = ref.watch(currentBrightnessProvider);
  final colorScheme = ref.watch(genColorSchemeProvider(brightness));
  return (
    enabled: enabled,
    brightness: brightness,
    tint: colorScheme.surfaceContainer,
  );
}

@riverpod
Brightness currentBrightness(Ref ref) {
  final themeMode = ref.watch(
    themeSettingProvider.select((state) => state.themeMode),
  );
  final systemBrightness = ref.watch(systemBrightnessProvider);
  return switch (themeMode) {
    ThemeMode.system => systemBrightness,
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
  };
}

