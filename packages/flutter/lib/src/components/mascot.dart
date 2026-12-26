import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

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

/// How [RefractionMascot] is painted. What is left out keeps the colors the
/// character has of its own, which are the same in every theme.
class RefractionMascotStyle
    extends RefractionComponentStyle<RefractionMascotStyle> {
  /// Outlines, mouth and closed eyes.
  final Color? lineColor;

  /// Width of the outlines, in a drawing 360 wide.
  final double? lineWidth;

  final Color? shellColor;

  /// The edge around the shell.
  final Color? shellRimColor;

  final Color? bellyColor;

  /// Head, front legs and tail.
  final Color? skinColor;

  /// The two legs behind.
  final Color? backLegColor;

  /// The leaves of the sprout. Defaults to [skinColor].
  final Color? leafColor;

  /// The stem of the sprout. Defaults to [shellRimColor].
  final Color? stemColor;

  /// The plates of the shell.
  final Color? scuteColor;

  /// The plates between them.
  final Color? scuteAltColor;

  /// The white of the eyes, and the glint in them.
  final Color? eyeColor;

  /// Defaults to [lineColor].
  final Color? pupilColor;

  final Color? cheekColor;

  /// The shadow on the ground.
  final Color? shadowColor;

  /// One bob, up or down.
  final Duration? bobDuration;

  /// One sway of the sprout, to one side.
  final Duration? swayDuration;

  const RefractionMascotStyle({
    this.lineColor,
    this.lineWidth,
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
    this.bobDuration,
    this.swayDuration,
  });

  @override
  RefractionMascotStyle merge(RefractionMascotStyle? other) {
    if (other == null) return this;
    return RefractionMascotStyle(
      lineColor: lineColor ?? other.lineColor,
      lineWidth: lineWidth ?? other.lineWidth,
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
      bobDuration: bobDuration ?? other.bobDuration,
      swayDuration: swayDuration ?? other.swayDuration,
    );
  }
}

/// A small drawn character for empty states, greetings and celebrations.
///
/// Supports three moods ([MascotMood.happy], [MascotMood.wave], and [MascotMood.think])
/// and toggleable animations (breathing bobbing, blinking timers, sprout swaying).
/// None of them runs for a person who asked for less motion.
///
/// Example usage:
/// ```dart
/// RefractionMascot(
///   size: 200,
///   mood: MascotMood.happy,
///   animate: true,
/// )
/// ```
class RefractionMascot extends StatefulWidget {
  /// The mood of the mascot. Defaults to [MascotMood.happy].
  final MascotMood mood;

  /// The size (both width and height constraints) of the widget.
  /// If specified, the mascot is drawn inside a box of this size,
  /// preserving its aspect ratio (360x300).
  final double size;

  /// Whether it bobs, blinks and sways, where [animateBobbing],
  /// [animateBlinking] and [animateSprout] do not say otherwise.
  final bool animate;

  /// Whether the breathing bobbing animation is enabled.
  /// Defaults to null, falling back to [animate].
  final bool? animateBobbing;

  /// Whether the blinking timer animation is enabled.
  /// Defaults to null, falling back to [animate].
  final bool? animateBlinking;

  /// Whether the sprout swaying animation is enabled.
  /// Defaults to null, falling back to [animate].
  final bool? animateSprout;

  /// What a screen reader says. Defaults to the mood, in English.
  final String? semanticLabel;

  /// Colors and motion of this one mascot.
  final RefractionMascotStyle? style;

  const RefractionMascot({
    super.key,
    this.size = 200.0,
    this.mood = MascotMood.happy,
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
  late final AnimationController _bobbingController = AnimationController(
    vsync: this,
  );
  late final Animation<double> _bobbingAnimation = _bobbingController
      .drive(CurveTween(curve: Curves.easeInOut))
      .drive(Tween(begin: 0.0, end: -7.0));

  late final AnimationController _swayController = AnimationController(
    vsync: this,
  );
  late final Animation<double> _swayAnimation = _swayController
      .drive(CurveTween(curve: Curves.easeInOut))
      .drive(Tween(begin: -5.0 * math.pi / 180.0, end: 5.0 * math.pi / 180.0));

  Timer? _blinkTimer;
  Timer? _openTimer;
  bool _isBlinking = false;
  RefractionMascotStyle _style = const RefractionMascotStyle();

  bool get _still => MediaQuery.disableAnimationsOf(context);
  bool get _shouldBob => !_still && (widget.animateBobbing ?? widget.animate);
  bool get _shouldSway => !_still && (widget.animateSprout ?? widget.animate);
  bool get _shouldBlink =>
      !_still && (widget.animateBlinking ?? widget.animate);

  /// Starts what should run and is not running, and stops what should not.
  void _syncAnimations() {
    _style =
        RefractionComponentStyle.resolve(context, widget.style) ??
        const RefractionMascotStyle();
    _run(
      _bobbingController,
      _shouldBob,
      _style.bobDuration ?? const Duration(milliseconds: 4600),
    );
    _run(
      _swayController,
      _shouldSway,
      _style.swayDuration ?? const Duration(milliseconds: 5200),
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

  void _run(AnimationController controller, bool on, Duration duration) {
    if (!on) {
      controller.stop();
    } else if (!controller.isAnimating || controller.duration != duration) {
      controller.duration = duration;
      controller.repeat(reverse: true);
    }
  }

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
    _bobbingController.dispose();
    _swayController.dispose();
    _blinkTimer?.cancel();
    _openTimer?.cancel();
    super.dispose();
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
    return Semantics(
      image: true,
      label:
          widget.semanticLabel ??
          switch (widget.mood) {
            MascotMood.happy => 'Mascot, happy',
            MascotMood.wave => 'Mascot, waving',
            MascotMood.think => 'Mascot, thinking',
          },
      child: SizedBox.square(
        dimension: widget.size,
        // It moves all the time, and what is around it does not.
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_bobbingAnimation, _swayAnimation]),
            builder: (context, child) => CustomPaint(
              painter: MascotPainter(
                mood: widget.mood,
                bobTranslationY: _shouldBob ? _bobbingAnimation.value : 0.0,
                sproutRotationAngle: _shouldSway ? _swayAnimation.value : 0.0,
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
  final MascotMood mood;
  final double bobTranslationY;
  final double sproutRotationAngle;
  final bool isBlinking;

  /// The colors to paint with, over the ones the character has of its own.
  final RefractionMascotStyle style;

  MascotPainter({
    required this.mood,
    required this.bobTranslationY,
    required this.sproutRotationAngle,
    required this.isBlinking,
    this.style = const RefractionMascotStyle(),
  });

  // The character's own colors.
  static const _line = Color(0xFF17532B); // token-check: allow its own
  static const _scuteLine = Color(0xFF1F6E3A); // token-check: allow its own
  static const _pupil = Color(0xFF113D20); // token-check: allow its own
  static const _shadow = Color(0x14000000); // token-check: allow its own
  static const _skin = Color(0xFF69E292); // token-check: allow its own
  static const _backLeg = Color(0xFF2EA356); // token-check: allow its own
  static const _shell = Color(0xFF37C769); // token-check: allow its own
  static const _shellRim = Color(0xFF268948); // token-check: allow its own
  static const _belly = Color(0xFFBBF3CE); // token-check: allow its own
  static const _scute = Color(0xFFFFAF3D); // token-check: allow its own
  static const _scuteAlt = Color(0xFF99ECB4); // token-check: allow its own
  static const _cheek = Color(0x73FF9557); // token-check: allow its own
  static const _eye = Colors.white; // token-check: allow its own

  static Path _polygon(List<Offset> points) => Path()..addPolygon(points, true);

  static Rect _oval(double cx, double cy, double rx, double ry) =>
      Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2);

  @override
  void paint(Canvas canvas, Size size) {
    // Base coordinate space is 360 wide by 300 high
    final double scale = math.min(size.width / 360.0, size.height / 300.0);

    canvas.save();
    // Center the mascot inside the viewport
    canvas.translate(
      (size.width - 360.0 * scale) / 2.0,
      (size.height - 300.0 * scale) / 2.0,
    );
    canvas.scale(scale);

    final lineWidth = style.lineWidth ?? 3.5;
    Paint fill(Color color) => Paint()..color = color;
    Paint stroke(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final line = stroke(style.lineColor ?? _line);
    final scuteLine = stroke(style.lineColor ?? _scuteLine);
    final skin = fill(style.skinColor ?? _skin);
    final backLeg = fill(style.backLegColor ?? _backLeg);
    final leaf = fill(style.leafColor ?? style.skinColor ?? _skin);
    final scute = fill(style.scuteColor ?? _scute);
    final scuteAlt = fill(style.scuteAltColor ?? _scuteAlt);
    final eye = fill(style.eyeColor ?? _eye);
    final pupil = fill(style.pupilColor ?? style.lineColor ?? _pupil);

    void shape(Path path, Paint inside, [Paint? outline]) {
      canvas.drawPath(path, inside);
      canvas.drawPath(path, outline ?? line);
    }

    void oval(Rect rect, Paint inside) {
      canvas.drawOval(rect, inside);
      canvas.drawOval(rect, line);
    }

    // The shadow stays on the ground; everything else bobs.
    canvas.drawOval(
      _oval(166, 280, 116, 16),
      fill(style.shadowColor ?? _shadow),
    );
    canvas.save();
    canvas.translate(0, bobTranslationY);

    // Back legs and tail
    oval(_oval(96, 222, 27, 32), backLeg);
    oval(_oval(214, 224, 27, 32), backLeg);
    shape(
      Path()
        ..moveTo(58, 176)
        ..cubicTo(40, 178, 28, 190, 26, 204)
        ..cubicTo(44, 206, 60, 196, 66, 182)
        ..close(),
      skin,
    );

    // Sprout, swaying around its foot, which the shell covers
    canvas.save();
    canvas.translate(158, 92);
    canvas.rotate(sproutRotationAngle);
    canvas.translate(-158, -92);
    canvas.drawPath(
      Path()
        ..moveTo(158, 92)
        ..cubicTo(158, 70, 158, 58, 158, 44),
      stroke(style.stemColor ?? style.shellRimColor ?? _shellRim),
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
    canvas.restore();

    // Edge of the shell, shell, belly
    shape(
      Path()
        ..moveTo(36, 196)
        ..cubicTo(30, 86, 92, 70, 162, 70)
        ..cubicTo(232, 70, 294, 86, 288, 196)
        ..cubicTo(288, 210, 252, 220, 162, 220)
        ..cubicTo(72, 220, 36, 210, 36, 196)
        ..close(),
      fill(style.shellRimColor ?? _shellRim),
    );
    shape(
      Path()
        ..moveTo(44, 190)
        ..cubicTo(40, 92, 96, 78, 162, 78)
        ..cubicTo(228, 78, 284, 92, 280, 190)
        ..cubicTo(280, 200, 246, 206, 162, 206)
        ..cubicTo(78, 206, 44, 200, 44, 190)
        ..close(),
      fill(style.shellColor ?? _shell),
    );
    shape(
      Path()
        ..moveTo(50, 192)
        ..cubicTo(92, 206, 232, 206, 274, 192)
        ..cubicTo(274, 202, 240, 210, 162, 210)
        ..cubicTo(84, 210, 50, 202, 50, 192)
        ..close(),
      fill(style.bellyColor ?? _belly),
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
    canvas.drawLine(const Offset(104, 250), const Offset(128, 250), line);
    if (mood == MascotMood.wave) {
      oval(_oval(250, 120, 15, 22), skin);
      canvas.drawPath(
        Path()
          ..moveTo(244, 104)
          ..quadraticBezierTo(250, 96, 256, 104),
        line,
      );
    } else {
      oval(_oval(236, 234, 25, 31), skin);
      canvas.drawLine(const Offset(224, 252), const Offset(248, 252), line);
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
    canvas.drawOval(_oval(280, 174, 11, 8), fill(style.cheekColor ?? _cheek));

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
        oldDelegate.sproutRotationAngle != sproutRotationAngle ||
        oldDelegate.isBlinking != isBlinking ||
        oldDelegate.style != style;
  }
}
