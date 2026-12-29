import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../internal/link_address.dart';
import '../internal/press_look.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// How much room a [RefractionActionListItem] takes.
enum RefractionActionListDensity {
  /// Room to read and to tap.
  regular,

  /// Less padding, for long lists.
  compact,
}

/// The look of a [RefractionActionList] and its rows, down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. [densities] corrects
/// single densities, and wins over the fields beside it. A style given to a
/// list holds for its rows as well.
class RefractionActionListStyle
    extends RefractionComponentStyle<RefractionActionListStyle> {
  /// The lines between the rows.
  final Color? borderColor;

  /// The width of the lines.
  final double? borderWidth;

  /// The corners of the list. Its rows are cut off at them.
  final BorderRadius? borderRadius;

  /// The fill of a row.
  final Color? background;

  /// The fill of the row under the pointer. Defaults to [background].
  final Color? hoverBackground;

  /// The fill of a row while it is held down.
  final Color? pressedBackground;

  /// The ring around the row that has the keyboard's focus.
  final Color? focusRingColor;

  /// The room around the content of a row.
  final EdgeInsetsGeometry? padding;

  /// The room between the text and the trailing column.
  final double? gap;

  /// The title, on top of the theme's text.
  final TextStyle? titleTextStyle;

  /// The line under the title, on top of the theme's text.
  final TextStyle? descriptionTextStyle;

  /// The third line, on top of the theme's text.
  final TextStyle? metaTextStyle;

  /// The trailing column, on top of the theme's text.
  final TextStyle? trailingTextStyle;

  /// Corrections for single densities.
  final Map<RefractionActionListDensity, RefractionActionListStyle> densities;

  /// Creates a style. Everything is optional.
  const RefractionActionListStyle({
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.background,
    this.hoverBackground,
    this.pressedBackground,
    this.focusRingColor,
    this.padding,
    this.gap,
    this.titleTextStyle,
    this.descriptionTextStyle,
    this.metaTextStyle,
    this.trailingTextStyle,
    this.densities = const {},
  });

  @override
  RefractionActionListStyle merge(RefractionActionListStyle? other) {
    if (other == null) return this;
    return RefractionActionListStyle(
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? background ?? other.hoverBackground,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      titleTextStyle:
          other.titleTextStyle?.merge(titleTextStyle) ?? titleTextStyle,
      descriptionTextStyle:
          other.descriptionTextStyle?.merge(descriptionTextStyle) ??
          descriptionTextStyle,
      metaTextStyle: other.metaTextStyle?.merge(metaTextStyle) ?? metaTextStyle,
      trailingTextStyle:
          other.trailingTextStyle?.merge(trailingTextStyle) ??
          trailingTextStyle,
      densities: densities.isEmpty ? other.densities : densities,
    );
  }

  /// The style of a row of this [density].
  RefractionActionListStyle of(RefractionActionListDensity density) =>
      densities[density]?.merge(this) ?? this;
}

/// Hands the style of a list to its rows.
class _ActionListStyle extends InheritedWidget {
  final RefractionActionListStyle? style;

  const _ActionListStyle({required this.style, required super.child});

  static RefractionActionListStyle? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ActionListStyle>()?.style;

  @override
  bool updateShouldNotify(_ActionListStyle oldWidget) =>
      style != oldWidget.style;
}

/// Tells a row which corners of the list's box it stands in.
class _RowCorners extends InheritedWidget {
  final BorderRadius? corners;

  const _RowCorners({required this.corners, required super.child});

  static BorderRadius? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RowCorners>()?.corners;

  @override
  bool updateShouldNotify(_RowCorners oldWidget) =>
      corners != oldWidget.corners;
}

/// A vertical list whose rows are each one action: open, select, go to.
///
/// Hairlines separate the rows. In a rounded box, give the style that box's
/// [RefractionActionListStyle.borderRadius]: the first and last row then take
/// its corners, fill and focus ring alike. Each row is one button, so Tab reaches it and
/// Enter or Space presses it. On a phone it is at least 44 pixels high.
///
/// ```dart
/// RefractionActionList(
///   children: [
///     RefractionActionListItem(
///       title: const Text('Quarterly report'),
///       description: const Text('Updated by Priya'),
///       trailing: const Text('2 MB'),
///       onPressed: () => open(report),
///     ),
///   ],
/// )
/// ```
class RefractionActionList extends StatelessWidget {
  /// The rows, normally [RefractionActionListItem]s.
  final List<Widget> children;

  /// What a screen reader calls the list.
  final String? semanticLabel;

  /// The look of this one list and its rows, before the theme's own style.
  final RefractionActionListStyle? style;

  /// Creates a list of actions.
  const RefractionActionList({
    super.key,
    required this.children,
    this.semanticLabel,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final line = BorderSide(
      color: style?.borderColor ?? theme.colors.borderSubtle,
      width: style?.borderWidth ?? theme.lineWidth,
    );
    final list = Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      label: semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed)
            Semantics(
              container: true,
              explicitChildNodes: true,
              role: SemanticsRole.listItem,
              child: _RowCorners(
                corners: switch (style?.borderRadius) {
                  final radius? => BorderRadius.only(
                    topLeft: index == 0 ? radius.topLeft : Radius.zero,
                    topRight: index == 0 ? radius.topRight : Radius.zero,
                    bottomLeft: index == children.length - 1
                        ? radius.bottomLeft
                        : Radius.zero,
                    bottomRight: index == children.length - 1
                        ? radius.bottomRight
                        : Radius.zero,
                  ),
                  null => null,
                },
                child: Container(
                  // The line is under a row, so that the row's box holds it.
                  decoration: index == children.length - 1
                      ? null
                      : BoxDecoration(border: Border(bottom: line)),
                  child: child,
                ),
              ),
            ),
        ],
      ),
    );
    return _ActionListStyle(
      style: this.style,
      child: switch (style?.borderRadius) {
        final radius? => ClipRRect(borderRadius: radius, child: list),
        null => list,
      },
    );
  }
}

/// One row of a [RefractionActionList]: a title, optional lines under it and a
/// trailing column. The whole row is one button.
class RefractionActionListItem extends StatelessWidget {
  /// The main line.
  final Widget title;

  /// The line under the title.
  final Widget? description;

  /// A third line, such as the owner or tags.
  final Widget? meta;

  /// The column at the end of the row: a date, a size or a count.
  final Widget? trailing;

  /// What the row does. Without it, and without an [href], the row is faded
  /// and takes no input.
  final VoidCallback? onPressed;

  /// The place the row leads to. In a web page the row is then a link: the
  /// browser shows the address and opens it in a new tab like any link.
  /// [onPressed] still runs, and is all a press does elsewhere.
  final String? href;

  /// Whether [onPressed] opens another place: a screen reader then says "link",
  /// not "button". A row with an [href] is one without this.
  final bool isLink;

  /// How much room the row takes.
  final RefractionActionListDensity density;

  /// The look of this one row, before the list's and the theme's own style.
  final RefractionActionListStyle? style;

  /// Creates a row that is one action.
  const RefractionActionListItem({
    super.key,
    required this.title,
    this.onPressed,
    this.href,
    this.description,
    this.meta,
    this.trailing,
    this.isLink = false,
    this.density = RefractionActionListDensity.regular,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final list = _ActionListStyle.of(context)?.of(density);
    final style = RefractionComponentStyle.resolve(
      context,
      this.style?.of(density).merge(list) ?? list,
    )?.of(density);
    // Lines 16 high under a title on lines of 20, as of a label.
    final small = type.caption.copyWith(
      color: colors.mutedForeground,
      height: 4 / 3,
    );
    final enabled = onPressed != null || href != null;
    final corners = _RowCorners.of(context);

    final hoverFill =
        style?.hoverBackground ?? style?.background ?? colors.muted;

    return PressLook(
      onPressed: onPressed,
      link: isLink || href != null,
      linkUrl: linkAddress(href),
      builder: (context, hovered, focused, pressed) => Opacity(
        opacity: enabled ? 1 : theme.disabledOpacity,
        child: Container(
          constraints: BoxConstraints(
            minHeight: TouchArea.byFinger(context) ? 44 : 0,
          ),
          color: pressed
              ? style?.pressedBackground ??
                    PressLook.fill(hoverFill, colors.foreground)
              : hovered
              ? hoverFill
              : style?.background,
          foregroundDecoration: focused
              ? BoxDecoration(
                  borderRadius: corners,
                  border: Border.all(
                    color: style?.focusRingColor ?? colors.ring,
                    width: theme.focusRingWidth,
                  ),
                )
              : null,
          padding:
              style?.padding ??
              switch (density) {
                RefractionActionListDensity.regular => EdgeInsets.symmetric(
                  horizontal: theme.spacingLg,
                  vertical: theme.spacingMd,
                ),
                RefractionActionListDensity.compact => EdgeInsets.symmetric(
                  horizontal: theme.spacingMd,
                  vertical: theme.spacingSm,
                ),
              },
          child: Row(
            spacing: style?.gap ?? theme.spacingLg,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: theme.spacingXs / 2,
                  children: [
                    DefaultTextStyle(
                      style: type.body
                          .copyWith(
                            color: colors.foreground,
                            fontWeight: FontWeight.w600,
                            height: type.label.height,
                          )
                          .merge(style?.titleTextStyle),
                      child: title,
                    ),
                    if (description != null)
                      DefaultTextStyle(
                        style: small.merge(style?.descriptionTextStyle),
                        child: description!,
                      ),
                    if (meta != null)
                      DefaultTextStyle(
                        style: small.merge(style?.metaTextStyle),
                        child: meta!,
                      ),
                  ],
                ),
              ),
              if (trailing != null)
                DefaultTextStyle(
                  style: small
                      .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                      .merge(style?.trailingTextStyle),
                  child: trailing!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
