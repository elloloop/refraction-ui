import 'package:flutter/material.dart';
import '../internal/label_tooltip.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';

/// Words the count of a [RefractionNavItem] for a screen reader.
///
/// It gets the count and the text of the badge, which is capped ("99+").
typedef RefractionNavCountLabel = String Function(int count, String display);

/// One destination of a sidebar or a rail, with an optional count of what
/// waits there.
///
/// A screen reader hears one name with the count in it: "Chats, 2 unread".
/// When [collapsed], only the icon is drawn: the count moves to its corner and
/// the label into a tooltip.
///
/// ```dart
/// RefractionNavItem(
///   label: 'Chats',
///   icon: const Icon(Icons.chat_bubble_outline),
///   activeIcon: const Icon(Icons.chat_bubble),
///   count: unread,
///   selected: page == Page.chats,
///   onTap: openChats,
/// )
/// ```
class RefractionNavItem extends StatelessWidget {
  /// The destination's name; the tooltip when [collapsed].
  final String label;

  /// The icon before the label, or alone when [collapsed].
  final Widget? icon;

  /// The icon while [selected]. Defaults to [icon].
  final Widget? activeIcon;

  /// How many things wait there. Zero or less draws no badge.
  final int count;

  /// The largest count that is written out; above it the badge reads "99+".
  final int maxCount;

  /// Whether this is where the person is now.
  final bool selected;

  /// Draws only the icon, for a narrow rail.
  final bool collapsed;

  /// What a press does. Without it the item is disabled.
  final VoidCallback? onTap;

  /// Replaces the whole name that a screen reader says.
  final String? semanticLabel;

  /// Words the count for a screen reader. Defaults to "2 unread".
  final RefractionNavCountLabel countLabel;

  /// A mark that something is live there, such as a [RefractionLiveDot].
  /// Say what it means in [semanticLabel]: a screen reader does not reach it.
  final Widget? liveDot;

  /// Creates one destination.
  const RefractionNavItem({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.activeIcon,
    this.count = 0,
    this.maxCount = 99,
    this.selected = false,
    this.collapsed = false,
    this.semanticLabel,
    this.countLabel = _unread,
    this.liveDot,
  }) : assert(maxCount > 0, 'maxCount must be more than 0');

  static String _unread(int count, String display) => '$display unread';

  /// The least width and height that a finger can hit.
  static const double _target = 44;

  static const double _iconSize = 20;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final display = count > maxCount ? '$maxCount+' : '$count';
    final hasCount = count > 0;
    final name =
        semanticLabel ??
        (hasCount ? '$label, ${countLabel(count, display)}' : label);
    final shownIcon = selected ? activeIcon ?? icon : icon;

    final badge = !hasCount
        ? null
        : Container(
            constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: ShapeDecoration(
              color: colors.primary,
              // On the icon, a ring in the page's colour sets it apart.
              shape: StadiumBorder(
                side: collapsed
                    ? BorderSide(
                        color: colors.background,
                        width: 2,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      )
                    : BorderSide.none,
              ),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                display,
                style: theme.textStyle.copyWith(
                  color: colors.primaryForeground,
                  fontSize: 12,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          );

    Widget content(Color foreground) {
      final iconBox = shownIcon == null && !collapsed
          ? null
          : SizedBox.square(
              dimension: _iconSize,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (shownIcon != null)
                    Center(
                      child: IconTheme.merge(
                        data: IconThemeData(size: _iconSize, color: foreground),
                        child: shownIcon,
                      ),
                    ),
                  if (collapsed && badge != null)
                    PositionedDirectional(top: -8, start: 10, child: badge),
                  if (collapsed && liveDot != null)
                    PositionedDirectional(bottom: -4, end: -4, child: liveDot!),
                ],
              ),
            );
      if (collapsed) {
        return SizedBox.square(
          dimension: _target,
          child: Center(child: iconBox),
        );
      }
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _target),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            spacing: 12,
            children: [
              ?iconBox,
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(
                    color: foreground,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (badge != null || liveDot != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [?badge, ?liveDot],
                ),
            ],
          ),
        ),
      );
    }

    return LabelTooltip(
      label: label,
      enabled: collapsed,
      beside: true,
      child: Pressable(
        onPressed: onTap,
        builder: (context, hovered, focused) {
          final lit = selected || hovered;
          return Semantics(
            label: name,
            selected: selected,
            excludeSemantics: true,
            child: Opacity(
              opacity: onTap == null ? 0.5 : 1,
              child: Container(
                foregroundDecoration: focused
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(theme.radiusMd),
                        border: Border.all(color: colors.ring, width: 2),
                      )
                    : null,
                decoration: BoxDecoration(
                  color: lit ? colors.accent : null,
                  borderRadius: BorderRadius.circular(theme.radiusMd),
                ),
                child: Stack(
                  children: [
                    content(
                      lit ? colors.accentForeground : colors.mutedForeground,
                    ),
                    if (selected)
                      PositionedDirectional(
                        start: 0,
                        top: 8,
                        bottom: 8,
                        width: 4,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
