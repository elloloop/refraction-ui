import 'package:flutter/widgets.dart';

/// What the field around a control knows about it, so that the control can look
/// and sound like it.
class FieldStatus extends InheritedWidget {
  /// Whether the field shows an error.
  final bool invalid;

  /// Whether the control must have a value.
  final bool required;

  const FieldStatus({
    super.key,
    required this.invalid,
    required this.required,
    required super.child,
  });

  /// Whether the field around [context] shows an error.
  static bool invalidOf(BuildContext context) => _of(context)?.invalid ?? false;

  /// Whether the field around [context] must have a value.
  static bool requiredOf(BuildContext context) =>
      _of(context)?.required ?? false;

  static FieldStatus? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FieldStatus>();

  @override
  bool updateShouldNotify(FieldStatus old) =>
      old.invalid != invalid || old.required != required;
}

/// Around a field whose error a [Form] says to a screen reader already, so that
/// it is not said twice.
class FieldErrorIsSaid extends InheritedWidget {
  /// The error that is said, if any.
  final String? error;

  const FieldErrorIsSaid({
    super.key,
    required this.error,
    required super.child,
  });

  /// The error around [context] that is said already.
  static String? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FieldErrorIsSaid>()?.error;

  @override
  bool updateShouldNotify(FieldErrorIsSaid old) => false;
}
