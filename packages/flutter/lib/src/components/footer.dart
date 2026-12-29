import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/even_grid.dart';
import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../internal/tooltip_host.dart';
import '../internal/tooltip_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'page_shell.dart';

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

  /// The width that what the footer holds, with the room at its sides, never
  /// goes over.
  final double? maxWidth;

  /// The room between columns, and between those and the last row.
  final double? gap;

  /// The least width of a column. Two always fit side by side.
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

  /// The time a change of color takes.
  final Duration? duration;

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
    this.duration,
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
      duration: duration ?? other.duration,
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
/// Puts the [columns] of [FooterLink]s side by side, as many as there is room
/// for and two on a phone. Below them a line sets the last row apart, with the
/// [copyright] at its start and the [socialLinks] at its end. Every link that
/// is pressed is reported to [onNavigate].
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
  /// The text at the start of the last row. Left out, it is
  /// "© 2026 All rights reserved.", with the [year].
  final String? copyright;

  /// The year in the default [copyright] text: the current one where it is left
  /// out.
  final int? year;

  /// Social links at the end of the last row.
  final List<SocialLink> socialLinks;

  /// Columns of links above the last row.
  final List<FooterColumn> columns;

  /// Called with the href of a link that is pressed. Without it the links are
  /// disabled.
  final ValueChanged<String>? onNavigate;

  /// The name of the footer for a screen reader.
  final String semanticLabel;

  /// The look of this one footer, before the theme's own footer style.
  final RefractionFooterStyle? style;

  /// Creates a [RefractionFooter].
  const RefractionFooter({
    super.key,
    this.copyright,
    this.year,
    this.socialLinks = const [],
    this.columns = const [],
    this.onNavigate,
    this.semanticLabel = 'Footer',
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final borderWidth = style?.borderWidth ?? theme.lineWidth;
    final gap = style?.gap ?? theme.spacingXl + theme.spacingSm;
    final padding =
        style?.padding ??
        EdgeInsets.symmetric(
          horizontal: theme.spacingLg,
          vertical: theme.spacingLg * 2,
        );
    // A link brings the room above and below it that may be pressed, so the
    // room around the links is that much less. A finger gets more of it in the
    // columns, whose links then stand further apart.
    final columnReach = switch (Theme.of(context).platform) {
      TargetPlatform.android || TargetPlatform.iOS => _FooterLink.fingerReach,
      _ => _FooterLink.reach,
    };
    double less(double room, [double reach = _FooterLink.reach]) =>
        math.max(0, room - reach);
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

    final footer = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: style?.background ?? colors.background,
        border: line,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: Container(
          constraints: BoxConstraints(maxWidth: style?.maxWidth ?? 1280),
          padding: padding.copyWith(
            top: columns.isEmpty ? less(padding.top) : null,
            bottom: less(padding.bottom),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (columns.isNotEmpty) ...[
                EvenGrid(
                  columns: EvenGrid.asManyAsFit,
                  leastColumns: 2,
                  minWidth: style?.columnWidth ?? 160,
                  columnGap: gap,
                  rowGap: less(gap, columnReach),
                  sameHeight: false,
                  children: [
                    for (final column in columns)
                      _column(context, column, style, columnReach),
                  ],
                ),
                SizedBox(height: less(gap, columnReach)),
              ],
              _divided(
                line: columns.isEmpty ? null : line,
                top: columns.isEmpty ? 0 : borderWidth + less(theme.spacingXl),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 32,
                  runSpacing: 16 - 2 * _FooterLink.reach,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: _FooterLink.reach,
                      ),
                      child: Text(
                        copyright ??
                            '© ${year ?? DateTime.now().year} '
                                'All rights reserved.',
                        style: text.copyWith(color: foreground),
                      ),
                    ),
                    if (socialLinks.isNotEmpty)
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 20,
                        runSpacing: 12 - 2 * _FooterLink.reach,
                        children: [
                          for (final social in socialLinks)
                            _IconName(
                              label: social.label,
                              enabled: social.icon != null,
                              child: _FooterLink(
                                label: social.label,
                                href: social.href,
                                icon: social.icon,
                                onPressed: _go(social.href),
                                style: style,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // A page shell's footer is that landmark already, and one does not stand
    // inside another.
    final landmark =
        context.findAncestorWidgetOfExactType<RefractionPageShellFooter>() ==
        null;
    return Semantics(
      role: landmark ? SemanticsRole.contentInfo : SemanticsRole.none,
      container: true,
      explicitChildNodes: true,
      label: landmark ? semanticLabel : null,
      child: footer,
    );
  }

  /// The last row, below a [line] where columns stand above it. The line's box
  /// ends with the words of the row, not with the room to press below them.
  Widget _divided({
    required Border? line,
    required double top,
    required Widget child,
  }) => Stack(
    children: [
      if (line != null)
        Positioned.fill(
          bottom: _FooterLink.reach,
          child: DecoratedBox(decoration: BoxDecoration(border: line)),
        ),
      Padding(
        padding: EdgeInsets.only(top: top),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ],
  );

  static const double _titleGap = 12;

  VoidCallback? _go(String href) {
    final onNavigate = this.onNavigate;
    return onNavigate == null ? null : () => onNavigate(href);
  }

  Widget _column(
    BuildContext context,
    FooterColumn column,
    RefractionFooterStyle? style,
    double reach,
  ) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          container: true,
          header: true,
          headingLevel: 3,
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
        SizedBox(height: math.max(0, _titleGap - reach)),
        Semantics(
          role: SemanticsRole.list,
          container: true,
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final link in column.links)
                Semantics(
                  role: SemanticsRole.listItem,
                  container: true,
                  explicitChildNodes: true,
                  child: _FooterLink(
                    label: link.label,
                    href: link.href,
                    onPressed: _go(link.href),
                    style: style,
                    reachY: reach,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The name of a social link that is an icon, in a tooltip that stands by the
/// icon and not by the room to press around it.
class _IconName extends StatelessWidget {
  const _IconName({
    required this.label,
    required this.enabled,
    required this.child,
  });

  final String label;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = TooltipLook.of(context);
    return TooltipHost(
      look: look,
      enabled: enabled,
      text: label,
      // Not a [Text]: the tooltip's own is the one that reads as the label.
      content: Builder(
        builder: (context) => RichText(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style,
            text: label,
          ),
        ),
      ),
      textStyle: context.refractionTheme.textStyle.merge(look.textStyle),
      gap: TooltipLook.gap - _FooterLink.reach,
      child: child,
    );
  }
}

/// A link of the footer: quiet at rest, plain text under the pointer.
class _FooterLink extends StatelessWidget {
  /// How far above and below the words a press counts: halfway to the next one.
  static const double reach = 5;

  /// [reach] in a column under a finger.
  static const double fingerReach = 12;

  final String href;
  final double reachY;

  final String label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final RefractionFooterStyle? style;

  const _FooterLink({
    required this.label,
    required this.href,
    required this.onPressed,
    required this.style,
    this.icon,
    this.reachY = reach,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return Pressable(
      onPressed: onPressed,
      link: true,
      linkUrl: linkAddress(href),
      builder: (context, hovered, focused) {
        final color = hovered || focused
            ? style?.hoverForeground ?? colors.foreground
            : style?.foreground ?? colors.mutedForeground;
        final icon = this.icon;
        return Padding(
          // Room for a finger. The ring stays close to the text.
          padding: EdgeInsets.symmetric(vertical: reachY),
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
                    duration: motionOf(context, style?.duration),
                    curve: theme.motionCurve,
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
