import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'chart_ramps.dart';
import 'hsl_color.dart';
import 'web_themes.g.dart' as web;

/// Semantic color tokens used by every Refraction UI widget.
///
/// Refraction UI never references raw colors inside components — it always
/// reads through this token set so that one swap of [RefractionColors] (via
/// [RefractionThemeData]) re-skins the entire app. The token names match
/// the React/Astro Refraction libraries and the shadcn convention
/// (`primary` / `primaryForeground`, `card` / `cardForeground`, …) so
/// designers can reuse the same Figma variables across platforms.
///
/// Each "thing" token is paired with a `Foreground` token that is
/// guaranteed to read accessibly on top of it — for example, draw text in
/// [primaryForeground] when the surface beneath it is filled with
/// [primary]. The status tokens ([success], [warning], [info]) are fills and
/// low-alpha tints; words in their color use [successText] and the like.
///
/// Every curated palette has the name and the values of the web theme of that
/// name, in light and dark. The palettes that began on the web are written
/// from its source, and a test holds all of them to one list.
///
/// Implements [ThemeExtension] so it can also be plugged into a Material
/// `ThemeData.extensions` list when interoperating with Material widgets.
class RefractionColors extends ThemeExtension<RefractionColors> {
  /// Brand action color. Used for primary buttons, links, selected states,
  /// focused indicators, and other "this is the main call to action"
  /// surfaces.
  final Color primary;

  /// Foreground color (text/icons) for content drawn on top of [primary].
  final Color primaryForeground;

  /// Secondary surface color. Used for secondary buttons, soft chips, and
  /// supporting surfaces that need to recede behind [primary].
  final Color secondary;

  /// Foreground color (text/icons) for content drawn on top of [secondary].
  final Color secondaryForeground;

  /// Destructive / danger color. Used for delete buttons, error toasts,
  /// validation messages, and irreversible actions.
  final Color destructive;

  /// Foreground color (text/icons) for content drawn on top of
  /// [destructive].
  final Color destructiveForeground;

  /// Muted surface color. Used for de-emphasized backgrounds — disabled
  /// fields, skeleton placeholders, quiet grouping panels.
  final Color muted;

  /// Foreground color for text/icons on top of [muted]. Also commonly used
  /// directly for secondary copy such as captions and hints.
  final Color mutedForeground;

  /// Accent surface color. Used for hover/active states on neutral
  /// surfaces and for subtle highlights.
  final Color accent;

  /// Foreground color (text/icons) for content drawn on top of [accent].
  final Color accentForeground;

  /// Page background — the bottommost surface of the app.
  final Color background;

  /// Default foreground color for body text and icons drawn directly on
  /// [background].
  final Color foreground;

  /// Card surface color. Used for raised content blocks that sit above
  /// [background].
  final Color card;

  /// Foreground color (text/icons) for content drawn on top of [card].
  final Color cardForeground;

  /// Floating-surface color used by popovers, dropdowns, menus, and
  /// command palettes.
  final Color popover;

  /// Foreground color (text/icons) for content drawn on top of [popover].
  final Color popoverForeground;

  /// Hairline color used for dividers and component borders.
  final Color border;

  /// Border/fill color for input controls — text fields, selects,
  /// checkboxes in their resting state.
  final Color input;

  /// Focus ring color drawn around interactive elements when they receive
  /// keyboard focus. Should provide strong contrast against [background].
  final Color ring;

  /// Success / positive status color. Used for confirmation banners, valid
  /// input borders, "live" badges, and other completed or healthy states.
  final Color success;

  /// Warning status color. Used for caution banners, raised-hand badges,
  /// and warning-level log output.
  final Color warning;

  /// Informational status color. Used for info banners and neutral
  /// highlights that should not read as the brand [primary].
  final Color info;

  // ---------------------------------------------------------------------------
  // Extended semantic roles (all optional).
  //
  // Every field below is stored as a nullable "override" and exposed through a
  // same-named getter that derives a sensible default from the base tokens
  // when the override is null. A palette that sets only the original tokens
  // therefore still exposes the whole extended vocabulary, and no existing
  // construction has to change. Supply an override to break away from the
  // derived default for one role without touching the rest.
  // ---------------------------------------------------------------------------

  final Color? _primaryHover;
  final Color? _primaryActive;
  final Color? _primarySoft;
  final Color? _primarySoftForeground;
  final List<Color>? _primaryGradient;
  final Color? _tertiary;
  final Color? _tertiaryForeground;
  final Color? _tertiarySoft;
  final Color? _tertiarySoftForeground;
  final Color? _placeholder;
  final Color? _surfaceSubtle;
  final Color? _borderSubtle;
  final Color? _positive;
  final Color? _positiveForeground;
  final Color? _caution;
  final Color? _cautionForeground;
  final Color? _done;
  final Color? _neutral;
  final Color? _neutralForeground;
  final Color? _pending;
  final Color? _pendingForeground;
  final Color? _primaryText;
  final Color? _destructiveText;
  final Color? _successText;
  final Color? _warningText;
  final Color? _infoText;
  final Color? _pendingText;
  final Color? _successForeground;
  final Color? _warningForeground;
  final Color? _infoForeground;
  final Color? _chart1;
  final Color? _chart2;
  final Color? _chart3;
  final Color? _chart4;
  final Color? _chart5;
  final Color? _overlay;
  final Color? _sidebarBackground;
  final Color? _sidebarForeground;
  final Color? _sidebarPrimary;
  final Color? _sidebarPrimaryForeground;
  final Color? _sidebarAccent;
  final Color? _sidebarAccentForeground;
  final Color? _sidebarBorder;
  final Color? _sidebarRing;

  /// The web theme this palette began as, for the palettes that have one.
  final RefractionColors? _theme;

  /// The web theme with the values it has for its roles, but only while the
  /// colors those roles belong to are its own: the hover step of the theme's
  /// [primary] says nothing about another [primary].
  RefractionColors? _themeWith(
    List<Color> Function(RefractionColors colors) sources,
  ) {
    final theme = _theme;
    return theme != null && listEquals(sources(this), sources(theme))
        ? theme
        : null;
  }

  static List<Color> _surfaces(RefractionColors colors) => [
    colors.background,
    colors.card,
    colors.popover,
    colors.muted,
  ];

  /// [color] as words or an icon on a surface of this palette, and on a light
  /// wash of the color itself.
  Color _asText(Color color) => ColorMath.readableOn(color, <Color>[
    background,
    card,
    popover,
    muted,
    ColorMath.mix(background, color, 0.15),
  ]);

  /// [primary] as words or an icon on a surface. [primary] itself is a fill,
  /// and can be too close to the surface to read.
  Color get primaryText =>
      _primaryText ??
      _themeWith((c) => [c.primary, ..._surfaces(c)])?._primaryText ??
      _asText(primary);

  /// [destructive] as words or an icon on a surface; see [primaryText].
  Color get destructiveText =>
      _destructiveText ??
      _themeWith((c) => [c.destructive, ..._surfaces(c)])?._destructiveText ??
      _asText(destructive);

  /// [success] as words or an icon on a surface; see [primaryText].
  Color get successText =>
      _successText ??
      _themeWith((c) => [c.success, ..._surfaces(c)])?._successText ??
      _asText(success);

  /// [warning] as words or an icon on a surface; see [primaryText].
  Color get warningText =>
      _warningText ??
      _themeWith((c) => [c.warning, ..._surfaces(c)])?._warningText ??
      _asText(warning);

  /// [info] as words or an icon on a surface; see [primaryText].
  Color get infoText =>
      _infoText ??
      _themeWith((c) => [c.info, ..._surfaces(c)])?._infoText ??
      _asText(info);

  /// [pending] as words or an icon on a surface; see [primaryText].
  Color get pendingText =>
      _pendingText ??
      _themeWith((c) => [c.pending, ..._surfaces(c)])?._pendingText ??
      _asText(pending);

  /// Foreground for content on [success]. Defaults to white or near-black,
  /// whichever can be read.
  Color get successForeground =>
      _successForeground ??
      _themeWith((c) => [c.success])?._successForeground ??
      ColorMath.onColor(success);

  /// Foreground for content on [warning]; see [successForeground].
  Color get warningForeground =>
      _warningForeground ??
      _themeWith((c) => [c.warning])?._warningForeground ??
      ColorMath.onColor(warning);

  /// Foreground for content on [info]; see [successForeground].
  Color get infoForeground =>
      _infoForeground ??
      _themeWith((c) => [c.info])?._infoForeground ??
      ColorMath.onColor(info);

  /// Hover step for [primary] surfaces. Defaults to [primary] darkened ~6%.
  Color get primaryHover =>
      _primaryHover ??
      _themeWith((c) => [c.primary])?._primaryHover ??
      ColorMath.darken(primary, 0.06);

  /// Pressed/active step for [primary] surfaces. Defaults to [primary]
  /// darkened ~12%.
  Color get primaryActive =>
      _primaryActive ??
      _themeWith((c) => [c.primary])?._primaryActive ??
      ColorMath.darken(primary, 0.12);

  /// Soft, tinted brand fill (e.g. selected rows, highlighted chips).
  /// Defaults to [primary] blended ~12% over [background].
  Color get primarySoft =>
      _primarySoft ??
      _themeWith((c) => [c.primary, c.background])?._primarySoft ??
      ColorMath.mix(background, primary, 0.12);

  /// Foreground for text/icons drawn on [primarySoft]. Defaults to
  /// [primary], darker or lighter where that is needed to read it.
  Color get primarySoftForeground =>
      _primarySoftForeground ??
      _themeWith((c) => [c.primary, c.primarySoft])?._primarySoftForeground ??
      ColorMath.readableOn(primary, <Color>[primarySoft]);

  /// Gradient stops for a brand-gradient fill. Defaults to
  /// `[primary, primaryActive]`, the `--primary-gradient` of the web, which runs
  /// from the top left to the bottom right (135 degrees).
  List<Color> get primaryGradient =>
      _primaryGradient ?? <Color>[primary, primaryActive];

  /// A second brand accent hue, distinct from [primary]. Defaults to
  /// [secondary] in a palette without one.
  Color get tertiary => _tertiary ?? _theme?._tertiary ?? secondary;

  /// Foreground for content on [tertiary]. Defaults to [secondaryForeground].
  Color get tertiaryForeground =>
      _tertiaryForeground ??
      _themeWith((c) => [c.tertiary])?._tertiaryForeground ??
      secondaryForeground;

  /// Soft, tinted second-accent fill. Defaults to [tertiary] blended ~12%
  /// over [background].
  Color get tertiarySoft =>
      _tertiarySoft ??
      _themeWith((c) => [c.tertiary, c.background])?._tertiarySoft ??
      ColorMath.mix(background, tertiary, 0.12);

  /// Foreground for content on [tertiarySoft]. Defaults to
  /// [tertiary], darker or lighter where that is needed to read it.
  Color get tertiarySoftForeground =>
      _tertiarySoftForeground ??
      _themeWith((c) => [c.tertiary, c.tertiarySoft])
          ?._tertiarySoftForeground ??
      ColorMath.readableOn(tertiary, <Color>[tertiarySoft]);

  /// Placeholder text color for empty inputs. Defaults to [mutedForeground].
  Color get placeholder =>
      _placeholder ??
      _themeWith((c) => [c.mutedForeground])?._placeholder ??
      mutedForeground;

  /// A quieter surface than [card]/[background] for subtle grouping.
  /// Defaults to [muted].
  Color get surfaceSubtle =>
      _surfaceSubtle ??
      _themeWith((c) => [c.muted, c.background])?._surfaceSubtle ??
      muted;

  /// A hairline border, lighter than [border]. Defaults to [border] pulled
  /// toward [background] or [card], whichever is more like it, so that the
  /// line can be seen on both.
  Color get borderSubtle =>
      _borderSubtle ??
      _themeWith((c) => [c.border, c.background, c.card])?._borderSubtle ??
      ColorMath.mix(
        border,
        ColorMath.contrast(border, card) <
                ColorMath.contrast(border, background)
            ? card
            : background,
        0.375,
      );

  /// Positive/confirmation status color. Defaults to [success].
  Color get positive => _positive ?? success;

  /// Foreground for content on [positive]. Defaults to white or
  /// near-black, whichever can be read.
  Color get positiveForeground =>
      _positiveForeground ??
      _themeWith((c) => [c.positive])?._positiveForeground ??
      ColorMath.onColor(positive);

  /// Caution status color (softer than [destructive]). Defaults to [warning].
  Color get caution => _caution ?? warning;

  /// Foreground for content on [caution]. Defaults to white or
  /// near-black, whichever can be read.
  Color get cautionForeground =>
      _cautionForeground ??
      _themeWith((c) => [c.caution])?._cautionForeground ??
      ColorMath.onColor(caution);

  /// "Completed"/done status color. Defaults to [success]; the palettes that
  /// began on the web have [info].
  Color get done => _done ?? _themeWith((c) => [c.info])?._done ?? success;

  /// Neutral status color (inactive/offline dots, muted chips). Defaults to
  /// [mutedForeground] — a mid gray independent of the brand hue.
  Color get neutral =>
      _neutral ??
      _themeWith((c) => [c.mutedForeground])?._neutral ??
      mutedForeground;

  /// Foreground for content on [neutral]. Defaults to white or
  /// near-black, whichever can be read.
  Color get neutralForeground =>
      _neutralForeground ??
      _themeWith((c) => [c.neutral])?._neutralForeground ??
      ColorMath.onColor(neutral);

  /// Pending/in-progress status color. Defaults to [warning].
  Color get pending =>
      _pending ?? _themeWith((c) => [c.warning])?._pending ?? warning;

  /// Foreground for content on [pending]. Defaults to white or
  /// near-black, whichever can be read.
  Color get pendingForeground =>
      _pendingForeground ??
      _themeWith((c) => [c.pending])?._pendingForeground ??
      ColorMath.onColor(pending);

  /// First categorical chart color. Defaults to [primary], made as much darker
  /// or lighter as it takes to be 3:1 on [card].
  Color get chart1 => _chart1 ?? _onCard(primary);

  /// Second categorical chart color.
  ///
  /// The built-in palettes, and any other with the [primary] of one of them,
  /// have four colors that go with it: any two of the five can be told apart,
  /// by people who see less red or green too. Another [primary] is hue-rotated
  /// 45° and made 3:1 on [card], which does not promise that. Set [chart1] to
  /// [chart5] where the colors have to be told apart. A [primary] with next to
  /// no color of its own has the colors of the default palette.
  Color get chart2 => _chart2 ?? _chart(0, 45);

  /// Third categorical chart color. As [chart2], with 135°.
  Color get chart3 => _chart3 ?? _chart(1, 135);

  /// Fourth categorical chart color. As [chart2], with 215°.
  Color get chart4 => _chart4 ?? _chart(2, 215);

  /// Fifth categorical chart color. As [chart2], with 300°.
  Color get chart5 => _chart5 ?? _chart(3, 300);

  Color _chart(int index, double degrees) {
    final ramp = chartRamp(
      primary,
      dark: background.computeLuminance() <= 0.18,
    );
    return _onCard(ramp?[index] ?? ColorMath.rotateHue(primary, degrees));
  }

  Color _onCard(Color color) => ColorMath.readableOn(color, [card], minimum: 3);

  /// What a dialog, a sheet or a drawer lays over the page, at the opacity
  /// `RefractionThemeData.overlayOpacity`. Defaults to the darker one of
  /// [background] and [foreground].
  Color get overlay =>
      _overlay ??
      (background.computeLuminance() < foreground.computeLuminance()
          ? background
          : foreground);

  /// The surface of a sidebar. Defaults to [background].
  Color get sidebarBackground =>
      _sidebarBackground ??
      _themeWith((c) => [c.background])?._sidebarBackground ??
      background;

  /// Words and icons on [sidebarBackground]. Defaults to [foreground].
  Color get sidebarForeground => _sidebarForeground ?? foreground;

  /// The mark of a place in a sidebar, such as its count. Defaults to
  /// [primary].
  Color get sidebarPrimary => _sidebarPrimary ?? primary;

  /// Words and icons on [sidebarPrimary]. Defaults to [primaryForeground].
  Color get sidebarPrimaryForeground =>
      _sidebarPrimaryForeground ?? primaryForeground;

  /// The place in a sidebar that is open or under the pointer. Defaults to
  /// [accent].
  Color get sidebarAccent => _sidebarAccent ?? accent;

  /// Words and icons on [sidebarAccent]. Defaults to [accentForeground].
  Color get sidebarAccentForeground =>
      _sidebarAccentForeground ?? accentForeground;

  /// The lines of a sidebar. Defaults to [border].
  Color get sidebarBorder => _sidebarBorder ?? border;

  /// The focus ring in a sidebar. Defaults to [ring].
  Color get sidebarRing => _sidebarRing ?? ring;

  /// Creates a [RefractionColors] palette.
  ///
  /// The base tokens (`primary`, `background`, …) are required — there are no
  /// implicit fallbacks for them, so a custom palette must explicitly opt into
  /// every base semantic role. The extended roles ([primaryHover],
  /// [tertiary], [borderSubtle], [chart1]…) are all optional: leave one out
  /// and its getter derives a sensible default from the base tokens. For most
  /// apps, prefer one of the curated constants ([minimalLight], [fintechDark],
  /// [wellnessLight], …) and use [copyWith] to tweak.
  const RefractionColors({
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.destructive,
    required this.destructiveForeground,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.border,
    required this.input,
    required this.ring,
    required this.success,
    required this.warning,
    required this.info,
    Color? primaryHover,
    Color? primaryActive,
    Color? primarySoft,
    Color? primarySoftForeground,
    List<Color>? primaryGradient,
    Color? tertiary,
    Color? tertiaryForeground,
    Color? tertiarySoft,
    Color? tertiarySoftForeground,
    Color? placeholder,
    Color? surfaceSubtle,
    Color? borderSubtle,
    Color? positive,
    Color? positiveForeground,
    Color? caution,
    Color? cautionForeground,
    Color? done,
    Color? neutral,
    Color? neutralForeground,
    Color? pending,
    Color? pendingForeground,
    Color? primaryText,
    Color? destructiveText,
    Color? successText,
    Color? warningText,
    Color? infoText,
    Color? pendingText,
    Color? successForeground,
    Color? warningForeground,
    Color? infoForeground,
    Color? chart1,
    Color? chart2,
    Color? chart3,
    Color? chart4,
    Color? chart5,
    Color? overlay,
    Color? sidebarBackground,
    Color? sidebarForeground,
    Color? sidebarPrimary,
    Color? sidebarPrimaryForeground,
    Color? sidebarAccent,
    Color? sidebarAccentForeground,
    Color? sidebarBorder,
    Color? sidebarRing,
  }) : _primaryHover = primaryHover,
       _primaryActive = primaryActive,
       _primarySoft = primarySoft,
       _primarySoftForeground = primarySoftForeground,
       _primaryGradient = primaryGradient,
       _tertiary = tertiary,
       _tertiaryForeground = tertiaryForeground,
       _tertiarySoft = tertiarySoft,
       _tertiarySoftForeground = tertiarySoftForeground,
       _placeholder = placeholder,
       _surfaceSubtle = surfaceSubtle,
       _borderSubtle = borderSubtle,
       _positive = positive,
       _positiveForeground = positiveForeground,
       _caution = caution,
       _cautionForeground = cautionForeground,
       _done = done,
       _neutral = neutral,
       _neutralForeground = neutralForeground,
       _pending = pending,
       _pendingForeground = pendingForeground,
       _primaryText = primaryText,
       _destructiveText = destructiveText,
       _successText = successText,
       _warningText = warningText,
       _infoText = infoText,
       _pendingText = pendingText,
       _successForeground = successForeground,
       _warningForeground = warningForeground,
       _infoForeground = infoForeground,
       _chart1 = chart1,
       _chart2 = chart2,
       _chart3 = chart3,
       _chart4 = chart4,
       _chart5 = chart5,
       _overlay = overlay,
       _sidebarBackground = sidebarBackground,
       _sidebarForeground = sidebarForeground,
       _sidebarPrimary = sidebarPrimary,
       _sidebarPrimaryForeground = sidebarPrimaryForeground,
       _sidebarAccent = sidebarAccent,
       _sidebarAccentForeground = sidebarAccentForeground,
       _sidebarBorder = sidebarBorder,
       _sidebarRing = sidebarRing,
       _theme = null;

  /// [colors] as a variation of [_theme].
  RefractionColors._of(RefractionColors colors, this._theme)
    : primary = colors.primary,
      primaryForeground = colors.primaryForeground,
      secondary = colors.secondary,
      secondaryForeground = colors.secondaryForeground,
      destructive = colors.destructive,
      destructiveForeground = colors.destructiveForeground,
      muted = colors.muted,
      mutedForeground = colors.mutedForeground,
      accent = colors.accent,
      accentForeground = colors.accentForeground,
      background = colors.background,
      foreground = colors.foreground,
      card = colors.card,
      cardForeground = colors.cardForeground,
      popover = colors.popover,
      popoverForeground = colors.popoverForeground,
      border = colors.border,
      input = colors.input,
      ring = colors.ring,
      success = colors.success,
      warning = colors.warning,
      info = colors.info,
      _primaryHover = colors._primaryHover,
      _primaryActive = colors._primaryActive,
      _primarySoft = colors._primarySoft,
      _primarySoftForeground = colors._primarySoftForeground,
      _primaryGradient = colors._primaryGradient,
      _tertiary = colors._tertiary,
      _tertiaryForeground = colors._tertiaryForeground,
      _tertiarySoft = colors._tertiarySoft,
      _tertiarySoftForeground = colors._tertiarySoftForeground,
      _placeholder = colors._placeholder,
      _surfaceSubtle = colors._surfaceSubtle,
      _borderSubtle = colors._borderSubtle,
      _positive = colors._positive,
      _positiveForeground = colors._positiveForeground,
      _caution = colors._caution,
      _cautionForeground = colors._cautionForeground,
      _done = colors._done,
      _neutral = colors._neutral,
      _neutralForeground = colors._neutralForeground,
      _pending = colors._pending,
      _pendingForeground = colors._pendingForeground,
      _primaryText = colors._primaryText,
      _destructiveText = colors._destructiveText,
      _successText = colors._successText,
      _warningText = colors._warningText,
      _infoText = colors._infoText,
      _pendingText = colors._pendingText,
      _successForeground = colors._successForeground,
      _warningForeground = colors._warningForeground,
      _infoForeground = colors._infoForeground,
      _chart1 = colors._chart1,
      _chart2 = colors._chart2,
      _chart3 = colors._chart3,
      _chart4 = colors._chart4,
      _chart5 = colors._chart5,
      _overlay = colors._overlay,
      _sidebarBackground = colors._sidebarBackground,
      _sidebarForeground = colors._sidebarForeground,
      _sidebarPrimary = colors._sidebarPrimary,
      _sidebarPrimaryForeground = colors._sidebarPrimaryForeground,
      _sidebarAccent = colors._sidebarAccent,
      _sidebarAccentForeground = colors._sidebarAccentForeground,
      _sidebarBorder = colors._sidebarBorder,
      _sidebarRing = colors._sidebarRing;

  /// The palette of [theme], with its roles read from it as long as the
  /// colors they belong to are the theme's own.
  static RefractionColors _web(RefractionColors theme) => RefractionColors._of(
    RefractionColors(
      primary: theme.primary,
      primaryForeground: theme.primaryForeground,
      secondary: theme.secondary,
      secondaryForeground: theme.secondaryForeground,
      destructive: theme.destructive,
      destructiveForeground: theme.destructiveForeground,
      muted: theme.muted,
      mutedForeground: theme.mutedForeground,
      accent: theme.accent,
      accentForeground: theme.accentForeground,
      background: theme.background,
      foreground: theme.foreground,
      card: theme.card,
      cardForeground: theme.cardForeground,
      popover: theme.popover,
      popoverForeground: theme.popoverForeground,
      border: theme.border,
      input: theme.input,
      ring: theme.ring,
      success: theme.success,
      warning: theme.warning,
      info: theme.info,
    ),
    theme,
  );

  /// Minimal palette, light mode. Pure monochrome — Apple/Nike aesthetic
  /// with deepest blacks, pure whites, and soft neutral grays.
  static const RefractionColors minimalLight = RefractionColors(
    primary: Color(0xFF000000),
    primaryForeground: Color(0xFFFFFFFF),
    secondary: Color(0xFFF5F5F7),
    secondaryForeground: Color(0xFF000000),
    destructive: Color(0xFFEA0C00),
    destructiveForeground: Color(0xFFFFFFFF),
    muted: Color(0xFFF5F5F7),
    mutedForeground: Color(0xFF6F6F74),
    accent: Color(0xFFF5F5F7),
    accentForeground: Color(0xFF000000),
    background: Color(0xFFFFFFFF),
    foreground: Color(0xFF000000),
    card: Color(0xFFFFFFFF),
    cardForeground: Color(0xFF000000),
    popover: Color(0xFFFFFFFF),
    popoverForeground: Color(0xFF000000),
    border: Color(0xFFE5E5EA),
    input: Color(0xFFE5E5EA),
    ring: Color(0xFF93939F),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF2196F3),
  );

  /// Minimal palette, dark mode. Inverse monochrome — pure black surfaces,
  /// pure white primaries.
  static const RefractionColors minimalDark = RefractionColors(
    primary: Color(0xFFFFFFFF),
    primaryForeground: Color(0xFF000000),
    secondary: Color(0xFF1C1C1E),
    secondaryForeground: Color(0xFFFFFFFF),
    destructive: Color(0xFFEA0D00),
    destructiveForeground: Color(0xFFFFFFFF),
    muted: Color(0xFF2A2A2C),
    mutedForeground: Color(0xFF949499),
    accent: Color(0xFF2C2C2E),
    accentForeground: Color(0xFFFFFFFF),
    background: Color(0xFF000000),
    foreground: Color(0xFFFFFFFF),
    card: Color(0xFF1C1C1E),
    cardForeground: Color(0xFFFFFFFF),
    popover: Color(0xFF1C1C1E),
    popoverForeground: Color(0xFFFFFFFF),
    border: Color(0xFF38383A),
    input: Color(0xFF38383A),
    ring: Color(0xFF5A5A5C),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF2196F3),
  );

  /// Fintech palette, light mode. Revolut-inspired — neon green primary on
  /// a crisp neutral surface for high-confidence financial UI.
  static const RefractionColors fintechLight = RefractionColors(
    primary: Color(0xFF00D632),
    primaryForeground: Color(0xFF17171C),
    secondary: Color(0xFFE9F2EB),
    secondaryForeground: Color(0xFF051810),
    destructive: Color(0xFFE22834),
    destructiveForeground: Color(0xFFFFFFFF),
    muted: Color(0xFFF1F4F7),
    mutedForeground: Color(0xFF637080),
    accent: Color(0xFFF1F4F7),
    accentForeground: Color(0xFF051810),
    background: Color(0xFFF6F8FA),
    foreground: Color(0xFF051810),
    card: Color(0xFFFFFFFF),
    cardForeground: Color(0xFF051810),
    popover: Color(0xFFFFFFFF),
    popoverForeground: Color(0xFF051810),
    border: Color(0xFFEAEDF0),
    input: Color(0xFFEAEDF0),
    ring: Color(0xFF00A627),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF2196F3),
  );

  /// Fintech palette, dark mode. Bright accent green over deep blue-black
  /// chrome — high-contrast trading/banking aesthetic.
  static const RefractionColors fintechDark = RefractionColors(
    primary: Color(0xFF05FF3E),
    primaryForeground: Color(0xFF051810),
    secondary: Color(0xFF18382A),
    secondaryForeground: Color(0xFF05FF3E),
    destructive: Color(0xFFEB0011),
    destructiveForeground: Color(0xFFFFFFFF),
    muted: Color(0xFF222731),
    mutedForeground: Color(0xFF8193A7),
    accent: Color(0xFF252A36),
    accentForeground: Color(0xFFFFFFFF),
    background: Color(0xFF0B0E14),
    foreground: Color(0xFFFFFFFF),
    card: Color(0xFF161920),
    cardForeground: Color(0xFFFFFFFF),
    popover: Color(0xFF161920),
    popoverForeground: Color(0xFFFFFFFF),
    border: Color(0xFF1F242C),
    input: Color(0xFF1F242C),
    ring: Color(0xFF05FF3E),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF2196F3),
  );

  /// Wellness palette, light mode. Warm off-whites, organic taupe borders,
  /// soft coral accents — Flo/Headspace inspired.
  static const RefractionColors wellnessLight = RefractionColors(
    primary: Color(0xFFFF6E66),
    primaryForeground: Color(0xFF17171C),
    secondary: Color(0xFFF2EFE9),
    secondaryForeground: Color(0xFF4A443C),
    destructive: Color(0xFFDE332B),
    destructiveForeground: Color(0xFFFFFFFF),
    muted: Color(0xFFF2EFE9),
    mutedForeground: Color(0xFF6E6B66),
    accent: Color(0xFFF2EFE9),
    accentForeground: Color(0xFF4A443C),
    background: Color(0xFFFCFBF8),
    foreground: Color(0xFF2A2320),
    card: Color(0xFFFFFFFF),
    cardForeground: Color(0xFF2A2320),
    popover: Color(0xFFFFFFFF),
    popoverForeground: Color(0xFF2A2320),
    border: Color(0xFFE8E5DF),
    input: Color(0xFFE8E5DF),
    ring: Color(0xFFFF5650),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF2196F3),
  );

  /// Wellness palette, dark mode. Warm browns and muted coral primaries
  /// for a calm, low-stimulation evening UI.
  static const RefractionColors wellnessDark = RefractionColors(
    primary: Color(0xFFFF837D),
    primaryForeground: Color(0xFF2A2320),
    secondary: Color(0xFF4D4139),
    secondaryForeground: Color(0xFFFF928C),
    destructive: Color(0xFFEB0A00),
    destructiveForeground: Color(0xFFFFFFFF),
    muted: Color(0xFF3A3029),
    mutedForeground: Color(0xFFA69891),
    accent: Color(0xFF3A3029),
    accentForeground: Color(0xFFE8E5DF),
    background: Color(0xFF201B18),
    foreground: Color(0xFFE8E5DF),
    card: Color(0xFF2E2622),
    cardForeground: Color(0xFFE8E5DF),
    popover: Color(0xFF2E2622),
    popoverForeground: Color(0xFFE8E5DF),
    border: Color(0xFF4D4139),
    input: Color(0xFF4D4139),
    ring: Color(0xFFFF837D),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF2196F3),
  );

  /// Creative palette, light mode. Discord-style "blurple" primaries on
  /// neutral white — well suited to gaming, social, and creative tools.
  static const RefractionColors creativeLight = RefractionColors(
    primary: Color(0xFF5046E5),
    primaryForeground: Color(0xFFFFFFFF),
    secondary: Color(0xFFE6E5FC),
    secondaryForeground: Color(0xFF1E177A),
    destructive: Color(0xFFE91414),
    destructiveForeground: Color(0xFFFFFFFF),
    muted: Color(0xFFF3F4F6),
    mutedForeground: Color(0xFF686E7C),
    accent: Color(0xFFF3F4F6),
    accentForeground: Color(0xFF111827),
    background: Color(0xFFFFFFFF),
    foreground: Color(0xFF111827),
    card: Color(0xFFFFFFFF),
    cardForeground: Color(0xFF111827),
    popover: Color(0xFFFFFFFF),
    popoverForeground: Color(0xFF111827),
    border: Color(0xFFE5E7EB),
    input: Color(0xFFE5E7EB),
    ring: Color(0xFF5046E5),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF2196F3),
  );

  /// Creative palette, dark mode. Indigo primaries on near-black surfaces
  /// for an OLED-friendly creative-tool aesthetic.
  static const RefractionColors creativeDark = RefractionColors(
    primary: Color(0xFF6164F1),
    primaryForeground: Color(0xFFFFFFFF),
    secondary: Color(0xFF1A1A40),
    secondaryForeground: Color(0xFF787BF3),
    destructive: Color(0xFF7F1D1D),
    destructiveForeground: Color(0xFFFFFFFF),
    muted: Color(0xFF27272A),
    mutedForeground: Color(0xFFA1A1AA),
    accent: Color(0xFF27272A),
    accentForeground: Color(0xFFFFFFFF),
    background: Color(0xFF09090B),
    foreground: Color(0xFFFAFAFA),
    card: Color(0xFF18181B),
    cardForeground: Color(0xFFFAFAFA),
    popover: Color(0xFF18181B),
    popoverForeground: Color(0xFFFAFAFA),
    border: Color(0xFF27272A),
    input: Color(0xFF27272A),
    ring: Color(0xFF6366F1),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF2196F3),
  );

  /// Productivity palette, light mode. Linear-style subdued blues on crisp
  /// clean grays — designed for long-session task and tracking apps.
  static const RefractionColors productivityLight = RefractionColors(
    primary: Color(0xFF3B82F6),
    primaryForeground: Color(0xFF17171C),
    secondary: Color(0xFFEFF6FF),
    secondaryForeground: Color(0xFF153F77),
    destructive: Color(0xFFDC2626),
    destructiveForeground: Color(0xFFFFFFFF),
    muted: Color(0xFFF4F4F5),
    mutedForeground: Color(0xFF6D6D76),
    accent: Color(0xFFF4F4F5),
    accentForeground: Color(0xFF18181B),
    background: Color(0xFFFAFAFA),
    foreground: Color(0xFF18181B),
    card: Color(0xFFFFFFFF),
    cardForeground: Color(0xFF18181B),
    popover: Color(0xFFFFFFFF),
    popoverForeground: Color(0xFF18181B),
    border: Color(0xFFE4E4E7),
    input: Color(0xFFE4E4E7),
    ring: Color(0xFF3B82F6),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF2196F3),
  );

  /// Productivity palette, dark mode. Soft sky blue primaries on graphite
  /// surfaces — easy on the eyes during long focused sessions.
  static const RefractionColors productivityDark = RefractionColors(
    primary: Color(0xFF60A5FA),
    primaryForeground: Color(0xFF121212),
    secondary: Color(0xFF1C2C47),
    secondaryForeground: Color(0xFF60A5FA),
    destructive: Color(0xFF991B1B),
    destructiveForeground: Color(0xFFFAFAFA),
    muted: Color(0xFF2B2B2B),
    mutedForeground: Color(0xFF949494),
    accent: Color(0xFF2B2B2B),
    accentForeground: Color(0xFFFAFAFA),
    background: Color(0xFF121212),
    foreground: Color(0xFFEFEFEF),
    card: Color(0xFF1A1A1A),
    cardForeground: Color(0xFFEFEFEF),
    popover: Color(0xFF1A1A1A),
    popoverForeground: Color(0xFFEFEFEF),
    border: Color(0xFF2B2B2B),
    input: Color(0xFF2B2B2B),
    ring: Color(0xFF60A5FA),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF2196F3),
  );

  /// Refraction palette, light mode. Calm and professional, without visual noise.
  static final RefractionColors refractionLight = _web(
    web.refractionLightColors,
  );

  /// Refraction palette, dark mode.
  static final RefractionColors refractionDark = _web(web.refractionDarkColors);

  /// Luxe palette, light mode. Premium and spacious.
  static final RefractionColors luxeLight = _web(web.luxeLightColors);

  /// Luxe palette, dark mode.
  static final RefractionColors luxeDark = _web(web.luxeDarkColors);

  /// Warm palette, light mode. Inviting and cozy.
  static final RefractionColors warmLight = _web(web.warmLightColors);

  /// Warm palette, dark mode.
  static final RefractionColors warmDark = _web(web.warmDarkColors);

  /// Signal palette, light mode. Focused and dense, for work that is done all day.
  static final RefractionColors signalLight = _web(web.signalLightColors);

  /// Signal palette, dark mode.
  static final RefractionColors signalDark = _web(web.signalDarkColors);

  /// Pulse palette, light mode. Energetic, bold and playful.
  static final RefractionColors pulseLight = _web(web.pulseLightColors);

  /// Pulse palette, dark mode.
  static final RefractionColors pulseDark = _web(web.pulseDarkColors);

  /// Mono palette, light mode. Technical and precise, in grays.
  static final RefractionColors monoLight = _web(web.monoLightColors);

  /// Mono palette, dark mode.
  static final RefractionColors monoDark = _web(web.monoDarkColors);

  /// The default light palette, which is the web's default too: [refractionLight].
  static final RefractionColors light = refractionLight;

  /// The default dark palette, which is the web's default too: [refractionDark].
  static final RefractionColors dark = refractionDark;

  /// Returns a copy of this palette with the given tokens replaced.
  ///
  /// Pass only the colors you want to change; everything else is carried
  /// through from the receiver. Useful for branding tweaks like a custom
  /// primary while keeping the rest of a curated palette intact.
  ///
  /// ```dart
  /// final brand = RefractionColors.minimalLight
  ///     .copyWith(primary: const Color(0xFF7C3AED));
  /// ```
  @override
  ThemeExtension<RefractionColors> copyWith({
    Color? primary,
    Color? primaryForeground,
    Color? secondary,
    Color? secondaryForeground,
    Color? destructive,
    Color? destructiveForeground,
    Color? muted,
    Color? mutedForeground,
    Color? accent,
    Color? accentForeground,
    Color? background,
    Color? foreground,
    Color? card,
    Color? cardForeground,
    Color? popover,
    Color? popoverForeground,
    Color? border,
    Color? input,
    Color? ring,
    Color? success,
    Color? warning,
    Color? info,
    Color? primaryHover,
    Color? primaryActive,
    Color? primarySoft,
    Color? primarySoftForeground,
    List<Color>? primaryGradient,
    Color? tertiary,
    Color? tertiaryForeground,
    Color? tertiarySoft,
    Color? tertiarySoftForeground,
    Color? placeholder,
    Color? surfaceSubtle,
    Color? borderSubtle,
    Color? positive,
    Color? positiveForeground,
    Color? caution,
    Color? cautionForeground,
    Color? done,
    Color? neutral,
    Color? neutralForeground,
    Color? pending,
    Color? pendingForeground,
    Color? primaryText,
    Color? destructiveText,
    Color? successText,
    Color? warningText,
    Color? infoText,
    Color? pendingText,
    Color? successForeground,
    Color? warningForeground,
    Color? infoForeground,
    Color? chart1,
    Color? chart2,
    Color? chart3,
    Color? chart4,
    Color? chart5,
    Color? overlay,
    Color? sidebarBackground,
    Color? sidebarForeground,
    Color? sidebarPrimary,
    Color? sidebarPrimaryForeground,
    Color? sidebarAccent,
    Color? sidebarAccentForeground,
    Color? sidebarBorder,
    Color? sidebarRing,
  }) {
    final copy = RefractionColors(
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      secondary: secondary ?? this.secondary,
      secondaryForeground: secondaryForeground ?? this.secondaryForeground,
      destructive: destructive ?? this.destructive,
      destructiveForeground:
          destructiveForeground ?? this.destructiveForeground,
      muted: muted ?? this.muted,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      card: card ?? this.card,
      cardForeground: cardForeground ?? this.cardForeground,
      popover: popover ?? this.popover,
      popoverForeground: popoverForeground ?? this.popoverForeground,
      border: border ?? this.border,
      input: input ?? this.input,
      ring: ring ?? this.ring,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      // Extended roles preserve their raw override state: passing nothing keeps
      // a role deriving from the base tokens rather than freezing its default.
      primaryHover: primaryHover ?? _primaryHover,
      primaryActive: primaryActive ?? _primaryActive,
      primarySoft: primarySoft ?? _primarySoft,
      primarySoftForeground: primarySoftForeground ?? _primarySoftForeground,
      primaryGradient: primaryGradient ?? _primaryGradient,
      tertiary: tertiary ?? _tertiary,
      tertiaryForeground: tertiaryForeground ?? _tertiaryForeground,
      tertiarySoft: tertiarySoft ?? _tertiarySoft,
      tertiarySoftForeground: tertiarySoftForeground ?? _tertiarySoftForeground,
      placeholder: placeholder ?? _placeholder,
      surfaceSubtle: surfaceSubtle ?? _surfaceSubtle,
      borderSubtle: borderSubtle ?? _borderSubtle,
      positive: positive ?? _positive,
      positiveForeground: positiveForeground ?? _positiveForeground,
      caution: caution ?? _caution,
      cautionForeground: cautionForeground ?? _cautionForeground,
      done: done ?? _done,
      neutral: neutral ?? _neutral,
      neutralForeground: neutralForeground ?? _neutralForeground,
      pending: pending ?? _pending,
      pendingForeground: pendingForeground ?? _pendingForeground,
      primaryText: primaryText ?? _primaryText,
      destructiveText: destructiveText ?? _destructiveText,
      successText: successText ?? _successText,
      warningText: warningText ?? _warningText,
      infoText: infoText ?? _infoText,
      pendingText: pendingText ?? _pendingText,
      successForeground: successForeground ?? _successForeground,
      warningForeground: warningForeground ?? _warningForeground,
      infoForeground: infoForeground ?? _infoForeground,
      chart1: chart1 ?? _chart1,
      chart2: chart2 ?? _chart2,
      chart3: chart3 ?? _chart3,
      chart4: chart4 ?? _chart4,
      chart5: chart5 ?? _chart5,
      overlay: overlay ?? _overlay,
      sidebarBackground: sidebarBackground ?? _sidebarBackground,
      sidebarForeground: sidebarForeground ?? _sidebarForeground,
      sidebarPrimary: sidebarPrimary ?? _sidebarPrimary,
      sidebarPrimaryForeground:
          sidebarPrimaryForeground ?? _sidebarPrimaryForeground,
      sidebarAccent: sidebarAccent ?? _sidebarAccent,
      sidebarAccentForeground:
          sidebarAccentForeground ?? _sidebarAccentForeground,
      sidebarBorder: sidebarBorder ?? _sidebarBorder,
      sidebarRing: sidebarRing ?? _sidebarRing,
    );
    return _theme == null ? copy : RefractionColors._of(copy, _theme);
  }

  /// Linearly interpolates every token between this palette and [other] by
  /// the fraction [t] (0.0 = this, 1.0 = other).
  ///
  /// Used by Flutter's animation machinery when a [ThemeData] containing
  /// this extension is animated — for example, cross-fading between light
  /// and dark mode. Returns the receiver unchanged when [other] is not a
  /// [RefractionColors].
  @override
  ThemeExtension<RefractionColors> lerp(
    ThemeExtension<RefractionColors>? other,
    double t,
  ) {
    if (other is! RefractionColors) {
      return this;
    }
    return RefractionColors(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryForeground: Color.lerp(
        primaryForeground,
        other.primaryForeground,
        t,
      )!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryForeground: Color.lerp(
        secondaryForeground,
        other.secondaryForeground,
        t,
      )!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      destructiveForeground: Color.lerp(
        destructiveForeground,
        other.destructiveForeground,
        t,
      )!,
      muted: Color.lerp(muted, other.muted, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentForeground: Color.lerp(
        accentForeground,
        other.accentForeground,
        t,
      )!,
      background: Color.lerp(background, other.background, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardForeground: Color.lerp(cardForeground, other.cardForeground, t)!,
      popover: Color.lerp(popover, other.popover, t)!,
      popoverForeground: Color.lerp(
        popoverForeground,
        other.popoverForeground,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      input: Color.lerp(input, other.input, t)!,
      ring: Color.lerp(ring, other.ring, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      // Interpolate the resolved (derived-or-overridden) values so animations
      // stay smooth whether or not a palette overrides an extended role.
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t),
      primaryActive: Color.lerp(primaryActive, other.primaryActive, t),
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t),
      primarySoftForeground: Color.lerp(
        primarySoftForeground,
        other.primarySoftForeground,
        t,
      ),
      primaryGradient: _lerpColorList(
        primaryGradient,
        other.primaryGradient,
        t,
      ),
      tertiary: Color.lerp(tertiary, other.tertiary, t),
      tertiaryForeground: Color.lerp(
        tertiaryForeground,
        other.tertiaryForeground,
        t,
      ),
      tertiarySoft: Color.lerp(tertiarySoft, other.tertiarySoft, t),
      tertiarySoftForeground: Color.lerp(
        tertiarySoftForeground,
        other.tertiarySoftForeground,
        t,
      ),
      placeholder: Color.lerp(placeholder, other.placeholder, t),
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t),
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t),
      positive: Color.lerp(positive, other.positive, t),
      positiveForeground: Color.lerp(
        positiveForeground,
        other.positiveForeground,
        t,
      ),
      caution: Color.lerp(caution, other.caution, t),
      cautionForeground: Color.lerp(
        cautionForeground,
        other.cautionForeground,
        t,
      ),
      done: Color.lerp(done, other.done, t),
      neutral: Color.lerp(neutral, other.neutral, t),
      neutralForeground: Color.lerp(
        neutralForeground,
        other.neutralForeground,
        t,
      ),
      pending: Color.lerp(pending, other.pending, t),
      pendingForeground: Color.lerp(
        pendingForeground,
        other.pendingForeground,
        t,
      ),
      primaryText: Color.lerp(primaryText, other.primaryText, t),
      destructiveText: Color.lerp(destructiveText, other.destructiveText, t),
      successText: Color.lerp(successText, other.successText, t),
      warningText: Color.lerp(warningText, other.warningText, t),
      infoText: Color.lerp(infoText, other.infoText, t),
      pendingText: Color.lerp(pendingText, other.pendingText, t),
      successForeground: Color.lerp(
        successForeground,
        other.successForeground,
        t,
      ),
      warningForeground: Color.lerp(
        warningForeground,
        other.warningForeground,
        t,
      ),
      infoForeground: Color.lerp(infoForeground, other.infoForeground, t),
      chart1: Color.lerp(chart1, other.chart1, t),
      chart2: Color.lerp(chart2, other.chart2, t),
      chart3: Color.lerp(chart3, other.chart3, t),
      chart4: Color.lerp(chart4, other.chart4, t),
      chart5: Color.lerp(chart5, other.chart5, t),
      overlay: Color.lerp(overlay, other.overlay, t),
      sidebarBackground: Color.lerp(
        sidebarBackground,
        other.sidebarBackground,
        t,
      ),
      sidebarForeground: Color.lerp(
        sidebarForeground,
        other.sidebarForeground,
        t,
      ),
      sidebarPrimary: Color.lerp(sidebarPrimary, other.sidebarPrimary, t),
      sidebarPrimaryForeground: Color.lerp(
        sidebarPrimaryForeground,
        other.sidebarPrimaryForeground,
        t,
      ),
      sidebarAccent: Color.lerp(sidebarAccent, other.sidebarAccent, t),
      sidebarAccentForeground: Color.lerp(
        sidebarAccentForeground,
        other.sidebarAccentForeground,
        t,
      ),
      sidebarBorder: Color.lerp(sidebarBorder, other.sidebarBorder, t),
      sidebarRing: Color.lerp(sidebarRing, other.sidebarRing, t),
    );
  }

  /// Interpolates two gradient stop lists. When the lists share a length the
  /// stops are lerped pairwise; otherwise the whole list snaps at the
  /// midpoint (nothing sensible interpolates a 2-stop ramp into a 5-stop one).
  static List<Color> _lerpColorList(List<Color> a, List<Color> b, double t) {
    if (a.length == b.length) {
      return <Color>[
        for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!,
      ];
    }
    return t < 0.5 ? a : b;
  }
}
