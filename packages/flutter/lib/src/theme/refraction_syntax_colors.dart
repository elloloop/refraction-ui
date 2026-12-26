import 'package:flutter/material.dart';

/// The colours of code, in every widget that shows some.
///
/// What a field leaves out comes from the theme.
///
/// ```dart
/// RefractionCodeBlockStyle(
///   syntaxColors: RefractionSyntaxColors(keyword: Colors.purple),
/// )
/// ```
@immutable
class RefractionSyntaxColors {
  /// Comments. The theme's muted text by default.
  final Color? comment;

  /// Keywords and tags. The theme's primary text by default.
  final Color? keyword;

  /// Strings. The theme's text of a success by default.
  final Color? string;

  /// Numbers and constants. The theme's text of what is pending by default.
  final Color? number;

  /// Types and attributes. The theme's text of an information by default.
  final Color? type;

  /// Functions. The theme's text of an information by default.
  final Color? function;

  /// Brackets and operators. The theme's muted text by default.
  final Color? punctuation;

  /// Creates the colours. Everything is optional.
  const RefractionSyntaxColors({
    this.comment,
    this.keyword,
    this.string,
    this.number,
    this.type,
    this.function,
    this.punctuation,
  });

  /// These colours, and those of [other] for what they leave out.
  RefractionSyntaxColors merge(RefractionSyntaxColors? other) {
    if (other == null) return this;
    return RefractionSyntaxColors(
      comment: comment ?? other.comment,
      keyword: keyword ?? other.keyword,
      string: string ?? other.string,
      number: number ?? other.number,
      type: type ?? other.type,
      function: function ?? other.function,
      punctuation: punctuation ?? other.punctuation,
    );
  }
}
