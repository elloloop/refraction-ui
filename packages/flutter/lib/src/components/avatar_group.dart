import 'package:flutter/material.dart';
import '../internal/avatar_frame.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'avatar.dart';

/// The look of a [RefractionAvatarGroup]. Its avatars take a
/// [RefractionAvatarStyle].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionAvatarGroupStyle
    extends RefractionComponentStyle<RefractionAvatarGroupStyle> {
  /// The gap between avatars: the color of the surface the group is on.
  final Color? gapColor;

  /// The width of that gap.
  final double? gapWidth;

  /// How far an avatar lies over the one before.
  final double? overlap;

  /// The look of the "+N" that ends the group, before the
  /// [RefractionAvatarStyle] of the theme.
  final RefractionAvatarStyle? overflow;

  /// Creates a style. Everything is optional.
  const RefractionAvatarGroupStyle({
    this.gapColor,
    this.gapWidth,
    this.overlap,
    this.overflow,
  });

  @override
  RefractionAvatarGroupStyle merge(RefractionAvatarGroupStyle? other) {
    if (other == null) return this;
    return RefractionAvatarGroupStyle(
      gapColor: gapColor ?? other.gapColor,
      gapWidth: gapWidth ?? other.gapWidth,
      overlap: overlap ?? other.overlap,
      overflow: overflow?.merge(other.overflow) ?? other.overflow,
    );
  }
}

/// A horizontally overlapping stack of [RefractionAvatar] widgets.
class RefractionAvatarGroup extends StatelessWidget {
  /// The people, first to last. Their own sizes do not count: [size] holds for
  /// all of them.
  final List<RefractionAvatar> avatars;

  /// How many avatars are drawn. The rest are counted in a "+N".
  final int max;

  /// The width and height of every avatar. Defaults to that of the theme's
  /// [RefractionAvatarStyle], and then to [RefractionAvatar.defaultSize].
  final double? size;

  /// How far an avatar lies over the one before. Defaults to that of [style],
  /// and then to a fifth of the size, which leaves initials free.
  final double? overlapSpacing;

  /// The look of this one group. What it leaves out comes from the
  /// [RefractionAvatarGroupStyle] of the theme, and then from its tokens.
  final RefractionAvatarGroupStyle? style;

  /// Creates a stack of [avatars].
  const RefractionAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 3,
    this.size,
    this.overlapSpacing,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final themed = theme.componentStyle<RefractionAvatarStyle>();
    final size = this.size ?? themed?.size ?? RefractionAvatar.defaultSize;
    final overlap = overlapSpacing ?? style?.overlap ?? size * 0.15;

    final shown = avatars.take(max).toList();
    final more = avatars.length - shown.length;
    final overflow = style?.overflow?.merge(themed) ?? themed;

    BorderRadius corners(double? radius, RefractionAvatarStyle? style) =>
        radius != null
        ? BorderRadius.circular(radius)
        : style?.borderRadius ??
              themed?.borderRadius ??
              BorderRadius.circular(theme.radiusPill);

    final items = [
      for (final avatar in shown)
        (
          corners(avatar.radius, avatar.style),
          RefractionAvatar(
            key: avatar.key,
            imageUrl: avatar.imageUrl,
            fallbackText: avatar.fallbackText,
            icon: avatar.icon,
            radius: avatar.radius,
            size: size,
            style: avatar.style,
          ),
        ),
      if (more > 0)
        (
          corners(null, overflow),
          AvatarFrame(size: size, style: overflow, text: '+$more'),
        ),
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, (radius, avatar)) in items.indexed)
          Align(
            // Every avatar but the last gives up the part the next one covers.
            alignment: AlignmentDirectional.centerStart,
            widthFactor: index == items.length - 1 ? 1 : 1 - overlap / size,
            heightFactor: 1,
            // Around the avatar, which keeps its size and shape.
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: style?.gapColor ?? theme.colors.background,
                    spreadRadius: style?.gapWidth ?? theme.spacingXs / 2,
                  ),
                ],
              ),
              child: avatar,
            ),
          ),
      ],
    );
  }
}
