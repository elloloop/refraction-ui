import 'package:flutter/material.dart';
import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionLinkCard], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionLinkCardStyle
    extends RefractionComponentStyle<RefractionLinkCardStyle> {
  /// The fill.
  final Color? background;

  /// The fill under the pointer.
  final Color? hoverBackground;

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

  /// The ring around the card that has the keyboard's focus.
  final Color? focusRingColor;

  /// The icon.
  final Color? iconColor;

  /// The icon's height and width.
  final double? iconSize;

  /// The title, on top of the theme's.
  final TextStyle? titleStyle;

  /// The description, on top of the theme's body text.
  final TextStyle? descriptionStyle;

  /// The address, on top of the theme's caption.
  final TextStyle? urlStyle;

  /// Creates a style. Everything is optional.
  const RefractionLinkCardStyle({
    this.background,
    this.hoverBackground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.focusRingColor,
    this.iconColor,
    this.iconSize,
    this.titleStyle,
    this.descriptionStyle,
    this.urlStyle,
  });

  @override
  RefractionLinkCardStyle merge(RefractionLinkCardStyle? other) {
    if (other == null) return this;
    return RefractionLinkCardStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      iconColor: iconColor ?? other.iconColor,
      iconSize: iconSize ?? other.iconSize,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      urlStyle: other.urlStyle?.merge(urlStyle) ?? urlStyle,
    );
  }
}

/// A card that acts entirely as a clickable link.
///
/// Typically used to display external resources, documentation links,
/// or navigational shortcuts. The pointer tints it, the keyboard's focus rings
/// it, and Enter or Space opens it.
class RefractionLinkCard extends StatelessWidget {
  /// The main title of the card.
  final String title;

  /// An optional supplementary description displayed below the title.
  final String? description;

  /// An optional URL or text string displayed to indicate the destination.
  final String? url;

  /// An optional icon displayed next to the text.
  final Widget? icon;

  /// Called when the card is tapped. If null, the card is disabled.
  final VoidCallback? onTap;

  /// The look of this one card, before the theme's own link card style.
  final RefractionLinkCardStyle? style;

  /// Creates a [RefractionLinkCard].
  const RefractionLinkCard({
    super.key,
    required this.title,
    this.description,
    this.url,
    this.icon,
    this.onTap,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final look = RefractionComponentStyle.resolve<RefractionLinkCardStyle>(
      context,
      style,
    );
    final background = look?.background ?? colors.card;
    final urlStyle = type.caption
        .copyWith(color: colors.mutedForeground)
        .merge(look?.urlStyle);

    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          IconTheme.merge(
            data: IconThemeData(
              color: look?.iconColor ?? colors.mutedForeground,
              // As high as the title's line, so both have one middle.
              size: look?.iconSize ?? type.title.fontSize,
            ),
            child: icon!,
          ),
          SizedBox(width: theme.spacingMd),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: type.title
                    .apply(fontSizeFactor: 0.8)
                    .copyWith(color: colors.cardForeground)
                    .merge(look?.titleStyle),
              ),
              if (description != null) ...[
                SizedBox(height: theme.spacingXs),
                Text(
                  description!,
                  style: type.body
                      .copyWith(color: colors.mutedForeground)
                      .merge(look?.descriptionStyle),
                ),
              ],
              if (url != null) ...[
                SizedBox(height: theme.spacingSm),
                Row(
                  children: [
                    Icon(
                      Icons.link,
                      size: MediaQuery.textScalerOf(
                        context,
                      ).scale(urlStyle.fontSize!),
                      color: urlStyle.color,
                    ),
                    SizedBox(width: theme.spacingXs),
                    Expanded(
                      child: Text(
                        url!,
                        style: urlStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );

    return Opacity(
      opacity: onTap == null ? theme.disabledOpacity : 1,
      child: Pressable(
        link: true,
        onPressed: onTap,
        builder: (context, hovered, focused) => AnimatedContainer(
          duration: motionOf(context),
          curve: theme.motionCurve,
          padding: look?.padding ?? EdgeInsets.all(theme.spacingLg),
          decoration: cardSurface(
            theme,
            background: hovered
                ? look?.hoverBackground ?? cardHover(theme, background)
                : background,
            borderColor: look?.borderColor,
            borderWidth: look?.borderWidth,
            borderRadius: look?.borderRadius,
            shadow: look?.shadow,
          ),
          foregroundDecoration: focused
              ? cardRing(
                  theme,
                  color: look?.focusRingColor ?? colors.ring,
                  borderRadius: look?.borderRadius,
                )
              : null,
          child: content,
        ),
      ),
    );
  }
}
