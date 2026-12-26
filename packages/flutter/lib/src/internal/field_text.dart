import 'package:flutter/material.dart';

/// The text in a field, with the letter spacing it names, or with none. When
/// it names none, a [TextField] sets what is typed as wide as Material's own
/// fields, and it no longer looks like the text around it.
TextStyle fieldText(TextStyle text) =>
    text.copyWith(letterSpacing: text.letterSpacing ?? 0);
