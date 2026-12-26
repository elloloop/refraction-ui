// The widget is kept for apps that have it.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../dev_tools/preview_canvas.dart';

class ChatInputPage extends StatefulWidget {
  const ChatInputPage({super.key});

  @override
  State<ChatInputPage> createState() => _ChatInputPageState();
}

class _ChatInputPageState extends State<ChatInputPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = RefractionTheme.of(context).colors;
    return PreviewCanvas(
      title: "Chat Input",
      description: "A field that grows with its text. New code uses the Composer, which does the same and more.",
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: RefractionRichChatInput(
            controller: _controller,
            placeholder: "Send a message...",
            prefixIcon: IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.add_circle_outline,
                color: colors.mutedForeground,
                size: 24,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              splashRadius: 20,
            ),
            suffixIcon: IconButton(
              onPressed: () {
                if (_controller.text.isNotEmpty) {
                  // Simulate submit
                  _controller.clear();
                }
              },
              icon: Icon(Icons.arrow_upward, color: colors.primary, size: 24),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              splashRadius: 20,
            ),
            onSubmitted: (value) {
              // Handle submit
              RefractionToast.show(
                context: context,
                title: "Message Sent",
                description: value,
              );
            },
          ),
        ),
      ),
    );
  }
}
