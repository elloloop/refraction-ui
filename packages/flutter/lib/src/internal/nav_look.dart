import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/badge.dart';
import '../components/nav_item.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'focus_ring.dart';
import 'pressable.dart';

/// The line of the small text under an icon: 16 for its size of 12, as on the
/// web. The caption's own line is higher and would make a docked tab higher.
const double _smallLineHeight = 4 / 3;

/// What every navigation entry of the package is drawn with: nav item, sidebar,
/// navbar, mobile, bottom and adaptive tab nav. One place, so that at rest,
/// under the pointer, pressed, current and focused look the same in all.
class NavLook {
  /// The look in [context]: [own] first, then the theme's [RefractionNavStyle],
  /// then [surface], for a place that has colours of its own, and the tokens.
  ///
  /// An [iconSize] of the place itself goes before that of every entry. The
  /// small text under an icon has [smallTextStyle] on top, and never the size
  /// that the theme gives to every entry: that is one for a row.
  factory NavLook.of(
    BuildContext context, {
    RefractionNavStyle? own,
    RefractionNavStyle? surface,
    double? iconSize,
    TextStyle? smallTextStyle,
  }) {
    final style = RefractionComponentStyle.resolve(context, own);
    return NavLook._(
      context.refractionTheme,
      style?.merge(surface) ?? surface,
      iconSize: iconSize ?? style?.iconSize ?? surface?.iconSize ?? 20,
      smallTextStyle: TextStyle(
        fontSize: own?.textStyle?.fontSize,
        height: own?.textStyle?.height,
      ).merge(smallTextStyle),
    );
  }

  const NavLook._(
    this.theme,
    this.style, {
    required this.iconSize,
    required this.smallTextStyle,
  });

  final RefractionThemeData theme;
  final RefractionNavStyle? style;

  /// The size of an icon that has none of its own.
  final double iconSize;

  /// What the small text under an icon has on top of the caption's.
  final TextStyle smallTextStyle;

  Color get foreground => style?.foreground ?? theme.colors.mutedForeground;
  Color get hoverForeground =>
      style?.hoverForeground ?? theme.colors.foreground;
  Color get selectedForeground =>
      style?.selectedForeground ?? theme.colors.accentForeground;

  Color get hoverBackground => style?.hoverBackground ?? theme.colors.muted;
  Color get pressedBackground =>
      style?.pressedBackground ??
      Color.lerp(theme.colors.muted, theme.colors.foreground, 0.06)!;
  Color get selectedBackground =>
      style?.selectedBackground ?? theme.colors.accent;

  BorderRadius get borderRadius =>
      style?.borderRadius ?? BorderRadius.circular(theme.radiusSm);
  Color get ringColor => style?.focusRingColor ?? theme.colors.ring;
  double get ringWidth => style?.focusRingWidth ?? theme.focusRingWidth;

  /// How long a change of colour takes in [context].
  Duration durationIn(BuildContext context) =>
      motionOf(context, style?.duration);

  /// The text of an entry, without its colour. [small] is under an icon.
  TextStyle textStyle({required bool selected, bool small = false}) {
    final typography = theme.resolvedTypography;
    final base = small ? typography.caption : typography.body;
    var text = base
        .copyWith(fontWeight: FontWeight.w500)
        .merge(style?.textStyle);
    if (small) {
      text = text
          .copyWith(fontSize: base.fontSize, height: _smallLineHeight)
          .merge(smallTextStyle);
    }
    return selected
        ? text
              .copyWith(fontWeight: FontWeight.w600)
              .merge(style?.selectedTextStyle)
        : text;
  }
}

/// Draws the content of a [NavEntry] with its text, which has its colour. The
/// [fill] is what the entry is filled with now, or null at rest.
typedef NavEntryBuilder =
    Widget Function(BuildContext context, TextStyle text, Color? fill);

/// One navigation entry: its fill, focus ring, icon colour, press and name.
/// The owner gives the content and its room.
class NavEntry extends StatefulWidget {
  final NavLook look;

  /// Whether this is where the person is now.
  final bool selected;

  /// Whether a screen reader hears [selected]. Not for a button that is drawn
  /// like an entry and leads nowhere.
  final bool marksSelection;

  /// Whether the person is at an entry below this one, which has the fill. This
  /// one has the heavier text only.
  final bool within;

  /// Without it the entry answers nothing.
  final VoidCallback? onPressed;

  /// The whole name for a screen reader, which then hears nothing else of the
  /// entry.
  final String label;

  /// Whether a press opens a page, and a screen reader says "link".
  final bool link;

  /// The address of that page, as [Pressable.linkUrl].
  final Uri? linkUrl;

  /// Whether the text is the small one under an icon.
  final bool small;

  /// Corners other than those of the look.
  final BorderRadius? borderRadius;

  /// Holds the entry's focus, for an owner that moves it.
  final FocusNode? focusNode;

  final NavEntryBuilder builder;

  const NavEntry({
    super.key,
    required this.look,
    required this.selected,
    required this.onPressed,
    required this.label,
    required this.builder,
    this.marksSelection = true,
    this.within = false,
    this.link = false,
    this.linkUrl,
    this.small = false,
    this.borderRadius,
    this.focusNode,
  });

  @override
  State<NavEntry> createState() => _NavEntryState();
}

class _NavEntryState extends State<NavEntry> {
  bool _pressed = false;

  void _press(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final selected = widget.selected;
    final radius = widget.borderRadius ?? look.borderRadius;
    return Pressable(
      onPressed: widget.onPressed,
      link: widget.link,
      linkUrl: widget.linkUrl,
      focusNode: widget.focusNode,
      builder: (context, hovered, focused) {
        final pressed =
            _pressed && (widget.onPressed != null || widget.linkUrl != null);
        final foreground = selected
            ? look.selectedForeground
            : hovered || pressed || widget.within
            ? look.hoverForeground
            : look.foreground;
        final fill = selected
            ? look.selectedBackground
            : pressed
            ? look.pressedBackground
            : hovered
            ? look.hoverBackground
            : null;
        return Listener(
          onPointerDown: (_) => _press(true),
          onPointerUp: (_) => _press(false),
          onPointerCancel: (_) => _press(false),
          child: Semantics(
            label: widget.label,
            selected: widget.marksSelection ? selected : null,
            excludeSemantics: true,
            child: Container(
              foregroundDecoration: focusRing(
                shown: focused,
                color: look.ringColor,
                width: look.ringWidth,
                borderRadius: radius,
                gap: -look.ringWidth,
              ),
              child: AnimatedContainer(
                duration: look.durationIn(context),
                curve: look.theme.motionCurve,
                decoration: BoxDecoration(
                  color: fill ?? look.hoverBackground.withValues(alpha: 0),
                  borderRadius: radius,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(size: look.iconSize, color: foreground),
                  child: widget.builder(
                    context,
                    look
                        .textStyle(
                          selected: selected || widget.within,
                          small: widget.small,
                        )
                        .copyWith(color: foreground),
                    fill,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The name of an entry on one line, with an ellipsis where there is no room.
/// It is as wide as the heavier text of the current entry, so that nothing in
/// a row moves when another one becomes current.
class NavLabel extends StatelessWidget {
  final NavLook look;
  final String label;
  final TextStyle style;
  final bool small;

  const NavLabel({
    super.key,
    required this.look,
    required this.label,
    required this.style,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    double widthOf(TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        maxLines: 1,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    return ConstrainedBox(
      // Not rounded up: a browser places entries at fractions of a pixel.
      constraints: BoxConstraints(
        minWidth: math.max(
          widthOf(look.textStyle(selected: false, small: small)),
          widthOf(look.textStyle(selected: true, small: small)),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: style,
      ),
    );
  }
}

/// What the badge of [count] things says: the number, or "99+" above [max].
String navCountText(int count, {int max = 99}) =>
    count > max ? '$max+' : '$count';

/// The words for a count that has none of its own.
String navUnread(int count, String display) => '$display unread';

/// The name of an entry for a screen reader, with its count in it.
String navCountName(
  String label,
  int count,
  RefractionNavCountLabel countLabel, {
  int max = 99,
}) => count > 0
    ? '$label, ${countLabel(count, navCountText(count, max: max))}'
    : label;

/// The count of an entry, as a badge.
class NavCount extends StatelessWidget {
  final String text;

  /// Whether it lies on the corner of the icon, where there is less room.
  final bool onIcon;

  /// The look of the badge, before that of every badge.
  final RefractionBadgeStyle? style;

  const NavCount(this.text, {super.key, required this.onIcon, this.style});

  /// Its corners when it has the look of [style].
  static BorderRadius cornersOf(
    RefractionThemeData theme,
    RefractionBadgeStyle? style,
  ) =>
      style?.borderRadius ??
      theme
          .componentStyle<RefractionBadgeStyle>()
          ?.of(RefractionBadgeVariant.primary)
          .borderRadius ??
      BorderRadius.circular(theme.badgeRadius);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final unit = theme.spacingXs;
    final size = unit * (onIcon ? 4 : 5);
    final fontSize = theme.resolvedTypography.caption.fontSize;
    return ConstrainedBox(
      // One figure is a round mark, as wide as it is high.
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      child: RefractionBadge(
        style: RefractionBadgeStyle(
          padding: EdgeInsets.symmetric(
            horizontal: unit * (onIcon ? .75 : 1.25),
          ),
          textStyle: TextStyle(
            fontSize: onIcon && fontSize != null ? fontSize - 1 : null,
            height: onIcon ? 1.2 : null,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ).merge(style),
        child: Center(widthFactor: 1, heightFactor: 1, child: Text(text)),
      ),
    );
  }
}

/// Sets what lies on the corner of an icon apart from the icon, by an edge in
/// the [color] of what is behind it: the fill of the entry, or what the entry
/// lies on.
class NavMarkEdge extends StatelessWidget {
  final NavLook look;
  final Color color;
  final BorderRadius borderRadius;
  final Widget child;

  const NavMarkEdge({
    super.key,
    required this.look,
    required this.color,
    required this.borderRadius,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: look.durationIn(context),
    curve: look.theme.motionCurve,
    decoration: BoxDecoration(
      borderRadius: borderRadius,
      boxShadow: [BoxShadow(color: color, spreadRadius: 2)],
    ),
    child: child,
  );
}

/// One entry of a bar at the edge of a phone: the icon over the name.
class NavTabEntry extends StatelessWidget {
  final NavLook look;
  final String label;
  final Widget? icon;

  /// How many things wait there, on the corner of the icon or in its place.
  final int count;
  final RefractionNavCountLabel countLabel;
  final RefractionBadgeStyle? badge;

  /// What the bar is filled with, which sets the count apart from the icon.
  final Color? surface;
  final bool selected;

  /// Without it the entry answers nothing.
  final VoidCallback? onPressed;

  /// Whether a press opens a page, and a screen reader says "link".
  final bool link;

  /// The address of that page, as [Pressable.linkUrl].
  final Uri? linkUrl;

  /// Whether the name is drawn; a screen reader hears it all the same.
  final bool showLabel;

  /// The least height, for a finger.
  final double minHeight;

  /// The room above and below the content.
  final double verticalPadding;

  const NavTabEntry({
    super.key,
    required this.look,
    required this.label,
    required this.selected,
    required this.onPressed,
    required this.minHeight,
    this.icon,
    this.count = 0,
    this.countLabel = navUnread,
    this.badge,
    this.surface,
    this.link = false,
    this.linkUrl,
    this.showLabel = true,
    this.verticalPadding = 4,
  });

  @override
  Widget build(BuildContext context) {
    final theme = look.theme;
    final gap = theme.spacingXs;
    final icon = this.icon;
    final mark = count <= 0
        ? null
        : NavCount(navCountText(count), onIcon: icon != null, style: badge);
    return NavEntry(
      look: look,
      selected: selected,
      onPressed: onPressed,
      link: link,
      linkUrl: linkUrl,
      label: navCountName(label, count, countLabel),
      small: true,
      builder: (context, text, fill) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: gap,
            vertical: verticalPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: gap,
            children: [
              if (icon != null && mark != null)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    icon,
                    PositionedDirectional(
                      top: -theme.spacingSm,
                      start: look.iconSize / 2,
                      child: NavMarkEdge(
                        look: look,
                        color: fill ?? surface ?? theme.colors.background,
                        borderRadius: NavCount.cornersOf(theme, badge),
                        child: mark,
                      ),
                    ),
                  ],
                )
              else
                ?icon ?? mark,
              if (showLabel)
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: text,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
