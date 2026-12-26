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

  /// Called when the text, the caret or what is marked changed.
  @protected
  @mustCallSuper
  void textChanged() => _changed();

  void _takeFocusNode() =>
      focusNode = (givenFocusNode(widget) ?? FocusNode())
        ..addListener(_changed);

  void _takeController() =>
      controller = (givenController(widget) ?? TextEditingController())
        ..addListener(textChanged);

  void _releaseFocusNode({required FocusNode? given}) {
    focusNode.removeListener(_changed);
    // Only its own.
    if (given == null) focusNode.dispose();
  }

  void _releaseController({required TextEditingController? given}) {
    controller.removeListener(textChanged);
    if (given == null) controller.dispose();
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
      _releaseFocusNode(given: oldFocusNode);
      _takeFocusNode();
    }
    final oldController = givenController(oldWidget);
    if (givenController(widget) != oldController) {
      _releaseController(given: oldController);
      _takeController();
    }
  }

  @override
  void dispose() {
    _releaseFocusNode(given: givenFocusNode(widget));
    _releaseController(given: givenController(widget));
    super.dispose();
  }
}
