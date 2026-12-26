import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionFooter], down to the pixel. What a field leaves out
/// comes from the theme's tokens.
class RefractionFooterStyle
    extends RefractionComponentStyle<RefractionFooterStyle> {
  /// The footer.
  final Color? background;

  /// The line above the footer and the one above its last row.
  final Color? borderColor;

  /// The width of those lines. Zero leaves them out.
  final double? borderWidth;

  /// The room around what the footer holds.
  final EdgeInsets? padding;

  /// The width that what the footer holds never goes over.
  final double? maxWidth;

  /// The room between columns, and between those and the last row.
  final double? gap;

  /// The least width of a column.
  final double? columnWidth;

  /// The titles of the columns, on top of the theme's text.
  final TextStyle? titleStyle;

  /// The links and the copyright line.
  final Color? foreground;

  /// A link under the pointer or with the keyboard's focus.
  final Color? hoverForeground;

  /// The ring around the link that has the keyboard's focus.
  final Color? focusRingColor;

  /// The size of an icon that has none of its own.
  final double? iconSize;

  /// The links and the copyright line, on top of the theme's text. Their color
  /// is one of the foregrounds.
  final TextStyle? textStyle;

  /// Creates a style. Everything is optional.
  const RefractionFooterStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.padding,
    this.maxWidth,
    this.gap,
    this.columnWidth,
    this.titleStyle,
    this.foreground,
    this.hoverForeground,
    this.focusRingColor,
    this.iconSize,
    this.textStyle,
  });

  @override
  RefractionFooterStyle merge(RefractionFooterStyle? other) {
    if (other == null) return this;
    return RefractionFooterStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      padding: padding ?? other.padding,
      maxWidth: maxWidth ?? other.maxWidth,
      gap: gap ?? other.gap,
      columnWidth: columnWidth ?? other.columnWidth,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      iconSize: iconSize ?? other.iconSize,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
    );
  }
}

/// A social-media link displayed in the trailing row of [RefractionFooter].
///
/// If [icon] is provided it is used as the visual; otherwise [label] is
/// rendered as text. Tapping the link emits [href] through
/// [RefractionFooter.onNavigate].
class SocialLink {
  /// Accessible label, also used as the visual fallback when [icon] is null.
  final String label;

  /// Navigation target reported through [RefractionFooter.onNavigate].
  final String href;

  /// Optional icon — typically a brand glyph.
  final Widget? icon;

  /// Creates a [SocialLink].
  const SocialLink({required this.label, required this.href, this.icon});
}

/// A single navigational link displayed inside a [FooterColumn].
class FooterLink {
  /// Visible text of the link.
  final String label;

  /// Navigation target reported through [RefractionFooter.onNavigate].
  final String href;

  /// Creates a [FooterLink].
  const FooterLink({required this.label, required this.href});
}

/// A titled column of [FooterLink]s rendered inside a [RefractionFooter].
class FooterColumn {
  /// Column heading.
  final String title;

  /// Links displayed beneath the heading.
  final List<FooterLink> links;

  /// Creates a [FooterColumn].
  const FooterColumn({required this.title, required this.links});
}

/// Site-wide footer with link columns, social links, and a copyright row.
///
/// Renders the [columns] of [FooterLink]s in a wrapping row; below them a
/// divider separates the bottom row containing [copyright] (left) and
/// [socialLinks] (right). All link taps emit through [onNavigate].
///
/// ```dart
/// RefractionFooter(
///   copyright: '(c) 2026 Acme',
///   onNavigate: (href) => router.go(href),
///   columns: const [
///     FooterColumn(title: 'Product', links: [
///       FooterLink(label: 'Pricing', href: '/pricing'),
///     ]),
///   ],
///   socialLinks: const [
///     SocialLink(label: 'Twitter', href: 'https://twitter.com/acme'),
///   ],
/// )
/// ```
class RefractionFooter extends StatelessWidget {
  /// Copyright text shown at the bottom-left. If null, defaults to the
  /// current year prefixed with the copyright symbol.
  final String? copyright;

  /// Social links shown at the bottom-right.
  final List<SocialLink> socialLinks;

  /// Columns of footer links shown above the divider. Defaults to empty.
  final List<FooterColumn> columns;

  /// Called with the tapped link's href.
  final ValueChanged<String>? onNavigate;

  /// The look of this one footer, before the theme's own footer style.
  final RefractionFooterStyle? style;

  /// Creates a [RefractionFooter].
  const RefractionFooter({
    super.key,
    this.copyright,
    this.socialLinks = const [],
    this.columns = const [],
    this.onNavigate,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final borderWidth = style?.borderWidth ?? math.max(1, theme.borderWidth);
    final gap = style?.gap ?? theme.spacingXl + theme.spacingSm;
    // Two columns stand side by side on a phone too.
    final columnWidth =
        style?.columnWidth ??
        (MediaQuery.sizeOf(context).width < 600 ? 120.0 : 160.0);
    final text = type.body.merge(style?.textStyle);
    final foreground = style?.foreground ?? colors.mutedForeground;
    final line = borderWidth > 0
        ? Border(
            top: BorderSide(
              color: style?.borderColor ?? colors.border,
              width: borderWidth,
            ),
          )
        : null;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: style?.background ?? colors.background,
        border: line,
      ),
      padding:
          style?.padding ??
          EdgeInsets.symmetric(
            horizontal: theme.spacingXl,
            vertical: theme.spacingXl * 2,
          ),
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: style?.maxWidth ?? 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (columns.isNotEmpty) ...[
                Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final column in columns)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: columnWidth,
                          maxWidth: math.max(columnWidth, 240),
                        ),
                        child: _column(context, column, style),
                      ),
                  ],
                ),
                SizedBox(height: gap),
                DecoratedBox(
                  decoration: BoxDecoration(border: line),
                  child: SizedBox(height: borderWidth),
                ),
                SizedBox(height: theme.spacingXl),
              ],
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: theme.spacingXl,
                runSpacing: theme.spacingSm,
                children: [
                  Text(
                    copyright ?? '© ${DateTime.now().year}',
                    style: text.copyWith(color: foreground),
                  ),
                  if (socialLinks.isNotEmpty)
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: theme.spacingLg,
                      children: [
                        for (final social in socialLinks)
                          LabelTooltip(
                            label: social.label,
                            enabled: social.icon != null,
                            child: _FooterLink(
                              label: social.label,
                              icon: social.icon,
                              onPressed: _go(social.href),
                              style: style,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  VoidCallback? _go(String href) {
    final onNavigate = this.onNavigate;
    return onNavigate == null ? null : () => onNavigate(href);
  }

  Widget _column(
    BuildContext context,
    FooterColumn column,
    RefractionFooterStyle? style,
  ) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            column.title,
            style: type.body
                .copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colors.foreground,
                )
                .merge(style?.titleStyle),
          ),
        ),
        SizedBox(height: theme.spacingSm),
        for (final link in column.links)
          _FooterLink(
            label: link.label,
            onPressed: _go(link.href),
            style: style,
          ),
      ],
    );
  }
}

/// A link of the footer: quiet at rest, plain text under the pointer.
class _FooterLink extends StatelessWidget {
  final String label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final RefractionFooterStyle? style;

  const _FooterLink({
    required this.label,
    required this.onPressed,
    required this.style,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return Pressable(
      onPressed: onPressed,
      link: true,
      builder: (context, hovered, focused) {
        final color = hovered || focused
            ? style?.hoverForeground ?? colors.foreground
            : style?.foreground ?? colors.mutedForeground;
        final icon = this.icon;
        return Padding(
          // Room for a finger. The ring stays close to the text.
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration:
                focusRing(
                  shown: focused,
                  color: style?.focusRingColor ?? colors.ring,
                  width: theme.focusRingWidth,
                  borderRadius: BorderRadius.circular(theme.radiusSm / 2),
                  gap: 2,
                ) ??
                const BoxDecoration(),
            child: icon == null
                ? AnimatedDefaultTextStyle(
                    duration: motionOf(context),
                    style: theme.resolvedTypography.body
                        .merge(style?.textStyle)
                        .copyWith(color: color),
                    child: Text(label),
                  )
                : Semantics(
                    label: label,
                    excludeSemantics: true,
                    child: IconTheme.merge(
                      data: IconThemeData(
                        color: color,
                        size: style?.iconSize ?? 20,
                      ),
                      // A glyph that is text takes the color too.
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: color),
                        child: icon,
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
