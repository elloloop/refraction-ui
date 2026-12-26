import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionBrandNetworkCell)
Widget brandNetworkCellDefaultUseCase(BuildContext context) {
  return RefractionBrandNetworkCell(
    glyph: 'D',
    glyphBg: Colors.purple,
    glyphColor: Colors.white,
    domain: 'docs.example.com',
    body: 'Guides for developers, from setup to deployment.',
    onTap: () {},
  );
}

@widgetbook.UseCase(name: 'Current Product', type: RefractionBrandNetworkCell)
Widget brandNetworkCellCurrentUseCase(BuildContext context) {
  return const RefractionBrandNetworkCell(
    glyph: 'M',
    glyphBg: Colors.blue,
    glyphColor: Colors.white,
    domain: 'app.example.com',
    body: 'The dashboard where you create and manage your products.',
    current: true,
  );
}
