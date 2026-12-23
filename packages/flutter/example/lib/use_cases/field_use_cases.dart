import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Above the control', type: RefractionField)
Widget defaultField(BuildContext context) => const SizedBox(
  width: 320,
  child: Column(
    spacing: 16,
    children: [
      RefractionField(
        label: 'Work email',
        hint: 'We only use it to sign you in.',
        child: RefractionInput(placeholder: 'ada@example.com'),
      ),
      RefractionField(label: 'Password', child: RefractionPasswordField()),
      RefractionField(
        label: 'Notes',
        labelTone: RefractionFieldLabelTone.eyebrow,
        child: RefractionTextarea(placeholder: 'Anything we should know?'),
      ),
    ],
  ),
);

@widgetbook.UseCase(name: 'Beside the control', type: RefractionField)
Widget inlineField(BuildContext context) => const _InlineFields();

class _InlineFields extends StatefulWidget {
  const _InlineFields();

  @override
  State<_InlineFields> createState() => _InlineFieldsState();
}

class _InlineFieldsState extends State<_InlineFields> {
  bool _remember = true;
  bool _sounds = false;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        RefractionField(
          label: 'Remember me',
          hint: 'Leave it off on a shared computer.',
          layout: RefractionFieldLayout.inline,
          child: RefractionCheckbox(
            value: _remember,
            onChanged: (_) => setState(() => _remember = !_remember),
          ),
        ),
        RefractionField(
          label: 'Play sounds',
          layout: RefractionFieldLayout.inline,
          child: RefractionSwitch(
            value: _sounds,
            onChanged: (value) => setState(() => _sounds = value),
          ),
        ),
      ],
    ),
  );
}
