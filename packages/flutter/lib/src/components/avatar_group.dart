import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/avatar_frame.dart';
import '../internal/corrected_style.dart';
import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'avatar.dart';
import 'presence_indicator.dart';

/// The look of a [RefractionAvatarGroup]. Its avatars take a
/// [RefractionAvatarStyle].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionAvatarGroupStyle
    extends RefractionComponentStyle<RefractionAvatarGroupStyle> {
  /// The outline around each avatar, which parts it from the next: the color of
  /// the surface the group is on.
  final Color? borderColor;

  /// The width of that outline. It stands around the avatar.
  final double? borderWidth;

  /// How far an avatar lies over the one before, in every size that [sizes]
  /// leaves out.
  final double? overlap;

  /// Corrections for single named sizes, such as an [overlap] of 20 for the
  /// largest. They win over the fields beside them.
  final Map<RefractionAvatarSize, RefractionAvatarGroupStyle> sizes;

  /// The look of the "+N" that ends the group, before the
  /// [RefractionAvatarStyle] of the theme.
  final RefractionAvatarStyle? overflow;

  /// The fill of a "+N" that can be pressed, under the pointer.
  final Color? overflowHoverBackground;

  /// The text of a "+N" that can be pressed, under the pointer.
  final Color? overflowHoverForeground;

  /// The focus ring of a "+N" that can be pressed.
  final Color? focusRingColor;

  /// Creates a style. Everything is optional.
  const RefractionAvatarGroupStyle({
    Color? borderColor,
    double? borderWidth,
    @Deprecated('Use borderColor') Color? gapColor,
    @Deprecated('Use borderWidth') double? gapWidth,
    this.overlap,
    this.sizes = const {},
    this.overflow,
    this.overflowHoverBackground,
    this.overflowHoverForeground,
    this.focusRingColor,
  }) : borderColor = borderColor ?? gapColor,
       borderWidth = borderWidth ?? gapWidth;

  /// The old name of [borderColor].
  @Deprecated('Use borderColor')
  Color? get gapColor => borderColor;

  /// The old name of [borderWidth].
  @Deprecated('Use borderWidth')
  double? get gapWidth => borderWidth;

  @override
  RefractionAvatarGroupStyle merge(RefractionAvatarGroupStyle? other) {
    if (other == null) return this;
    return RefractionAvatarGroupStyle(
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      overlap: overlap ?? other.overlap,
      sizes: {
        ...other.sizes,
        for (final MapEntry(:key, :value) in sizes.entries)
          key: value.merge(other.sizes[key]),
      },
      overflow: overflow?.merge(other.overflow) ?? other.overflow,
      overflowHoverBackground:
          overflowHoverBackground ?? other.overflowHoverBackground,
      overflowHoverForeground:
          overflowHoverForeground ?? other.overflowHoverForeground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
    );
  }

  /// The style of a group with avatars of a named [size].
  RefractionAvatarGroupStyle of(RefractionAvatarSize? size) =>
      sizes[size]?.merge(this) ?? this;
}

/// A horizontally overlapping stack of [RefractionAvatar] widgets that ends in
/// a count of the people it leaves out.
///
/// A screen reader hears how many people there are, then the name of each with
/// their presence, and then how many more.
///
/// ```dart
/// RefractionAvatarGroup(
///   semanticLabel: 'Guests',
///   avatars: [
///     for (final guest in guests)
///       RefractionAvatar(
///         fallbackText: guest.name,
///         imageUrl: guest.photo,
///         presence: guest.presence,
///       ),
///   ],
///   onOverflowPressed: (_) => showAllGuests(),
/// )
/// ```
class RefractionAvatarGroup extends StatelessWidget {
  /// The people, first to last. Their own sizes do not count: that of the group
  /// holds for all of them.
  final List<RefractionAvatar> avatars;

  /// How many avatars are shown before the rest are counted as "+N". 0 or
  /// less, the default, shows all of them.
  final int max;

  /// The width and height of every avatar in pixels. It wins over [sizeName].
  /// Without either, that of the theme's [RefractionAvatarStyle] holds, and then
  /// [RefractionAvatar.defaultSize].
  final double? size;

  /// The size of every avatar by its name.
  final RefractionAvatarSize? sizeName;

  /// How far an avatar lies over the one before. Defaults to that of [style],
  /// and then grows with the size, which leaves initials free: 6 for avatars of
  /// 40.
  final double? overlapSpacing;

  /// Makes the "+N" a button, such as to open a list of everyone. It is given
  /// the context of the "+N", to place that list beside it.
  final ValueChanged<BuildContext>? onOverflowPressed;

  /// What a screen reader calls the group, such as "Guests". Defaults to how
  /// many people there are: "5 users".
  final String? semanticLabel;

  /// What a screen reader calls the "+N". Defaults to "2 more users".
  final String? overflowLabel;

  /// The look of this one group. What it leaves out comes from the
  /// [RefractionAvatarGroupStyle] of the theme, and then from its tokens.
  final RefractionAvatarGroupStyle? style;

  /// Creates a stack of [avatars].
  const RefractionAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 0,
    this.size,
    this.sizeName,
    this.overlapSpacing,
    this.onOverflowPressed,
    this.semanticLabel,
    this.overflowLabel,
    this.style,
  });

  static String _count(int count, [String more = '']) =>
      '$count $more${count == 1 ? 'user' : 'users'}';

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final name =
        sizeName ?? (this.size == null ? RefractionAvatarSize.md : null);
    final style = correctedStyle(context, this.style, (each) => each.of(name));
    final size = AvatarLook.of(
      context,
      size: this.size,
      sizeName: sizeName,
    ).size;
    final overlap =
        overlapSpacing ?? style?.overlap ?? math.max(0.0, (size - 16) / 4);

    AvatarLook lookOf(RefractionAvatarStyle? own) =>
        AvatarLook.of(context, style: own, size: size, sizeName: name);

    final shown = max > 0 ? avatars.take(max).toList() : avatars;
    final more = avatars.length - shown.length;

    final items = [
      for (final avatar in shown)
        (
          lookOf(
            avatar.style,
          ).corners(context, shape: avatar.shape, radius: avatar.radius),
          Semantics(
            container: true,
            image: true,
            label: AvatarPresence.join(
              avatar.semanticLabel ?? avatar.fallbackText,
              avatar.presence,
              avatar.presenceLabel,
            ),
            child: ExcludeSemantics(
              child: RefractionAvatar(
                key: avatar.key,
                imageUrl: avatar.imageUrl,
                fallbackText: avatar.fallbackText,
                icon: avatar.icon,
                shape: avatar.shape,
                radius: avatar.radius,
                size: size,
                sizeName: name,
                style: avatar.style,
              ),
            ),
          ),
        ),
      if (more > 0)
        (
          lookOf(style?.overflow).corners(context),
          _Overflow(
            count: more,
            label: overflowLabel ?? _count(more, 'more '),
            look: lookOf(style?.overflow),
            style: style,
            onPressed: onOverflowPressed,
          ),
        ),
    ];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel ?? _count(avatars.length),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, (radius, avatar)) in items.indexed)
                Align(
                  // Every avatar but the last gives up the part the next one covers.
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: index == items.length - 1
                      ? 1
                      : 1 - overlap / size,
                  heightFactor: 1,
                  // Around the avatar, which keeps its size and shape.
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      boxShadow: [
                        BoxShadow(
                          color: style?.borderColor ?? theme.colors.background,
                          spreadRadius:
                              style?.borderWidth ?? theme.spacingXs / 2,
                        ),
                      ],
                    ),
                    child: avatar,
                  ),
                ),
            ],
          ),
          // Above all avatars, because the next one would cover the dot.
          for (final (index, avatar) in shown.indexed)
            if (avatar.presence case final presence?)
              _presence(
                presence,
                start: index * (size - overlap),
                look: lookOf(avatar.style),
                corners: items[index].$1,
                borderColor: style?.borderColor,
              ),
        ],
      ),
    );
  }

  /// The dot of the avatar that begins at [start].
  static Widget _presence(
    RefractionPresenceStatus status, {
    required double start,
    required AvatarLook look,
    required BorderRadius corners,
    required Color? borderColor,
  }) {
    final inset = look.presenceInset(corners);
    return PositionedDirectional(
      start: start + look.size - look.presenceSize - inset,
      bottom: inset,
      child: IgnorePointer(
        // The name of the avatar says it.
        child: ExcludeSemantics(
          child: AvatarPresence(
            status: status,
            look: look,
            borderColor: borderColor,
          ),
        ),
      ),
    );
  }
}

/// The "+N" that ends a group. With [onPressed] it is a button.
class _Overflow extends StatelessWidget {
  final int count;
  final String label;
  final AvatarLook look;
  final RefractionAvatarGroupStyle? style;
  final ValueChanged<BuildContext>? onPressed;

  const _Overflow({
    required this.count,
    required this.label,
    required this.look,
    required this.style,
    required this.onPressed,
  });

  Widget _frame(RefractionAvatarStyle? style) => ExcludeSemantics(
    child: AvatarFrame(
      size: look.size,
      // Figures of one width, so that the count does not move as it changes.
      style: const RefractionAvatarStyle(
        textStyle: TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
      ).merge(style),
      text: '+$count',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final onPressed = this.onPressed;
    if (onPressed == null) {
      return Semantics(
        container: true,
        image: true,
        label: label,
        child: _frame(look.style),
      );
    }

    final data = RefractionTheme.of(context).data;
    return Semantics(
      container: true,
      child: Pressable(
        onPressed: () => onPressed(context),
        builder: (_, hovered, focused) => Semantics(
          label: label,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration:
                focusRing(
                  shown: focused,
                  color: style?.focusRingColor ?? data.colors.ring,
                  width: data.focusRingWidth,
                  borderRadius: look.corners(context),
                ) ??
                const BoxDecoration(),
            child: _frame(
              hovered
                  ? RefractionAvatarStyle(
                      background:
                          style?.overflowHoverBackground ?? data.colors.accent,
                      foreground:
                          style?.overflowHoverForeground ??
                          data.colors.accentForeground,
                    ).merge(look.style)
                  : look.style,
            ),
          ),
        ),
      ),
    );
  }
}
