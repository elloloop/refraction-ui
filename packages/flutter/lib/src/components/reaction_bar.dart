import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/touch_area.dart';
import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import '../internal/line_icons.dart';

/// A single reaction item used in a [RefractionReactionBar].
class RefractionReaction {
  /// Unique identifier for this reaction (e.g., 'thumbs_up', 'heart').
  final String id;

  /// The visual representation of the reaction, typically a [Text] with an emoji
  /// or an [Icon].
  final Widget icon;

  /// The number of times this reaction has been selected. Defaults to 0, which
  /// is not written down.
  final int count;

  /// Whether the reader is among the people who reacted. Defaults to false.
  final bool userReacted;

  /// What a screen reader calls this reaction ("Agree"). Without it the text of
  /// [icon] is read, and the [id] where [icon] has none.
  final String? label;

  /// The names of the people who reacted, in the order to show them. The
  /// tooltip of the reaction names them; without names there is no tooltip.
  ///
  /// The bar never changes them: put the reader's own entry ("You") where it
  /// belongs.
  final List<String> reactors;

  /// Creates a [RefractionReaction].
  const RefractionReaction({
    required this.id,
    required this.icon,
    this.count = 0,
    bool userReacted = false,
    @Deprecated('Use userReacted') bool isActive = false,
    this.label,
    this.reactors = const [],
  }) : userReacted = userReacted || isActive;

  /// Whether the reader is among the people who reacted.
  @Deprecated('Use userReacted')
  bool get isActive => userReacted;

  /// Creates a copy of this reaction with the given fields replaced.
  RefractionReaction copyWith({
    String? id,
    Widget? icon,
    int? count,
    bool? userReacted,
    @Deprecated('Use userReacted') bool? isActive,
    String? label,
    List<String>? reactors,
  }) {
    return RefractionReaction(
      id: id ?? this.id,
      icon: icon ?? this.icon,
      count: count ?? this.count,
      userReacted: userReacted ?? isActive ?? this.userReacted,
      label: label ?? this.label,
      reactors: reactors ?? this.reactors,
    );
  }

  String get _name =>
      label ??
      switch (icon) {
        Text(:final data?) => data,
        Icon(:final semanticLabel?) => semanticLabel,
        _ => id,
      };
}

/// The words of a [RefractionReactionBar], in English unless told otherwise.
@immutable
class RefractionReactionBarStrings {
  /// The name of the bar for a screen reader.
  final String groupLabel;

  /// The name of the button that adds a reaction.
  final String addReaction;

  /// The words on the button that shows the reactions left out.
  final String Function(int hidden) showMore;

  /// The name of that button for a screen reader.
  final String Function(int hidden) showMoreLabel;

  /// The words on that button while every reaction shows.
  final String showLess;

  /// The name of a reaction for a screen reader.
  final String Function(String label, int count, bool reactedByYou)
  reactionSemantics;

  /// Says who reacted. The count is the reaction's own, and can be more than
  /// the number of names.
  final String Function(List<String> reactors, String label, int count)
  reactorsTooltip;

  /// Creates the words of a bar.
  const RefractionReactionBarStrings({
    this.groupLabel = 'Reactions',
    this.addReaction = 'Add reaction',
    this.showMore = _showMore,
    this.showMoreLabel = _showMoreLabel,
    this.showLess = 'Show less',
    this.reactionSemantics = _reactionSemantics,
    this.reactorsTooltip = _reactorsTooltip,
  });

  static String _showMore(int hidden) => '+$hidden';

  static String _showMoreLabel(int hidden) =>
      'Show $hidden more reaction${hidden == 1 ? '' : 's'}';

  static String _reactionSemantics(String label, int count, bool you) =>
      '$label $count reaction${count == 1 ? '' : 's'}'
      '${you ? ', you reacted' : ''}';

  static String _reactorsTooltip(
    List<String> reactors,
    String label,
    int count,
  ) => '${formatReactorNames(reactors, total: count)} reacted with $label';

  /// Joins names for a sentence: "Ana", "Ana and Dev", "Ana, Dev and Sam",
  /// "Ana, Dev, Sam and 2 others". No names give an empty text.
  ///
  /// [total] is everybody who reacted, where that is more than the [names].
  /// After [maxNamed] names the rest are counted.
  static String formatReactorNames(
    List<String> names, {
    int? total,
    int maxNamed = 3,
  }) {
    if (names.isEmpty) return '';
    final named = names.take(math.max(1, maxNamed)).toList();
    final others = math.max(names.length, total ?? 0) - named.length;
    if (others > 0) {
      return '${named.join(', ')} and $others '
          '${others == 1 ? 'other' : 'others'}';
    }
    if (named.length == 1) return named.single;
    return '${named.take(named.length - 1).join(', ')} and ${named.last}';
  }
}

/// The look of a [RefractionReactionBar].
///
/// What a field leaves out comes from the theme's tokens. Who reacted stands in
/// a tooltip, which has the look of every tooltip ([RefractionTooltipStyle]).
///
/// ```dart
/// RefractionReactionBarStyle(
///   height: 32,
///   borderRadius: BorderRadius.circular(8),
/// )
/// ```
class RefractionReactionBarStyle
    extends RefractionComponentStyle<RefractionReactionBarStyle> {
  /// The room between the reactions.
  final double? gap;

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

  /// The buttons after the reactions.
  final Color? mutedForeground;

  /// The outline.
  final Color? borderColor;

  /// The outline of a reaction that is the reader's.
  final Color? activeBorderColor;

  /// The outline of the button that adds a reaction, which has none by itself.
  final Color? addBorderColor;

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
    this.gap,
    this.background,
    this.hoverBackground,
    this.activeBackground,
    this.activeHoverBackground,
    this.foreground,
    this.hoverForeground,
    this.activeForeground,
    this.mutedForeground,
    this.borderColor,
    this.activeBorderColor,
    this.addBorderColor,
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
      gap: gap ?? other.gap,
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      activeBackground: activeBackground ?? other.activeBackground,
      activeHoverBackground:
          activeHoverBackground ?? other.activeHoverBackground,
      foreground: foreground ?? other.foreground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      activeForeground: activeForeground ?? other.activeForeground,
      mutedForeground: mutedForeground ?? other.mutedForeground,
      borderColor: borderColor ?? other.borderColor,
      activeBorderColor: activeBorderColor ?? other.activeBorderColor,
      addBorderColor: addBorderColor ?? other.addBorderColor,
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

/// The reactions that people gave, each with its count. A press adds the
/// reader's own or takes it back.
///
/// ```dart
/// RefractionReactionBar(
///   reactions: const [
///     RefractionReaction(
///       id: 'agree',
///       icon: Text('👍'),
///       label: 'Agree',
///       count: 5,
///       userReacted: true,
///       reactors: ['You', 'Dev'],
///     ),
///   ],
///   onToggle: toggle,
///   maxVisible: 3,
///   onAddReaction: (button) => openPicker(button),
/// )
/// ```
///
/// See also:
///
///  * [RefractionReactionTray], a few reactions to choose from.
class RefractionReactionBar extends StatefulWidget {
  /// The reactions, in order.
  final List<RefractionReaction> reactions;

  /// Called with the [RefractionReaction.id] of the reaction that is pressed.
  /// Without it the reactions are shown and cannot be pressed.
  final ValueChanged<String>? onToggle;

  /// Called with the [RefractionReaction.id] of the reaction that is pressed.
  @Deprecated('Use onToggle')
  final ValueChanged<String>? onReactionTapped;

  /// Called when the button that adds a reaction is pressed, with that button's
  /// own context, so that a picker can open beside it. Without it there is no
  /// such button.
  final ValueChanged<BuildContext>? onAddReaction;

  /// Whether the button that adds a reaction shows. Defaults to true.
  final bool showAddButton;

  /// How many reactions show before a button such as "+2", which opens the
  /// rest and then folds them again. Without it every reaction shows.
  final int? maxVisible;

  /// Whether to show the count next to each reaction. Defaults to true. A count
  /// of 0 is never shown.
  final bool showCounts;

  /// The room between the reactions. Defaults to 4.
  @Deprecated('Use RefractionReactionBarStyle.gap')
  final double? spacing;

  /// The words of the bar.
  final RefractionReactionBarStrings strings;

  /// The look of this one bar. What it leaves out comes from the
  /// [RefractionReactionBarStyle] of the theme, and then from its tokens.
  final RefractionReactionBarStyle? style;

  /// Creates a [RefractionReactionBar].
  const RefractionReactionBar({
    super.key,
    required this.reactions,
    this.onToggle,
    @Deprecated('Use onToggle') this.onReactionTapped,
    this.onAddReaction,
    this.showAddButton = true,
    this.maxVisible,
    this.showCounts = true,
    @Deprecated('Use RefractionReactionBarStyle.gap') this.spacing,
    this.strings = const RefractionReactionBarStrings(),
    this.style,
  });

  @override
  State<RefractionReactionBar> createState() => _RefractionReactionBarState();
}

class _RefractionReactionBarState extends State<RefractionReactionBar> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final strings = widget.strings;
    final set = widget.spacing ?? style?.gap ?? theme.spacingXs;
    // Far enough apart for a finger to hit the one it means.
    final gap = TouchArea.byFinger(context) ? math.max(set, _fingerGap) : set;

    final reactions = widget.reactions;
    final limit = math.max(0, widget.maxVisible ?? reactions.length);
    final overflows = reactions.length > limit;
    final visible = overflows && !_expanded ? limit : reactions.length;
    final hidden = reactions.length - visible;

    Color quiet(bool hovered) => hovered
        ? style?.hoverForeground ?? colors.accentForeground
        : style?.mutedForeground ?? colors.mutedForeground;
    final hoverFill = style?.hoverBackground ?? colors.accent;

    // Outermost, so that a finger above or below the bar reaches a button too.
    return TouchArea(
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: strings.groupLabel,
        child: Wrap(
          spacing: gap,
          runSpacing: gap,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final reaction in reactions.take(visible))
              _reaction(reaction, theme, style),
            if (overflows)
              _BarButton(
                key: const ValueKey('overflow'),
                label: _expanded
                    ? strings.showLess
                    : strings.showMoreLabel(hidden),
                expanded: _expanded,
                onPressed: () => setState(() => _expanded = !_expanded),
                background: (hovered) => hovered
                    ? hoverFill
                    : style?.background ?? colors.background,
                foreground: quiet,
                borderColor: style?.borderColor ?? colors.border,
                style: style,
                children: [
                  Text(_expanded ? strings.showLess : strings.showMore(hidden)),
                ],
              ),
            if (widget.onAddReaction != null && widget.showAddButton)
              Builder(
                key: const ValueKey('add'),
                builder: (context) => _BarButton(
                  label: strings.addReaction,
                  onPressed: () => widget.onAddReaction!(context),
                  background: (hovered) => hovered ? hoverFill : null,
                  foreground: quiet,
                  borderColor: style?.addBorderColor ?? Colors.transparent,
                  padded: false,
                  style: style,
                  // A smiling face with a plus: a bare plus would read like one
                  // more "+2".
                  children: const [
                    RefractionIcon(RefractionIcons.addReaction, size: 16),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _reaction(
    RefractionReaction reaction,
    RefractionThemeData theme,
    RefractionReactionBarStyle? style,
  ) {
    final colors = theme.colors;
    final mine = reaction.userReacted;
    final onToggle = widget.onToggle ?? widget.onReactionTapped;
    final name = reaction._name;
    Color tint(double alpha) => Color.alphaBlend(
      colors.primary.withValues(alpha: alpha),
      style?.background ?? colors.background,
    );
    return _BarButton(
      label: widget.strings.reactionSemantics(name, reaction.count, mine),
      tooltip: reaction.reactors.isEmpty
          ? null
          : widget.strings.reactorsTooltip(
              reaction.reactors,
              name,
              reaction.count,
            ),
      pressed: onToggle == null ? null : mine,
      onPressed: onToggle == null ? null : () => onToggle(reaction.id),
      background: (hovered) => switch ((mine, hovered)) {
        (false, false) => style?.background ?? colors.background,
        (false, true) => style?.hoverBackground ?? colors.accent,
        (true, false) => style?.activeBackground ?? tint(0.08),
        (true, true) =>
          style?.activeHoverBackground ?? style?.activeBackground ?? tint(0.14),
      },
      foreground: (hovered) => switch ((mine, hovered)) {
        (true, _) => style?.activeForeground ?? colors.primaryText,
        (false, true) => style?.hoverForeground ?? colors.accentForeground,
        (false, false) => style?.foreground ?? colors.foreground,
      },
      borderColor: mine
          ? style?.activeBorderColor ?? colors.primary
          : style?.borderColor ?? colors.border,
      style: style,
      children: [
        _Glyph(size: style?.iconSize ?? 16, child: reaction.icon),
        if (widget.showCounts && reaction.count > 0) Text('${reaction.count}'),
      ],
    );
  }
}

/// The least room between two reactions that fingers press.
const double _fingerGap = 8;

/// The emoji or icon of a reaction, in the size of the bar.
class _Glyph extends StatelessWidget {
  final double size;
  final Widget child;

  const _Glyph({required this.size, required this.child});

  @override
  Widget build(BuildContext context) => IconTheme.merge(
    data: IconThemeData(size: size),
    child: DefaultTextStyle(
      style: context.refractionTheme.resolvedTypography.caption.copyWith(
        color: IconTheme.of(context).color,
        fontSize: size,
        height: 1,
      ),
      child: child,
    ),
  );
}

/// A reaction, or a button after them: one height, one outline, one focus ring.
/// Without [onPressed] it is a picture with a name.
class _BarButton extends StatelessWidget {
  final String label;
  final String? tooltip;

  /// Whether the reader has it down, for a button that stays down.
  final bool? pressed;
  final bool? expanded;
  final VoidCallback? onPressed;
  final Color? Function(bool hovered) background;
  final Color Function(bool hovered) foreground;
  final Color borderColor;

  /// Whether there is room left and right of the [children].
  final bool padded;

  final RefractionReactionBarStyle? style;
  final List<Widget> children;

  const _BarButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.background,
    required this.foreground,
    required this.borderColor,
    required this.style,
    required this.children,
    this.tooltip,
    this.pressed,
    this.expanded,
    this.padded = true,
  });

  @override
  Widget build(BuildContext context) {
    final button = onPressed != null
        ? Pressable(onPressed: onPressed, builder: _face)
        // Who reacted is for the keyboard too, also where nothing is pressed.
        : _Shown(focusable: tooltip != null, builder: _face);
    return TouchArea(
      child: tooltip == null
          ? button
          : LabelTooltip(label: tooltip!, child: button),
    );
  }

  Widget _face(BuildContext context, bool hovered, bool focused) {
    final theme = RefractionTheme.of(context).data;
    final ink = foreground(hovered);
    final height = style?.height ?? 28;
    final radius =
        style?.borderRadius ?? BorderRadius.circular(theme.radiusPill);
    return Semantics(
      label: label,
      // Said after the name, not as a part of it.
      hint: tooltip,
      image: onPressed == null,
      selected: pressed,
      expanded: expanded,
      child: AnimatedContainer(
        duration: motionOf(context),
        curve: theme.motionCurve,
        constraints: BoxConstraints(minHeight: height, minWidth: height),
        padding: EdgeInsets.symmetric(
          horizontal: padded ? style?.padding ?? theme.spacingSm : 0,
        ),
        decoration: BoxDecoration(
          color: background(hovered),
          borderRadius: radius,
          border: Border.all(
            color: borderColor,
            width: style?.borderWidth ?? theme.lineWidth,
          ),
        ),
        foregroundDecoration: focusRing(
          shown: focused,
          color: style?.focusRingColor ?? theme.colors.ring,
          width: theme.focusRingWidth,
          borderRadius: radius,
        ),
        // The label says it all in one sentence.
        child: ExcludeSemantics(
          child: IconTheme.merge(
            data: IconThemeData(color: ink),
            child: DefaultTextStyle(
              style: theme.resolvedTypography.caption
                  .copyWith(
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )
                  .merge(style?.countStyle)
                  .copyWith(color: ink),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: theme.spacingXs,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws a reaction that nobody can press, with the focus ring where the
/// keyboard may stop at it.
class _Shown extends StatefulWidget {
  final bool focusable;
  final PressableBuilder builder;

  const _Shown({required this.focusable, required this.builder});

  @override
  State<_Shown> createState() => _ShownState();
}

class _ShownState extends State<_Shown> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: FocusableActionDetector(
      enabled: widget.focusable,
      onShowFocusHighlight: (shown) => setState(() => _focused = shown),
      child: widget.builder(context, false, widget.focusable && _focused),
    ),
  );
}
