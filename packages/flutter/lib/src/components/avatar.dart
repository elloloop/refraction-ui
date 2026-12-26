import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../internal/avatar_frame.dart';
import '../internal/initials.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'presence_indicator.dart';

/// The look of a [RefractionAvatar], also in a [RefractionAvatarGroup].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionAvatarStyle
    extends RefractionComponentStyle<RefractionAvatarStyle> {
  /// The fill behind the initials.
  final Color? background;

  /// The initials or the icon.
  final Color? foreground;

  /// The hairline inside the edge.
  final Color? borderColor;

  /// The hairline's width.
  final double? borderWidth;

  /// The corners. Defaults to a circle.
  final BorderRadius? borderRadius;

  /// The width and height.
  final double? size;

  /// The initials, on top of the theme's text. Their color is [foreground].
  final TextStyle? textStyle;

  /// The width and height of the presence dot. Defaults to a quarter of the
  /// avatar's. Its colors are those of a [RefractionPresenceIndicatorStyle].
  final double? presenceSize;

  /// The gap around the presence dot: the color of the surface the avatar is
  /// on.
  final Color? presenceGapColor;

  /// The width of that gap.
  final double? presenceGapWidth;

  /// Creates a style. Everything is optional.
  const RefractionAvatarStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.size,
    this.textStyle,
    this.presenceSize,
    this.presenceGapColor,
    this.presenceGapWidth,
  });

  @override
  RefractionAvatarStyle merge(RefractionAvatarStyle? other) {
    if (other == null) return this;
    return RefractionAvatarStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      size: size ?? other.size,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      presenceSize: presenceSize ?? other.presenceSize,
      presenceGapColor: presenceGapColor ?? other.presenceGapColor,
      presenceGapWidth: presenceGapWidth ?? other.presenceGapWidth,
    );
  }
}

/// A circular profile image with a graceful text fallback.
///
/// Renders the network image at [imageUrl]; if the URL is null, and until the
/// image is there, the initials of [fallbackText] are displayed on a muted
/// background.
///
/// Mirrors the shadcn-ui `Avatar` primitive shipped in the React and
/// Astro Refraction UI packages.
///
/// ```dart
/// RefractionAvatar(
///   imageUrl: 'https://example.com/jane.png',
///   fallbackText: 'Jane Doe',
///   size: 48,
/// )
/// ```
///
/// To stack several avatars together, use [RefractionAvatarGroup].
class RefractionAvatar extends StatelessWidget {
  /// Network URL of the avatar image. If null or unloadable, the
  /// initials fallback is shown.
  final String? imageUrl;

  /// The name the fallback initials come from.
  ///
  /// They are the first letters of its first and its last word, uppercased:
  /// `"Jane Doe"` displays `"JD"`, and `"Ada"` displays `"A"`. Two capitals, such
  /// as `"JD"`, are initials already and stay as they are.
  final String fallbackText;

  /// Stands in place of the initials, such as `Icon(Icons.groups)` for a team.
  /// A screen reader then says [fallbackText].
  final Widget? icon;

  /// Shows a dot at the lower corner. A [RefractionAvatarGroup] leaves it out,
  /// because the next avatar would cover it.
  final RefractionPresenceStatus? presence;

  /// The words a screen reader has for [presence], such as in another language.
  /// Defaults to those of a [RefractionPresenceIndicator].
  final String? presenceLabel;

  /// Corner radius applied to the container, in logical pixels.
  ///
  /// Defaults to that of [style], and then to a circle. Lower values produce
  /// a rounded square.
  final double? radius;

  /// Width and height of the avatar in logical pixels. Defaults to that of
  /// [style], and then to [defaultSize].
  final double? size;

  /// The look of this one avatar. What it leaves out comes from the
  /// [RefractionAvatarStyle] of the theme, and then from its tokens.
  final RefractionAvatarStyle? style;

  /// The width and height of an avatar that is given none.
  static const double defaultSize = 40;

  /// Creates a [RefractionAvatar].
  ///
  /// [fallbackText] is required because it is used both as the visible
  /// fallback and (typically) for accessibility.
  const RefractionAvatar({
    super.key,
    this.imageUrl,
    required this.fallbackText,
    this.icon,
    this.presence,
    this.presenceLabel,
    this.radius,
    this.size,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, this.style);
    final initials = initialsOf(fallbackText);
    final size = this.size ?? style?.size ?? defaultSize;
    final avatar = AvatarFrame(
      size: size,
      borderRadius: radius == null ? null : BorderRadius.circular(radius!),
      style: style,
      text: initials.isEmpty ? '?' : initials,
      icon: icon == null
          ? null
          : Semantics(label: fallbackText, child: ExcludeSemantics(child: icon)),
      imageUrl: imageUrl,
    );
    final presence = this.presence;
    if (presence == null) return avatar;

    final theme = RefractionTheme.of(context).data;
    final isCircle = radius == null && style?.borderRadius == null;
    // A square reaches into its corner, so there the dot stands over the edge.
    final inset = isCircle ? 0.0 : -2.0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        PositionedDirectional(
          bottom: inset,
          end: inset,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: style?.presenceGapColor ?? theme.colors.background,
                  spreadRadius: style?.presenceGapWidth ?? theme.spacingXs / 2,
                ),
              ],
            ),
            child: RefractionPresenceIndicator(
              status: presence,
              label: presenceLabel,
              style: RefractionPresenceIndicatorStyle(
                dotSizes: {
                  RefractionPresenceSize.md:
                      style?.presenceSize ?? math.max(7, size / 4),
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
