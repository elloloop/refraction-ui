import 'package:flutter/widgets.dart';

/// Runs [open] once it is on the screen: a dialog or a sheet for
/// `expectReadableInEveryTheme`.
class Opened extends StatefulWidget {
  const Opened(this.open, {super.key});

  final void Function(BuildContext context) open;

  @override
  State<Opened> createState() => _OpenedState();
}

class _OpenedState extends State<Opened> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.open(context));
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
