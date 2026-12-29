import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/avatar.dart'
    show RefractionAvatarShape, RefractionAvatarSize, RefractionAvatarStyle;
import '../components/presence_indicator.dart';
import '../theme/refraction_theme.dart';
import 'corrected_style.dart';

/// The size of an avatar and the style that holds for it. Shared with the
/// avatars of a group.
class AvatarLook {
  final double size;
  final RefractionAvatarStyle? style;

  const AvatarLook._(this.size, this.style);

  /// Of an avatar that is [size] pixels wide, or as wide as the [sizeName] says,
  /// with its own [style] before the theme's.
  factory AvatarLook.of(
    BuildContext context, {
    RefractionAvatarStyle? style,
    double? size,
    RefractionAvatarSize? sizeName,
  }) {
    // A number of pixels is no named size, so it takes no corrections for one.
    final name = sizeName ?? (size == null ? RefractionAvatarSize.md : null);
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionAvatarStyle>();
    double? named(RefractionAvatarStyle? from) =>
        from?.sizes[name]?.size ??
        // The plain size is that of an avatar that is given none.
        (name == RefractionAvatarSize.md ? from?.size : null);
    return AvatarLook._(
      size ??
          named(style) ??
          named(themed) ??
          (name ?? RefractionAvatarSize.md).pixels,
      correctedStyle(context, style, (each) => each.of(name)),
    );
  }

  /// The width and height of the presence dot.
  double get presenceSize => style?.presenceSize ?? math.max(7.0, size / 4);

  /// How far from the edges of an avatar with these [corners] the presence dot
  /// stands. A square reaches into its corner, so there it stands over the edge.
  double presenceInset(BorderRadius corners) =>
      corners.bottomRight.x * 2 >= size ? 0 : -2;

  /// The corners of an avatar of this [shape], or of its own [radius].
  BorderRadius corners(
    BuildContext context, {
    RefractionAvatarShape shape = RefractionAvatarShape.circle,
    double? radius,
  }) {
    final data = RefractionTheme.of(context).data;
    if (radius != null) return BorderRadius.circular(radius);
    return switch (shape) {
      RefractionAvatarShape.circle =>
        style?.borderRadius ?? BorderRadius.circular(data.avatarRadius),
      RefractionAvatarShape.square =>
        style?.squareRadius ?? BorderRadius.circular(data.radiusSm),
    };
  }
}

/// The dot at the lower corner of an avatar that says whether somebody is
/// there, with an outline that parts it from the avatar.
class AvatarPresence extends StatelessWidget {
  final RefractionPresenceStatus status;

  /// The words for [status].
  final String? label;

  /// The look of the avatar.
  final AvatarLook look;

  /// The outline's color where the look has none.
  final Color? borderColor;

  const AvatarPresence({
    super.key,
    required this.status,
    required this.look,
    this.label,
    this.borderColor,
  });

  static String _wordsFor(RefractionPresenceStatus status, String? label) =>
      label ?? RefractionPresenceIndicator.defaultLabels[status]!;

  /// What a screen reader calls an avatar with a dot: "Ada Lovelace (Away)".
  static String join(
    String name,
    RefractionPresenceStatus? status,
    String? label,
  ) => status == null ? name : '$name (${_wordsFor(status, label)})';

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = look.style;
    final size = look.presenceSize;
    return Semantics(
      label: _wordsFor(status, label),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color:
              data
                  .componentStyle<RefractionPresenceIndicatorStyle>()
                  ?.dotColors[status] ??
              RefractionPresenceIndicator.colorFor(data.colors, status),
          borderRadius:
              style?.presenceRadius ?? BorderRadius.circular(data.radiusPill),
          boxShadow: [
            BoxShadow(
              color:
                  style?.presenceBorderColor ??
                  borderColor ??
                  data.colors.background,
              spreadRadius: style?.presenceBorderWidth ?? data.spacingXs / 2,
            ),
          ],
        ),
      ),
    );
  }
}

/// Draws an avatar: a photo over initials. Shared with the "+N" that ends a
/// group, so that the two always match.
class AvatarFrame extends StatelessWidget {
  /// The width and height.
  final double size;

  /// The corners. Defaults to those of [style].
  final BorderRadius? borderRadius;

  /// The resolved look.
  final RefractionAvatarStyle? style;

  /// What shows without a photo.
  final String text;

  /// What shows without a photo in place of [text].
  final Widget? icon;

  final String? imageUrl;

  const AvatarFrame({
    super.key,
    required this.size,
    required this.text,
    this.borderRadius,
    this.style,
    this.icon,
    this.imageUrl,
  });

  /// How high initials are in an avatar of [size]: 10 in one of 24 and 20 in
  /// one of 64. Two capitals then leave some room to the edge of a circle.
  static double _textSize(double size) => 4 + size / 4;

  /// The share of the size that an icon has, whose drawing leaves some room at
  /// its own edge.
  static const double _iconScale = 0.5;

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final radius =
        borderRadius ??
        style?.borderRadius ??
        BorderRadius.circular(theme.avatarRadius);

    final foreground = style?.foreground ?? theme.colors.mutedForeground;
    // The fill is the fallback's own: a photo with see-through parts lies on
    // the page.
    final initialsOrIcon = Center(
      child: icon != null
          ? IconTheme.merge(
              data: IconThemeData(size: size * _iconScale, color: foreground),
              child: icon!,
            )
          // A larger text size shrinks to fit instead of running over the edge.
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                maxLines: 1,
                style: theme.resolvedTypography.label
                    .copyWith(
                      fontSize: _textSize(size),
                      height: 1,
                      letterSpacing: 0,
                    )
                    .merge(style?.textStyle)
                    .copyWith(color: foreground),
              ),
            ),
    );
    final fallback = ColoredBox(
      color: style?.background ?? theme.colors.muted,
      child: initialsOrIcon,
    );

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: radius),
      // Keeps a pale fill or photo from melting into the page.
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color:
              style?.borderColor ??
              theme.colors.foreground.withValues(alpha: 0.08),
          width: style?.borderWidth ?? theme.borderWidth,
        ),
      ),
      child: imageUrl == null
          ? fallback
          : Image.network(
              imageUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              // The initials or the icon stay until there is a photo to put in their place.
              frameBuilder: (_, image, frame, wasSynchronouslyLoaded) =>
                  frame == null && !wasSynchronouslyLoaded ? fallback : image,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
