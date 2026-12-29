import 'package:flutter/material.dart';

/// The two fonts that this package brings, under the names that an app reaches
/// them by. They are the files that the web packages serve, so text has the same
/// shapes and widths on every device.
abstract final class RefractionFonts {
  /// Inter, the font of text: weights 300 to 700, upright and italic. For an
  /// app's own text outside the components, give it to
  /// `ThemeData(fontFamily: RefractionFonts.sans)`.
  static const String sans = 'packages/refraction_ui/Inter';

  /// JetBrains Mono without ligatures, the font of code: weights 300 to 700.
  static const String mono = 'packages/refraction_ui/JetBrains Mono';
}

/// Typography tokens for a Refraction UI app: fonts-by-role, a role-based type
/// scale, an optional variable-font weight axis, and a global text-scale
/// factor.
///
/// Like [RefractionColors], every field is optional and every role resolves to
/// a sensible default, so `const RefractionTypography()` already exposes a
/// complete, usable scale. Supply a font-by-role (e.g. a display face distinct
/// from body copy), override an individual role's [TextStyle], set a
/// [variableWeight] to drive a variable font's `wght` axis, or nudge
/// [textScale] to grow/shrink the whole scale — each independently of the rest.
///
/// The role names mirror the React/Astro Refraction type scale so the same
/// design decision travels across platforms.
@immutable
class RefractionTypography {
  /// Font family for large display/headline/title roles. Falls back to
  /// [fontBody] when unset.
  final String? fontDisplay;

  /// Font family for body/label/caption/kicker roles. When unset, a role has the
  /// family of its own [TextStyle], and without one [RefractionFonts.sans].
  final String? fontBody;

  /// Monospace font family for code, file paths and time codes. When unset,
  /// those use [RefractionFonts.mono], never [fontBody]: lines of code only
  /// line up in a font of equal widths.
  final String? fontMono;

  /// Serif font family. Advertised as a token for consumers; not applied to
  /// any role in the default scale.
  final String? fontSerif;

  /// Global multiplier applied to every role's `fontSize`. Defaults to `1.0`
  /// (no scaling). Use it for a responsive/accessibility bump without editing
  /// each role.
  final double textScale;

  /// Optional variable-font weight (the `wght` axis, ~1–1000). When set it is
  /// applied as a [FontVariation] to every role, so a single value re-weights
  /// the whole scale on a variable face.
  final double? variableWeight;

  /// The weight of [display], [headline] and [title]. Defaults to
  /// [FontWeight.w600].
  final FontWeight headingWeight;

  /// The space between the letters of [display], [headline] and [title], as a
  /// share of their font size (an `em` on the web). Defaults to `-0.02`.
  final double headingLetterSpacing;

  /// The line height of [display], [headline] and [title], as a multiple of
  /// their font size. Defaults to `1.2`.
  final double headingLineHeight;

  final TextStyle? _display;
  final TextStyle? _headline;
  final TextStyle? _title;
  final TextStyle? _body;
  final TextStyle? _label;
  final TextStyle? _caption;
  final TextStyle? _kicker;

  /// Creates a [RefractionTypography]. All arguments are optional; omitted
  /// roles fall back to the default scale below.
  const RefractionTypography({
    this.fontDisplay,
    this.fontBody,
    this.fontMono,
    this.fontSerif,
    this.textScale = 1.0,
    this.variableWeight,
    this.headingWeight = FontWeight.w600,
    this.headingLetterSpacing = -0.02,
    this.headingLineHeight = 1.2,
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? kicker,
  }) : _display = display,
       _headline = headline,
       _title = title,
       _body = body,
       _label = label,
       _caption = caption,
       _kicker = kicker;

  // The roles that are not headings (family/weight/text-scale are layered on at read time).
  static const TextStyle _bodyBase = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle _labelBase = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle _captionBase = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle _kickerBase = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.3,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: 0.8,
  );

  /// Largest role — hero/marketing headlines. 36 pixels.
  TextStyle get display => _heading(_display, 36);

  /// Section headline. 30 pixels.
  TextStyle get headline => _heading(_headline, 30);

  /// Card/panel title. 20 pixels.
  TextStyle get title => _heading(_title, 20);

  /// Default body copy. 14 pixels.
  TextStyle get body => _resolve(_body ?? _bodyBase, fontBody);

  /// Form labels and small emphasis. 14 pixels.
  TextStyle get label => _resolve(_label ?? _labelBase, fontBody);

  /// Secondary/caption copy. 12 pixels.
  TextStyle get caption => _resolve(_caption ?? _captionBase, fontBody);

  /// Uppercase eyebrow/kicker above a heading. 11 pixels.
  TextStyle get kicker => _resolve(_kicker ?? _kickerBase, fontBody);

  String? get _displayFont => fontDisplay ?? fontBody;

  TextStyle _heading(TextStyle? own, double size) => _resolve(
    own ??
        TextStyle(
          fontSize: size,
          fontWeight: headingWeight,
          height: headingLineHeight,
          leadingDistribution: TextLeadingDistribution.even,
          letterSpacing: headingLetterSpacing * size * textScale,
        ),
    _displayFont,
  );

  TextStyle _resolve(TextStyle base, String? family) {
    var style = base;
    // A style's own family is left as it is: writing it again would add the
    // name of its package twice.
    if (family != null || style.fontFamily == null) {
      style = style.copyWith(fontFamily: family ?? RefractionFonts.sans);
    }
    if (textScale != 1.0 && style.fontSize != null) {
      style = style.copyWith(fontSize: style.fontSize! * textScale);
    }
    if (variableWeight != null) {
      style = style.copyWith(
        fontVariations: <FontVariation>[FontVariation('wght', variableWeight!)],
      );
    }
    return style;
  }

  /// Returns a copy whose unset font-by-role families fall back to [base].
  ///
  /// [RefractionThemeData] calls this with its `fontFamily` so the whole type
  /// scale defaults to the theme's font, matching the pre-existing behavior of
  /// `RefractionThemeData.textStyle`.
  RefractionTypography resolveFontFamily(String? base) {
    if (base == null) return this;
    return copyWith(
      fontDisplay: fontDisplay ?? base,
      fontBody: fontBody ?? base,
      fontSerif: fontSerif ?? base,
    );
  }

  /// Returns a copy with the given fields replaced; omitted fields are carried
  /// through from the receiver (including any per-role [TextStyle] overrides).
  RefractionTypography copyWith({
    String? fontDisplay,
    String? fontBody,
    String? fontMono,
    String? fontSerif,
    double? textScale,
    double? variableWeight,
    FontWeight? headingWeight,
    double? headingLetterSpacing,
    double? headingLineHeight,
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? kicker,
  }) {
    return RefractionTypography(
      fontDisplay: fontDisplay ?? this.fontDisplay,
      fontBody: fontBody ?? this.fontBody,
      fontMono: fontMono ?? this.fontMono,
      fontSerif: fontSerif ?? this.fontSerif,
      textScale: textScale ?? this.textScale,
      variableWeight: variableWeight ?? this.variableWeight,
      headingWeight: headingWeight ?? this.headingWeight,
      headingLetterSpacing: headingLetterSpacing ?? this.headingLetterSpacing,
      headingLineHeight: headingLineHeight ?? this.headingLineHeight,
      display: display ?? _display,
      headline: headline ?? _headline,
      title: title ?? _title,
      body: body ?? _body,
      label: label ?? _label,
      caption: caption ?? _caption,
      kicker: kicker ?? _kicker,
    );
  }
}
