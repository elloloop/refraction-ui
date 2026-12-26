import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

Widget _icon(IconData icon, String label) => RefractionButton(
  variant: RefractionButtonVariant.ghost,
  size: RefractionButtonSize.icon,
  semanticLabel: label,
  onPressed: () {},
  child: Icon(icon, size: 18),
);

@widgetbook.UseCase(name: 'Split view', type: RefractionPaneHeader)
Widget defaultPaneHeader(BuildContext context) {
  // A phone shows one pane at a time.
  final both = MediaQuery.sizeOf(context).width >= 600;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (both)
        SizedBox(
          width: 200,
          child: RefractionPaneHeader(
            title: const Text('Messages'),
            actions: [_icon(Icons.edit_outlined, 'New message')],
          ),
        ),
      Expanded(
        child: RefractionPaneHeader(
          leading: _icon(Icons.arrow_back, 'Back'),
          avatar: const RefractionAvatar(fallbackText: 'PS', size: 32),
          title: const Text('Priya Shah'),
          subtitle: const Text('Online'),
          titleHint: 'Show contact details',
          onTitlePressed: () {},
          actions: [
            _icon(Icons.call_outlined, 'Call'),
            _icon(Icons.more_vert, 'More'),
          ],
        ),
      ),
    ],
  );
}
