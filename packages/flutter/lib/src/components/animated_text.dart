import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart' show Colors;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../internal/filled_text.dart' show paragraphIn;
import '../internal/selectable_words.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The type of animation to apply to the text.
enum RefractionTextAnimationType {
  /// Fades the text in.
  fade,

  /// Types the text out character by character, all of it in one duration. A
  /// [RefractionTypewriterText] has a cursor and a pace for each letter.
  typewriter,

  /// Slides the text up while fading it in.
  slideUp,
}

/// The look of a [RefractionAnimatedText] and of a [RefractionTypewriterText].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionAnimatedTextStyle
    extends RefractionComponentStyle<RefractionAnimatedTextStyle> {
  /// The text. What it leaves out comes from the text around it.
  final TextStyle? textStyle;

  /// The pace of a text that comes in, from its start to its end.
  final Curve? curve;

  /// How far below its place a text that slides up starts, in heights of it.
  final double? slideDistance;

  /// The cursor of a typewriter. Defaults to the color of the text.
  final Color? cursorColor;

  /// The width of the cursor. Defaults to 0.08 of the text's size, and to one
  /// pixel at least.
  final double? cursorWidth;

  /// The room between the last letter and the cursor. Defaults to 0.06 of the
  /// text's size.
  final double? cursorGap;

  /// How long one blink takes, on and off.
  final Duration? cursorDuration;

  /// Creates a style. Everything is optional.
  const RefractionAnimatedTextStyle({
    this.textStyle,
    this.curve,
    this.slideDistance,
    this.cursorColor,
    this.cursorWidth,
    this.cursorGap,
    this.cursorDuration,
  });

  @override
  RefractionAnimatedTextStyle merge(RefractionAnimatedTextStyle? other) {
    if (other == null) return this;
    return RefractionAnimatedTextStyle(
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      curve: curve ?? other.curve,
      slideDistance: slideDistance ?? other.slideDistance,
      cursorColor: cursorColor ?? other.cursorColor,
      cursorWidth: cursorWidth ?? other.cursorWidth,
      cursorGap: cursorGap ?? other.cursorGap,
      cursorDuration: cursorDuration ?? other.cursorDuration,
    );
  }
}

/// A text that moves: one that fades in, slides up or types itself out, or
/// several [words] that give way to each other.
///
/// Someone who asked for less motion gets the whole of it at once, and so does
/// a screen reader. The words then change without a fade.
///
/// ```dart
/// Text.rich(
///   TextSpan(
///     text: 'Interfaces that are ',
///     children: [
///       WidgetSpan(
///         alignment: PlaceholderAlignment.baseline,
///         baseline: TextBaseline.alphabetic,
///         child: RefractionAnimatedText.words(
///           words: const ['calm.', 'accessible.', 'fast.'],
///           style: headline,
///         ),
///       ),
///     ],
///   ),
///   style: headline,
/// )
/// ```
class RefractionAnimatedText extends StatelessWidget {
  /// The text to display and animate. Another one starts over.
  final String text;

  /// The words, shown one after the other. Null for a single [text].
  final List<String>? words;

  /// The time from one of the [words] to the next.
  final Duration interval;

  /// The time a change of [words] takes, half for the old word to fade out and
  /// half for the new one to fade in.
  final Duration transitionDuration;

  /// The style of the text, on top of that of the text around it.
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

  /// Creates a [text] that comes in once.
  const RefractionAnimatedText({
    super.key,
    required this.text,
    this.style,
    this.duration = const Duration(milliseconds: 500),
    this.type = RefractionTextAnimationType.fade,
    this.onFinished,
    this.look,
  }) : words = null,
       interval = Duration.zero,
       transitionDuration = Duration.zero;

  /// Creates a text that goes through [words], over and over.
  const RefractionAnimatedText.words({
    super.key,
    required List<String> this.words,
    this.style,
    this.interval = const Duration(milliseconds: 2500),
    this.transitionDuration = const Duration(milliseconds: 1000),
    this.look,
  }) : text = '',
       duration = Duration.zero,
       type = RefractionTextAnimationType.fade,
       onFinished = null;

  @override
  Widget build(BuildContext context) {
    final look = RefractionComponentStyle.resolve(context, this.look);
    final style = _styleOf(context, this.style, look);
    final words = this.words;
    return SelectableWords(
      child: words != null
          ? _WordCarousel(
              words: words,
              interval: interval,
              transitionDuration: transitionDuration,
              style: style,
            )
          : _EnteringText(
              text: text,
              style: style,
              duration: duration,
              type: type,
              onFinished: onFinished,
              look: look,
            ),
    );
  }
}

TextStyle _styleOf(
  BuildContext context,
  TextStyle? own,
  RefractionAnimatedTextStyle? look,
) {
  // The theme lies under the text around it, which says the colour and the font.
  final around = context.refractionTheme.textStyle.merge(
    DefaultTextStyle.of(context).style,
  );
  return around.merge(look?.textStyle).merge(own);
}

class _WordCarousel extends StatefulWidget {
  final List<String> words;
  final Duration interval;
  final Duration transitionDuration;
  final TextStyle style;

  const _WordCarousel({
    required this.words,
    required this.interval,
    required this.transitionDuration,
    required this.style,
  });

  @override
  State<_WordCarousel> createState() => _WordCarouselState();
}

class _WordCarouselState extends State<_WordCarousel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    value: 1,
  )..addStatusListener(_handleStatusChange);
  Timer? _tick;
  int _index = 0;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(covariant _WordCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.words.length != oldWidget.words.length ||
        widget.interval != oldWidget.interval ||
        widget.transitionDuration != oldWidget.transitionDuration) {
      _start();
    }
  }

  void _start() {
    _tick?.cancel();
    _fade
      ..duration = widget.transitionDuration ~/ 2
      ..value = 1;
    if (widget.words.length < 2) return;
    _tick = Timer.periodic(widget.interval, (_) {
      if (_still) {
        setState(() => _index++);
      } else {
        _fade.reverse();
      }
    });
  }

  void _handleStatusChange(AnimationStatus status) {
    if (status != AnimationStatus.dismissed) return;
    setState(() => _index++);
    _fade.forward();
  }

  @override
  void dispose() {
    _tick?.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.words;
    if (words.isEmpty) return const SizedBox.shrink();
    return Semantics(
      container: true,
      liveRegion: true,
      child: FadeTransition(
        opacity: _fade.drive(CurveTween(curve: Curves.fastOutSlowIn)),
        alwaysIncludeSemantics: true,
        child: Text(words[_index % words.length], style: widget.style),
      ),
    );
  }
}

class _EnteringText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Duration duration;
  final RefractionTextAnimationType type;
  final VoidCallback? onFinished;
  final RefractionAnimatedTextStyle? look;

  const _EnteringText({
    required this.text,
    required this.style,
    required this.duration,
    required this.type,
    required this.onFinished,
    required this.look,
  });

  @override
  State<_EnteringText> createState() => _EnteringTextState();
}

class _EnteringTextState extends State<_EnteringText>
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
  void didUpdateWidget(covariant _EnteringText oldWidget) {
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
    final look = widget.look;
    final curve = look?.curve ?? Curves.easeOut;
    final still = MediaQuery.disableAnimationsOf(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final done = still ? 1.0 : curve.transform(_controller.value);
        return switch (widget.type) {
          RefractionTextAnimationType.fade => _fade(done, child!),
          RefractionTextAnimationType.typewriter => _TypedText(
            widget.text,
            typed: (widget.text.characters.length * done.clamp(0.0, 1.0))
                .round(),
            style: widget.style,
          ),
          RefractionTextAnimationType.slideUp => _fade(
            done,
            FractionalTranslation(
              translation: Offset(0, (look?.slideDistance ?? 0.5) * (1 - done)),
              child: child,
            ),
          ),
        };
      },
      child: Text(widget.text, style: widget.style),
    );
  }

  /// A curve may go past its end, and an opacity may not.
  Widget _fade(double done, Widget child) => Opacity(
    opacity: done.clamp(0.0, 1.0),
    alwaysIncludeSemantics: true,
    child: child,
  );
}

/// A text that types itself out letter by letter, with a cursor after the last
/// one that blinks until all of it is there.
///
/// It holds the room of the whole text from the start, so no line jumps while
/// it types. Someone who asked for less motion gets the whole of it at once,
/// and so does a screen reader.
///
/// ```dart
/// RefractionTypewriterText(
///   text: 'Good morning. Three people replied overnight.',
///   startDelay: const Duration(milliseconds: 400),
/// )
/// ```
class RefractionTypewriterText extends StatefulWidget {
  /// The text to type out. Another one starts over.
  final String text;

  /// The time from one letter to the next.
  final Duration speed;

  /// The time before the first letter.
  final Duration startDelay;

  /// Called when the last letter is there; at once for someone who asked for
  /// less motion.
  final VoidCallback? onFinished;

  /// The style of the text, on top of that of the text around it.
  final TextStyle? style;

  /// The look of this one text and of its cursor. What it leaves out comes from
  /// the [RefractionAnimatedTextStyle] of the theme, and then from its tokens. A
  /// [style] wins over the text style in it.
  final RefractionAnimatedTextStyle? look;

  /// Creates a text that types itself out.
  const RefractionTypewriterText({
    super.key,
    required this.text,
    this.speed = const Duration(milliseconds: 50),
    this.startDelay = Duration.zero,
    this.onFinished,
    this.style,
    this.look,
  });

  @override
  State<RefractionTypewriterText> createState() =>
      _RefractionTypewriterTextState();
}

class _RefractionTypewriterTextState extends State<RefractionTypewriterText> {
  Timer? _typing;
  Timer? _blinking;
  int _typed = 0;
  bool _cursorOn = true;
  bool? _still;

  int get _length => widget.text.characters.length;

  RefractionAnimatedTextStyle? get _look =>
      RefractionComponentStyle.resolve(context, widget.look);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still == _still) return;
    _still = still;
    _start();
  }

  @override
  void didUpdateWidget(covariant RefractionTypewriterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text ||
        widget.speed != oldWidget.speed ||
        widget.startDelay != oldWidget.startDelay) {
      _start();
    }
  }

  void _start() {
    _stop();
    final still = _still!;
    _cursorOn = true;
    _typed = still ? _length : 0;
    _typing = Timer(still ? Duration.zero : widget.startDelay, _type);
    final half = (_look?.cursorDuration ?? const Duration(seconds: 1)) ~/ 2;
    if (still || half <= Duration.zero) return;
    _blinking = Timer.periodic(
      half,
      (_) => setState(() => _cursorOn = !_cursorOn),
    );
  }

  void _type() {
    if (_typed < _length) setState(() => _typed++);
    if (_typed < _length) {
      _typing = Timer(widget.speed, _type);
    } else {
      _stop();
      widget.onFinished?.call();
    }
  }

  void _stop() {
    _typing?.cancel();
    _blinking?.cancel();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = _look;
    // One picture with a name, so that a screen reader does not read the text
    // again with each letter.
    return Semantics(
      image: true,
      label: widget.text,
      child: ExcludeSemantics(
        child: SelectableWords(
          child: _TypedText(
            widget.text,
            typed: _typed,
            style: _styleOf(context, widget.style, look),
            look: look,
            showCursor: _cursorOn,
          ),
        ),
      ),
    );
  }
}

/// The first letters of a text in the room of all of it, so that nothing around
/// it moves and no word jumps to the next line half typed.
class _TypedText extends StatelessWidget {
  final String text;

  /// How many letters. Whole ones: half of an emoji cannot be drawn.
  final int typed;

  final TextStyle style;
  final RefractionAnimatedTextStyle? look;

  /// Whether a cursor stands after the last letter.
  final bool showCursor;

  const _TypedText(
    this.text, {
    required this.typed,
    required this.style,
    this.look,
    this.showCursor = false,
  });

  /// The letters still to come. A paint wins over any color or paint of a style.
  static final TextStyle _unseen = TextStyle(
    foreground: Paint()..color = Colors.transparent,
    background: Paint()..color = Colors.transparent,
    decoration: TextDecoration.none,
    shadows: const [],
  );

  @override
  Widget build(BuildContext context) {
    final seen = text.characters.take(typed).toString();
    if (seen.length == text.length) return Text(text, style: style);

    final drawn = DefaultTextStyle.of(context).style.merge(style);
    final size = MediaQuery.textScalerOf(
      context,
    ).scale(drawn.fontSize ?? kDefaultFontSize);
    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: _Cursor(
          look: showCursor
              ? (
                  offset: seen.length,
                  color:
                      look?.cursorColor ??
                      drawn.color ??
                      context.refractionTheme.colors.foreground,
                  width: look?.cursorWidth ?? math.max(1.0, size * 0.08),
                  gap: look?.cursorGap ?? size * 0.06,
                  height: size * 1.2,
                )
              : null,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: seen),
                TextSpan(text: text.substring(seen.length), style: _unseen),
              ],
            ),
            style: style,
          ),
        ),
      ),
    );
  }
}

/// Where a cursor stands, which is after the letter that ends at `offset`, and
/// how it looks.
typedef _CursorLook = ({
  int offset,
  Color color,
  double width,
  double gap,
  double height,
});

/// Draws a cursor over a text. It takes no room and is no place to break a
/// line, so no letter moves because of it.
class _Cursor extends SingleChildRenderObjectWidget {
  /// Null while it is not shown.
  final _CursorLook? look;

  const _Cursor({required this.look, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCursor(look);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderCursor renderObject,
  ) => renderObject.look = look;
}

class _RenderCursor extends RenderProxyBox {
  _CursorLook? _look;

  _RenderCursor(this._look);

  set look(_CursorLook? value) {
    if (value == _look) return;
    _look = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final look = _look;
    final paragraph = look == null ? null : paragraphIn(child);
    if (look == null || paragraph == null) return;

    // At the end of a line, not at the start of the next.
    final place = TextPosition(
      offset: look.offset,
      affinity: TextAffinity.upstream,
    );
    final caret = paragraph.getOffsetForCaret(place, Rect.zero);
    final line = paragraph.getFullHeightForCaret(place);
    final left = switch (paragraph.textDirection) {
      TextDirection.ltr => caret.dx + look.gap,
      TextDirection.rtl => caret.dx - look.gap - look.width,
    };
    context.canvas.drawRect(
      offset +
              paragraph.localToGlobal(Offset.zero, ancestor: this) +
              Offset(left, caret.dy + (line - look.height) / 2) &
          Size(look.width, look.height),
      Paint()..color = look.color,
    );
  }
}
