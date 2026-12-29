import 'package:flutter/material.dart';

import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';

/// The look of a [RefractionBrandNetworkCell], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionBrandNetworkCellStyle
    extends RefractionComponentStyle<RefractionBrandNetworkCellStyle> {
  /// The fill.
  final Color? background;

  /// The fill under the pointer, where the cell leads somewhere.
  final Color? hoverBackground;

  /// The outline.
  final Color? borderColor;

  /// The outline of the current cell, whatever [borderColor] is.
  final Color? currentBorderColor;

  /// The outline's width. `0` draws none.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under the fill.
  final List<BoxShadow>? shadow;

  /// The room inside.
  final EdgeInsetsGeometry? padding;

  /// The ring around the cell that has the keyboard's focus.
  final Color? focusRingColor;

  /// How long the change under the pointer takes.
  final Duration? duration;

  /// The fill of the glyph box, when the cell names none.
  final Color? glyphBackground;

  /// The glyph, when the cell names no color for it.
  final Color? glyphForeground;

  /// The height and width of the glyph box.
  final double? glyphSize;

  /// The corners of the glyph box.
  final BorderRadius? glyphBorderRadius;

  /// The domain, on top of the theme's title.
  final TextStyle? domainStyle;

  /// The body, on top of the theme's body text.
  final TextStyle? bodyStyle;

  /// The link, on top of the theme's body text.
  final TextStyle? linkStyle;

  /// The badge, before the theme's own badge style.
  final RefractionBadgeStyle? badgeStyle;

  /// Creates a style. Everything is optional.
  const RefractionBrandNetworkCellStyle({
    this.background,
    this.hoverBackground,
    this.borderColor,
    this.currentBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.focusRingColor,
    this.duration,
    this.glyphBackground,
    this.glyphForeground,
    this.glyphSize,
    this.glyphBorderRadius,
    this.domainStyle,
    this.bodyStyle,
    this.linkStyle,
    this.badgeStyle,
  });

  @override
  RefractionBrandNetworkCellStyle merge(
    RefractionBrandNetworkCellStyle? other,
  ) {
    if (other == null) return this;
    return RefractionBrandNetworkCellStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      borderColor: borderColor ?? other.borderColor,
      currentBorderColor: currentBorderColor ?? other.currentBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
      glyphBackground: glyphBackground ?? other.glyphBackground,
      glyphForeground: glyphForeground ?? other.glyphForeground,
      glyphSize: glyphSize ?? other.glyphSize,
      glyphBorderRadius: glyphBorderRadius ?? other.glyphBorderRadius,
      domainStyle: other.domainStyle?.merge(domainStyle) ?? domainStyle,
      bodyStyle: other.bodyStyle?.merge(bodyStyle) ?? bodyStyle,
      linkStyle: other.linkStyle?.merge(linkStyle) ?? linkStyle,
      badgeStyle: badgeStyle?.merge(other.badgeStyle) ?? other.badgeStyle,
    );
  }
}

/// RefractionBrandNetworkCell — a card for surfacing related products in a brand network.
///
/// Renders a glyph monogram (brand tint via background/foreground colors), the product domain,
/// a "You are here" badge when [current] is true, body copy, and an optional visit link.
///
/// The whole cell is one link: the pointer tints it, the keyboard's focus rings
/// it, and Enter or Space opens it.
///
/// Mirrors the react-brand-network-cell / astro-brand-network-cell equivalents.
class RefractionBrandNetworkCell extends StatefulWidget {
  /// Single character or short string used as the brand monogram.
  final String glyph;

  /// Brand tint color for the glyph box background. Defaults to the soft tint
  /// of the theme.
  final Color? glyphBg;

  /// Color for the glyph text.
  final Color? glyphColor;

  /// Primary identifier shown below the glyph (product domain or name).
  final String domain;

  /// Supporting description text.
  final String body;

  /// Marks this cell as the current/active product in the network.
  final bool current;

  /// Text of the link at the bottom of the cell. Defaults to "Visit →".
  final String? linkLabel;

  /// Opens the product. The whole cell leads there; without it and [href] the
  /// cell leads nowhere, and shows no link.
  final VoidCallback? onTap;

  /// Where the product is. The whole cell is then a link there, which a browser
  /// shows the address of; [onTap], where given, is what a press does instead.
  final String? href;

  /// The look of this one cell, before the theme's own style for these cells.
  final RefractionBrandNetworkCellStyle? style;

  /// Creates a [RefractionBrandNetworkCell].
  const RefractionBrandNetworkCell({
    super.key,
    required this.glyph,
    this.glyphBg,
    this.glyphColor,
    required this.domain,
    required this.body,
    this.current = false,
    this.linkLabel,
    this.onTap,
    this.href,
    this.style,
  });

  @override
  State<RefractionBrandNetworkCell> createState() =>
      _RefractionBrandNetworkCellState();
}

class _RefractionBrandNetworkCellState
    extends State<RefractionBrandNetworkCell> {
  bool _hovered = false;
  bool _focused = false;

  bool get _leads => widget.onTap != null || widget.href != null;

  String get _linkLabel => widget.linkLabel ?? 'Visit →';

  @override
  Widget build(BuildContext context) {
    // A group named after the product, with its words and, over all of them,
    // one link.
    final cell = Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.domain,
      // What was under the pointer or had the focus may have lost its link.
      child: _cell(context, _leads && _hovered, _leads && _focused),
    );
    if (!_leads) return cell;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          cell,
          Positioned.fill(
            child: Pressable(
              link: true,
              linkUrl: linkAddress(widget.href),
              onPressed: widget.onTap,
              onFocusShown: (shown) => setState(() => _focused = shown),
              builder: (context, hovered, focused) => Semantics(
                label: '$_linkLabel ${widget.domain}',
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, bool hovered, bool focused) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final look =
        RefractionComponentStyle.resolve<RefractionBrandNetworkCellStyle>(
          context,
          widget.style,
        );
    final background = look?.background ?? colors.card;
    final lineWidth = look?.borderWidth ?? theme.borderWidth;
    final glyphSize = look?.glyphSize ?? theme.controlHeightMd;

    // The domain says the same in full.
    final glyphBox = ExcludeSemantics(
      child: Container(
        width: glyphSize,
        height: glyphSize,
        padding: EdgeInsets.all(theme.spacingXs),
        decoration: BoxDecoration(
          color: widget.glyphBg ?? look?.glyphBackground ?? colors.primarySoft,
          borderRadius:
              look?.glyphBorderRadius ?? BorderRadius.circular(theme.radiusSm),
        ),
        // A longer glyph gets smaller instead of leaving its box.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            widget.glyph,
            style: type.body.copyWith(
              fontWeight: FontWeight.w700,
              color:
                  widget.glyphColor ??
                  look?.glyphForeground ??
                  colors.primarySoftForeground,
            ),
          ),
        ),
      ),
    );

    return AnimatedContainer(
      duration: motionOf(context, look?.duration),
      curve: theme.motionCurve,
      padding: look?.padding ?? EdgeInsets.all(theme.cardPadding / 1.5),
      decoration:
          cardSurface(
            theme,
            background: hovered
                ? look?.hoverBackground ?? cardHover(theme, background)
                : background,
            borderColor: look?.borderColor,
            borderWidth: lineWidth,
            borderRadius: look?.borderRadius,
            shadow: look?.shadow,
          ).copyWith(
            // One pixel more than its neighbours have, and that one lies outside
            // the box: the content stays where theirs is.
            border: widget.current
                ? Border.all(
                    color: look?.currentBorderColor ?? colors.primary,
                    width: lineWidth + 1,
                    strokeAlign: 2 / (lineWidth + 1) - 1,
                  )
                : null,
          ),
      foregroundDecoration: cardFocusRing(
        theme,
        shown: focused,
        color: look?.focusRingColor,
        borderRadius: look?.borderRadius,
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
              glyphBox,
              SizedBox(height: theme.spacingMd),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: theme.spacingSm,
                runSpacing: theme.spacingXs,
                children: [
                  // The cell's group is named by it.
                  ExcludeSemantics(
                    child: Text(
                      widget.domain,
                      style: type.title
                          .apply(fontSizeFactor: 0.8)
                          .copyWith(
                            color: colors.cardForeground,
                            height: 1.375,
                            letterSpacing: 0,
                          )
                          .merge(look?.domainStyle),
                    ),
                  ),
                  if (widget.current)
                    RefractionBadge(
                      style: (look?.badgeStyle ?? const RefractionBadgeStyle())
                          .merge(
                            RefractionBadgeStyle(
                              background: colors.primarySoft,
                              foreground: colors.primarySoftForeground,
                            ),
                          ),
                      child: const Text('You are here'),
                    ),
                ],
              ),
              SizedBox(height: theme.spacingXs),
              Text(
                widget.body,
                style: type.body
                    .copyWith(color: colors.mutedForeground)
                    .merge(look?.bodyStyle),
              ),
            ],
          ),
          if (_leads)
            Padding(
              padding: EdgeInsets.only(top: theme.spacingMd),
              child: Text(
                _linkLabel,
                style: type.body
                    .copyWith(
                      fontWeight: type.label.fontWeight,
                      color: colors.primaryText,
                      decoration: hovered ? TextDecoration.underline : null,
                    )
                    .merge(look?.linkStyle),
              ),
            ),
        ],
      ),
    );
  }
}
