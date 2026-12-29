import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/corrected_style.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The mood of the mascot.
enum MascotMood {
  /// Happy/Smiling face.
  happy,

  /// Waving arm mood, using a smiling face.
  wave,

  /// Thinking face.
  think,
}

/// How a [RefractionMascot] moves.
enum MascotAnimation {
  /// It stands still.
  none,

  /// It jumps.
  bounce,

  /// It floats up and down.
  float,
}

/// A named size of a [RefractionMascot].
enum RefractionMascotSize {
  /// 96 pixels wide.
  sm(96),

  /// 144 pixels wide.
  md(144),

  /// 192 pixels wide.
  lg(192),

  /// 256 pixels wide.
  xl(256);

  const RefractionMascotSize(this.width);

  /// How wide a mascot of this size is. Its height follows.
  final double width;
}

/// How [RefractionMascot] is painted. What is left out keeps the colors the
/// character has of its own in its mood, which are the same in every theme.
class RefractionMascotStyle
    extends RefractionComponentStyle<RefractionMascotStyle> {
  /// Outlines, mouth and closed eyes.
  final Color? borderColor;

  /// Width of the outlines, in a drawing 340 wide. Those of the plates and of
  /// the stem follow it.
  final double? borderWidth;

  /// The shell.
  final Color? shellColor;

  /// The edge around the shell.
  final Color? shellRimColor;

  /// The belly.
  final Color? bellyColor;

  /// Head and front legs.
  final Color? skinColor;

  /// The two legs behind, and the tail.
  final Color? backLegColor;

  /// The leaves of the sprout.
  final Color? leafColor;

  /// The stem of the sprout. Defaults to a darker [leafColor].
  final Color? stemColor;

  /// The plates of the shell.
  final Color? scuteColor;

  /// The plates between them.
  final Color? scuteAltColor;

  /// The white of the eyes, and the glint in them.
  final Color? eyeColor;

  /// The pupils.
  final Color? pupilColor;

  /// The cheek.
  final Color? cheekColor;

  /// The shadow on the ground.
  final Color? shadowColor;

  /// How wide a mascot is that is given no size in pixels, in every named
  /// size that [sizes] leaves out. Its height follows.
  final double? width;

  /// The style of single named sizes, such as their [width].
  final Map<RefractionMascotSize, RefractionMascotStyle> sizes;

  /// Half of a float: the way up, or the way down.
  final Duration? bobDuration;

  /// Half of a sway of the sprout: there, or back. Defaults to [bobDuration].
  final Duration? swayDuration;

  /// One whole jump.
  final Duration? bounceDuration;

  /// One whole wave of the arm.
  final Duration? waveDuration;

  /// Creates a style. Everything is optional.
  const RefractionMascotStyle({
    Color? borderColor,
    double? borderWidth,
    @Deprecated('Use borderColor') Color? lineColor,
    @Deprecated('Use borderWidth') double? lineWidth,
    this.shellColor,
    this.shellRimColor,
    this.bellyColor,
    this.skinColor,
    this.backLegColor,
    this.leafColor,
    this.stemColor,
    this.scuteColor,
    this.scuteAltColor,
    this.eyeColor,
    this.pupilColor,
    this.cheekColor,
    this.shadowColor,
    this.width,
    this.sizes = const {},
    this.bobDuration,
    this.swayDuration,
    this.bounceDuration,
    this.waveDuration,
  }) : borderColor = borderColor ?? lineColor,
       borderWidth = borderWidth ?? lineWidth;

  /// The old name of [borderColor].
  @Deprecated('Use borderColor')
  Color? get lineColor => borderColor;

  /// The old name of [borderWidth].
  @Deprecated('Use borderWidth')
  double? get lineWidth => borderWidth;

  @override
  RefractionMascotStyle merge(RefractionMascotStyle? other) {
    if (other == null) return this;
    return RefractionMascotStyle(
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      shellColor: shellColor ?? other.shellColor,
      shellRimColor: shellRimColor ?? other.shellRimColor,
      bellyColor: bellyColor ?? other.bellyColor,
      skinColor: skinColor ?? other.skinColor,
      backLegColor: backLegColor ?? other.backLegColor,
      leafColor: leafColor ?? other.leafColor,
      stemColor: stemColor ?? other.stemColor,
      scuteColor: scuteColor ?? other.scuteColor,
      scuteAltColor: scuteAltColor ?? other.scuteAltColor,
      eyeColor: eyeColor ?? other.eyeColor,
      pupilColor: pupilColor ?? other.pupilColor,
      cheekColor: cheekColor ?? other.cheekColor,
      shadowColor: shadowColor ?? other.shadowColor,
      width: width ?? other.width,
      sizes: {
        ...other.sizes,
        for (final MapEntry(:key, :value) in sizes.entries)
          key: value.merge(other.sizes[key]),
      },
      bobDuration: bobDuration ?? other.bobDuration,
      swayDuration: swayDuration ?? other.swayDuration,
      bounceDuration: bounceDuration ?? other.bounceDuration,
      waveDuration: waveDuration ?? other.waveDuration,
    );
  }

  /// The style of a mascot of a named [size].
  RefractionMascotStyle of(RefractionMascotSize? size) =>
      sizes[size]?.merge(this) ?? this;
}

/// A small drawn character for empty states, greetings and celebrations.
///
/// It has three moods, each with colors of its own, and stands still unless an
/// [animation] is given. It blinks, and waves in [MascotMood.wave], while
/// [animate] is on. Nothing moves for a person who asked for less motion.
///
/// ```dart
/// RefractionMascot(
///   sizeName: RefractionMascotSize.lg,
///   mood: MascotMood.wave,
///   animation: MascotAnimation.float,
/// )
/// ```
class RefractionMascot extends StatefulWidget {
  /// The mood of the mascot. Defaults to [MascotMood.happy].
  final MascotMood mood;

  /// How it moves. Defaults to [MascotAnimation.none].
  final MascotAnimation animation;

  /// The side of the square that the mascot is drawn in, in pixels. It goes
  /// before [sizeName] and [RefractionMascotStyle.width]. Without any of the
  /// three it is [RefractionMascotSize.md].
  final double? size;

  /// How wide the mascot is, by name. Its height follows.
  final RefractionMascotSize? sizeName;

  /// Whether it moves, sways, waves and blinks, where [animateBobbing],
  /// [animateBlinking] and [animateSprout] do not say otherwise.
  final bool animate;

  /// Whether it jumps or floats, as [animation] says. Defaults to [animate].
  final bool? animateBobbing;

  /// Whether it blinks. Defaults to [animate].
  final bool? animateBlinking;

  /// Whether the sprout sways while it jumps or floats. Defaults to [animate].
  final bool? animateSprout;

  /// What a screen reader says. Defaults to the mood, in English.
  final String? semanticLabel;

  /// Colors, width and motion of this one mascot.
  final RefractionMascotStyle? style;

  /// Creates a mascot.
  const RefractionMascot({
    super.key,
    this.size,
    this.sizeName,
    this.mood = MascotMood.happy,
    this.animation = MascotAnimation.none,
    this.animate = true,
    this.animateBobbing,
    this.animateBlinking,
    this.animateSprout,
    this.semanticLabel,
    this.style,
  });

  @override
  State<RefractionMascot> createState() => _RefractionMascotState();
}

class _RefractionMascotState extends State<RefractionMascot>
    with TickerProviderStateMixin {
  // Those that reverse take half of their motion, and the jump a whole one.
  late final _float = AnimationController(vsync: this);
  late final _sway = AnimationController(vsync: this);
  late final _bounce = AnimationController(vsync: this);
  late final _wave = AnimationController(vsync: this);

  Timer? _blinkTimer;
  Timer? _openTimer;
  bool _isBlinking = false;
  RefractionMascotStyle _style = const RefractionMascotStyle();

  bool get _still => MediaQuery.disableAnimationsOf(context);
  bool get _shouldBob => !_still && (widget.animateBobbing ?? widget.animate);
  bool get _shouldFloat =>
      _shouldBob && widget.animation == MascotAnimation.float;
  bool get _shouldBounce =>
      _shouldBob && widget.animation == MascotAnimation.bounce;
  bool get _shouldSway =>
      !_still &&
      widget.animation != MascotAnimation.none &&
      (widget.animateSprout ?? widget.animate);
  bool get _shouldWave =>
      !_still && widget.animate && widget.mood == MascotMood.wave;
  bool get _shouldBlink =>
      !_still && (widget.animateBlinking ?? widget.animate);

  /// Starts what should run and is not running, and stops what should not.
  void _syncAnimations() {
    _style =
        correctedStyle(
          context,
          widget.style,
          (each) => each.of(
            widget.size == null
                ? widget.sizeName ?? RefractionMascotSize.md
                : null,
          ),
        ) ??
        const RefractionMascotStyle();
    final half = _style.bobDuration ?? const Duration(milliseconds: 1500);
    _run(_float, _shouldFloat, half);
    _run(_sway, _shouldSway, _style.swayDuration ?? half);
    _run(
      _bounce,
      _shouldBounce,
      _style.bounceDuration ?? const Duration(milliseconds: 1200),
      reverse: false,
    );
    _run(
      _wave,
      _shouldWave,
      (_style.waveDuration ?? const Duration(milliseconds: 1200)) ~/ 2,
    );
    if (!_shouldBlink) {
      _blinkTimer?.cancel();
      _blinkTimer = null;
      _openTimer?.cancel();
      _isBlinking = false;
    } else {
      _blinkTimer ??= Timer.periodic(const Duration(seconds: 4), (_) {
        setState(() => _isBlinking = true);
        _openTimer = Timer(
          const Duration(milliseconds: 150),
          () => setState(() => _isBlinking = false),
        );
      });
    }
  }

  void _run(
    AnimationController controller,
    bool on,
    Duration duration, {
    bool reverse = true,
  }) {
    if (!on) {
      controller.reset();
    } else if (!controller.isAnimating || controller.duration != duration) {
      controller.duration = duration;
      controller.repeat(reverse: reverse);
    }
  }

  /// How far it is on its jump: 0 on the ground, 1 at the top. It leaves the
  /// ground fast and comes back to it fast.
  double get _height => _bounce.value < 0.5
      ? const Cubic(0, 0, 0.2, 1).transform(_bounce.value * 2)
      : 1 - const Cubic(0.8, 0, 1, 1).transform(_bounce.value * 2 - 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimations();
  }

  @override
  void didUpdateWidget(covariant RefractionMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimations();
  }

  @override
  void dispose() {
    _float.dispose();
    _sway.dispose();
    _bounce.dispose();
    _wave.dispose();
    _blinkTimer?.cancel();
    _openTimer?.cancel();
    super.dispose();
  }

  /// The mascot in its room: a square of [RefractionMascot.size], or a width
  /// that its height follows.
  Widget _sized(Widget child) {
    final size = widget.size;
    if (size != null) return SizedBox.square(dimension: size, child: child);
    final width =
        _style.width ?? (widget.sizeName ?? RefractionMascotSize.md).width;
    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: MascotPainter._drawing.aspectRatio,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = _style.merge(
      RefractionMascotStyle(
        // Black would not be seen on a dark page.
        shadowColor: RefractionTheme.of(
          context,
        ).data.colors.foreground.withValues(alpha: 0.12),
      ),
    );
    double eased(AnimationController controller, double end) =>
        Curves.easeInOut.transform(controller.value) * end;
    return Semantics(
      image: true,
      label:
          widget.semanticLabel ??
          switch (widget.mood) {
            MascotMood.happy => 'Mascot, happy',
            MascotMood.wave => 'Mascot, waving',
            MascotMood.think => 'Mascot, thinking',
          },
      child: _sized(
        // It moves all the time, and what is around it does not.
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_float, _sway, _bounce, _wave]),
            builder: (context, child) => CustomPaint(
              painter: MascotPainter(
                mood: widget.mood,
                bobTranslationY: _shouldBounce
                    ? -16 * _height
                    : eased(_float, -8),
                squash: _shouldBounce ? 1 - _height : 0,
                sproutRotationAngle: eased(_sway, 4 * math.pi / 180),
                armRotationAngle: eased(_wave, -18 * math.pi / 180),
                isBlinking: _isBlinking,
                style: style,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A CustomPainter that draws the mascot from paths and shapes.
class MascotPainter extends CustomPainter {
  /// The mood, which has colors of its own.
  final MascotMood mood;

  /// How far it is from its place: below 0 it is above it.
  final double bobTranslationY;

  /// How much it is pressed to the ground: 0 not at all, 1 as it leaves it for
  /// a jump.
  final double squash;

  /// How far the sprout leans to the right, in radians.
  final double sproutRotationAngle;

  /// How far the waving arm leans to the right, in radians.
  final double armRotationAngle;

  /// Whether its eyes are closed.
  final bool isBlinking;

  /// The colors to paint with, over the ones the character has of its own.
  final RefractionMascotStyle style;

  /// Creates a painter of the mascot.
  MascotPainter({
    required this.mood,
    required this.bobTranslationY,
    required this.sproutRotationAngle,
    required this.isBlinking,
    this.squash = 0,
    this.armRotationAngle = 0,
    this.style = const RefractionMascotStyle(),
  });

  static const _drawing = Size(340, 300);

  // The character's own colors.
  static const _line = Color(0xFF114120); // token-check: allow its own
  static const _leaf = Color(0xFF69D88A); // token-check: allow its own
  static const _shadow = Color(0x1F000000); // token-check: allow its own
  static const _eye = Colors.white; // token-check: allow its own
  static const _stemShade = Colors.black; // token-check: allow its own
  static const _moods = {
    MascotMood.happy: RefractionMascotStyle(
      shellColor: Color(0xFF37CD64), // token-check: allow its own
      shellRimColor: Color(0xFF279147), // token-check: allow its own
      bellyColor: Color(0xFFBAEEC9), // token-check: allow its own
      skinColor: Color(0xFF69D88A), // token-check: allow its own
      backLegColor: Color(0xFF2EAD54), // token-check: allow its own
      scuteColor: Color(0xFFFFC53D), // token-check: allow its own
      scuteAltColor: Color(0xFF96E4AD), // token-check: allow its own
      cheekColor: Color(0xFFFFA057), // token-check: allow its own
    ),
    MascotMood.wave: RefractionMascotStyle(
      shellColor: Color(0xFFEC6A13), // token-check: allow its own
      shellRimColor: Color(0xFFBD550F), // token-check: allow its own
      bellyColor: Color(0xFFF9D2B8), // token-check: allow its own
      skinColor: Color(0xFFF3A068), // token-check: allow its own
      backLegColor: Color(0xFFEF8239), // token-check: allow its own
      scuteColor: Color(0xFF2EB88A), // token-check: allow its own
      scuteAltColor: Color(0xFF248F6B), // token-check: allow its own
      cheekColor: Color(0xFFF67E55), // token-check: allow its own
    ),
    MascotMood.think: RefractionMascotStyle(
      shellColor: Color(0xFF5B42D7), // token-check: allow its own
      shellRimColor: Color(0xFF3A24A8), // token-check: allow its own
      bellyColor: Color(0xFFC8C0F2), // token-check: allow its own
      skinColor: Color(0xFF9989E6), // token-check: allow its own
      backLegColor: Color(0xFF745FDD), // token-check: allow its own
      scuteColor: Color(0xFFAF57DB), // token-check: allow its own
      scuteAltColor: Color(0xFF9B2DD2), // token-check: allow its own
      cheekColor: Color(0xFFED5EBE), // token-check: allow its own
    ),
  };

  static Path _polygon(List<Offset> points) => Path()..addPolygon(points, true);

  static Rect _oval(double cx, double cy, double rx, double ry) =>
      Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / _drawing.width,
      size.height / _drawing.height,
    );

    canvas.save();
    // Center the mascot inside the viewport
    canvas.translate(
      (size.width - _drawing.width * scale) / 2,
      (size.height - _drawing.height * scale) / 2,
    );
    canvas.scale(scale);

    final style = this.style.merge(_moods[mood]);
    final lineWidth = style.borderWidth ?? 3;
    final lineColor = style.borderColor ?? _line;
    final leafColor = style.leafColor ?? _leaf;
    Paint fill(Color? color) => Paint()..color = color!;
    Paint stroke(Color color, [double thickness = 1]) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth * thickness
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final line = stroke(lineColor);
    final faintLine = stroke(lineColor.withValues(alpha: lineColor.a * 0.4));
    final scuteLine = stroke(lineColor, 0.83);
    final skin = fill(style.skinColor);
    final backLeg = fill(style.backLegColor);
    final leaf = fill(leafColor);
    final scute = fill(style.scuteColor);
    final scuteAlt = fill(style.scuteAltColor);
    final eye = fill(style.eyeColor ?? _eye);
    final pupil = fill(style.pupilColor ?? _line);

    void shape(Path path, Paint inside, [Paint? outline]) {
      canvas.drawPath(path, inside);
      canvas.drawPath(path, outline ?? line);
    }

    void oval(Rect rect, Paint inside) {
      canvas.drawOval(rect, inside);
      canvas.drawOval(rect, line);
    }

    void turned(Offset around, double angle, VoidCallback draw) {
      canvas
        ..save()
        ..translate(around.dx, around.dy)
        ..rotate(angle)
        ..translate(-around.dx, -around.dy);
      draw();
      canvas.restore();
    }

    // The shadow stays on the ground; everything else bobs.
    canvas.drawOval(
      _oval(166, 280, 116, 16),
      fill(style.shadowColor ?? _shadow),
    );
    canvas.save();
    // Its feet, which stay where they are when it is pressed to the ground.
    const feet = Offset(166, 264);
    canvas
      ..translate(feet.dx, feet.dy + bobTranslationY)
      ..scale(1 + 0.02 * squash, 1 - 0.04 * squash)
      ..translate(-feet.dx, -feet.dy);

    // Back legs and tail
    oval(_oval(96, 222, 27, 32), backLeg);
    oval(_oval(214, 224, 27, 32), backLeg);
    shape(
      Path()
        ..moveTo(58, 176)
        ..cubicTo(40, 178, 28, 190, 26, 204)
        ..cubicTo(44, 206, 60, 196, 66, 182)
        ..close(),
      backLeg,
    );

    // Sprout, swaying around its foot, which the shell covers
    turned(const Offset(158, 92), sproutRotationAngle, () {
      canvas.drawPath(
        Path()
          ..moveTo(158, 92)
          ..cubicTo(158, 70, 158, 58, 158, 44),
        stroke(style.stemColor ?? Color.lerp(leafColor, _stemShade, 0.4)!, 1.5),
      );
      shape(
        Path()
          ..moveTo(158, 56)
          ..cubicTo(140, 50, 126, 58, 128, 74)
          ..cubicTo(146, 76, 158, 70, 158, 56)
          ..close(),
        leaf,
      );
      shape(
        Path()
          ..moveTo(158, 50)
          ..cubicTo(176, 42, 192, 50, 190, 66)
          ..cubicTo(172, 70, 158, 64, 158, 50)
          ..close(),
        leaf,
      );
    });

    // Edge of the shell, shell, belly
    shape(
      Path()
        ..moveTo(36, 196)
        ..cubicTo(30, 86, 92, 70, 162, 70)
        ..cubicTo(232, 70, 294, 86, 288, 196)
        ..cubicTo(288, 210, 252, 220, 162, 220)
        ..cubicTo(72, 220, 36, 210, 36, 196)
        ..close(),
      fill(style.shellRimColor),
    );
    shape(
      Path()
        ..moveTo(44, 190)
        ..cubicTo(40, 92, 96, 78, 162, 78)
        ..cubicTo(228, 78, 284, 92, 280, 190)
        ..cubicTo(280, 200, 246, 206, 162, 206)
        ..cubicTo(78, 206, 44, 200, 44, 190)
        ..close(),
      fill(style.shellColor),
    );
    shape(
      Path()
        ..moveTo(50, 192)
        ..cubicTo(92, 206, 232, 206, 274, 192)
        ..cubicTo(274, 202, 240, 210, 162, 210)
        ..cubicTo(84, 210, 50, 202, 50, 192)
        ..close(),
      fill(style.bellyColor),
    );

    // Plates: center top and bottom, left and right, the two below
    for (final (points, paint) in [
      (
        const [
          Offset(162, 86),
          Offset(190, 102),
          Offset(190, 134),
          Offset(162, 150),
          Offset(134, 134),
          Offset(134, 102),
        ],
        scute,
      ),
      (
        const [
          Offset(162, 150),
          Offset(186, 162),
          Offset(186, 184),
          Offset(162, 196),
          Offset(138, 184),
          Offset(138, 162),
        ],
        scuteAlt,
      ),
      (
        const [
          Offset(104, 108),
          Offset(126, 120),
          Offset(126, 148),
          Offset(104, 160),
          Offset(82, 148),
          Offset(82, 120),
        ],
        scuteAlt,
      ),
      (
        const [
          Offset(220, 108),
          Offset(242, 120),
          Offset(242, 148),
          Offset(220, 160),
          Offset(198, 148),
          Offset(198, 120),
        ],
        scuteAlt,
      ),
      (
        const [
          Offset(108, 162),
          Offset(126, 172),
          Offset(126, 190),
          Offset(108, 200),
          Offset(90, 190),
          Offset(90, 172),
        ],
        scute,
      ),
      (
        const [
          Offset(216, 162),
          Offset(234, 172),
          Offset(234, 190),
          Offset(216, 200),
          Offset(198, 190),
          Offset(198, 172),
        ],
        scute,
      ),
    ]) {
      shape(_polygon(points), paint, scuteLine);
    }

    // Front legs, or one leg and the waving arm
    oval(_oval(116, 232, 25, 31), skin);
    canvas.drawLine(const Offset(104, 250), const Offset(128, 250), faintLine);
    if (mood == MascotMood.wave) {
      turned(const Offset(250, 142), armRotationAngle, () {
        oval(_oval(250, 120, 15, 22), skin);
        canvas.drawPath(
          Path()
            ..moveTo(244, 104)
            ..quadraticBezierTo(250, 96, 256, 104),
          faintLine,
        );
      });
    } else {
      oval(_oval(236, 234, 25, 31), skin);
      canvas.drawLine(
        const Offset(224, 252),
        const Offset(248, 252),
        faintLine,
      );
    }

    // Neck, head and cheek
    shape(
      Path()
        ..moveTo(262, 150)
        ..cubicTo(276, 142, 296, 142, 310, 150)
        ..lineTo(312, 176)
        ..cubicTo(300, 188, 274, 188, 262, 178)
        ..close(),
      skin,
    );
    oval(_oval(296, 156, 40, 36), skin);
    canvas.drawOval(_oval(280, 174, 11, 8), fill(style.cheekColor));

    if (isBlinking) {
      canvas.drawPath(
        Path()
          ..moveTo(275, 150)
          ..cubicTo(280, 155, 292, 155, 297, 150)
          ..moveTo(304, 152)
          ..cubicTo(309, 157, 319, 157, 324, 152),
        line,
      );
    } else {
      oval(_oval(286, 150, 11, 13), eye);
      oval(_oval(314, 152, 10, 12), eye);
      // Thinking, it looks up.
      final look = mood == MascotMood.think
          ? const Offset(-1, -6)
          : Offset.zero;
      canvas.drawCircle(const Offset(289, 152) + look, 5.5, pupil);
      canvas.drawCircle(const Offset(316, 154) + look, 5.0, pupil);
      canvas.drawCircle(const Offset(291, 149) + look, 1.9, eye);
      canvas.drawCircle(const Offset(318, 151) + look, 1.7, eye);
    }

    final mouth = Path();
    if (mood == MascotMood.think) {
      mouth
        ..moveTo(280, 174)
        ..quadraticBezierTo(290, 169, 298, 175);
    } else {
      mouth
        ..moveTo(286, 172)
        ..cubicTo(294, 180, 306, 180, 314, 171);
    }
    canvas.drawPath(mouth, line);

    canvas.restore(); // restore bobbing
    canvas.restore(); // restore scaling
  }

  @override
  bool shouldRepaint(covariant MascotPainter oldDelegate) {
    return oldDelegate.mood != mood ||
        oldDelegate.bobTranslationY != bobTranslationY ||
        oldDelegate.squash != squash ||
        oldDelegate.armRotationAngle != armRotationAngle ||
        oldDelegate.sproutRotationAngle != sproutRotationAngle ||
        oldDelegate.isBlinking != isBlinking ||
        oldDelegate.style != style;
  }
}
