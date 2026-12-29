import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// A single segment of a [RefractionBreadcrumbs] trail.
///
/// Items with a non-null [href] (and that are not the final segment) are
/// links to it: a press emits [href] through
/// [RefractionBreadcrumbs.onNavigate], or without one the browser goes there.
/// The last item is always rendered as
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

  /// The time the colour of a link takes to change.
  final Duration? duration;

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
    this.duration,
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
      duration: duration ?? other.duration,
    );
  }
}

/// A horizontal trail showing the user's location in a hierarchy.
///
/// Renders each [BreadcrumbItem] in [items] separated by [separator], or makes
/// them from a [pathname]. The final item represents the current page and is
/// emphasized. Earlier items with an [BreadcrumbItem.href] are links: in a web
/// page each has its address, and a press emits through [onNavigate] or, without
/// it, follows the address. Outside of a browser only [onNavigate] opens one;
/// without it the trail can only be read. A trail that is
/// too long goes on in the next line or is shortened with [maxItems], and a name
/// wider than the trail ends in an ellipsis.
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
///
/// From the path of the page:
///
/// ```dart
/// RefractionBreadcrumbs(
///   pathname: '/settings/team-members',
///   labels: const {'team-members': 'People'},
///   onNavigate: (href) => router.go(href),
/// )
/// ```
class RefractionBreadcrumbs extends StatelessWidget {
  /// The room on each side of a separator.
  static const double _gap = 6;

  final List<BreadcrumbItem>? _items;

  /// Ordered segments to render, root-to-leaf: the ones that were given, or
  /// those of the [pathname].
  List<BreadcrumbItem> get items => _items ?? _fromPath();

  /// The path of the current page, such as `'/settings/team-members'`. The trail
  /// starts with "Home", and each part of the path is a step: "Settings", "Team
  /// Members". Left out where the items are given.
  final String? pathname;

  /// Other names for parts of the [pathname], by the part, such as
  /// `'team-members'`, or by the path up to it.
  final Map<String, String> labels;

  /// The most steps to show. Of a longer trail the first and the last ones stay,
  /// with "..." between them; the first and the current page always do.
  final int? maxItems;

  /// Glyph drawn between segments. Defaults to `'/'`. Common alternatives
  /// include `'›'` and `'>'`.
  final String separator;

  /// Called with [BreadcrumbItem.href] when a non-final, linkable segment
  /// is tapped. In a browser a press that asks for a new tab goes there
  /// instead.
  final ValueChanged<String>? onNavigate;

  /// What a screen reader calls the trail.
  final String semanticLabel;

  /// The look of this one trail, before the theme's own breadcrumbs style.
  final RefractionBreadcrumbsStyle? style;

  /// Creates a [RefractionBreadcrumbs] trail of [items], or of a [pathname].
  const RefractionBreadcrumbs({
    super.key,
    List<BreadcrumbItem>? items,
    this.pathname,
    this.labels = const {},
    this.maxItems,
    this.separator = '/',
    this.onNavigate,
    this.semanticLabel = 'Breadcrumb',
    this.style,
  }) : _items = items,
       assert(
         items != null || pathname != null,
         'Breadcrumbs need items or a pathname.',
       );

  List<BreadcrumbItem> _fromPath() {
    final path = pathname ?? '';
    if (path.isEmpty) return const [];
    final steps = [const BreadcrumbItem(label: 'Home', href: '/')];
    var href = '';
    for (final part in path.split('/').where((part) => part.isNotEmpty)) {
      href += '/$part';
      final name = _decoded(part);
      steps.add(
        BreadcrumbItem(
          label: labels[part] ?? labels[name] ?? labels[href] ?? _title(name),
          href: href,
        ),
      );
    }
    return steps;
  }

  /// A path in the address bar is percent-encoded: `/caf%C3%A9` reads `café`.
  static String _decoded(String part) {
    try {
      return Uri.decodeComponent(part);
    } on ArgumentError {
      // Not an encoded part, such as `100%`: shown as it is.
      return part;
    } on FormatException {
      return part;
    }
  }

  /// `team-members` as "Team Members".
  static String _title(String name) => [
    for (final word in name.split('-'))
      if (word.isEmpty) word else word[0].toUpperCase() + word.substring(1),
  ].join(' ');

  /// The [items], shortened to [maxItems].
  List<BreadcrumbItem> _shown() {
    final all = items;
    final most = maxItems ?? 0;
    if (most <= 0 || all.length <= most) return all;
    return [
      all.first,
      const BreadcrumbItem(label: '...'),
      ...all.skip(all.length - math.max(1, most - 1)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = _shown();
    if (items.isEmpty) return const SizedBox.shrink();

    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final gap = style?.gap ?? _gap;
    final onNavigate = this.onNavigate;
    final text = DefaultTextStyle.of(context).style
        .merge(theme.resolvedTypography.body)
        .copyWith(color: style?.foreground ?? colors.mutedForeground)
        .merge(style?.textStyle);

    final trail = Wrap(
      spacing: gap,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (index, item) in items.indexed)
          // A separator stays with the step after it when the trail wraps.
          Semantics(
            container: true,
            explicitChildNodes: true,
            role: SemanticsRole.listItem,
            child: Row(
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
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                Flexible(
                  child: index == items.length - 1
                      ? Semantics(
                          // The page the reader is on.
                          selected: true,
                          child: _Step(
                            item.label,
                            style: text
                                .copyWith(
                                  color:
                                      style?.currentForeground ??
                                      colors.foreground,
                                  fontWeight: FontWeight.w500,
                                )
                                .merge(style?.currentTextStyle),
                          ),
                        )
                      : item.href == null ||
                            (onNavigate == null &&
                                (linkBrowser == null ||
                                    linkAddress(item.href) == null))
                      ? _Step(item.label, style: text)
                      : _StepLink(
                          item.label,
                          style: style,
                          textStyle: text,
                          linkUrl: linkAddress(item.href),
                          onPressed: onNavigate == null
                              ? null
                              : () => onNavigate(item.href!),
                        ),
                ),
              ],
            ),
          ),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.navigation,
      label: semanticLabel,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.list,
        child: trail,
      ),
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
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: ring ?? const BoxDecoration(),
    child: Padding(
      // The ring goes round this room too; every step has it.
      padding: const EdgeInsets.symmetric(vertical: 2),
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
  final Uri? linkUrl;
  final VoidCallback? onPressed;

  const _StepLink(
    this.label, {
    required this.style,
    required this.textStyle,
    required this.linkUrl,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return Pressable(
      link: true,
      linkUrl: linkUrl,
      onPressed: onPressed,
      builder: (context, hovered, focused) => AnimatedDefaultTextStyle(
        duration: motionOf(context, style?.duration),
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
                style?.borderRadius ?? BorderRadius.circular(theme.radiusSm),
          ),
        ),
      ),
    );
  }
}
