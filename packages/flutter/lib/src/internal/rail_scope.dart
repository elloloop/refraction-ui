import 'package:flutter/widgets.dart';

/// Tells what is in the sidebar of a shell that there is room for icons only.
///
/// The shell knows when its sidebar is a rail and when it is a drawer with room
/// for the names again, so that an app does not have to.
class RailScope extends InheritedWidget {
  const RailScope({super.key, required this.collapsed, required super.child});

  final bool collapsed;

  /// Whether [context] is in a rail for icons only.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RailScope>()?.collapsed ??
      false;

  @override
  bool updateShouldNotify(RailScope oldWidget) =>
      collapsed != oldWidget.collapsed;
}
