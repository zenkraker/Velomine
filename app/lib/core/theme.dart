import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'tokens.dart';

// The Velomine visual language (the Stitch project Velomine Design System). Every colour below is a token in
// docs/design/tokens.json, Night first; test/design_tokens_test.dart keeps the two equal.

// Night.
const asphalt = Color(0xFF0E0F0C);
const graphite = Color(0xFF22241F);
const volt = Color(0xFFD4F23A);
const tailLight = Color(0xFFFF7A3D);
const mist = Color(0xFFE9EBE4);

// Day.
const cloudDancer = Color(0xFFF0EEE9);
const olive = Color(0xFF4E6300);
const ironOxide = Color(0xFFB24A22);
const forestInk = Color(0xFF18201E);

/// The colour theme the rider picks in Profile (Color theme), on top of Night or Day: `color.palettes` in
/// docs/design/tokens.json. Volt is the default and the tokens' own values.
enum Palette {
  volt(_voltNight, _voltDay),
  road(_roadNight, _roadDay),
  gravel(_gravelNight, _gravelDay),
  mtb(_mtbNight, _mtbDay);

  const Palette(this._night, this._day);

  final _Swatch _night;
  final _Swatch _day;

  /// The dot beside the palette's name in the picker: its accent, the same by night and by day.
  Color get swatchColor => _night.accent;
}

/// The colours a palette changes, for one of Night or Day. Every other token (map, series) is Volt's.
@immutable
class _Swatch {
  const _Swatch({
    required this.canvas,
    required this.card,
    required this.cardRaised,
    required this.hairline,
    required this.track,
    required this.ink,
    required this.inkMuted,
    required this.accent,
    required this.onAccent,
    required this.accentStrong,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.barMuted,
    required this.signal,
    required this.signalSoft,
    required this.warning,
    required this.danger,
    this.outline,
    this.cardLow,
  });

  final Color canvas;
  final Color card;
  final Color cardRaised;
  final Color hairline;
  final Color track;
  final Color ink;
  final Color inkMuted;
  final Color accent;
  final Color onAccent;
  final Color accentStrong;
  final Color accentSoft;
  final Color onAccentSoft;
  final Color barMuted;
  final Color signal;
  final Color signalSoft;
  final Color warning;
  final Color danger;

  /// Material slots with no token: Volt keeps its own; the other palettes take the midpoint
  /// of ink-muted and hairline, and (by night) of canvas and card.
  final Color? outline;
  final Color? cardLow;
}

const _voltNight = _Swatch(
  canvas: asphalt,
  card: graphite,
  cardRaised: Color(0xFF2C2F28),
  hairline: Color(0xFF3A3D34),
  track: Color(0xFF2C2F28),
  ink: mist,
  inkMuted: Color(0xFFA6AA9E),
  accent: volt,
  onAccent: asphalt,
  accentStrong: volt,
  accentSoft: Color(0xFF3A3D34),
  onAccentSoft: volt,
  barMuted: Color(0xFF6E7F25),
  signal: tailLight,
  signalSoft: Color(0xFF3D2416),
  warning: Color(0xFFFFC94D),
  danger: Color(0xFFFF6F4F),
  outline: Color(0xFF6B6F63),
  cardLow: Color(0xFF181A15),
);

const _voltDay = _Swatch(
  canvas: cloudDancer,
  card: Colors.white,
  cardRaised: Color(0xFFF7F5F1),
  hairline: Color(0xFFE0DDD5),
  track: Color(0xFFECEAE4),
  ink: forestInk,
  inkMuted: Color(0xFF5C625E),
  accent: volt,
  onAccent: asphalt,
  accentStrong: olive,
  accentSoft: Color(0xFFEEF6CC),
  onAccentSoft: Color(0xFF2E3A00),
  barMuted: Color(0xFF8A9A55),
  signal: ironOxide,
  signalSoft: Color(0xFFFBE6DC),
  warning: Color(0xFF7A5C00),
  danger: Color(0xFFB3261E),
  outline: Color(0xFF8A8F8A),
);

// Road · Carbon Navy.
const _roadNight = _Swatch(
  canvas: Color(0xFF061224),
  card: Color(0xFF0F2036),
  cardRaised: Color(0xFF1A2B41),
  hairline: Color(0xFF2B3E57),
  track: Color(0xFF1A2B41),
  ink: Color(0xFFDCE8FF),
  inkMuted: Color(0xFF96ABC9),
  accent: Color(0xFF00EBD6),
  onAccent: Color(0xFF002420),
  accentStrong: Color(0xFF5CF7E8),
  accentSoft: Color(0xFF003D37),
  onAccentSoft: Color(0xFF5CF7E8),
  barMuted: Color(0xFF007A6F),
  signal: Color(0xFFFF8A61),
  signalSoft: Color(0xFF421A0B),
  warning: Color(0xFFFFD152),
  danger: Color(0xFFFF756B),
);

const _roadDay = _Swatch(
  canvas: Color(0xFFEFF3FF),
  card: Colors.white,
  cardRaised: Color(0xFFF7F9FF),
  hairline: Color(0xFFD4E3FF),
  track: Color(0xFFE2ECFF),
  ink: Color(0xFF0B1C31),
  inkMuted: Color(0xFF4D5D73),
  accent: Color(0xFF00EBD6),
  onAccent: Color(0xFF002420),
  accentStrong: Color(0xFF006B61),
  accentSoft: Color(0xFFCCF7F2),
  onAccentSoft: Color(0xFF004D45),
  barMuted: Color(0xFF2BA69A),
  signal: Color(0xFFAA3602),
  signalSoft: Color(0xFFFDE6DE),
  warning: Color(0xFF7A5800),
  danger: Color(0xFFBA1A1A),
);

// Gravel · Umber Stone.
const _gravelNight = _Swatch(
  canvas: Color(0xFF1C1105),
  card: Color(0xFF2A1D0F),
  cardRaised: Color(0xFF352718),
  hairline: Color(0xFF524534),
  track: Color(0xFF352718),
  ink: Color(0xFFF6DEC7),
  inkMuted: Color(0xFFC9B29A),
  accent: Color(0xFFFF642E),
  onAccent: Color(0xFF1F0700),
  accentStrong: Color(0xFFFF9673),
  accentSoft: Color(0xFF4A1A08),
  onAccentSoft: Color(0xFFFF9673),
  barMuted: Color(0xFF8C3214),
  signal: Color(0xFFFF9B82),
  signalSoft: Color(0xFF541A0B),
  warning: Color(0xFFFFD152),
  danger: Color(0xFFFF8273),
);

const _gravelDay = _Swatch(
  canvas: Color(0xFFFFF1E6),
  card: Colors.white,
  cardRaised: Color(0xFFFFF8F4),
  hairline: Color(0xFFECD5BF),
  track: Color(0xFFF5E4D4),
  ink: Color(0xFF25190B),
  inkMuted: Color(0xFF5E4E3D),
  accent: Color(0xFFFF642E),
  onAccent: Color(0xFF1F0700),
  accentStrong: Color(0xFFBD3500),
  accentSoft: Color(0xFFFFE3D8),
  onAccentSoft: Color(0xFF8F2400),
  barMuted: Color(0xFFE06840),
  signal: Color(0xFFA43C24),
  signalSoft: Color(0xFFFFE4DD),
  warning: Color(0xFF795900),
  danger: Color(0xFFBA1A1A),
);

// MTB · Alpine Pine.
const _mtbNight = _Swatch(
  canvas: Color(0xFF00170F),
  card: Color(0xFF02251A),
  cardRaised: Color(0xFF0E3024),
  hairline: Color(0xFF25473A),
  track: Color(0xFF0E3024),
  ink: Color(0xFFD4F2E3),
  inkMuted: Color(0xFF8FB8A4),
  accent: Color(0xFF9EFF00),
  onAccent: Color(0xFF0B2100),
  accentStrong: Color(0xFF9EFF00),
  accentSoft: Color(0xFF1C3D00),
  onAccentSoft: Color(0xFF9EFF00),
  barMuted: Color(0xFF4B7800),
  signal: Color(0xFFFF9B7A),
  signalSoft: Color(0xFF4A1B0A),
  warning: Color(0xFFFFD152),
  danger: Color(0xFFFF7E70),
);

const _mtbDay = _Swatch(
  canvas: Color(0xFFE7FFF2),
  card: Colors.white,
  cardRaised: Color(0xFFF4FFF9),
  hairline: Color(0xFFC6EBD9),
  track: Color(0xFFD8F5E6),
  ink: Color(0xFF002116),
  inkMuted: Color(0xFF3B574B),
  accent: Color(0xFF9EFF00),
  onAccent: Color(0xFF0B2100),
  accentStrong: Color(0xFF386600),
  accentSoft: Color(0xFFDCF7B5),
  onAccentSoft: Color(0xFF274700),
  barMuted: Color(0xFF69A300),
  signal: Color(0xFFAA3602),
  signalSoft: Color(0xFFFDE6DE),
  warning: Color(0xFF805600),
  danger: Color(0xFFBA1A1A),
);

/// Colours the app draws with itself (cards, charts, maps, wear), one set per theme, so they stay readable on
/// either. Each field is the token of the same name in docs/design/tokens.json.
@immutable
class VelomineColors extends ThemeExtension<VelomineColors> {
  const VelomineColors({
    required this.accent,
    required this.onAccent,
    required this.accentStrong,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.cardRaised,
    required this.glass,
    required this.track,
    required this.barMuted,
    required this.signal,
    required this.signalSoft,
    required this.warning,
    required this.mapGround,
    required this.mapRoad,
    required this.routeGlow,
    required this.route,
    required this.finish,
    required this.halo,
    required this.wearOk,
    required this.wearSoon,
    required this.series,
  });

  /// Volt as a fill: the main action. Text on it is [onAccent].
  final Color accent;
  final Color onAccent;

  /// The accent as text or a mark: links, the current bar, gauge arcs. Olive by day, so it reads on white.
  final Color accentStrong;

  /// The ground of a selected item and the text on it.
  final Color accentSoft;
  final Color onAccentSoft;

  /// A hovered row or an inset block inside a card.
  final Color cardRaised;

  /// Floating elements only: the nav pill, sheets, the info card over a map.
  final Color glass;

  /// The empty part of a gauge or progress bar.
  final Color track;

  /// Past periods beside the current one in a bar chart.
  final Color barMuted;

  /// A state that asks for care (go easy); the ground of a chip that carries it.
  final Color signal;
  final Color signalSoft;
  final Color warning;

  /// The dimmed map and its roads, and the blurred stroke under the route.
  final Color mapGround;
  final Color mapRoad;
  final Color routeGlow;

  /// The route line, its finish and the pale edge around markers, so they stand out on any map tile.
  final Color route;
  final Color finish;
  final Color halo;
  final Color wearOk;
  final Color wearSoon;

  /// One colour per chart, so a signal looks the same wherever it appears.
  final Map<String, Color> series;

  /// The app's themes carry these; any other theme (a screen shown on its own) gets the set for its brightness.
  static VelomineColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<VelomineColors>() ??
        (theme.brightness == Brightness.dark ? night : day);
  }

  static const night = VelomineColors(
    accent: volt,
    onAccent: asphalt,
    accentStrong: volt,
    accentSoft: Color(0xFF3A3D34),
    onAccentSoft: volt,
    cardRaised: Color(0xFF2C2F28),
    glass: Color(0xD122241F),
    track: Color(0xFF2C2F28),
    barMuted: Color(0xFF6E7F25),
    signal: tailLight,
    signalSoft: Color(0xFF3D2416),
    warning: Color(0xFFFFC94D),
    mapGround: Color(0xFF15170F),
    mapRoad: Color(0xFF2E3128),
    routeGlow: Color(0x73D4F23A),
    route: volt,
    finish: tailLight,
    halo: asphalt,
    wearOk: volt,
    wearSoon: Color(0xFFFFC94D),
    series: {
      'elevation': Color(0xFFA6AA9E),
      'speed': volt,
      'power': tailLight,
      'estimatedpower': Color(0xFFFFB98C),
      'heartrate': Color(0xFFFF6F4F),
      'cadence': Color(0xFF9CC3E6),
      'wprime': Color(0xFFC792EA),
    },
  );

  static const day = VelomineColors(
    accent: volt,
    onAccent: asphalt,
    accentStrong: olive,
    accentSoft: Color(0xFFEEF6CC),
    onAccentSoft: Color(0xFF2E3A00),
    cardRaised: Color(0xFFF7F5F1),
    glass: Color(0xC7FFFFFF),
    track: Color(0xFFECEAE4),
    barMuted: Color(0xFF8A9A55),
    signal: ironOxide,
    signalSoft: Color(0xFFFBE6DC),
    warning: Color(0xFF7A5C00),
    mapGround: Color(0xFFE4E1D9),
    mapRoad: Colors.white,
    routeGlow: Color(0xD9D4F23A),
    route: olive,
    finish: ironOxide,
    halo: Colors.white,
    wearOk: olive,
    wearSoon: Color(0xFF7A5C00),
    series: {
      'elevation': Color(0xFF6B7A7C),
      'speed': Color(0xFF0F4C4A),
      'power': ironOxide,
      'estimatedpower': Color(0xFFC98A6B),
      'heartrate': Color(0xFFB3261E),
      'cadence': Color(0xFF7A5C00),
      'wprime': Color(0xFF8E44AD),
    },
  );

  /// The set for a palette's [s]watch: the route and wear follow its accent, the finish its signal; the map and
  /// the chart series stay Volt's, so a signal looks the same in every palette. For Volt this is [night] or [day].
  factory VelomineColors._from(_Swatch s, {required bool night}) {
    final volt = night ? VelomineColors.night : VelomineColors.day;
    return VelomineColors(
      accent: s.accent,
      onAccent: s.onAccent,
      accentStrong: s.accentStrong,
      accentSoft: s.accentSoft,
      onAccentSoft: s.onAccentSoft,
      cardRaised: s.cardRaised,
      // glass: the card at 82 % by night, 78 % by day; route-glow: the accent at 45 % and 85 % (tokens.json).
      glass: s.card.withAlpha(night ? 0xD1 : 0xC7),
      track: s.track,
      barMuted: s.barMuted,
      signal: s.signal,
      signalSoft: s.signalSoft,
      warning: s.warning,
      mapGround: volt.mapGround,
      mapRoad: volt.mapRoad,
      routeGlow: s.accent.withAlpha(night ? 0x73 : 0xD9),
      route: s.accentStrong,
      finish: s.signal,
      halo: night ? s.canvas : Colors.white,
      wearOk: s.accentStrong,
      wearSoon: s.warning,
      series: volt.series,
    );
  }

  @override
  VelomineColors copyWith() => this;

  @override
  VelomineColors lerp(VelomineColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// The `fontFeatures` that make a number sit in its column: a table cell, a stat, a clock. Every style the
/// theme builds carries them, and a style built by hand adds them with `copyWith(fontFeatures: tabularFigures)`.
const tabularFigures = <FontFeature>[FontFeature.tabularFigures()];

/// `shadow-float`: the one shadow of everything that floats over the page (pill, map card, sheets).
List<BoxShadow> floatShadowOf(BuildContext context) => [
  BoxShadow(
    color: Theme.of(context).brightness == Brightness.dark
        ? Colors.black.withValues(alpha: AppShadow.nightAlpha)
        : forestInk.withValues(alpha: AppShadow.dayAlpha),
    blurRadius: AppShadow.blur,
    offset: const Offset(0, AppShadow.offsetY),
  ),
];

/// The styles the text theme has no slot for: a stat card's one big number, a secondary number, the
/// navigation label, which is not Material's `labelLarge` 14 (`docs/design/tokens.json`, *nav-label*).
@immutable
class VelomineText extends ThemeExtension<VelomineText> {
  const VelomineText({
    required this.kpi,
    required this.kpiMobile,
    required this.pageTitleMobile,
    required this.stat,
    required this.navLabel,
    required this.brand,
  });

  /// The one big number of a stat card: regular weight, size makes it stand out.
  final TextStyle kpi;

  /// [kpi] below 600 dp (`kpi-mobile`): 32/36.
  final TextStyle kpiMobile;

  /// The large page title below 600 dp (`page-title-mobile`): the display face at 32/36.
  final TextStyle pageTitleMobile;

  /// [kpi] or [kpiMobile] for a window [width] wide.
  TextStyle kpiFor(double width) =>
      width < AppBreakpoint.compactWidth ? kpiMobile : kpi;

  /// A secondary number: a gauge's centre, a value in a list row.
  final TextStyle stat;

  /// A nav pill and sidebar label: 15, medium, never squeezed.
  final TextStyle navLabel;

  /// The wordmark at the top of the expanded sidebar and above every signed-out screen (`brand`): the display face at 26/28.
  final TextStyle brand;

  static VelomineText of(BuildContext context) =>
      Theme.of(context).extension<VelomineText>() ?? _fallback;

  static const _fallback = VelomineText(
    kpi: TextStyle(fontSize: 40, height: 44 / 40, fontWeight: FontWeight.w400),
    kpiMobile: TextStyle(
      fontSize: 32,
      height: 36 / 32,
      fontWeight: FontWeight.w400,
    ),
    pageTitleMobile: TextStyle(
      fontSize: 32,
      height: 36 / 32,
      fontWeight: FontWeight.w600,
    ),
    stat: TextStyle(fontSize: 24, height: 28 / 24, fontWeight: FontWeight.w500),
    navLabel: TextStyle(
      fontSize: 15,
      height: 20 / 15,
      fontWeight: FontWeight.w500,
    ),
    brand: TextStyle(
      fontSize: 26,
      height: 28 / 26,
      fontWeight: FontWeight.w500,
    ),
  );

  @override
  VelomineText copyWith({
    TextStyle? kpi,
    TextStyle? kpiMobile,
    TextStyle? pageTitleMobile,
    TextStyle? stat,
    TextStyle? navLabel,
    TextStyle? brand,
  }) => VelomineText(
    kpi: kpi ?? this.kpi,
    kpiMobile: kpiMobile ?? this.kpiMobile,
    pageTitleMobile: pageTitleMobile ?? this.pageTitleMobile,
    stat: stat ?? this.stat,
    navLabel: navLabel ?? this.navLabel,
    brand: brand ?? this.brand,
  );

  @override
  VelomineText lerp(VelomineText? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// The 13 type tokens of `docs/design/tokens.json`, the only styles text takes (`AppText`).
enum TextToken {
  pageTitle,
  pageTitleMobile,
  brand,
  kpi,
  kpiMobile,
  stat,
  cardTitle,
  body,
  bodyStrong,
  navLabel,
  buttonLabel,
  caption,
  axis;

  /// [kpi], or [kpiMobile] below 600 dp.
  static TextToken kpiFor(double width) =>
      width < AppBreakpoint.compactWidth ? kpiMobile : kpi;
}

/// The theme's style for [token]: the one place a token becomes a `TextStyle`.
TextStyle? textStyleOf(BuildContext context, TextToken token) {
  final theme = Theme.of(context);
  final text = theme.textTheme;
  final v = VelomineText.of(context);
  return switch (token) {
    TextToken.pageTitle => text.headlineLarge,
    TextToken.pageTitleMobile => v.pageTitleMobile,
    TextToken.brand => v.brand,
    TextToken.kpi => v.kpi,
    TextToken.kpiMobile => v.kpiMobile,
    TextToken.stat => v.stat,
    TextToken.cardTitle => text.titleMedium,
    TextToken.body => text.bodyMedium,
    TextToken.bodyStrong => text.titleSmall,
    TextToken.navLabel => v.navLabel,
    TextToken.buttonLabel => theme.filledButtonTheme.style?.textStyle?.resolve(
      const {},
    ),
    TextToken.caption => text.bodySmall,
    TextToken.axis => text.labelMedium,
  };
}

/// What [AppText] and [AppSpan] draw with: [token]'s style (or the surrounding component's, when null), in [color],
/// underlined for a link.
TextStyle? appTextStyle(
  BuildContext context,
  TextToken? token, {
  Color? color,
  bool underline = false,
}) {
  final base = token == null ? null : textStyleOf(context, token);
  if (color == null && !underline) return base;
  return (base ?? const TextStyle()).copyWith(
    color: color,
    decoration: underline ? TextDecoration.underline : null,
  );
}

/// The fields on the signed-out card: outlines with the label sitting on the border and the placeholder inside, as
/// the kit draws them over the photo backdrop. Every other field takes the app's `inputDecorationTheme`.
InputDecorationTheme signedOutFieldTheme(BuildContext context) {
  final theme = Theme.of(context);
  final text = theme.textTheme;
  final scheme = theme.colorScheme;
  final colors = VelomineColors.of(context);
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.medium),
    borderSide: BorderSide(color: color, width: AppStroke.hairline),
  );
  return InputDecorationTheme(
    filled: false,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.md,
    ),
    labelStyle: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
    floatingLabelStyle: text.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    ),
    hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
    helperStyle: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
    errorStyle: text.bodySmall?.copyWith(color: scheme.error),
    border: border(scheme.outlineVariant),
    enabledBorder: border(scheme.outlineVariant),
    focusedBorder: border(colors.accentStrong),
    errorBorder: border(scheme.error),
    focusedErrorBorder: border(scheme.error),
    disabledBorder: border(scheme.outlineVariant),
  );
}

ThemeData dayTheme([Palette palette = Palette.volt]) {
  final s = palette._day;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: s.accentStrong,
        brightness: Brightness.light,
      ).copyWith(
        primary: s.accentStrong,
        onPrimary: Colors.white,
        primaryContainer: s.accentSoft,
        onPrimaryContainer: s.onAccentSoft,
        secondary: s.inkMuted,
        surface: s.canvas,
        onSurface: s.ink,
        onSurfaceVariant: s.inkMuted,
        surfaceContainerLowest: s.card,
        surfaceContainerLow: s.cardRaised,
        surfaceContainer: s.card,
        surfaceContainerHigh: s.cardRaised,
        surfaceContainerHighest: s.track,
        tertiary: s.signal,
        error: s.danger,
        outline: s.outline ?? Color.lerp(s.inkMuted, s.hairline, 0.5),
        outlineVariant: s.hairline,
      );
  return _theme(scheme, VelomineColors._from(s, night: false));
}

ThemeData nightTheme([Palette palette = Palette.volt]) {
  final s = palette._night;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: s.accentStrong,
        brightness: Brightness.dark,
      ).copyWith(
        primary: s.accentStrong,
        onPrimary: s.onAccent,
        primaryContainer: s.accentSoft,
        onPrimaryContainer: s.onAccentSoft,
        secondary: s.ink,
        surface: s.canvas,
        onSurface: s.ink,
        onSurfaceVariant: s.inkMuted,
        surfaceContainerLowest: s.canvas,
        surfaceContainerLow: s.cardLow ?? Color.lerp(s.canvas, s.card, 0.5),
        surfaceContainer: s.card,
        surfaceContainerHigh: s.card,
        surfaceContainerHighest: s.cardRaised,
        tertiary: s.signal,
        error: s.danger,
        outline: s.outline ?? Color.lerp(s.inkMuted, s.hairline, 0.5),
        outlineVariant: s.hairline,
      );
  return _theme(scheme, VelomineColors._from(s, night: true));
}

ThemeData _theme(ColorScheme scheme, VelomineColors colors) {
  const sans = 'Geist';
  const displayFamily = 'Afacad Flux';
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: sans,
  );
  final baseText = base.textTheme.apply(fontFamily: sans);
  // Material's slots carry letter-spacing (0.1 to 0.5); the scale has none outside the display and the numbers.
  TextStyle? tabular(TextStyle? style) =>
      style?.copyWith(fontFeatures: tabularFigures, letterSpacing: 0);
  // Numbers line up in columns in every stat, table and clock. Sizes follow the type scale in tokens.json:
  // card-title 17, body 15, caption 13, axis 12. titleSmall is Material's 14, a size the scale has no slot
  // for, so it carries `body-strong` (15/600): the weight a row's main line and a chart's title read at.
  final text = baseText.copyWith(
    displayLarge: tabular(baseText.displayLarge),
    displayMedium: tabular(baseText.displayMedium),
    displaySmall: tabular(baseText.displaySmall),
    headlineLarge: tabular(baseText.headlineLarge),
    headlineMedium: tabular(baseText.headlineMedium),
    headlineSmall: tabular(baseText.headlineSmall)
        ?.copyWith(fontSize: 24, height: 28 / 24, fontWeight: FontWeight.w500),
    // Material's titleLarge is 22 and labelLarge 14 and labelMedium 12: the scale has no slot for the first
    // two, so they carry card-title and body-strong, and labelMedium the axis weight.
    titleLarge: tabular(baseText.titleLarge)
        ?.copyWith(fontSize: 17, height: 24 / 17, fontWeight: FontWeight.w600),
    titleMedium: tabular(baseText.titleMedium)
        ?.copyWith(fontSize: 17, height: 24 / 17, fontWeight: FontWeight.w600),
    titleSmall: tabular(baseText.titleSmall)
        ?.copyWith(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w600),
    bodyLarge: tabular(baseText.bodyLarge)
        ?.copyWith(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w400),
    bodyMedium: tabular(baseText.bodyMedium)
        ?.copyWith(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w400),
    bodySmall: tabular(baseText.bodySmall)
        ?.copyWith(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400),
    labelLarge: tabular(baseText.labelLarge)
        ?.copyWith(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w600),
    labelMedium: tabular(baseText.labelMedium)
        ?.copyWith(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500),
    labelSmall: tabular(baseText.labelSmall)
        ?.copyWith(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500),
  );
  // Afacad Flux is one variable font: the weight is its `wght` axis, set beside the weight the layout asks for.
  TextStyle display(double size, double lineHeight, int weight) => TextStyle(
    fontFamily: displayFamily,
    fontSize: size,
    height: lineHeight / size,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    fontVariations: [FontVariation('wght', weight.toDouble())],
    letterSpacing: -0.02 * size,
  );
  TextStyle displayStyle(TextStyle? style, double size) =>
      (style ?? const TextStyle()).merge(display(size, 44, 600));
  // Colourless, so a component's own foreground colour still applies.
  const caption = TextStyle(
    fontFamily: sans,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  const navLabelStyle = TextStyle(
    fontFamily: sans,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );
  const buttonLabelStyle = TextStyle(
    fontFamily: sans,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  final numbers = VelomineText(
    kpi: TextStyle(
      fontFamily: sans,
      fontSize: 40,
      height: 44 / 40,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.8,
      color: scheme.onSurface,
      fontFeatures: tabularFigures,
    ),
    kpiMobile: TextStyle(
      fontFamily: sans,
      fontSize: 32,
      height: 36 / 32,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.64,
      color: scheme.onSurface,
      fontFeatures: tabularFigures,
    ),
    pageTitleMobile: display(32, 36, 600).copyWith(color: scheme.onSurface),
    stat: TextStyle(
      fontFamily: sans,
      fontSize: 24,
      height: 28 / 24,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.24,
      color: scheme.onSurface,
      fontFeatures: tabularFigures,
    ),
    navLabel: navLabelStyle.copyWith(color: scheme.onSurface),
    brand: display(26, 28, 500).copyWith(color: scheme.onSurface),
  );
  final buttonShape = WidgetStatePropertyAll<OutlinedBorder>(
    const StadiumBorder(),
  );
  const buttonLabel = WidgetStatePropertyAll(buttonLabelStyle);
  // `.vm-input`: always a 1 px hairline edge, so a field stays visible on a sheet or card of its own fill.
  OutlineInputBorder inputBorderOf(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.medium),
    borderSide: BorderSide(color: color, width: AppStroke.hairline),
  );
  final inputBorder = inputBorderOf(scheme.outlineVariant);
  ButtonStyle pill() => ButtonStyle(
    shape: buttonShape,
    minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
    textStyle: buttonLabel,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: sans,
    // Without this, Flutter resolves the tap target to `shrinkWrap` on linux/macOS/windows, which is what
    // the web build reports, and a 32 dp chip has a 32 dp tap area under the design's 48 dp minimum.
    materialTapTargetSize: MaterialTapTargetSize.padded,
    scaffoldBackgroundColor: scheme.surface,
    // The web has no snapshotting, so the platform's zoom keeps the old page on screen; fade instead.
    pageTransitionsTheme: kIsWeb ? webPageTransitions : null,
    textTheme: text.copyWith(
      // Nothing reaches for the three display slots; they carry page-title so no size is off the scale.
      displayLarge: displayStyle(text.displayLarge, 40),
      displayMedium: displayStyle(text.displayMedium, 40),
      displaySmall: displayStyle(text.displaySmall, 40),
      headlineLarge: displayStyle(text.headlineLarge, 40),
      headlineMedium: text.headlineMedium?.copyWith(fontSize: 24),
      headlineSmall: text.headlineSmall?.copyWith(fontSize: 24),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: AppColor.none,
      shape: const RoundedRectangleBorder(),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: AppColor.none,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(textStyle: const WidgetStatePropertyAll(caption)),
    ),
    // `.vm-input`: the raised fill, 16 corners and a hairline edge that turns accent-strong on focus; an error
    // is the danger colour on the edge and under the field.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.cardRaised,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorderOf(colors.accentStrong),
      errorBorder: inputBorderOf(scheme.error),
      focusedErrorBorder: inputBorderOf(scheme.error),
      disabledBorder: inputBorder,
      // Labels, hints, helper and validation text are caption 13/18; what is typed is body (bodyLarge).
      labelStyle: caption.copyWith(color: scheme.onSurfaceVariant),
      floatingLabelStyle: caption.copyWith(color: scheme.onSurfaceVariant),
      hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      helperStyle: caption.copyWith(color: scheme.onSurfaceVariant),
      errorStyle: caption.copyWith(color: scheme.error),
    ),
    // The one main action of a screen is volt in both themes, with dark text on it.
    // `button-primary`: 48 high, 24 either side, 15/600. Disabled it is the track with muted text at 60 %.
    filledButtonTheme: FilledButtonThemeData(
      style: pill().copyWith(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? colors.track.withValues(alpha: 0.6)
              : colors.accent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? scheme.onSurfaceVariant.withValues(alpha: 0.6)
              : colors.onAccent,
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        ),
        textStyle: buttonLabel,
      ),
    ),
    // `button-secondary`: transparent with a hairline outline and the ink text; hovered it takes the raised fill.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: pill().copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(48, 40)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.hovered)
              ? colors.cardRaised
              : AppColor.none,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? scheme.onSurfaceVariant.withValues(alpha: 0.6)
              : scheme.onSurface,
        ),
        side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        ),
        textStyle: buttonLabel,
      ),
    ),
    // A text link is the strong accent, as the kit draws Forgot password and Show.
    textButtonTheme: TextButtonThemeData(
      style: pill().copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(48, 40)),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? scheme.onSurfaceVariant.withValues(alpha: 0.6)
              : colors.accentStrong,
        ),
        // A text link is `nav-label`: 15/500.
        textStyle: const WidgetStatePropertyAll(navLabelStyle),
        // A link is text, not a pill: 8 either side, so it takes no more room than its words.
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        ),
      ),
    ),
    // Content cards stand out from the page by their fill alone: no shadow, no border (the empty and error
    // cards draw their own hairline). The gap between them is the page's own spacing.
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainer,
      surfaceTintColor: AppColor.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
    ),
    // A filter chip is a hairline outline with muted text when it is off and the soft accent ground when it
    // is on (`chip-filter`, `chip-filter-selected`).
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      color: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? scheme.primaryContainer
            : AppColor.none,
      ),
      backgroundColor: AppColor.none,
      disabledColor: AppColor.none,
      selectedColor: scheme.primaryContainer,
      surfaceTintColor: AppColor.none,
      elevation: 0,
      pressElevation: 0,
      side: BorderSide(color: scheme.outlineVariant),
      // 36 high (the 13/18 caption, its hairline and 8 above and below) and `px 12`; the 48 dp tap area comes from the padded
      // tap target.
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppControl.chipVerticalPadding,
      ),
      labelPadding: EdgeInsets.zero,
      labelStyle: caption.copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: const WidgetStatePropertyAll(navLabelStyle),
    ),
    tabBarTheme: const TabBarThemeData(
      labelStyle: navLabelStyle,
      unselectedLabelStyle: navLabelStyle,
    ),
    navigationRailTheme: NavigationRailThemeData(
      indicatorColor: scheme.primaryContainer,
      selectedLabelTextStyle: navLabelStyle,
      unselectedLabelTextStyle: navLabelStyle,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    // `modal-standard` and `modal-alert`: the card ground, 28 corners, a card-title heading over a muted
    // 15 px body.
    // `dropdown-panel`: the raised fill, 16 corners, 4 of padding, 160 wide at least and 280 at most; an item is
    // 34 high, 16 round and the chosen one is the strong accent on the soft ground.
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.cardRaised),
        surfaceTintColor: const WidgetStatePropertyAll(AppColor.none),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(AppSpacing.xs)),
        minimumSize: const WidgetStatePropertyAll(
          Size(AppControl.menuMinWidth, 0),
        ),
        maximumSize: const WidgetStatePropertyAll(
          Size(AppControl.menuMaxWidth, double.infinity),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
      ),
    ),
    menuButtonTheme: MenuButtonThemeData(
      style: ButtonStyle(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        // A row is 34 high with `px 12` and `py 8` (`dropdown-panel`), and as wide as the panel's 160 to 280 less its
        // 4 of padding either side, so the hover and the chosen ground fill the row.
        minimumSize: const WidgetStatePropertyAll(
          Size(
            AppControl.menuMinWidth - 2 * AppSpacing.xs,
            AppControl.menuRowHeight,
          ),
        ),
        maximumSize: const WidgetStatePropertyAll(
          Size(AppControl.menuMaxWidth - 2 * AppSpacing.xs, double.infinity),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
        ),
        textStyle: const WidgetStatePropertyAll(caption),
      ),
    ),
    // A list row lines up with the card's other content, so it adds no inset of its own.
    // A switch, checkbox or radio row is 48 high in the kit.
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.zero,
      minTileHeight: AppControl.toggleRowHeight,
    ),
    // Every bar and ring the same: 8 high with round ends on the `track` colour, rings at `stroke-line`.
    progressIndicatorTheme: ProgressIndicatorThemeData(
      linearTrackColor: colors.track,
      linearMinHeight: AppSpacing.sm,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      strokeWidth: AppStroke.line,
    ),
    // The kit's checkbox: 20 square with 8 corners, a hairline on the canvas fill; checked it is the accent
    // fill with an on-accent check. A row is 48 high (`listTileTheme`). Material fixes the box at 18; the shape,
    // the colours and the row are the kit's.
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.selected)
              ? colors.accent
              : scheme.outlineVariant,
          width: AppStroke.hairline,
        ),
      ),
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.accent
            : scheme.surface,
      ),
      checkColor: WidgetStatePropertyAll(colors.onAccent),
    ),
    // The kit's radio: a ring in ink-muted, the accent when chosen, with an accent dot.
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.accent
            : scheme.onSurfaceVariant,
      ),
    ),
    // The kit's switch: on it is the accent track with the on-accent thumb; off the track fill with a muted
    // thumb and no outline. Material fixes its size at 52 x 32: the kit's 48 x 28 is `KitSwitch`.
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.onAccent
            : scheme.onSurfaceVariant,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.accent
            : colors.track,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(AppColor.none),
    ),
    dialogTheme: DialogThemeData(
      // `modal-standard`: 400 wide at most.
      constraints: const BoxConstraints(maxWidth: 400),
      backgroundColor: scheme.surfaceContainer,
      surfaceTintColor: AppColor.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      titleTextStyle: text.titleMedium?.copyWith(color: scheme.onSurface),
      contentTextStyle: text.bodyLarge?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    ),
    extensions: [colors, numbers],
  );
}
