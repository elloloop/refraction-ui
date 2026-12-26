import 'package:flutter/material.dart';

import '../internal/card_surface.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'button.dart';

/// Visual style of the CTA button in a [RefractionPricingCard].
enum RefractionPricingCtaVariant {
  /// Standard filled button, using the theme's primary colors.
  defaultVariant,

  /// Outlined button, using the theme's outline / input colors.
  outline,
}

/// The look of a [RefractionPricingCard], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionPricingCardStyle
    extends RefractionComponentStyle<RefractionPricingCardStyle> {
  /// The fill.
  final Color? background;

  /// The fill of the featured card. Defaults to [background].
  final Color? featuredBackground;

  /// The plan's name, the price and the features.
  final Color? foreground;

  /// The outline.
  final Color? borderColor;

  /// The outline of the featured card, whatever [borderColor] is.
  final Color? featuredBorderColor;

  /// The outline's width. `0` draws none.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under the fill.
  final List<BoxShadow>? shadow;

  /// The shadows under the featured card.
  final List<BoxShadow>? featuredShadow;

  /// The room inside.
  final EdgeInsetsGeometry? padding;

  /// The room above the features and above the button.
  final double? gap;

  /// The plan's name, on top of the theme's title.
  final TextStyle? nameStyle;

  /// The price, on top of the theme's largest text.
  final TextStyle? priceStyle;

  /// The period and the description, on top of the theme's body text.
  final TextStyle? descriptionStyle;

  /// The features, on top of the theme's body text.
  final TextStyle? featureStyle;

  /// The tick before a feature.
  final Color? tickColor;

  /// The badge, before the theme's own badge style.
  final RefractionBadgeStyle? badgeStyle;

  /// The button, before the theme's own button style.
  final RefractionButtonStyle? ctaStyle;

  /// Creates a style. Everything is optional.
  const RefractionPricingCardStyle({
    this.background,
    this.featuredBackground,
    this.foreground,
    this.borderColor,
    this.featuredBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.featuredShadow,
    this.padding,
    this.gap,
    this.nameStyle,
    this.priceStyle,
    this.descriptionStyle,
    this.featureStyle,
    this.tickColor,
    this.badgeStyle,
    this.ctaStyle,
  });

  @override
  RefractionPricingCardStyle merge(RefractionPricingCardStyle? other) {
    if (other == null) return this;
    return RefractionPricingCardStyle(
      background: background ?? other.background,
      featuredBackground: featuredBackground ?? other.featuredBackground,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      featuredBorderColor: featuredBorderColor ?? other.featuredBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      featuredShadow: featuredShadow ?? other.featuredShadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      nameStyle: other.nameStyle?.merge(nameStyle) ?? nameStyle,
      priceStyle: other.priceStyle?.merge(priceStyle) ?? priceStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      featureStyle: other.featureStyle?.merge(featureStyle) ?? featureStyle,
      tickColor: tickColor ?? other.tickColor,
      badgeStyle: badgeStyle?.merge(other.badgeStyle) ?? other.badgeStyle,
      ctaStyle: ctaStyle?.merge(other.ctaStyle) ?? other.ctaStyle,
    );
  }
}

/// RefractionPricingCard — a self-contained pricing plan card.
///
/// Renders an optional badge, the plan name, price + optional period, optional
/// description, a feature checklist, and an optional full-width CTA button. In a row of
/// cards of one height, the buttons line up at the bottom.
///
/// Mirrors the react-pricing-card / astro-pricing-card equivalents.
class RefractionPricingCard extends StatelessWidget {
  /// Optional badge label (e.g. "Most popular"), at the end of the line of the
  /// plan's name, or above it when the name is long.
  final String? badge;

  /// Plan name (e.g. "Pro", "Starter").
  final String name;

  /// The level of the name as a heading for a screen reader, from 1 to 6: the
  /// one that fits the outline of the page. Without it the name is plain text.
  final int? headingLevel;

  /// Price string (e.g. "$29", "Free").
  final String price;

  /// Billing period or qualifier (e.g. "/ month", "forever").
  final String? period;

  /// Short marketing description.
  final String? description;

  /// List of included features to render as a checklist.
  final List<String> features;

  /// CTA button label. Leave it out for a plan with nothing to press, such as
  /// the current one.
  final String? cta;

  /// Visual variant for the CTA. Defaults to [RefractionPricingCtaVariant.defaultVariant].
  final RefractionPricingCtaVariant ctaVariant;

  /// Highlights the card with an outline in the primary color and a deeper
  /// shadow.
  final bool featured;

  /// Click handler for the CTA button.
  final VoidCallback? onCtaPressed;

  /// The look of this one card, before the theme's own pricing card style.
  final RefractionPricingCardStyle? style;

  /// Creates a [RefractionPricingCard].
  const RefractionPricingCard({
    super.key,
    this.badge,
    required this.name,
    this.headingLevel,
    required this.price,
    this.period,
    this.description,
    required this.features,
    this.cta,
    this.ctaVariant = RefractionPricingCtaVariant.defaultVariant,
    this.featured = false,
    this.onCtaPressed,
    this.style,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'headingLevel must be from 1 to 6',
       );

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final look = RefractionComponentStyle.resolve<RefractionPricingCardStyle>(
      context,
      style,
    );
    final foreground = look?.foreground ?? colors.cardForeground;
    final gap = look?.gap ?? theme.spacingXl;
    final aside = type.body
        .copyWith(color: colors.mutedForeground)
        .merge(look?.descriptionStyle);
    final featureStyle = type.body
        .copyWith(color: foreground)
        .merge(look?.featureStyle);
    // As high as the first line of a feature, so the tick sits in its middle.
    final tickHeight =
        MediaQuery.textScalerOf(context).scale(featureStyle.fontSize!) *
        featureStyle.height!;

    final head = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      // Beside a long name there is no room for the badge: it goes above.
      verticalDirection: VerticalDirection.up,
      spacing: theme.spacingMd,
      runSpacing: theme.spacingSm,
      children: [
        Semantics(
          header: headingLevel != null,
          headingLevel: headingLevel,
          child: Text(
            name,
            style: type.title
                .apply(fontSizeFactor: 0.9)
                .copyWith(color: foreground)
                .merge(look?.nameStyle),
          ),
        ),
        if (badge != null)
          RefractionBadge(
            style: (look?.badgeStyle ?? const RefractionBadgeStyle()).merge(
              RefractionBadgeStyle(
                background: colors.primarySoft,
                foreground: colors.primarySoftForeground,
              ),
            ),
            child: Text(badge!),
          ),
      ],
    );

    // One paragraph, so that both stand on one line and a long period moves
    // to the next.
    final amount = Text.rich(
      TextSpan(
        style: aside,
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Text(
              price,
              style: type.display
                  .copyWith(color: foreground)
                  .merge(look?.priceStyle),
            ),
          ),
          if (period != null) ...[
            const TextSpan(text: ' '),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: Text(period!, style: aside),
            ),
          ],
        ],
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: name,
      child: Container(
        padding: look?.padding ?? EdgeInsets.all(theme.cardPadding),
        decoration: cardSurface(
          theme,
          background: featured
              ? look?.featuredBackground ?? look?.background
              : look?.background,
          borderColor: look?.borderColor,
          borderWidth: look?.borderWidth,
          borderRadius: look?.borderRadius,
          shadow: featured
              ? look?.featuredShadow ?? theme.elevationMd
              : look?.shadow,
        ),
        foregroundDecoration: featured
            ? cardRing(
                theme,
                color: look?.featuredBorderColor ?? colors.primary,
                borderRadius: look?.borderRadius,
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                head,
                SizedBox(height: theme.spacingMd),
                amount,
                if (description != null) ...[
                  SizedBox(height: theme.spacingSm),
                  Text(description!, style: aside),
                ],
                for (final (index, feature) in features.indexed)
                  Padding(
                    padding: EdgeInsets.only(
                      top: index == 0 ? gap : _featureGap,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: tickHeight,
                          child: Icon(
                            Icons.check_rounded,
                            size: theme.spacingLg,
                            color: look?.tickColor ?? colors.primaryText,
                          ),
                        ),
                        const SizedBox(width: _featureGap),
                        Expanded(child: Text(feature, style: featureStyle)),
                      ],
                    ),
                  ),
              ],
            ),
            if (cta case final cta?)
              Padding(
                padding: EdgeInsets.only(top: gap),
                child: RefractionButton(
                  onPressed: onCtaPressed,
                  variant:
                      ctaVariant == RefractionPricingCtaVariant.defaultVariant
                      ? RefractionButtonVariant.primary
                      : RefractionButtonVariant.outline,
                  style: look?.ctaStyle,
                  child: Text(cta, textAlign: TextAlign.center),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Between two features, and between a tick and its feature.
  static const _featureGap = 10.0;
}
