import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Horizontal', type: RefractionInputGroup)
Widget horizontalInputGroup(BuildContext context) {
  return const SizedBox(
    width: 360,
    child: RefractionInputGroup(
      children: [
        RefractionInputGroupAddon(child: Text('\$')),
        RefractionInput(placeholder: '0.00'),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Vertical', type: RefractionInputGroup)
Widget verticalInputGroup(BuildContext context) {
  return const SizedBox(
    width: 360,
    child: RefractionInputGroup(
      orientation: RefractionInputGroupOrientation.vertical,
      children: [
        RefractionInput(placeholder: 'First name'),
        RefractionInput(placeholder: 'Last name'),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'With words and buttons', type: RefractionInputGroup)
Widget wordsAndButtonsInputGroup(BuildContext context) {
  return SizedBox(
    width: 360,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        RefractionInputGroup(
          semanticLabel: 'Web address',
          children: [
            const RefractionInputGroupText(child: Text('https://')),
            const RefractionInput(placeholder: 'northwind'),
            const RefractionInputGroupText(child: Text('.example.com')),
            RefractionInputGroupButton(
              onPressed: () {},
              child: const Text('Check'),
            ),
          ],
        ),
        RefractionInputGroup(
          semanticLabel: 'Invitation link',
          children: [
            const RefractionInputGroupText(child: Icon(Icons.link)),
            const RefractionInput(
              placeholder: 'https://example.com/join/4f8a',
              readOnly: true,
            ),
            RefractionInputGroupButton(
              onPressed: () {},
              semanticLabel: 'Copy link',
              child: const Icon(Icons.copy),
            ),
          ],
        ),
      ],
    ),
  );
}
