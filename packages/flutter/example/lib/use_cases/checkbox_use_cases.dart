import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

void _ignore(bool? _) {}

@widgetbook.UseCase(name: 'Sizes and states', type: RefractionCheckbox)
Widget checkboxSizesAndStates(BuildContext context) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      for (final size in RefractionCheckboxSize.values)
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 24,
          children: [
            for (final disabled in [false, true]) ...[
              for (final value in [false, true])
                RefractionCheckbox(
                  value: value,
                  size: size,
                  disabled: disabled,
                  onChanged: _ignore,
                ),
              RefractionCheckbox(
                value: false,
                indeterminate: true,
                size: size,
                disabled: disabled,
                onChanged: _ignore,
              ),
            ],
            for (final value in [false, true])
              RefractionCheckbox(
                value: value,
                invalid: true,
                size: size,
                onChanged: _ignore,
              ),
          ],
        ),
    ],
  );
}

@widgetbook.UseCase(name: 'With words', type: RefractionCheckbox)
Widget checkboxWithWords(BuildContext context) => const _Terms();

class _Terms extends StatefulWidget {
  const _Terms();

  @override
  State<_Terms> createState() => _TermsState();
}

class _TermsState extends State<_Terms> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) => RefractionField(
    label: 'I agree to the terms',
    hint: 'You can read them on the next page.',
    error: _agreed ? null : 'Agree to the terms to go on.',
    layout: RefractionFieldLayout.inline,
    child: RefractionCheckbox(
      value: _agreed,
      onChanged: (value) => setState(() => _agreed = value ?? false),
    ),
  );
}
