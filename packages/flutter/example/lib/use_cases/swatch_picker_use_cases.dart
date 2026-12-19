import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Choosing a colour', type: RefractionSwatchPicker)
Widget defaultSwatchPicker(BuildContext context) {
  return const _SwatchPickerDemo();
}

@widgetbook.UseCase(name: 'Disabled', type: RefractionSwatchPicker)
Widget disabledSwatchPicker(BuildContext context) {
  return const _SwatchPickerDemo(disabled: true);
}

class _SwatchPickerDemo extends StatefulWidget {
  final bool disabled;
  const _SwatchPickerDemo({this.disabled = false});

  @override
  State<_SwatchPickerDemo> createState() => _SwatchPickerDemoState();
}

class _SwatchPickerDemoState extends State<_SwatchPickerDemo> {
  String _colour = 'primary';

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionColors;
    return RefractionSwatchPicker<String>(
      label: 'Label colour',
      value: _colour,
      disabled: widget.disabled,
      onChanged: (next) => setState(() => _colour = next),
      options: [
        RefractionSwatchOption(
          value: 'neutral',
          label: 'Neutral',
          color: colors.mutedForeground,
        ),
        RefractionSwatchOption(
          value: 'primary',
          label: 'Primary',
          color: colors.primary,
        ),
        RefractionSwatchOption(
          value: 'success',
          label: 'Success',
          color: colors.success,
        ),
        RefractionSwatchOption(
          value: 'warning',
          label: 'Warning',
          color: colors.warning,
        ),
        RefractionSwatchOption(
          value: 'destructive',
          label: 'Destructive',
          color: colors.destructive,
        ),
      ],
    );
  }
}
