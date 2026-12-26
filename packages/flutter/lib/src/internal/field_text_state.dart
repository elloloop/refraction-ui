import 'package:flutter/widgets.dart';

/// The focus and the text of a field: those the caller gave, or its own, which
/// it also disposes of. The field builds again when either one changes.
mixin FieldTextState<T extends StatefulWidget> on State<T> {
  /// The focus node that [widget] was given, if any.
  FocusNode? givenFocusNode(T widget);

  /// The controller that [widget] was given, if any.
  TextEditingController? givenController(T widget);

  late FocusNode focusNode;
  late TextEditingController controller;

  void _changed() => setState(() {});

  void _takeFocusNode() =>
      focusNode = (givenFocusNode(widget) ?? FocusNode())
        ..addListener(_changed);

  void _takeController() =>
      controller = (givenController(widget) ?? TextEditingController())
        ..addListener(_changed);

  /// Lets go of [used], which is the field's own when none was [given].
  void _release(ChangeNotifier used, {required ChangeNotifier? given}) {
    used.removeListener(_changed);
    if (given == null) used.dispose();
  }

  @override
  void initState() {
    super.initState();
    _takeFocusNode();
    _takeController();
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldFocusNode = givenFocusNode(oldWidget);
    if (givenFocusNode(widget) != oldFocusNode) {
      _release(focusNode, given: oldFocusNode);
      _takeFocusNode();
    }
    final oldController = givenController(oldWidget);
    if (givenController(widget) != oldController) {
      _release(controller, given: oldController);
      _takeController();
    }
  }

  @override
  void dispose() {
    _release(focusNode, given: givenFocusNode(widget));
    _release(controller, given: givenController(widget));
    super.dispose();
  }
}
