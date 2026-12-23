import 'package:flutter/widgets.dart';
import '../theme/refraction_theme.dart';

/// The surface of a [RefractionMediaFrame], seen while the media loads and
/// where it does not cover the frame.
enum RefractionMediaFrameTone {
  /// The neutral [RefractionColors.muted] surface.
  neutral,

  /// The theme's [RefractionColors.tertiary] accent.
  tertiary,
}

/// A box of a fixed shape for an image, a video or a live preview, with an
/// optional caption in a corner.
///
/// The box keeps its shape before the media loads, so nothing around it moves.
/// It takes the width it is given; the [child] fills it.
///
/// ```dart
/// RefractionMediaFrame(
///   aspectRatio: 16 / 9,
///   label: const Text('1920×1080 · PNG'),
///   child: Image.network(url, fit: BoxFit.cover),
/// )
/// ```
class RefractionMediaFrame extends StatelessWidget {
  /// Width divided by height.
  final double aspectRatio;

  /// The media.
  final Widget? child;

  /// The caption, such as a format, a size or a time.
  final Widget? label;

  /// The corner the caption sits in.
  final AlignmentGeometry labelAlignment;

  /// The surface behind the media.
  final RefractionMediaFrameTone tone;

  /// Creates a frame of a fixed shape around [child].
  const RefractionMediaFrame({
    super.key,
    this.aspectRatio = 1,
    this.child,
    this.label,
    this.labelAlignment = AlignmentDirectional.topStart,
    this.tone = RefractionMediaFrameTone.neutral,
  }) : assert(aspectRatio > 0, 'aspectRatio must be more than 0');

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final tertiary = tone == RefractionMediaFrameTone.tertiary;

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: tertiary ? colors.tertiary : colors.muted,
          border: Border.all(color: colors.borderSubtle),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ?child,
            if (label != null)
              IgnorePointer(
                child: Align(
                  alignment: labelAlignment,
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: (tertiary ? colors.tertiary : colors.background)
                          .withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(theme.radiusSm / 2),
                    ),
                    child: DefaultTextStyle(
                      style: TextStyle(
                        fontFamily: theme.resolvedTypography.fontMono,
                        fontSize: 10,
                        letterSpacing: 0.5,
                        color: tertiary
                            ? colors.tertiaryForeground
                            : colors.foreground,
                      ),
                      child: label!,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
