import 'package:flutter/widgets.dart';

/// What a field in a group is like now.
typedef _Field = ({bool focused, bool readOnly, Color? stateColor, bool valid});

/// What the fields of one group tell it, for it draws the one fill, outline and
/// focus ring around them all.
class FieldGroup extends ChangeNotifier {
  final Map<Object, _Field> _fields = {};

  /// Whether one of the fields has the focus.
  bool get focused => _fields.values.any((field) => field.focused);

  /// Whether the text of one of the fields can only be read.
  bool get readOnly => _fields.values.any((field) => field.readOnly);

  /// The field whose state the outline shows: the one that is wrong, or else
  /// the first one that has a state.
  _Field? get _shown {
    final fields = _fields.values.where((field) => field.stateColor != null);
    return fields.where((field) => !field.valid).firstOrNull ??
        fields.firstOrNull;
  }

  /// The outline of a state such as "invalid", if a field has one.
  Color? get stateColor => _shown?.stateColor;

  /// Whether the state of [stateColor] is that a value is right.
  bool get valid => _shown?.valid ?? false;

  /// Takes in how [field] is now.
  void report(
    Object field, {
    required bool focused,
    bool readOnly = false,
    Color? stateColor,
    bool valid = false,
  }) {
    final now = (
      focused: focused,
      readOnly: readOnly,
      stateColor: stateColor,
      valid: valid,
    );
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

  /// Whether the group fills the whole of its row while a field can only be
  /// read. Otherwise the field fills its own place.
  final bool fillsRow;

  /// Whether words before the field read on into it, so that it keeps no room
  /// on that side.
  final bool joinedStart;

  /// Whether the field reads on into words after it.
  final bool joinedEnd;

  const FieldGroupScope({
    super.key,
    required this.group,
    this.fillsRow = false,
    this.joinedStart = false,
    this.joinedEnd = false,
    required super.child,
  });

  static FieldGroupScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FieldGroupScope>();

  /// The [room] around the text of a field here.
  EdgeInsetsGeometry? roomIn(EdgeInsetsGeometry? room, TextDirection? text) {
    if (room == null || !joinedStart && !joinedEnd) return room;
    final sides = room.resolve(text);
    final rtl = text == TextDirection.rtl;
    return sides.copyWith(
      left: (rtl ? joinedEnd : joinedStart) ? 0 : null,
      right: (rtl ? joinedStart : joinedEnd) ? 0 : null,
    );
  }

  @override
  bool updateShouldNotify(FieldGroupScope oldWidget) =>
      group != oldWidget.group ||
      fillsRow != oldWidget.fillsRow ||
      joinedStart != oldWidget.joinedStart ||
      joinedEnd != oldWidget.joinedEnd;
}
