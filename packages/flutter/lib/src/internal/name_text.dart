import 'package:flutter/widgets.dart';

final _letter = RegExp(r'\p{L}', unicode: true);
final _rightToLeft = RegExp(r'[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]');

/// A name on one line, which ends in an ellipsis when it is too long.
///
/// It reads the way its first letter does, and stands at the start of the
/// text around it. So the dot of `.env` stays in front in an app that reads
/// from right to left.
class NameText extends StatelessWidget {
  /// The name.
  final String name;

  /// How it is written.
  final TextStyle style;

  /// Creates a name.
  const NameText(this.name, {super.key, required this.style});

  @override
  Widget build(BuildContext context) {
    final around = Directionality.of(context);
    final letter = _letter.stringMatch(name);
    return Text(
      name,
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textDirection: letter == null
          ? around
          : _rightToLeft.hasMatch(letter)
          ? TextDirection.rtl
          : TextDirection.ltr,
      textAlign: around == TextDirection.rtl ? TextAlign.right : TextAlign.left,
    );
  }
}
