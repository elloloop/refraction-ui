import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Notes', type: RefractionInlineEditor)
Widget defaultInlineEditor(BuildContext context) => const _Notes();

class _Notes extends StatefulWidget {
  const _Notes();

  @override
  State<_Notes> createState() => _NotesState();
}

class _NotesState extends State<_Notes> {
  String _notes = 'We meet in the lobby at noon and walk over together.';

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 560,
    child: RefractionInlineEditor(
      value: _notes,
      onSave: (notes) => setState(() => _notes = notes),
    ),
  );
}

@widgetbook.UseCase(name: 'Without a text', type: RefractionInlineEditor)
Widget emptyInlineEditor(BuildContext context) => const SizedBox(
  width: 560,
  child: Column(
    spacing: 16,
    children: [
      RefractionInlineEditor(value: ''),
      RefractionInlineEditor(value: '', placeholder: 'Add notes'),
    ],
  ),
);

@widgetbook.UseCase(name: 'Branded', type: RefractionInlineEditor)
Widget brandedInlineEditor(BuildContext context) {
  final colors = RefractionTheme.of(context).data.colors;
  return SizedBox(
    width: 560,
    child: RefractionInlineEditor(
      value: 'Tell us about your project',
      style: RefractionInlineEditorStyle(
        background: colors.muted,
        hoverBackground: colors.accent,
        borderColor: colors.muted,
        hoverBorderColor: colors.foreground,
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        textStyle: const TextStyle(fontSize: 16),
        previewBackground: colors.muted,
        actionBorderRadius: BorderRadius.circular(16),
        shadow: const [],
      ),
    ),
  );
}
