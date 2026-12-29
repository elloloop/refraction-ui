import 'dart:ui' show TextDirection;

/// A tile's name. A shared screen is told apart from the same person's camera.
String videoTileName(
  String name, {
  required bool screenShare,
  required String screenShareLabel,
}) => screenShare ? '$name ($screenShareLabel)' : name;

final _rightToLeft = RegExp('[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFC]');
final _letter = RegExp(r'\p{L}', unicode: true);

/// The way [name] is written, from its first letter.
TextDirection videoTileNameDirection(String name) {
  final first = _letter.firstMatch(name)?.group(0);
  return first != null && _rightToLeft.hasMatch(first)
      ? TextDirection.rtl
      : TextDirection.ltr;
}
