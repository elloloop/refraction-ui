import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../internal/focus_ring.dart';
import '../internal/key_display.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Whose keyboard a [RefractionKeyLegend] is printed for.
enum RefractionKeyPlatform {
  /// Apple: ⌥ Option, ⌘ Command.
  apple,

  /// Every other keyboard: Alt, Ctrl.
  other;

  /// The one that the app runs on.
  static RefractionKeyPlatform get current => switch (defaultTargetPlatform) {
    TargetPlatform.macOS || TargetPlatform.iOS => apple,
    _ => other,
  };
}

/// Which key of a pair, such as the two Shift keys.
enum RefractionKeySide {
  /// The one on the left.
  left('Left'),

  /// The one on the right.
  right('Right');

  const RefractionKeySide(this._word);
  final String _word;
}

/// What a [RefractionKeyLegend] prints.
enum RefractionKeyLegendShow {
  /// The sign on the key (⌥), or the word where it has none.
  glyph,

  /// The word (Option).
  word,

  /// The sign and the word (⌥ Option).
  both,
}

/// How large a [RefractionKeycap] is.
enum RefractionKeycapSize {
  /// 20 high, for running text.
  sm(20, 4),

  /// 24 high.
  md(24, 6),

  /// 32 high.
  lg(32, 8);

  const RefractionKeycapSize(this._side, this._padding);
  final double _side;
  final double _padding;
}

/// The look of a [RefractionKeycap] and its [RefractionKeyLegend], down to the
/// pixel. What a field leaves out comes from the theme's tokens.
class RefractionKeycapStyle
    extends RefractionComponentStyle<RefractionKeycapStyle> {
  /// The fill.
  final Color? background;

  /// The fill of a key that is held down.
  final Color? pressedBackground;

  /// The fill of a key that stands out. While such a key is held down it has
  /// [pressedBackground], and [foreground] on it.
  final Color? highlightedBackground;

  /// What is printed on the key.
  final Color? foreground;

  /// What is printed on a key that stands out.
  final Color? highlightedForeground;

  /// The outline, and the front of the key below it.
  final Color? borderColor;

  /// The outline of a key that stands out.
  final Color? highlightedBorderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The height of the front of the key: the thicker lower edge of a key that
  /// is not held down.
  final double? lipWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows under a key that is not held down.
  final List<BoxShadow>? shadow;

  /// The ring around a key that stands out.
  final List<BoxShadow>? highlightedRing;

  /// The height, and the least width.
  final double? height;

  /// The room beside the legend.
  final EdgeInsetsGeometry? padding;

  /// The legend, on top of the theme's text for the size of the key. Its color
  /// is [foreground].
  final TextStyle? textStyle;

  /// The word for the side, as in "Right Shift".
  final Color? sideColor;

  /// The word for the side, on top of the legend. Its color is [sideColor].
  final TextStyle? sideStyle;

  /// The room between the word for the side and the key itself. A quarter of
  /// the size of the text by default.
  final double? legendGap;

  /// How long a press takes to show. No time at all for a person who asked for
  /// less motion.
  final Duration? duration;

  /// Corrections for single sizes.
  final Map<RefractionKeycapSize, RefractionKeycapStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionKeycapStyle({
    this.background,
    this.pressedBackground,
    this.highlightedBackground,
    this.foreground,
    this.highlightedForeground,
    this.borderColor,
    this.highlightedBorderColor,
    this.borderWidth,
    this.lipWidth,
    this.borderRadius,
    this.shadow,
    this.highlightedRing,
    this.height,
    this.padding,
    this.textStyle,
    this.sideColor,
    this.sideStyle,
    this.legendGap,
    this.duration,
    this.sizes = const {},
  });

  @override
  RefractionKeycapStyle merge(RefractionKeycapStyle? other) {
    if (other == null) return this;
    return RefractionKeycapStyle(
      background: background ?? other.background,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      highlightedBackground:
          highlightedBackground ?? other.highlightedBackground,
      foreground: foreground ?? other.foreground,
      highlightedForeground:
          highlightedForeground ?? other.highlightedForeground,
      borderColor: borderColor ?? other.borderColor,
      highlightedBorderColor:
          highlightedBorderColor ?? other.highlightedBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      lipWidth: lipWidth ?? other.lipWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      highlightedRing: highlightedRing ?? other.highlightedRing,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      sideColor: sideColor ?? other.sideColor,
      sideStyle: other.sideStyle?.merge(sideStyle) ?? sideStyle,
      legendGap: legendGap ?? other.legendGap,
      duration: duration ?? other.duration,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of a key of [size]: the corrections for that size, then the
  /// fields that hold for every key.
  RefractionKeycapStyle of(RefractionKeycapSize size) =>
      sizes[size]?.merge(this) ?? this;

  /// The style of a key in [context], with [own] before the theme's.
  static RefractionKeycapStyle? resolve(
    BuildContext context,
    RefractionKeycapStyle? own,
    RefractionKeycapSize size,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionKeycapStyle>()?.of(size);
    return own?.of(size).merge(themed) ?? themed;
  }
}

/// What is printed on a key: a sign, a word or an icon.
///
/// A screen reader hears the name of the key ("Right Option"), never its sign.
///
/// See also:
///
///  * [RefractionKeycap], the key around it.
///  * [RefractionShortcutBadge], a whole shortcut in a menu.
class RefractionKeyLegend extends StatelessWidget {
  /// The key: `Alt`, `Option`, `Shift`, `Enter`, `K`. `Mod` is Command on an
  /// Apple keyboard and Ctrl on any other. Any other word is printed as it is.
  final String word;

  /// Drawn in place of the sign or the word; [word] still names the key.
  final Widget? icon;

  /// Which key of a pair.
  final RefractionKeySide? side;

  /// Whether to print the sign, the word or both.
  final RefractionKeyLegendShow show;

  /// Whose keyboard it is printed for, by default the one the app runs on.
  final RefractionKeyPlatform? platform;

  /// Creates what is printed on the key [word].
  const RefractionKeyLegend(
    this.word, {
    super.key,
    this.icon,
    this.side,
    this.show = RefractionKeyLegendShow.glyph,
    this.platform,
  });

  @override
  Widget build(BuildContext context) {
    final apple =
        (platform ?? RefractionKeyPlatform.current) ==
        RefractionKeyPlatform.apple;
    final key = keyOf(word, apple: apple);
    final name = keyName(key, apple: apple);
    final glyph = (apple ? appleKeyDisplay : otherKeyDisplay)[key] ?? name;
    final text = switch (show) {
      RefractionKeyLegendShow.glyph => glyph,
      RefractionKeyLegendShow.word => name,
      // "Esc Escape" would say one word twice: only a sign goes beside a word.
      RefractionKeyLegendShow.both =>
        glyph.length == 1 && glyph != name ? '$glyph $name' : name,
    };

    final data = RefractionTheme.of(context).data;
    // The key around it says how the legend looks; on its own it has the look
    // that the theme gives to keys.
    final style = RefractionComponentStyle.resolve(
      context,
      context.dependOnInheritedWidgetOfExactType<_KeycapLook>()?.style,
    );
    final side = this.side;
    final fontSize =
        DefaultTextStyle.of(context).style.fontSize ??
        data.resolvedTypography.body.fontSize!;
    return Semantics(
      label: side == null ? name : '${side._word} $name',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing:
            style?.legendGap ??
            MediaQuery.textScalerOf(context).scale(fontSize) / 4,
        children: [
          if (side != null)
            Text(
              side._word,
              style:
                  TextStyle(fontWeight: data.resolvedTypography.body.fontWeight)
                      .merge(style?.sideStyle)
                      .copyWith(
                        color: style?.sideColor ?? data.colors.mutedForeground,
                      ),
            ),
          icon ?? Text(text),
        ],
      ),
    );
  }
}

/// A key as it is on a keyboard, for a shortcut in a sentence or a lesson.
///
/// It shows a key and does nothing itself. [pressed] flattens the key and
/// moves it down; [highlighted] puts a ring around it. Neither depends on
/// colour alone.
///
/// ```dart
/// RefractionKeycap(legend: RefractionKeyLegend('Mod'))
/// ```
class RefractionKeycap extends StatelessWidget {
  /// What is printed on the key, normally a [RefractionKeyLegend].
  final Widget legend;

  /// How large the key is.
  final RefractionKeycapSize size;

  /// Whether the key is held down.
  final bool pressed;

  /// Whether the key stands out, such as the one to press next.
  final bool highlighted;

  /// The least width, for a wide key such as Space.
  final double? minWidth;

  /// What a screen reader says in place of the [legend].
  final String? semanticLabel;

  /// The look of this one key, before the theme's own keycap style.
  final RefractionKeycapStyle? style;

  /// Creates a key.
  const RefractionKeycap({
    super.key,
    required this.legend,
    this.size = RefractionKeycapSize.md,
    this.pressed = false,
    this.highlighted = false,
    this.minWidth,
    this.semanticLabel,
    this.style,
  }) : assert(minWidth == null || minWidth >= 0, 'minWidth must not be < 0');

  static const Duration _pressTime = Duration(milliseconds: 100);

  /// How far the two lines of the ring around a highlighted key reach, and how
  /// strong the wider one is.
  static const double _ringLine = 1;
  static const double _ringGlow = 4;
  static const double _ringGlowAlpha = 0.2;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final type = data.resolvedTypography;
    final style = RefractionKeycapStyle.resolve(context, this.style, size);
    final height = style?.height ?? size._side;
    // Without an outline there is no key, so also a theme that draws none has
    // one here.
    final width = style?.borderWidth ?? data.lineWidth;
    final line = BorderSide(
      // Drawn in the color of the text, which stands out from every surface: a
      // dark theme's own outline is no lighter than the key.
      color: highlighted
          ? style?.highlightedBorderColor ?? colors.primary
          : style?.borderColor ?? colors.foreground.withValues(alpha: 0.16),
      width: width,
    );
    // Held down, it looks held down also while it stands out; the outline and
    // the ring still say that it does.
    final raised = highlighted && !pressed;
    final color = raised
        ? style?.highlightedForeground ?? colors.accentForeground
        : style?.foreground ?? colors.foreground;
    final text =
        switch (size) {
              RefractionKeycapSize.sm => type.caption,
              RefractionKeycapSize.md => type.body,
              RefractionKeycapSize.lg => type.body.apply(fontSizeFactor: 8 / 7),
            }
            .copyWith(
              fontWeight: FontWeight.w500,
              height: 1,
              leadingDistribution: TextLeadingDistribution.even,
            )
            .merge(style?.textStyle)
            .copyWith(color: color);

    final duration = motionOf(context, style?.duration ?? _pressTime);
    final radius =
        style?.borderRadius ??
        // A round theme would make so small a key a pill.
        BorderRadius.circular(math.min(data.radiusMd, 6));
    final ring =
        style?.highlightedRing ??
        [
          BoxShadow(
            color: colors.primary.withValues(alpha: _ringGlowAlpha),
            spreadRadius: _ringGlow,
          ),
          BoxShadow(color: colors.primary, spreadRadius: _ringLine),
        ];

    final face = AnimatedContainer(
      duration: duration,
      constraints: BoxConstraints(
        minHeight: height,
        minWidth: minWidth ?? height,
      ),
      padding:
          style?.padding ?? EdgeInsets.symmetric(horizontal: size._padding),
      decoration: BoxDecoration(
        color: raised
            ? style?.highlightedBackground ?? colors.accent
            : pressed
            ? style?.pressedBackground ?? colors.muted
            : style?.background ?? colors.card,
        borderRadius: radius,
        // The thick lower edge is the front of the key; pressing hides it.
        border: Border(
          top: line,
          left: line,
          right: line,
          bottom: pressed
              ? line
              : line.copyWith(width: style?.lipWidth ?? width + 1),
        ),
        boxShadow: highlighted || pressed
            ? const []
            : style?.shadow ?? data.elevationSm,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: IconTheme.merge(
          data: IconThemeData(size: text.fontSize, color: color),
          child: DefaultTextStyle(
            style: text,
            child: _KeycapLook(style: style, child: legend),
          ),
        ),
      ),
    );
    // The key and its ring go down together.
    final key = TweenAnimationBuilder<double>(
      tween: Tween(end: pressed ? 1 : 0),
      duration: duration,
      builder: (context, down, child) =>
          Transform.translate(offset: Offset(0, down), child: child),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: highlighted ? 1 : 0),
        duration: duration,
        builder: (context, shown, child) => CustomPaint(
          painter: shown == 0
              ? null
              : _RingPainter(
                  ring: ring,
                  radius: radius.resolve(Directionality.of(context)),
                  shown: shown,
                ),
          child: child,
        ),
        child: face,
      ),
    );
    return semanticLabel == null
        ? key
        : Semantics(label: semanticLabel, excludeSemantics: true, child: key);
  }
}

/// The ring of a highlighted key. Its corners grow with how far it reaches, so
/// that it runs round the key's own at an even distance, which a [BoxShadow] in
/// a box decoration does not do.
class _RingPainter extends CustomPainter {
  final List<BoxShadow> ring;
  final BorderRadius radius;

  /// From 0, on the edge of the key and clear, to 1.
  final double shown;

  const _RingPainter({
    required this.ring,
    required this.radius,
    required this.shown,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final key = radius.toRRect(Offset.zero & size);
    for (final layer in ring) {
      final paint = layer.toPaint()
        ..color = layer.color.withValues(alpha: layer.color.a * shown);
      canvas.drawDRRect(
        key.shift(layer.offset).inflate(layer.spreadRadius * shown),
        // Only what reaches beyond the key is seen.
        key,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.shown != shown || old.radius != radius || !listEquals(old.ring, ring);
}

/// Hands the look of a key to the legend on it.
class _KeycapLook extends InheritedWidget {
  final RefractionKeycapStyle? style;

  const _KeycapLook({required this.style, required super.child});

  @override
  bool updateShouldNotify(_KeycapLook old) => old.style != style;
}
