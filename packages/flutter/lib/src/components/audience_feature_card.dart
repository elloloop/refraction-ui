import 'package:flutter/material.dart';

import '../internal/card_surface.dart';
import 'card/fill_width.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionAudienceFeatureCard], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionAudienceFeatureCardStyle
    extends RefractionComponentStyle<RefractionAudienceFeatureCardStyle> {
  /// The fill.
  final Color? background;

  /// The text of the title.
  final Color? foreground;

  /// The outline.
  final Color? borderColor;

  /// The outline's width. `0` draws none.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under the fill.
  final List<BoxShadow>? shadow;

  /// The room inside.
  final EdgeInsetsGeometry? padding;

  /// The kicker, on top of the theme's.
  final TextStyle? kickerStyle;

  /// The title, on top of the theme's.
  final TextStyle? titleStyle;

  /// The body, on top of the theme's body text.
  final TextStyle? bodyStyle;

  /// Text in the footer, on top of the theme's caption.
  final TextStyle? footerStyle;

  /// Creates a style. Everything is optional.
  const RefractionAudienceFeatureCardStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.kickerStyle,
    this.titleStyle,
    this.bodyStyle,
    this.footerStyle,
  });

  @override
  RefractionAudienceFeatureCardStyle merge(
    RefractionAudienceFeatureCardStyle? other,
  ) {
    if (other == null) return this;
    return RefractionAudienceFeatureCardStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      kickerStyle: other.kickerStyle?.merge(kickerStyle) ?? kickerStyle,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      bodyStyle: other.bodyStyle?.merge(bodyStyle) ?? bodyStyle,
      footerStyle: other.footerStyle?.merge(footerStyle) ?? footerStyle,
    );
  }
}

/// RefractionAudienceFeatureCard — a marketing feature/audience card.
///
/// Accepts kicker, title, body, and an optional footer slot. In a row of cards
/// of one height, the footers line up at the bottom.
///
/// Mirrors the react-audience-feature-card / astro-audience-feature-card equivalents.
class RefractionAudienceFeatureCard extends StatelessWidget {
  /// A few words above the title, such as "For teams". A [Text] of them is
  /// shown in capitals and read as written.
  final Widget? kicker;

  /// Main title.
  final Widget title;

  /// The level of the [title] as a heading, 1 to 6.
  final int headingLevel;

  /// Body copy.
  final Widget body;

  /// Footer slot.
  final Widget? footer;

  /// The look of this one card, before the theme's own style for these cards.
  final RefractionAudienceFeatureCardStyle? style;

  /// Creates a [RefractionAudienceFeatureCard].
  const RefractionAudienceFeatureCard({
    super.key,
    this.kicker,
    required this.title,
    this.headingLevel = 3,
    required this.body,
    this.footer,
    this.style,
  }) : assert(headingLevel >= 1 && headingLevel <= 6);

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final look =
        RefractionComponentStyle.resolve<RefractionAudienceFeatureCardStyle>(
          context,
          style,
        );

    // A title that is plain text names the card.
    final heading = title;
    // Its line height and the room between its letters follow its size.
    final kickerSize = type.kicker.fontSize ?? 11;
    final card = Semantics(
      container: true,
      explicitChildNodes: true,
      label: heading is Text ? heading.data : null,
      child: Container(
        padding: look?.padding ?? EdgeInsets.all(theme.cardPadding),
        decoration: cardSurface(
          theme,
          background: look?.background,
          borderColor: look?.borderColor,
          borderWidth: look?.borderWidth,
          borderRadius: look?.borderRadius,
          shadow: look?.shadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (kicker != null) ...[
                  DefaultTextStyle(
                    style: type.kicker
                        .copyWith(
                          color: colors.primaryText,
                          height: 16 / kickerSize,
                          letterSpacing: 0.08 * kickerSize,
                        )
                        .merge(look?.kickerStyle),
                    child: _capitals(kicker!),
                  ),
                  SizedBox(height: theme.spacingSm),
                ],
                Semantics(
                  container: true,
                  header: true,
                  headingLevel: headingLevel,
                  child: DefaultTextStyle(
                    style: type.title
                        .apply(
                          fontSizeFactor: 0.9,
                          letterSpacingFactor: type.title.letterSpacing == null
                              ? 1
                              : 0.9,
                        )
                        .copyWith(
                          color: look?.foreground ?? colors.cardForeground,
                          height: 1.25,
                        )
                        .merge(look?.titleStyle),
                    child: title,
                  ),
                ),
                SizedBox(height: theme.spacingXs * 1.5),
                Semantics(
                  container: true,
                  child: DefaultTextStyle(
                    style: type.body
                        .copyWith(color: colors.mutedForeground)
                        .merge(look?.bodyStyle),
                    child: body,
                  ),
                ),
              ],
            ),
            if (footer != null)
              Padding(
                padding: EdgeInsets.only(top: theme.spacingLg),
                child: Semantics(
                  container: true,
                  child: DefaultTextStyle(
                    style: type.caption
                        .copyWith(color: colors.mutedForeground, height: 1.5)
                        .merge(look?.footerStyle),
                    child: footer!,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return FillWidth(child: card);
  }

  static Widget _capitals(Widget kicker) {
    final words = kicker is Text ? kicker.data : null;
    if (words == null) return kicker;
    final text = kicker as Text;
    return Text(
      words.toUpperCase(),
      semanticsLabel: text.semanticsLabel ?? words,
      style: text.style,
      textAlign: text.textAlign,
      maxLines: text.maxLines,
      overflow: text.overflow,
    );
  }
}
