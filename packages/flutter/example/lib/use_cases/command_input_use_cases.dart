import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import '../pages/command_input_page.dart';

@widgetbook.UseCase(name: 'Mentions and commands', type: RefractionCommandInput)
Widget suggestingCommandInput(BuildContext context) => const SizedBox(
  width: 440,
  child: SuggestingInput(placeholder: 'Write a comment, with @ and /'),
);

@widgetbook.UseCase(name: 'States', type: RefractionCommandInput)
Widget commandInputStates(BuildContext context) => const _States();

class _States extends StatefulWidget {
  const _States();

  @override
  State<_States> createState() => _StatesState();
}

class _StatesState extends State<_States> {
  final _long = TextEditingController(
    text:
        'The plan is ready for review. Please read the second part first, it '
        'changed the most.\n\nWe can talk about the rest tomorrow.',
  );
  final _wrong = TextEditingController(text: 'Assign to @nobody');
  final _closed = TextEditingController(text: 'Comments are closed.');

  @override
  void dispose() {
    _long.dispose();
    _wrong.dispose();
    _closed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 440,
    child: Column(
      spacing: 16,
      children: [
        const RefractionCommandInput(placeholder: 'Write a comment'),
        RefractionCommandInput(controller: _long),
        RefractionCommandInput(controller: _wrong, invalid: true),
        RefractionCommandInput(controller: _closed, disabled: true),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Branded', type: RefractionCommandInput)
Widget brandedCommandInput(BuildContext context) {
  final colors = RefractionTheme.of(context).colors;
  return SizedBox(
    width: 440,
    child: RefractionCommandInput(
      placeholder: 'Message',
      style: RefractionCommandInputStyle(
        background: colors.foreground,
        foreground: colors.background,
        placeholderColor: colors.background,
        borderColor: colors.foreground,
        borderWidth: 2,
        borderRadius: BorderRadius.zero,
        shadow: const [],
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        textStyle: const TextStyle(fontSize: 16),
      ),
    ),
  );
}
