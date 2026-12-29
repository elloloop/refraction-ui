import 'package:flutter/material.dart';

import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/link_address.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../internal/line_icons.dart';
import 'card/fill_width.dart';

/// The look of a [RefractionLinkCard], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionLinkCardStyle
    extends RefractionComponentStyle<RefractionLinkCardStyle> {
  /// The fill.
  final Color? background;

  /// The fill under the pointer.
  final Color? hoverBackground;

  /// The text and icons of a card with content of its own, and the title.
  final Color? foreground;

  /// The outline.
  final Color? borderColor;

  /// The outline under the pointer.
  final Color? hoverBorderColor;

  /// The outline's width. `0` draws none.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under the fill.
  final List<BoxShadow>? shadow;

  /// The shadows under the pointer.
  final List<BoxShadow>? hoverShadow;

  /// The room inside.
  final EdgeInsetsGeometry? padding;

  /// The ring around the card that has the keyboard's focus.
  final Color? focusRingColor;

  /// How long the change under the pointer takes.
  final Duration? duration;

  /// How much of a disabled card shows, from 0 to 1.
  final double? disabledOpacity;

  /// The room between the icon and the words.
  final double? gap;

  /// The room above the description.
  final double? descriptionGap;

  /// The room above the address.
  final double? urlGap;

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
    this.foreground,
    this.borderColor,
    this.hoverBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.hoverShadow,
    this.padding,
    this.focusRingColor,
    this.duration,
    this.disabledOpacity,
    this.gap,
    this.descriptionGap,
    this.urlGap,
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
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor: hoverBorderColor ?? other.hoverBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      hoverShadow: hoverShadow ?? other.hoverShadow,
      padding: padding ?? other.padding,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      gap: gap ?? other.gap,
      descriptionGap: descriptionGap ?? other.descriptionGap,
      urlGap: urlGap ?? other.urlGap,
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
/// or navigational shortcuts. The pointer lifts it, the keyboard's focus rings
/// it, and Enter opens it, as in a browser.
///
/// Give it a [title], and a [description], a [url] and an [icon] to go with it,
/// or a [child] of your own, which holds no button or link itself.
///
/// ```dart
/// RefractionLinkCard(
///   title: 'Documentation',
///   description: 'How to add the components to an app.',
///   url: 'docs.example.com',
///   icon: const Icon(Icons.menu_book),
///   onTap: _openDocs,
/// )
/// ```
class RefractionLinkCard extends StatelessWidget {
  /// The main title of the card.
  final String title;

  /// An optional supplementary description displayed below the title.
  final String? description;

  /// An optional URL or text string displayed to indicate the destination.
  final String? url;

  /// An optional icon displayed next to the text.
  final Widget? icon;

  /// Content of your own, in place of [title], [description], [url] and [icon].
  final Widget? child;

  /// Where the card leads. In a web page it is a link there: the browser shows
  /// the address, and follows it when there is no [onTap].
  final String? href;

  /// Called when the card is tapped. Without it and without an [href] the
  /// browser can follow, the card is disabled.
  final VoidCallback? onTap;

  /// The look of this one card, before the theme's own link card style.
  final RefractionLinkCardStyle? style;

  /// Creates a [RefractionLinkCard] with a [title] or a [child].
  const RefractionLinkCard({
    super.key,
    this.title = '',
    this.description,
    this.url,
    this.icon,
    this.child,
    this.href,
    this.onTap,
    this.style,
  }) : assert(
         title != '' || child != null,
         'A link card needs a title or a child',
       );

  /// The icon beside the title, the description and the address.
  Widget _words(BuildContext context, RefractionLinkCardStyle? look) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final urlStyle = type.caption
        .copyWith(color: colors.mutedForeground, height: 1.5)
        .merge(look?.urlStyle);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: look?.gap ?? theme.spacingMd,
      children: [
        if (icon != null)
          // The words say what the picture shows.
          ExcludeSemantics(
            child: IconTheme.merge(
              data: IconThemeData(
                color: look?.iconColor ?? colors.mutedForeground,
                // As high as the title's line, so both have one middle.
                size: look?.iconSize ?? type.title.fontSize,
              ),
              child: icon!,
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: type.title
                    .apply(
                      fontSizeFactor: 0.8,
                      letterSpacingFactor: type.title.letterSpacing == null
                          ? 1
                          : 0.8,
                    )
                    .copyWith(color: look?.foreground ?? colors.cardForeground)
                    .merge(look?.titleStyle),
              ),
              if (description != null) ...[
                SizedBox(height: look?.descriptionGap ?? theme.spacingXs),
                Text(
                  description!,
                  style: type.body
                      .copyWith(color: colors.mutedForeground)
                      .merge(look?.descriptionStyle),
                ),
              ],
              if (url != null && url!.isNotEmpty) ...[
                SizedBox(height: look?.urlGap ?? theme.spacingSm),
                Row(
                  children: [
                    RefractionIcon(
                      RefractionIcons.link,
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve(context, style);
    final background = look?.background ?? theme.colors.card;
    final foreground = look?.foreground ?? theme.colors.cardForeground;
    final content = child == null
        ? _words(context, look)
        : IconTheme.merge(
            data: IconThemeData(color: foreground),
            child: DefaultTextStyle.merge(
              style: theme.textStyle.copyWith(color: foreground),
              child: child!,
            ),
          );

    final address = linkAddress(href);
    final disabled = onTap == null && (linkBrowser == null || address == null);
    // With content of its own the title only names where it leads.
    final note = child != null && title.isNotEmpty ? title : null;

    final card = Opacity(
      opacity: disabled ? look?.disabledOpacity ?? theme.disabledOpacity : 1,
      child: Pressable(
        link: true,
        linkUrl: address,
        semanticHint: note,
        onPressed: onTap,
        builder: (context, hovered, focused) => AnimatedContainer(
          duration: motionOf(context, look?.duration),
          curve: theme.motionCurve,
          padding: look?.padding ?? EdgeInsets.all(theme.cardPadding),
          decoration: cardSurface(
            theme,
            background: hovered
                ? look?.hoverBackground ?? cardHover(theme, background)
                : background,
            borderColor: hovered
                ? look?.hoverBorderColor ?? cardHoverBorder(theme)
                : look?.borderColor,
            borderWidth: look?.borderWidth,
            borderRadius: look?.borderRadius,
            shadow: hovered
                ? look?.hoverShadow ?? theme.elevationMd
                : look?.shadow,
          ),
          foregroundDecoration: cardFocusRing(
            theme,
            shown: focused,
            color: look?.focusRingColor,
            borderRadius: look?.borderRadius,
          ),
          child: content,
        ),
      ),
    );
    return FillWidth(
      child: note == null ? card : LabelTooltip(label: note, child: card),
    );
  }
}
