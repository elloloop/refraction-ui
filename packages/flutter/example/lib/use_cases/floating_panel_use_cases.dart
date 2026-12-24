import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionFloatingPanel)
Widget floatingPanel(BuildContext context) => const Stack(
  children: [
    Positioned.fill(
      child: RefractionFloatingPanel(
        label: 'Call with Ada Lovelace',
        header: Text('Ada Lovelace'),
        child: SizedBox(height: 160, child: Center(child: Text('00:42'))),
      ),
    ),
  ],
);
