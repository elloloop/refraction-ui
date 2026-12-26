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

@widgetbook.UseCase(name: 'Folded, with a brand', type: RefractionFloatingPanel)
Widget foldedFloatingPanel(BuildContext context) => const Stack(
  children: [
    Positioned.fill(
      child: RefractionFloatingPanel(
        label: 'Design review call',
        header: Text('Design review · 04:12'),
        defaultCorner: RefractionFloatingPanelCorner.topRight,
        defaultCollapsed: true,
        margin: 24,
        width: 320,
        style: RefractionFloatingPanelStyle(
          background: Color(0xFF14213D),
          foreground: Color(0xFFFFFFFF),
          borderWidth: 0,
          handleColor: Color(0xFFB8C4E0),
          handleHoverColor: Color(0xFFFFFFFF),
          handleHoverBackground: Color(0x33FFFFFF),
        ),
        child: SizedBox(height: 160, child: Center(child: Text('04:12'))),
      ),
    ),
  ],
);
