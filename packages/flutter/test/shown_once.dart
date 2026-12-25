import 'package:flutter/widgets.dart';

/// Calls [show] when it first appears, for what is shown by a call.
class ShownOnce extends StatefulWidget {
  const ShownOnce({super.key, required this.show});

  final void Function(BuildContext context) show;

  @override
  State<ShownOnce> createState() => _ShownOnceState();
}

class _ShownOnceState extends State<ShownOnce> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.show(context));
  }

  @override
  Widget build(BuildContext context) => const SizedBox(height: 100);
}
