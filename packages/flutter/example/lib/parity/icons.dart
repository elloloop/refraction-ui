import 'package:flutter/material.dart';

/// The same drawings as docs-site/parity/icons.tsx, in the size and colour of
/// the [IconTheme] around them.
class ParityIcon extends StatelessWidget {
  const ParityIcon(this.draw, {super.key});

  final void Function(Path path) draw;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 24),
      painter: _IconPainter(draw, theme.color ?? const Color(0xFF000000)),
    );
  }
}

class PlusIcon extends ParityIcon {
  const PlusIcon({super.key}) : super(_plus);
}

class MailIcon extends ParityIcon {
  const MailIcon({super.key}) : super(_mail);
}

void _plus(Path path) => path
  ..moveTo(5, 12)
  ..lineTo(19, 12)
  ..moveTo(12, 5)
  ..lineTo(12, 19);

void _mail(Path path) => path
  ..addRRect(RRect.fromLTRBR(2, 4, 22, 20, const Radius.circular(2)))
  ..moveTo(22, 7)
  ..lineTo(12, 13)
  ..lineTo(2, 7);

class _IconPainter extends CustomPainter {
  const _IconPainter(this.draw, this.color);

  final void Function(Path path) draw;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    draw(path);
    canvas
      ..scale(size.width / 24)
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.color != color;
}
