import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'refraction_colors.dart';
import 'refraction_component_style.dart';
import 'refraction_typography.dart';
import 'web_themes.g.dart' as web;

/// The full visual configuration for a Refraction UI app.
///
/// Bundles the semantic [RefractionColors] palette together with shared
/// values that every component reads — corner radius, optional font family,
/// and the soft/heavy [BoxShadow] stacks used by elevated surfaces such as
/// dialogs, popovers, and cards.
///
/// Use one of the named factory constructors for a curated palette
/// (`minimalLight`, `fintechDark`, `wellnessLight`, `creativeDark`,
/// `productivityLight`, …), or construct directly with a custom
/// [RefractionColors] for a fully bespoke brand.
///
/// Pass the resulting object to a [RefractionTheme] near the root of your
/// app:
///
/// ```dart
/// RefractionTheme(
///   data: RefractionThemeData.fintechDark(),
///   child: const MyApp(),
/// )
/// ```
///
/// Every curated theme has the name and the values of the web theme of that
/// name: colors, corners, shadows, heights, headings, motion, and the fonts,
/// which are the two of [RefractionFonts].
class RefractionThemeData {
  /// Semantic color tokens (`primary`, `background`, `border`, …) that all
  /// Refraction widgets paint themselves with.
  final RefractionColors colors;

  /// Default corner radius (in logical pixels) that [radiusSm], [radiusMd],
  /// [radiusLg], [radiusSheet] and [buttonRadius] come from. Defaults to `8.0`.
  final double borderRadius;

  /// The app's own font for text, in place of [RefractionFonts.sans]; also
  /// applied through [textStyle].
  final String? fontFamily;

  /// Typography tokens — fonts-by-role, the role-based type scale, an optional
  /// variable-font weight, and a text-scale factor. Defaults to a complete
  /// scale (`const RefractionTypography()`); read [resolvedTypography] to get
  /// the scale with this theme's [fontFamily] folded in.
  final RefractionTypography typography;

  // ---------------------------------------------------------------------------
  // Optional scale tokens.
  //
  // Each is stored as a nullable override with a same-named getter that
  // derives a default from an existing token (the base [borderRadius], the
  // soft/heavy shadow stacks, or a fixed step). Nothing existing has to pass
  // them. The defaults are the values of the web tokens.
  // ---------------------------------------------------------------------------

  /// Styles that correct one kind of component each; see
  /// [RefractionComponentStyle]. At most one of each kind is read, the last.
  final List<RefractionComponentStyle<dynamic>> componentStyles;

  /// How long a change of state takes: a hover, a press, a toggle. Defaults to
  /// 150 milliseconds.
  final Duration motionDuration;

  /// The curve of a change of state. Defaults to [Curves.fastOutSlowIn].
  final Curve motionCurve;

  /// The width of a border.
  final double borderWidth;

  /// The width of the ring that shows keyboard focus.
  final double focusRingWidth;

  /// How strong a disabled component is drawn, from 0 to 1.
  final double disabledOpacity;

  final List<BoxShadow>? _softShadow;
  final List<BoxShadow>? _heavyShadow;
  final List<BoxShadow>? _elevationSm;
  final List<BoxShadow>? _elevationMd;
  final List<BoxShadow>? _elevationLg;
  final Color? _shadowTint;
  final double? _radiusSm;
  final double? _radiusMd;
  final double? _radiusLg;
  final double? _radiusPill;
  final double? _radiusSheet;
  final double? _spacingXs;
  final double? _spacingSm;
  final double? _spacingMd;
  final double? _spacingLg;
  final double? _spacingXl;
  final double? _gutter;
  final double? _controlHeightSm;
  final double? _controlHeightMd;
  final double? _controlHeightLg;
  final double? _buttonRadius;
  final double? _badgeRadius;
  final double? _avatarRadius;
  final double? _cardPadding;
  final List<BoxShadow>? _cardShadow;
  final List<BoxShadow>? _dropdownShadow;
  final List<BoxShadow>? _dialogShadow;
  final double? _overlayOpacity;

  /// The shadow of a button that has a fill or an outline, unless its style has
  /// one. `null` and an empty list are none.
  final List<BoxShadow>? buttonShadow;

  /// The web theme this theme began as, for the themes that have one.
  final RefractionThemeData? _theme;

  /// The web theme, while the value that [source] reads is its own: the card
  /// corners of the theme go with its [borderRadius], not with another one.
  RefractionThemeData? _themeWith(
    Object? Function(RefractionThemeData data) source,
  ) {
    final theme = _theme;
    return theme != null && source(this) == source(theme) ? theme : null;
  }

  bool get _isDark =>
      colors.background.computeLuminance() <
      colors.foreground.computeLuminance();

  /// Soft, low-opacity shadow stack used for resting elevation — cards,
  /// quiet popovers, subtle floating panels. Back-compat alias for
  /// [elevationSm]: returns the explicit `softShadow` if one was given,
  /// otherwise the small elevation step.
  List<BoxShadow>? get softShadow => _softShadow ?? _elevationSm;

  /// Heavier shadow stack used for prominent elevation — dialogs, menus,
  /// command palettes, sheets. Back-compat alias for [elevationLg]: returns
  /// the explicit `heavyShadow` if one was given, otherwise the large
  /// elevation step.
  List<BoxShadow>? get heavyShadow => _heavyShadow ?? _elevationLg;

  /// Small resting elevation. Defaults to [softShadow].
  List<BoxShadow>? get elevationSm => _elevationSm ?? _softShadow;

  /// Medium elevation, between resting and prominent. Defaults to the heavy
  /// stack, then the soft stack.
  List<BoxShadow>? get elevationMd =>
      _elevationMd ??
      _themeWith((data) => data.heavyShadow)?._elevationMd ??
      _heavyShadow ??
      _softShadow;

  /// Large, prominent elevation. Defaults to [heavyShadow].
  List<BoxShadow>? get elevationLg => _elevationLg ?? _heavyShadow;

  /// The shadow of a card at rest. Defaults to [elevationSm].
  List<BoxShadow>? get cardShadow =>
      _cardShadow ??
      _themeWith((data) => data.elevationSm)?._cardShadow ??
      elevationSm;

  /// The shadow of a menu, a popover or the list of a select. Defaults to
  /// [elevationMd].
  List<BoxShadow>? get dropdownShadow =>
      _dropdownShadow ??
      _themeWith((data) => data.elevationMd)?._dropdownShadow ??
      elevationMd;

  /// The shadow of a dialog, a sheet or a floating panel. Defaults to
  /// [elevationLg].
  List<BoxShadow>? get dialogShadow =>
      _dialogShadow ??
      _themeWith((data) => data.elevationLg)?._dialogShadow ??
      elevationLg;

  /// How strong [RefractionColors.overlay] is behind a dialog, a sheet or a
  /// drawer, from 0 to 1. Defaults to `0.5`, and to `0.65` where the page is
  /// darker than its words.
  double get overlayOpacity =>
      _overlayOpacity ??
      _themeWith((data) => data._isDark)?._overlayOpacity ??
      (_isDark ? 0.65 : 0.5);

  /// Base color a themed shadow tints toward. Defaults to
  /// `colors.foreground`. Advertised as a token; the built-in shadow stacks
  /// keep their neutral black so appearance is unchanged.
  Color get shadowTint => _shadowTint ?? colors.foreground;

  /// Small corner radius — inputs, rows, and what sits in a larger surface.
  /// Defaults to [borderRadius] less `2`.
  double get radiusSm => _radiusSm ?? math.max(0, borderRadius - 2);

  /// Medium corner radius. Defaults to the base [borderRadius].
  double get radiusMd => _radiusMd ?? borderRadius;

  /// Large corner radius — cards, sheets, prominent surfaces. Defaults to the
  /// base [borderRadius] (set it larger for rounder cards than controls).
  double get radiusLg =>
      _radiusLg ??
      _themeWith((data) => data.borderRadius)?._radiusLg ??
      borderRadius;

  /// The corners of a button. Defaults to [radiusMd].
  double get buttonRadius =>
      _buttonRadius ??
      _themeWith((data) => data.radiusMd)?._buttonRadius ??
      radiusMd;

  /// The corners of a badge. Defaults to [radiusPill].
  double get badgeRadius =>
      _badgeRadius ??
      _themeWith((data) => data.radiusPill)?._badgeRadius ??
      radiusPill;

  /// The corners of an avatar. Defaults to [radiusPill].
  double get avatarRadius =>
      _avatarRadius ??
      _themeWith((data) => data.radiusPill)?._avatarRadius ??
      radiusPill;

  /// Fully-rounded ("pill") radius for chips, avatars, and toggles. Defaults
  /// to `999`.
  double get radiusPill => _radiusPill ?? 999.0;

  /// Bottom-sheet / large-surface radius. Defaults to `borderRadius * 3`.
  double get radiusSheet =>
      _radiusSheet ??
      _themeWith((data) => data.borderRadius)?._radiusSheet ??
      borderRadius * 3;

  /// Extra-small spacing step. Defaults to `4`.
  double get spacingXs => _spacingXs ?? 4.0;

  /// Small spacing step. Defaults to `8`.
  double get spacingSm => _spacingSm ?? 8.0;

  /// Medium spacing step. Defaults to `12`.
  double get spacingMd => _spacingMd ?? 12.0;

  /// Large spacing step. Defaults to `16`.
  double get spacingLg => _spacingLg ?? 16.0;

  /// Extra-large spacing step — card/section padding. Defaults to `24`.
  double get spacingXl => _spacingXl ?? 24.0;

  /// The space between the edge of a card, a dialog or a sheet and what is in
  /// it. Defaults to [spacingXl].
  double get cardPadding =>
      _cardPadding ??
      _themeWith((data) => data.spacingXl)?._cardPadding ??
      spacingXl;

  /// Gutter between columns/list items. Defaults to `16`.
  double get gutter => _gutter ?? 16.0;

  /// Minimum height for small controls. Defaults to `32`.
  double get controlHeightSm => _controlHeightSm ?? 32.0;

  /// Minimum height for default controls: buttons, inputs, selects. Defaults
  /// to `40`.
  double get controlHeightMd => _controlHeightMd ?? 40.0;

  /// Minimum height for large controls. Defaults to `44`.
  double get controlHeightLg => _controlHeightLg ?? 44.0;

  /// The [typography] scale with this theme's [fontFamily] folded in as the
  /// fallback family for every role, so the scale defaults to the theme font.
  RefractionTypography get resolvedTypography =>
      typography.resolveFontFamily(fontFamily);

  /// The style of one kind of component in this theme, or `null`.
  T? componentStyle<T extends RefractionComponentStyle<T>>() =>
      componentStyles.whereType<T>().lastOrNull;

  /// Creates a [RefractionThemeData] from explicit tokens.
  ///
  /// Only [colors] is required; [borderRadius] defaults to `8.0`, the shadow
  /// stacks default to `null` (components fall back to flat surfaces), and the
  /// scale tokens ([radiusMd], [spacingXl], [elevationSm], …) each derive a
  /// default from these. Most apps should prefer one of the curated factories
  /// such as [RefractionThemeData.light] or [RefractionThemeData.fintechDark].
  const RefractionThemeData({
    required this.colors,
    this.borderRadius = 8.0,
    this.fontFamily,
    this.typography = const RefractionTypography(),
    this.componentStyles = const <RefractionComponentStyle<dynamic>>[],
    this.motionDuration = const Duration(milliseconds: 150),
    this.motionCurve = Curves.fastOutSlowIn,
    this.borderWidth = 1.0,
    this.focusRingWidth = 2.0,
    this.disabledOpacity = 0.5,
    List<BoxShadow>? softShadow,
    List<BoxShadow>? heavyShadow,
    List<BoxShadow>? elevationSm,
    List<BoxShadow>? elevationMd,
    List<BoxShadow>? elevationLg,
    Color? shadowTint,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusPill,
    double? radiusSheet,
    double? spacingXs,
    double? spacingSm,
    double? spacingMd,
    double? spacingLg,
    double? spacingXl,
    double? gutter,
    double? controlHeightSm,
    double? controlHeightMd,
    double? controlHeightLg,
    double? buttonRadius,
    double? badgeRadius,
    double? avatarRadius,
    double? cardPadding,
    List<BoxShadow>? cardShadow,
    List<BoxShadow>? dropdownShadow,
    List<BoxShadow>? dialogShadow,
    double? overlayOpacity,
    this.buttonShadow,
  }) : _softShadow = softShadow,
       _heavyShadow = heavyShadow,
       _elevationSm = elevationSm,
       _elevationMd = elevationMd,
       _elevationLg = elevationLg,
       _shadowTint = shadowTint,
       _radiusSm = radiusSm,
       _radiusMd = radiusMd,
       _radiusLg = radiusLg,
       _radiusPill = radiusPill,
       _radiusSheet = radiusSheet,
       _spacingXs = spacingXs,
       _spacingSm = spacingSm,
       _spacingMd = spacingMd,
       _spacingLg = spacingLg,
       _spacingXl = spacingXl,
       _gutter = gutter,
       _controlHeightSm = controlHeightSm,
       _controlHeightMd = controlHeightMd,
       _controlHeightLg = controlHeightLg,
       _buttonRadius = buttonRadius,
       _badgeRadius = badgeRadius,
       _avatarRadius = avatarRadius,
       _cardPadding = cardPadding,
       _cardShadow = cardShadow,
       _dropdownShadow = dropdownShadow,
       _dialogShadow = dialogShadow,
       _overlayOpacity = overlayOpacity,
       _theme = null;

  /// [data] as a variation of [_theme]. For the theme itself, the values that
  /// go with another one are left to [_themeWith].
  RefractionThemeData._of(RefractionThemeData data, this._theme)
    : colors = data.colors,
      borderRadius = data.borderRadius,
      fontFamily = data.fontFamily,
      typography = data.typography,
      componentStyles = data.componentStyles,
      motionDuration = data.motionDuration,
      motionCurve = data.motionCurve,
      borderWidth = data.borderWidth,
      focusRingWidth = data.focusRingWidth,
      disabledOpacity = data.disabledOpacity,
      buttonShadow = data.buttonShadow,
      _softShadow = data._softShadow,
      _heavyShadow = data._heavyShadow,
      _elevationSm = data._elevationSm,
      _elevationMd = identical(data, _theme) ? null : data._elevationMd,
      _elevationLg = data._elevationLg,
      _shadowTint = data._shadowTint,
      _radiusSm = data._radiusSm,
      _radiusMd = data._radiusMd,
      _radiusLg = identical(data, _theme) ? null : data._radiusLg,
      _radiusPill = data._radiusPill,
      _radiusSheet = identical(data, _theme) ? null : data._radiusSheet,
      _spacingXs = data._spacingXs,
      _spacingSm = data._spacingSm,
      _spacingMd = data._spacingMd,
      _spacingLg = data._spacingLg,
      _spacingXl = data._spacingXl,
      _gutter = data._gutter,
      _controlHeightSm = data._controlHeightSm,
      _controlHeightMd = data._controlHeightMd,
      _controlHeightLg = data._controlHeightLg,
      _buttonRadius = identical(data, _theme) ? null : data._buttonRadius,
      _badgeRadius = identical(data, _theme) ? null : data._badgeRadius,
      _avatarRadius = identical(data, _theme) ? null : data._avatarRadius,
      _cardPadding = identical(data, _theme) ? null : data._cardPadding,
      _cardShadow = identical(data, _theme) ? null : data._cardShadow,
      _dropdownShadow = identical(data, _theme) ? null : data._dropdownShadow,
      _dialogShadow = identical(data, _theme) ? null : data._dialogShadow,
      _overlayOpacity = identical(data, _theme) ? null : data._overlayOpacity;

  RefractionThemeData._web(RefractionThemeData theme) : this._of(theme, theme);

  /// Minimal palette in light mode — pure monochrome, Apple/Nike feel.
  factory RefractionThemeData.minimalLight() => RefractionThemeData(
    colors: RefractionColors.minimalLight,
    softShadow: _lightSoftShadow,
    heavyShadow: _lightHeavyShadow,
  );

  /// Minimal palette in dark mode — deepest blacks, soft white foregrounds.
  factory RefractionThemeData.minimalDark() => RefractionThemeData(
    colors: RefractionColors.minimalDark,
    softShadow: _darkSoftShadow,
    heavyShadow: _darkHeavyShadow,
  );

  /// Fintech palette in light mode — Revolut-style neon green primary on a
  /// crisp neutral surface.
  factory RefractionThemeData.fintechLight() => RefractionThemeData(
    colors: RefractionColors.fintechLight,
    softShadow: _lightSoftShadow,
    heavyShadow: _lightHeavyShadow,
  );

  /// Fintech palette in dark mode — bright accent green over deep blue-black
  /// chrome.
  factory RefractionThemeData.fintechDark() => RefractionThemeData(
    colors: RefractionColors.fintechDark,
    softShadow: _darkSoftShadow,
    heavyShadow: _darkHeavyShadow,
  );

  /// Wellness palette in light mode — warm off-whites, organic taupe
  /// borders, soft coral accents (Flo / Headspace feel).
  factory RefractionThemeData.wellnessLight() => RefractionThemeData(
    colors: RefractionColors.wellnessLight,
    softShadow: _lightSoftShadow,
    heavyShadow: _lightHeavyShadow,
  );

  /// Wellness palette in dark mode — warm browns and muted coral primaries.
  factory RefractionThemeData.wellnessDark() => RefractionThemeData(
    colors: RefractionColors.wellnessDark,
    softShadow: _darkSoftShadow,
    heavyShadow: _darkHeavyShadow,
  );

  /// Creative palette in light mode — Discord/Figma "blurple" energy on
  /// neutral white chrome.
  factory RefractionThemeData.creativeLight() => RefractionThemeData(
    colors: RefractionColors.creativeLight,
    softShadow: _lightSoftShadow,
    heavyShadow: _lightHeavyShadow,
  );

  /// Creative palette in dark mode — indigo primaries on near-black
  /// surfaces.
  factory RefractionThemeData.creativeDark() => RefractionThemeData(
    colors: RefractionColors.creativeDark,
    softShadow: _darkSoftShadow,
    heavyShadow: _darkHeavyShadow,
  );

  /// Productivity palette in light mode — Linear-style subdued blues on
  /// crisp clean grays.
  factory RefractionThemeData.productivityLight() => RefractionThemeData(
    colors: RefractionColors.productivityLight,
    softShadow: _lightSoftShadow,
    heavyShadow: _lightHeavyShadow,
  );

  /// Productivity palette in dark mode — soft sky blue on graphite.
  factory RefractionThemeData.productivityDark() => RefractionThemeData(
    colors: RefractionColors.productivityDark,
    softShadow: _darkSoftShadow,
    heavyShadow: _darkHeavyShadow,
  );

  /// Refraction theme in light mode — calm and professional, without visual
  /// noise.
  static RefractionThemeData refractionLight() =>
      RefractionThemeData._web(web.refractionLight());

  /// Refraction theme in dark mode; see [refractionLight].
  static RefractionThemeData refractionDark() =>
      RefractionThemeData._web(web.refractionDark());

  /// Luxe theme in light mode — premium and spacious, with round buttons.
  static RefractionThemeData luxeLight() =>
      RefractionThemeData._web(web.luxeLight());

  /// Luxe theme in dark mode; see [luxeLight].
  static RefractionThemeData luxeDark() =>
      RefractionThemeData._web(web.luxeDark());

  /// Warm theme in light mode — inviting and cozy, with soft corners.
  static RefractionThemeData warmLight() =>
      RefractionThemeData._web(web.warmLight());

  /// Warm theme in dark mode; see [warmLight].
  static RefractionThemeData warmDark() =>
      RefractionThemeData._web(web.warmDark());

  /// Signal theme in light mode — focused and dense, with 32 pixel controls.
  static RefractionThemeData signalLight() =>
      RefractionThemeData._web(web.signalLight());

  /// Signal theme in dark mode; see [signalLight].
  static RefractionThemeData signalDark() =>
      RefractionThemeData._web(web.signalDark());

  /// Pulse theme in light mode — energetic and bold, with round buttons.
  static RefractionThemeData pulseLight() =>
      RefractionThemeData._web(web.pulseLight());

  /// Pulse theme in dark mode; see [pulseLight].
  static RefractionThemeData pulseDark() =>
      RefractionThemeData._web(web.pulseDark());

  /// Mono theme in light mode — technical and precise, without shadows, with
  /// headings in [RefractionFonts.mono].
  static RefractionThemeData monoLight() =>
      RefractionThemeData._web(_monoHeadings(web.monoLight()));

  /// Mono theme in dark mode; see [monoLight].
  static RefractionThemeData monoDark() =>
      RefractionThemeData._web(_monoHeadings(web.monoDark()));

  static RefractionThemeData _monoHeadings(RefractionThemeData data) =>
      data.copyWith(
        typography: data.typography.copyWith(fontDisplay: RefractionFonts.mono),
      );

  /// The default light theme, which is the web's default too: [refractionLight].
  factory RefractionThemeData.light() => RefractionThemeData.refractionLight();

  /// The default dark theme, which is the web's default too: [refractionDark].
  factory RefractionThemeData.dark() => RefractionThemeData.refractionDark();

  // Soft, diffused shadows in layers: those of the web themes of the same
  // names, where each blur is a CSS length. `(length - 1) * _perCssBlur` is the
  // `blurRadius` that blurs as much, as CSS takes half the length for its sigma
  // and Flutter `blurRadius / √3 + 0.5`.
  static const double _perCssBlur = 0.8660254037844386;

  static const List<BoxShadow> _lightSoftShadow = [
    BoxShadow(
      color: Color(0x05000000),
      blurRadius: 3 * _perCssBlur,
      offset: Offset(0, 2),
    ),
    BoxShadow(
      color: Color(0x05000000),
      blurRadius: 9 * _perCssBlur,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> _lightHeavyShadow = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 11 * _perCssBlur,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x05000000),
      blurRadius: 31 * _perCssBlur,
      offset: Offset(0, 12),
    ),
  ];

  static const List<BoxShadow> _darkSoftShadow = [
    BoxShadow(
      color: Color(0x19000000),
      blurRadius: 7 * _perCssBlur,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> _darkHeavyShadow = [
    BoxShadow(
      color: Color(0x2A000000),
      blurRadius: 23 * _perCssBlur,
      offset: Offset(0, 10),
    ),
  ];

  /// Returns a copy of this theme data with the given fields replaced.
  ///
  /// Pass only the fields you want to override; everything else is carried
  /// from the receiver. Useful for deriving variants — for example, a
  /// theme with the wellness palette but a custom font:
  ///
  /// ```dart
  /// final branded = RefractionThemeData.wellnessLight()
  ///     .copyWith(fontFamily: 'Inter', borderRadius: 12);
  /// ```
  RefractionThemeData copyWith({
    RefractionColors? colors,
    double? borderRadius,
    String? fontFamily,
    RefractionTypography? typography,
    List<RefractionComponentStyle<dynamic>>? componentStyles,
    Duration? motionDuration,
    Curve? motionCurve,
    double? borderWidth,
    double? focusRingWidth,
    double? disabledOpacity,
    List<BoxShadow>? softShadow,
    List<BoxShadow>? heavyShadow,
    List<BoxShadow>? elevationSm,
    List<BoxShadow>? elevationMd,
    List<BoxShadow>? elevationLg,
    Color? shadowTint,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusPill,
    double? radiusSheet,
    double? spacingXs,
    double? spacingSm,
    double? spacingMd,
    double? spacingLg,
    double? spacingXl,
    double? gutter,
    double? controlHeightSm,
    double? controlHeightMd,
    double? controlHeightLg,
    double? buttonRadius,
    double? badgeRadius,
    double? avatarRadius,
    double? cardPadding,
    List<BoxShadow>? cardShadow,
    List<BoxShadow>? dropdownShadow,
    List<BoxShadow>? dialogShadow,
    double? overlayOpacity,
    List<BoxShadow>? buttonShadow,
  }) {
    final copy = RefractionThemeData(
      colors: colors ?? this.colors,
      borderRadius: borderRadius ?? this.borderRadius,
      fontFamily: fontFamily ?? this.fontFamily,
      typography: typography ?? this.typography,
      componentStyles: componentStyles ?? this.componentStyles,
      motionDuration: motionDuration ?? this.motionDuration,
      motionCurve: motionCurve ?? this.motionCurve,
      borderWidth: borderWidth ?? this.borderWidth,
      focusRingWidth: focusRingWidth ?? this.focusRingWidth,
      disabledOpacity: disabledOpacity ?? this.disabledOpacity,
      // Scale tokens carry their raw override state (never the derived
      // default) so an untouched tier keeps deriving from the base tokens.
      softShadow: softShadow ?? _softShadow,
      heavyShadow: heavyShadow ?? _heavyShadow,
      elevationSm: elevationSm ?? _elevationSm,
      elevationMd: elevationMd ?? _elevationMd,
      elevationLg: elevationLg ?? _elevationLg,
      shadowTint: shadowTint ?? _shadowTint,
      radiusSm: radiusSm ?? _radiusSm,
      radiusMd: radiusMd ?? _radiusMd,
      radiusLg: radiusLg ?? _radiusLg,
      radiusPill: radiusPill ?? _radiusPill,
      radiusSheet: radiusSheet ?? _radiusSheet,
      spacingXs: spacingXs ?? _spacingXs,
      spacingSm: spacingSm ?? _spacingSm,
      spacingMd: spacingMd ?? _spacingMd,
      spacingLg: spacingLg ?? _spacingLg,
      spacingXl: spacingXl ?? _spacingXl,
      gutter: gutter ?? _gutter,
      controlHeightSm: controlHeightSm ?? _controlHeightSm,
      controlHeightMd: controlHeightMd ?? _controlHeightMd,
      controlHeightLg: controlHeightLg ?? _controlHeightLg,
      buttonRadius: buttonRadius ?? _buttonRadius,
      badgeRadius: badgeRadius ?? _badgeRadius,
      avatarRadius: avatarRadius ?? _avatarRadius,
      cardPadding: cardPadding ?? _cardPadding,
      cardShadow: cardShadow ?? _cardShadow,
      dropdownShadow: dropdownShadow ?? _dropdownShadow,
      dialogShadow: dialogShadow ?? _dialogShadow,
      overlayOpacity: overlayOpacity ?? _overlayOpacity,
      buttonShadow: buttonShadow ?? this.buttonShadow,
    );
    return _theme == null ? copy : RefractionThemeData._of(copy, _theme);
  }

  /// A base [TextStyle] in the theme's font and [RefractionColors.foreground].
  /// The font is [fontFamily], else [RefractionTypography.fontBody], else
  /// [RefractionFonts.sans].
  ///
  /// Use this as the starting point for body copy so text picks up the
  /// active palette automatically and stays readable across light/dark
  /// switches.
  TextStyle get textStyle {
    return TextStyle(
      fontFamily: fontFamily ?? typography.fontBody ?? RefractionFonts.sans,
      color: colors.foreground,
    );
  }
}
