import 'package:flutter/widgets.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The type of animation to apply to the text.
enum RefractionTextAnimationType {
  /// Fades the text in.
  fade,

  /// Types the text out character by character.
  typewriter,

  /// Slides the text up while fading it in.
  slideUp,
}

/// The look of a [RefractionAnimatedText].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionAnimatedTextStyle
    extends RefractionComponentStyle<RefractionAnimatedTextStyle> {
  /// The text. What it leaves out comes from the theme.
  final TextStyle? textStyle;

  /// The pace of the animation from its start to its end.
  final Curve? curve;

  /// How far below its place a text that slides up starts, in heights of it.
  final double? slideDistance;

  /// Creates a style. Everything is optional.
  const RefractionAnimatedTextStyle({
    this.textStyle,
    this.curve,
    this.slideDistance,
  });

  @override
  RefractionAnimatedTextStyle merge(RefractionAnimatedTextStyle? other) {
    if (other == null) return this;
    return RefractionAnimatedTextStyle(
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      curve: curve ?? other.curve,
      slideDistance: slideDistance ?? other.slideDistance,
    );
  }
}

/// A text that fades in, slides up or types itself out.
///
/// Someone who asked for less motion gets the whole of it at once, and so does
/// a screen reader.
class RefractionAnimatedText extends StatefulWidget {
  /// The text to display and animate.
  final String text;

  /// The text style to apply. If null, the theme's default text style is used.
  final TextStyle? style;

  /// The duration of the animation.
  final Duration duration;

  /// The type of animation to play.
  final RefractionTextAnimationType type;

  /// Callback fired when the animation completes.
  final VoidCallback? onFinished;

  /// The look of this one text. What it leaves out comes from the
  /// [RefractionAnimatedTextStyle] of the theme, and then from its tokens. A
  /// [style] wins over the text style in it.
  final RefractionAnimatedTextStyle? look;

  /// Creates a [RefractionAnimatedText].
  const RefractionAnimatedText({
    super.key,
    required this.text,
    this.style,
    this.duration = const Duration(milliseconds: 500),
    this.type = RefractionTextAnimationType.fade,
    this.onFinished,
    this.look,
  });

  @override
  State<RefractionAnimatedText> createState() => _RefractionAnimatedTextState();
}

class _RefractionAnimatedTextState extends State<RefractionAnimatedText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..addStatusListener(_handleStatusChange);

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant RefractionAnimatedText oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;
    if (widget.text != oldWidget.text || widget.type != oldWidget.type) {
      _controller.forward(from: 0.0);
    }
  }

  void _handleStatusChange(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onFinished?.call();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look = RefractionComponentStyle.resolve<RefractionAnimatedTextStyle>(
      context,
      widget.look,
    );
    final textStyle = widget.style ?? theme.textStyle.merge(look?.textStyle);
    final curve = look?.curve ?? Curves.easeOut;
    final still = MediaQuery.disableAnimationsOf(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final done = still ? 1.0 : curve.transform(_controller.value);
        return switch (widget.type) {
          RefractionTextAnimationType.fade => _fade(done, child!),
          RefractionTextAnimationType.typewriter => _type(done, textStyle),
          RefractionTextAnimationType.slideUp => _fade(
            done,
            FractionalTranslation(
              translation: Offset(0, (look?.slideDistance ?? 0.5) * (1 - done)),
              child: child,
            ),
          ),
        };
      },
      child: Text(widget.text, style: textStyle),
    );
  }

  /// A curve may go past its end, and an opacity may not.
  Widget _fade(double done, Widget child) => Opacity(
    opacity: done.clamp(0.0, 1.0),
    alwaysIncludeSemantics: true,
    child: child,
  );

  Widget _type(double done, TextStyle textStyle) {
    // Whole characters: half of an emoji cannot be drawn.
    final characters = widget.text.characters;
    final typed = (characters.length * done.clamp(0.0, 1.0)).round();
    if (typed == characters.length) return Text(widget.text, style: textStyle);

    final around = DefaultTextStyle.of(context);
    return Semantics(
      label: widget.text,
      child: ExcludeSemantics(
        child: Stack(
          children: [
            // Holds the room of the whole text, so nothing around it moves.
            Visibility.maintain(
              visible: false,
              child: RichText(
                text: TextSpan(
                  text: widget.text,
                  style: around.style.merge(textStyle),
                ),
                textAlign: around.textAlign ?? TextAlign.start,
                softWrap: around.softWrap,
                overflow: around.overflow,
                maxLines: around.maxLines,
                textScaler: MediaQuery.textScalerOf(context),
              ),
            ),
            Positioned.fill(
              child: Text(characters.take(typed).toString(), style: textStyle),
            ),
          ],
        ),
      ),
    );
  }
}
