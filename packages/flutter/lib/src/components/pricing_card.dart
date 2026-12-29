import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/button_look.dart';
import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'button.dart';
import '../internal/line_icons.dart';
import 'pricing_card/price_row.dart';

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

  /// Click handler for the CTA button. In a web page with a [ctaHref] the
  /// address is followed in its place.
  final VoidCallback? onCtaPressed;

  /// Where the CTA leads, which makes it a link. Outside of a browser only
  /// [onCtaPressed] can open it.
  final String? ctaHref;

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
    this.ctaHref,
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
        // The badge is read before the name, though it is written after it.
        Semantics(
          sortKey: const OrdinalSortKey(1),
          header: headingLevel != null,
          headingLevel: headingLevel,
          child: Text(
            name,
            style: type.title
                .apply(
                  fontSizeFactor: 0.9,
                  letterSpacingFactor: type.title.letterSpacing == null
                      ? 1
                      : 0.9,
                )
                .copyWith(color: foreground, height: 1.375)
                .merge(look?.nameStyle),
          ),
        ),
        if (badge != null)
          Semantics(
            sortKey: const OrdinalSortKey(0),
            child: RefractionBadge(
              style: (look?.badgeStyle ?? const RefractionBadgeStyle()).merge(
                RefractionBadgeStyle(
                  background: colors.primarySoft,
                  foreground: colors.primarySoftForeground,
                ),
              ),
              child: Text(badge!),
            ),
          ),
      ],
    );

    final amount = PriceRow(
      gap: _priceGap,
      price: Text(
        price,
        style: type.display
            .copyWith(
              color: foreground,
              fontFeatures: const [FontFeature.tabularFigures()],
            )
            .merge(look?.priceStyle),
      ),
      period: period == null ? null : Text(period!, style: aside),
    );
    // A label on two lines keeps the room above and below it.
    final ctaPadding = RefractionButtonSize.defaultSize
        .paddingIn(theme)
        .resolve(Directionality.of(context));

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
          borderColor: featured
              ? look?.featuredBorderColor ?? colors.primary
              : look?.borderColor,
          borderWidth: look?.borderWidth,
          borderRadius: look?.borderRadius,
          shadow: featured
              ? look?.featuredShadow ?? theme.elevationMd
              : look?.shadow,
        ),
        // A second line outside the card, so its content sits where its
        // neighbours' does.
        foregroundDecoration: featured
            ? focusRing(
                shown: true,
                color: look?.featuredBorderColor ?? colors.primary,
                width: _featuredLine,
                gap: 0,
                borderRadius:
                    look?.borderRadius ?? BorderRadius.circular(theme.radiusLg),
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
                Semantics(container: true, child: amount),
                if (description != null) ...[
                  SizedBox(height: theme.spacingSm),
                  Semantics(
                    container: true,
                    child: Text(description!, style: aside),
                  ),
                ],
                if (features.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: gap),
                    child: Semantics(
                      role: SemanticsRole.list,
                      container: true,
                      explicitChildNodes: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        spacing: _featureGap,
                        children: [
                          for (final feature in features)
                            Semantics(
                              role: SemanticsRole.listItem,
                              container: true,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    height: tickHeight,
                                    child: RefractionIcon(
                                      RefractionIcons.priceTick,
                                      size: theme.spacingLg,
                                      color:
                                          look?.tickColor ?? colors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(width: _featureGap),
                                  Expanded(
                                    child: Text(feature, style: featureStyle),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            if (cta case final cta?)
              Padding(
                padding: EdgeInsets.only(top: gap),
                child: RefractionButton(
                  onPressed: ctaHref != null && linkBrowser != null
                      ? null
                      : onCtaPressed,
                  href: ctaHref,
                  variant:
                      ctaVariant == RefractionPricingCtaVariant.defaultVariant
                      ? RefractionButtonVariant.primary
                      : RefractionButtonVariant.outline,
                  style: (look?.ctaStyle ?? const RefractionButtonStyle())
                      .merge(
                        RefractionButtonStyle(
                          padding: ctaPadding.copyWith(
                            top: theme.spacingSm,
                            bottom: theme.spacingSm,
                          ),
                        ),
                      ),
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

  /// Between the price and its period.
  static const _priceGap = 6.0;

  /// The line outside a featured card.
  static const _featuredLine = 1.0;
}
