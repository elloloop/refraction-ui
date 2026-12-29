import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../components/chat_bubble.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// How far a picture stands off the edge of its bubble.
const double bubbleInset = 4;

/// The corners of a bubble in [data], also those of the card or picture that
/// lies in it. Round, but never so round that a line of text is a pill.
double bubbleRadius(RefractionThemeData data) =>
    math.min(16, data.radiusMd * 2);

/// What the bubble of a message is drawn with: its style, and the tokens of the
/// theme for what that leaves out.
@immutable
class BubbleLook {
  final Color background;
  final Color foreground;

  /// The name, the time and the ticks: quieter than the text, and still read.
  final Color quiet;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final TextStyle textStyle;
  final TextStyle authorStyle;
  final TextStyle timeStyle;

  const BubbleLook._({
    required this.background,
    required this.foreground,
    required this.quiet,
    required this.borderRadius,
    required this.padding,
    required this.textStyle,
    required this.authorStyle,
    required this.timeStyle,
  });

  /// The look of one side of the conversation. [style] is resolved already.
  ///
  /// With [wordsOutside] the name and the time stand on the page, not in the
  /// bubble. With [quietIsInk] what is quiet in one of the reader's own has the
  /// colour of the text, which is read on any primary colour.
  factory BubbleLook.of(
    BuildContext context,
    RefractionChatBubbleStyle? style, {
    required bool outgoing,
    bool wordsOutside = false,
    bool quietIsInk = false,
  }) {
    final theme = RefractionTheme.of(context).data;
    final RefractionThemeData(:colors, resolvedTypography: type) = theme;
    final side = outgoing ? style?.outgoing : style?.incoming;
    final look = side?.merge(style) ?? style;

    final background =
        look?.background ?? (outgoing ? colors.primary : colors.muted);
    final foreground =
        look?.foreground ??
        (outgoing ? colors.primaryForeground : colors.foreground);
    final quiet =
        look?.mutedForeground ??
        (outgoing
            ? (quietIsInk ? foreground : quietOn(background, foreground))
            : ColorMath.readableOn(colors.mutedForeground, [background]));

    final corners =
        look?.borderRadius ?? BorderRadius.circular(bubbleRadius(theme));
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final onRight = outgoing == ltr;
    final corner = onRight ? corners.bottomRight : corners.bottomLeft;
    final tail = Radius.circular(look?.tailRadius ?? math.min(4, corner.x));

    final caption = type.caption.copyWith(
      color: wordsOutside
          ? ColorMath.readableOn(colors.mutedForeground, [colors.background])
          : quiet,
    );
    return BubbleLook._(
      background: background,
      foreground: foreground,
      quiet: quiet,
      borderRadius: onRight
          ? corners.copyWith(bottomRight: tail)
          : corners.copyWith(bottomLeft: tail),
      padding:
          look?.padding ??
          EdgeInsets.symmetric(
            horizontal: theme.spacingMd,
            vertical: theme.spacingSm,
          ),
      textStyle: type.body.copyWith(color: foreground).merge(look?.textStyle),
      authorStyle: caption
          .copyWith(fontWeight: FontWeight.w500)
          .merge(look?.authorStyle),
      timeStyle: caption
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()])
          .merge(look?.timeStyle),
    );
  }

  BoxDecoration get decoration =>
      BoxDecoration(color: background, borderRadius: borderRadius);
}

/// [ink] faded into [surface], as far as it can still be read there.
Color quietOn(Color surface, Color ink) {
  final faded = ColorMath.mix(surface, ink, 0.78);
  return ColorMath.contrast(faded, surface) >= ColorMath.textContrast
      ? faded
      : ink;
}

/// Tells what lies in a bubble which colors it lies on.
class BubbleScope extends InheritedWidget {
  final BubbleLook look;

  const BubbleScope({super.key, required this.look, required super.child});

  static BubbleLook? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BubbleScope>()?.look;

  @override
  bool updateShouldNotify(BubbleScope oldWidget) =>
      look.background != oldWidget.look.background ||
      look.foreground != oldWidget.look.foreground ||
      look.quiet != oldWidget.look.quiet;
}
