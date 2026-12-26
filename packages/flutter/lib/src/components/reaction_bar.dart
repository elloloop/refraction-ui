import 'package:flutter/material.dart';

import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// A single reaction item used in a [RefractionReactionBar].
class RefractionReaction {
  /// Unique identifier for this reaction (e.g., 'thumbs_up', 'heart').
  final String id;

  /// The visual representation of the reaction, typically a [Text] with an emoji
  /// or an [Icon].
  final Widget icon;

  /// The number of times this reaction has been selected. Defaults to 0.
  final int count;

  /// Whether the current user has selected this reaction. Defaults to false.
  final bool isActive;

  /// Creates a [RefractionReaction].
  const RefractionReaction({
    required this.id,
    required this.icon,
    this.count = 0,
    this.isActive = false,
  });

  /// Creates a copy of this reaction with the given fields replaced.
  RefractionReaction copyWith({
    String? id,
    Widget? icon,
    int? count,
    bool? isActive,
  }) {
    return RefractionReaction(
      id: id ?? this.id,
      icon: icon ?? this.icon,
      count: count ?? this.count,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// The look of a [RefractionReactionBar].
///
/// What a field leaves out comes from the theme's tokens.
///
/// ```dart
/// RefractionReactionBarStyle(
///   height: 32,
///   borderRadius: BorderRadius.circular(8),
/// )
/// ```
class RefractionReactionBarStyle
    extends RefractionComponentStyle<RefractionReactionBarStyle> {
  /// The fill of a reaction.
  final Color? background;

  /// The fill under the pointer.
  final Color? hoverBackground;

  /// The fill of a reaction that is the reader's.
  final Color? activeBackground;

  /// The fill of a reaction that is the reader's, under the pointer.
  final Color? activeHoverBackground;

  /// The count and an icon.
  final Color? foreground;

  /// The count and an icon under the pointer.
  final Color? hoverForeground;

  /// The count and an icon of a reaction that is the reader's.
  final Color? activeForeground;

  /// The outline.
  final Color? borderColor;

  /// The outline of a reaction that is the reader's.
  final Color? activeBorderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The focus ring.
  final Color? focusRingColor;

  /// The height of a reaction, which grows with larger text.
  final double? height;

  /// The room left and right in a reaction.
  final double? padding;

  /// The size of the emoji or icon.
  final double? iconSize;

  /// The count, on top of the theme's. Its color is [foreground].
  final TextStyle? countStyle;

  /// Creates a style. Everything is optional.
  const RefractionReactionBarStyle({
    this.background,
    this.hoverBackground,
    this.activeBackground,
    this.activeHoverBackground,
    this.foreground,
    this.hoverForeground,
    this.activeForeground,
    this.borderColor,
    this.activeBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.focusRingColor,
    this.height,
    this.padding,
    this.iconSize,
    this.countStyle,
  });

  @override
  RefractionReactionBarStyle merge(RefractionReactionBarStyle? other) {
    if (other == null) return this;
    return RefractionReactionBarStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      activeBackground: activeBackground ?? other.activeBackground,
      activeHoverBackground:
          activeHoverBackground ?? other.activeHoverBackground,
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      activeForeground: activeForeground ?? other.activeForeground,
      borderColor: borderColor ?? other.borderColor,
      activeBorderColor: activeBorderColor ?? other.activeBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      iconSize: iconSize ?? other.iconSize,
      countStyle: other.countStyle?.merge(countStyle) ?? countStyle,
    );
  }
}

/// A row of emoji or icon reactions that can be tapped, showing selection state
/// and optionally counts.
class RefractionReactionBar extends StatelessWidget {
  /// The list of reactions to display.
  final List<RefractionReaction> reactions;

  /// Callback fired when a reaction is tapped. Provides the [RefractionReaction.id].
  final ValueChanged<String>? onReactionTapped;

  /// Whether to show the count next to each reaction. Defaults to true.
  final bool showCounts;

  /// The spacing between reaction items. Defaults to 8.0.
  final double spacing;

  /// The look of this one bar. What it leaves out comes from the
  /// [RefractionReactionBarStyle] of the theme, and then from its tokens.
  final RefractionReactionBarStyle? style;

  /// Creates a [RefractionReactionBar].
  const RefractionReactionBar({
    super.key,
    required this.reactions,
    this.onReactionTapped,
    this.showCounts = true,
    this.spacing = 8.0,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final reaction in reactions)
          _ReactionButton(
            reaction: reaction,
            onTap: () => onReactionTapped?.call(reaction.id),
            showCount: showCounts,
            theme: theme,
            style: style,
          ),
      ],
    );
  }
}

class _ReactionButton extends StatelessWidget {
  final RefractionReaction reaction;
  final VoidCallback onTap;
  final bool showCount;
  final RefractionThemeData theme;
  final RefractionReactionBarStyle? style;

  const _ReactionButton({
    required this.reaction,
    required this.onTap,
    required this.showCount,
    required this.theme,
    required this.style,
  });

  Color _background({required bool hovered}) {
    final colors = theme.colors;
    if (!reaction.isActive) {
      return hovered
          ? style?.hoverBackground ?? colors.accent
          : style?.background ?? colors.background;
    }
    Color tint(double alpha) => Color.alphaBlend(
      colors.primary.withValues(alpha: alpha),
      colors.background,
    );
    return hovered
        ? style?.activeHoverBackground ?? style?.activeBackground ?? tint(0.14)
        : style?.activeBackground ?? tint(0.08);
  }

  Color _foreground({required bool hovered}) {
    final colors = theme.colors;
    if (reaction.isActive) return style?.activeForeground ?? colors.primaryText;
    return hovered
        ? style?.hoverForeground ?? colors.accentForeground
        : style?.foreground ?? colors.foreground;
  }

  @override
  Widget build(BuildContext context) {
    final colors = theme.colors;
    final isActive = reaction.isActive;
    final showsCount = showCount && reaction.count > 0;
    final height = style?.height ?? 28;
    final padding = style?.padding ?? theme.spacingSm;
    final iconSize = style?.iconSize ?? 16;
    final radius =
        style?.borderRadius ?? BorderRadius.circular(theme.radiusPill);
    final caption = theme.resolvedTypography.caption;

    return Pressable(
      onPressed: onTap,
      builder: (context, hovered, focused) {
        final ink = _foreground(hovered: hovered);
        return Semantics(
          toggled: isActive,
          child: AnimatedContainer(
            duration: motionOf(context),
            curve: theme.motionCurve,
            constraints: BoxConstraints(minHeight: height, minWidth: height),
            padding: EdgeInsets.symmetric(horizontal: padding),
            decoration: BoxDecoration(
              color: _background(hovered: hovered),
              borderRadius: radius,
              border: Border.all(
                color: isActive
                    ? style?.activeBorderColor ?? colors.primary
                    : style?.borderColor ?? colors.border,
                width: style?.borderWidth ?? 1,
              ),
            ),
            foregroundDecoration: focusRing(
              shown: focused,
              color: style?.focusRingColor ?? colors.ring,
              width: theme.focusRingWidth,
              borderRadius: radius,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: theme.spacingXs,
              children: [
                IconTheme(
                  data: IconThemeData(color: ink, size: iconSize),
                  child: DefaultTextStyle(
                    style: caption.copyWith(
                      color: ink,
                      fontSize: iconSize,
                      height: 1,
                    ),
                    child: reaction.icon,
                  ),
                ),
                if (showsCount)
                  Text(
                    '${reaction.count}',
                    style: caption
                        .copyWith(
                          fontWeight: FontWeight.w500,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        )
                        .merge(style?.countStyle)
                        .copyWith(color: ink),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
