import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The least size of typed text in a browser on a phone or a tablet, which
/// zooms the page in on a field with smaller text.
const double _touchTextSize = 16;

/// The text in a field, with the letter spacing it names, or with none. When
/// it names none, a [TextField] sets what is typed as wide as Material's own
/// fields, and it no longer looks like the text around it. In a browser on a
/// phone or a tablet it is at least 16 in size, on lines as high as before.
TextStyle fieldText(TextStyle text, {bool web = kIsWeb}) =>
    _forTouch(text.copyWith(letterSpacing: text.letterSpacing ?? 0), web: web);

TextStyle _forTouch(TextStyle text, {required bool web}) {
  final size = text.fontSize;
  final touch =
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  if (!web || !touch || size == null || size >= _touchTextSize) return text;
  final height = text.height;
  return text.copyWith(
    fontSize: _touchTextSize,
    height: height == null ? null : height * size / _touchTextSize,
  );
}

/// The decoration of a [TextField] without a look of its own, whose placeholder
/// is only seen. A browser does not count it in the name of the field, so who
/// uses this gives it to a screen reader as the hint of the field while the
/// field is empty. [maxLines] is that of the placeholder: none lets it wrap.
InputDecoration fieldPlaceholder(
  String? placeholder,
  TextStyle style, {
  int? maxLines = 1,
}) => const InputDecoration.collapsed(hintText: null).copyWith(
  // Or it says it is 48 high to who asks before the layout.
  isDense: true,
  hint: placeholder == null
      ? null
      : ExcludeSemantics(
          child: Text(
            placeholder,
            style: _forTouch(style, web: kIsWeb),
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
          ),
        ),
);
