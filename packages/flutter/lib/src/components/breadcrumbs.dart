import 'package:flutter/widgets.dart';

import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// A single segment of a [RefractionBreadcrumbs] trail.
///
/// Items with a non-null [href] (and that are not the final segment) are
/// rendered as tappable links that emit [href] through
/// [RefractionBreadcrumbs.onNavigate]. The last item is always rendered as
/// non-interactive emphasized text representing the current location.
class BreadcrumbItem {
  /// Visible text for this segment.
  final String label;

  /// Optional navigation target. If supplied — and this is not the last
  /// item — the segment becomes tappable.
  final String? href;

  /// Creates a [BreadcrumbItem].
  const BreadcrumbItem({required this.label, this.href});
}

/// The look of [RefractionBreadcrumbs]. What a field leaves out comes from the
/// theme's tokens.
class RefractionBreadcrumbsStyle
    extends RefractionComponentStyle<RefractionBreadcrumbsStyle> {
  /// The steps above the current page.
  final Color? foreground;

  /// A link under the pointer or in focus.
  final Color? hoverForeground;

  /// The current page.
  final Color? currentForeground;

  /// The glyph between two steps.
  final Color? separatorColor;

  /// Every step and separator, on top of the theme's text.
  final TextStyle? textStyle;

  /// The current page, on top of [textStyle].
  final TextStyle? currentTextStyle;

  /// The room on each side of a separator.
  final double? gap;

  /// The ring around a link with the keyboard's focus.
  final Color? focusRingColor;

  /// The corners of that ring.
  final BorderRadius? borderRadius;

  /// Creates a style. Everything is optional.
  const RefractionBreadcrumbsStyle({
    this.foreground,
    this.hoverForeground,
    this.currentForeground,
    this.separatorColor,
    this.textStyle,
    this.currentTextStyle,
    this.gap,
    this.focusRingColor,
    this.borderRadius,
  });

  @override
  RefractionBreadcrumbsStyle merge(RefractionBreadcrumbsStyle? other) {
    if (other == null) return this;
    return RefractionBreadcrumbsStyle(
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      currentForeground: currentForeground ?? other.currentForeground,
      separatorColor: separatorColor ?? other.separatorColor,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      currentTextStyle:
          other.currentTextStyle?.merge(currentTextStyle) ?? currentTextStyle,
      gap: gap ?? other.gap,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderRadius: borderRadius ?? other.borderRadius,
    );
  }
}

/// A horizontal trail showing the user's location in a hierarchy.
///
/// Renders each [BreadcrumbItem] in [items] separated by [separator]. The
/// final item represents the current page and is bolded. Earlier items with
/// an [BreadcrumbItem.href] are tappable and emit through [onNavigate]. A trail
/// that is too long goes on in the next line, and a name wider than the trail
/// ends in an ellipsis.
///
/// Mirrors the shadcn-ui `Breadcrumb` primitive shipped in the React
/// and Astro Refraction UI packages.
///
/// ```dart
/// RefractionBreadcrumbs(
///   onNavigate: (href) => router.go(href),
///   items: const [
///     BreadcrumbItem(label: 'Home', href: '/'),
///     BreadcrumbItem(label: 'Docs', href: '/docs'),
///     BreadcrumbItem(label: 'Breadcrumbs'),
///   ],
/// )
/// ```
class RefractionBreadcrumbs extends StatelessWidget {
  /// Ordered segments to render, root-to-leaf.
  final List<BreadcrumbItem> items;

  /// Glyph drawn between segments. Defaults to `'/'`. Common alternatives
  /// include `'›'` and `'>'`.
  final String separator;

  /// Called with [BreadcrumbItem.href] when a non-final, linkable segment
  /// is tapped.
  final ValueChanged<String>? onNavigate;

  /// The look of this one trail, before the theme's own breadcrumbs style.
  final RefractionBreadcrumbsStyle? style;

  /// Creates a [RefractionBreadcrumbs] trail.
  const RefractionBreadcrumbs({
    super.key,
    required this.items,
    this.separator = '/',
    this.onNavigate,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final gap = style?.gap ?? theme.spacingSm;
    final text = DefaultTextStyle.of(context).style
        .merge(theme.resolvedTypography.body)
        .copyWith(color: style?.foreground ?? colors.mutedForeground)
        .merge(style?.textStyle);

    return Wrap(
      spacing: gap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (index, item) in items.indexed)
          // A separator stays with the step after it when the trail wraps.
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: gap,
            children: [
              if (index > 0)
                ExcludeSemantics(
                  child: Text(
                    separator,
                    style: text.copyWith(
                      color:
                          style?.separatorColor ??
                          colors.mutedForeground.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              Flexible(
                child: index == items.length - 1
                    ? _Step(
                        item.label,
                        style: text
                            .copyWith(
                              color:
                                  style?.currentForeground ?? colors.foreground,
                              fontWeight: FontWeight.w600,
                            )
                            .merge(style?.currentTextStyle),
                      )
                    : item.href == null
                    ? _Step(item.label, style: text)
                    : _StepLink(
                        item.label,
                        style: style,
                        textStyle: text,
                        onPressed: () => onNavigate?.call(item.href!),
                      ),
              ),
            ],
          ),
      ],
    );
  }
}

/// The name of a step, on one line.
class _Step extends StatelessWidget {
  final String label;
  final TextStyle? style;

  /// The ring around the name while it has the keyboard's focus.
  final BoxDecoration? ring;

  const _Step(this.label, {this.style, this.ring});

  @override
  Widget build(BuildContext context) => Padding(
    // Room for a finger and for the ring; it moves nothing, as every step has
    // it.
    padding: EdgeInsets.symmetric(vertical: context.refractionTheme.spacingXs),
    child: DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ring ?? const BoxDecoration(),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    ),
  );
}

class _StepLink extends StatelessWidget {
  final String label;
  final RefractionBreadcrumbsStyle? style;
  final TextStyle textStyle;
  final VoidCallback onPressed;

  const _StepLink(
    this.label, {
    required this.style,
    required this.textStyle,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return Pressable(
      link: true,
      onPressed: onPressed,
      builder: (context, hovered, focused) => AnimatedDefaultTextStyle(
        duration: motionOf(context),
        curve: theme.motionCurve,
        style: textStyle.copyWith(
          color: hovered || focused
              ? style?.hoverForeground ?? colors.foreground
              : textStyle.color,
        ),
        child: _Step(
          label,
          ring: focusRing(
            shown: focused,
            color: style?.focusRingColor ?? colors.ring,
            width: theme.focusRingWidth,
            borderRadius:
                style?.borderRadius ??
                BorderRadius.circular(theme.radiusSm / 2),
          ),
        ),
      ),
    );
  }
}
