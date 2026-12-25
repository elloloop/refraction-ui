import 'package:flutter/widgets.dart';
import '../components/social_auth_button.dart';

/// One provider's mark: shapes in the units of [box]. A shape without a fill
/// has the colour of the text beside it.
typedef _Mark = ({Rect box, List<({Color? fill, String data})> paths});

/// The same marks as the web's `PROVIDER_MARKS`, as absolute path commands.
/// The colours of Google and Microsoft are part of their marks and stay the
/// same in every theme.
const Map<RefractionSocialProvider, _Mark> _marks = {
  // The G fills its 24 units; a unit of room on each side makes it as large to
  // the eye as the other three.
  RefractionSocialProvider.google: (
    box: Rect.fromLTWH(-1, -1, 26, 26),
    paths: [
      (
        // token-check: allow Google's own colour
        fill: Color(0xFF4285F4),
        data:
            'M 22.56 12.25 C 22.56 11.47 22.49 10.72 22.36 10 L 12 10 '
            'L 12 14.26 L 17.92 14.26 '
            'C 17.66 15.63 16.88 16.79 15.71 17.57 L 15.71 20.34 '
            'L 19.28 20.34 C 21.36 18.42 22.56 15.6 22.56 12.25 Z',
      ),
      (
        // token-check: allow Google's own colour
        fill: Color(0xFF34A853),
        data:
            'M 12 23 C 14.97 23 17.46 22.02 19.28 20.34 L 15.71 17.57 '
            'C 14.73 18.23 13.48 18.63 12 18.63 '
            'C 9.14 18.63 6.71 16.7 5.84 14.1 L 2.18 14.1 L 2.18 16.94 '
            'C 3.99 20.53 7.7 23 12 23 Z',
      ),
      (
        // token-check: allow Google's own colour
        fill: Color(0xFFFBBC05),
        data:
            'M 5.84 14.09 C 5.62 13.43 5.49 12.73 5.49 12 '
            'C 5.49 11.27 5.62 10.57 5.84 9.91 L 5.84 7.07 L 2.18 7.07 '
            'C 1.43 8.55 1 10.22 1 12 C 1 13.78 1.43 15.45 2.18 16.93 '
            'L 5.03 14.71 L 5.84 14.09 Z',
      ),
      (
        // token-check: allow Google's own colour
        fill: Color(0xFFEA4335),
        data:
            'M 12 5.38 C 13.62 5.38 15.06 5.94 16.21 7.02 L 19.36 3.87 '
            'C 17.45 2.09 14.97 1 12 1 C 7.7 1 3.99 3.47 2.18 7.07 '
            'L 5.84 9.91 C 6.71 7.31 9.14 5.38 12 5.38 Z',
      ),
    ],
  ),
  RefractionSocialProvider.github: (
    box: Rect.fromLTWH(0, 0, 24, 24),
    paths: [
      (
        fill: null,
        data:
            'M 12 2 C 7.092 1.996 2.907 5.555 2.122 10.4 '
            'C 1.336 15.244 4.182 19.943 8.84 21.49 '
            'C 9.34 21.58 9.52 21.27 9.52 21.01 L 9.51 19.31 '
            'C 6.73 19.91 6.14 17.97 6.14 17.97 '
            'C 5.69 16.81 5.03 16.51 5.03 16.51 '
            'C 4.12 15.89 5.1 15.9 5.1 15.9 '
            'C 6.1 15.97 6.63 16.93 6.63 16.93 '
            'C 7.53 18.46 8.99 18.02 9.57 17.76 '
            'C 9.66 17.11 9.92 16.67 10.2 16.42 '
            'C 7.98 16.17 5.65 15.31 5.65 11.48 '
            'C 5.65 10.39 6.04 9.5 6.68 8.8 '
            'C 6.58 8.55 6.23 7.53 6.78 6.15 '
            'C 6.78 6.15 7.62 5.88 9.53 7.17 '
            'C 11.167 6.728 12.893 6.728 14.53 7.17 '
            'C 16.44 5.88 17.28 6.15 17.28 6.15 '
            'C 17.83 7.53 17.48 8.55 17.38 8.8 '
            'C 18.02 9.5 18.41 10.39 18.41 11.48 '
            'C 18.41 15.32 16.07 16.17 13.84 16.42 '
            'C 14.2 16.73 14.52 17.34 14.52 18.27 L 14.51 21.01 '
            'C 14.51 21.28 14.69 21.59 15.2 21.49 '
            'C 19.865 19.94 22.712 15.23 21.915 10.38 '
            'C 21.119 5.529 16.915 1.977 12 2 Z',
      ),
    ],
  ),
  RefractionSocialProvider.microsoft: (
    box: Rect.fromLTWH(0, 0, 24, 24),
    paths: [
      (
        // token-check: allow Microsoft's own colour
        fill: Color(0xFFF25022),
        data: 'M 3 3 L 11.5 3 L 11.5 11.5 L 3 11.5 Z',
      ),
      (
        // token-check: allow Microsoft's own colour
        fill: Color(0xFF7FBA00),
        data: 'M 12.5 3 L 21 3 L 21 11.5 L 12.5 11.5 Z',
      ),
      (
        // token-check: allow Microsoft's own colour
        fill: Color(0xFF00A4EF),
        data: 'M 3 12.5 L 11.5 12.5 L 11.5 21 L 3 21 Z',
      ),
      (
        // token-check: allow Microsoft's own colour
        fill: Color(0xFFFFB900),
        data: 'M 12.5 12.5 L 21 12.5 L 21 21 L 12.5 21 Z',
      ),
    ],
  ),
  RefractionSocialProvider.apple: (
    box: Rect.fromLTWH(0, 0, 24, 24),
    paths: [
      (
        fill: null,
        data:
            'M 16.37 12.78 C 16.34 10.16 18.51 8.9 18.61 8.84 '
            'C 17.39 7.05 15.49 6.81 14.82 6.78 '
            'C 13.21 6.62 11.67 7.73 10.85 7.73 '
            'C 10.03 7.73 8.77 6.8 7.43 6.83 '
            'C 5.67 6.86 4.04 7.85 3.14 9.43 '
            'C 1.31 12.61 2.67 17.31 4.45 19.89 '
            'C 5.32 21.15 6.36 22.56 7.72 22.51 '
            'C 9.03 22.46 9.53 21.66 11.12 21.66 '
            'C 12.7 21.66 13.15 22.51 14.54 22.48 '
            'C 15.95 22.46 16.85 21.2 17.71 19.93 '
            'C 18.7 18.47 19.11 17.05 19.13 16.98 '
            'C 19.1 16.97 16.4 15.93 16.37 12.83 M 13.9 5.1 '
            'C 14.62 4.22 15.11 3.01 14.98 1.8 '
            'C 13.94 1.84 12.68 2.49 11.94 3.36 '
            'C 11.28 4.13 10.7 5.37 10.85 6.55 '
            'C 12.01 6.64 13.19 5.96 13.9 5.1',
      ),
    ],
  ),
};

/// The mark of a sign-in provider, as large and as strong as the icons of the
/// [IconTheme] around it. It is decoration: the label beside it has the name.
class ProviderMark extends StatelessWidget {
  final RefractionSocialProvider provider;

  const ProviderMark({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final icons = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(icons.size!),
      painter: _MarkPainter(_marks[provider]!, icons.color!),
    );
  }
}

class _MarkPainter extends CustomPainter {
  final _Mark mark;
  final Color ink;

  const _MarkPainter(this.mark, this.ink);

  static final _paths = <String, Path>{};

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / mark.box.width, size.height / mark.box.height)
      ..translate(-mark.box.left, -mark.box.top);
    for (final (:fill, :data) in mark.paths) {
      canvas.drawPath(
        _paths.putIfAbsent(data, () => _parse(data)),
        // Dimmed with the text of a disabled button.
        Paint()..color = fill?.withValues(alpha: ink.a) ?? ink,
      );
    }
  }

  /// Reads the commands M, L, C and Z, with a space between any two parts.
  static Path _parse(String data) {
    final path = Path();
    final parts = data.split(' ').iterator;
    double next() => double.parse((parts..moveNext()).current);
    while (parts.moveNext()) {
      switch (parts.current) {
        case 'M':
          path.moveTo(next(), next());
        case 'L':
          path.lineTo(next(), next());
        case 'C':
          path.cubicTo(next(), next(), next(), next(), next(), next());
        case 'Z':
          path.close();
      }
    }
    return path;
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) =>
      oldDelegate.mark != mark || oldDelegate.ink != ink;
}
