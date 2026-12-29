// The component is deprecated on this side; it is what is compared here.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _send = Icon(Icons.send);

class _Filled extends StatefulWidget {
  const _Filled(this.value);

  final String value;

  @override
  State<_Filled> createState() => _FilledState();
}

class _FilledState extends State<_Filled> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RefractionRichChatInput(controller: _controller, suffixIcon: _send);
}

final Map<String, WidgetBuilder> examples = {
  'states': (context) => const Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      RefractionRichChatInput(suffixIcon: _send),
      _Filled('The draft is ready.'),
      RefractionRichChatInput(disabled: true, suffixIcon: _send),
    ],
  ),
  'long': (context) => const _Filled('One\nTwo\nThree\nFour\nFive\nSix\nSeven'),
  'rtl': (context) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionRichChatInput(
      placeholder: 'اكتب رسالة',
      suffixIcon: _send,
    ),
  ),
};
