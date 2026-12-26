import 'package:flutter/widgets.dart';

/// Two characters that are initials already, such as "JD".
final _readyInitials = RegExp(r'^[^\p{Ll}\p{Lo}\p{M}\s]{2}$', unicode: true);

/// The initials of a [name]: the first letters of its first and its last word,
/// uppercased. Two capitals are initials already and stay as they are.
///
/// The same rule as `getInitials` of the web's avatar.
String initialsOf(String name) {
  final text = name.trim();
  if (text.isEmpty || _readyInitials.hasMatch(text)) return text;
  final words = text.split(RegExp(r'\s+'));
  return [
    words.first.characters.first,
    if (words.length > 1) words.last.characters.first,
  ].join().toUpperCase();
}
