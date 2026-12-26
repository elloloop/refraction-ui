import 'package:flutter/material.dart';
import '../components/avatar.dart' show RefractionAvatarStyle;
import '../theme/refraction_theme.dart';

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

  /// The share of the size that initials are high. Two capitals then leave
  /// some room to the edge of a circle.
  static const double _textScale = 0.36;

  /// The same for an icon, whose drawing leaves some room at its own edge.
  static const double _iconScale = 0.5;

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final radius =
        borderRadius ??
        style?.borderRadius ??
        BorderRadius.circular(theme.radiusPill);

    final foreground = style?.foreground ?? theme.colors.mutedForeground;
    final fallback = Center(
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
                      fontSize: size * _textScale,
                      height: 1,
                      letterSpacing: 0,
                    )
                    .merge(style?.textStyle)
                    .copyWith(color: foreground),
              ),
            ),
    );

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: style?.background ?? theme.colors.muted,
        borderRadius: radius,
      ),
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
