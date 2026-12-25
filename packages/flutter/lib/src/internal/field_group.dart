import 'package:flutter/widgets.dart';

/// What the fields of one group tell it, for it draws the one outline and
/// focus ring around them all.
class FieldGroup extends ChangeNotifier {
  final Map<Object, ({bool focused, Color? stateColor})> _fields = {};

  /// Whether one of the fields has the focus.
  bool get focused => _fields.values.any((field) => field.focused);

  /// The outline of a state such as "invalid": that of the field with the
  /// focus, or else of the first one that has such a state.
  Color? get stateColor {
    final fields = _fields.values.where((field) => field.stateColor != null);
    return (fields.where((field) => field.focused).firstOrNull ??
            fields.firstOrNull)
        ?.stateColor;
  }

  /// Takes in how [field] is now.
  void report(Object field, {required bool focused, Color? stateColor}) {
    final now = (focused: focused, stateColor: stateColor);
    if (_fields[field] == now) return;
    _fields[field] = now;
    notifyListeners();
  }

  /// Forgets [field].
  void remove(Object field) {
    if (_fields.remove(field) != null) notifyListeners();
  }
}

/// Puts the fields below it into [group].
class FieldGroupScope extends InheritedWidget {
  final FieldGroup group;

  const FieldGroupScope({super.key, required this.group, required super.child});

  static FieldGroup? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FieldGroupScope>()?.group;

  @override
  bool updateShouldNotify(FieldGroupScope oldWidget) =>
      group != oldWidget.group;
}
