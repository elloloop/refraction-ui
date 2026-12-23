import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Copy of an app', type: RefractionMarkupText)
Widget defaultMarkupText(BuildContext context) => SizedBox(
  width: 340,
  child: RefractionMarkupText(
    'Press {key}, choose **Privacy & Security**, or run `open settings`.',
    inline: const {'key': RefractionKeycap(legend: Text('Esc'))},
    style: TextStyle(color: context.refractionColors.foreground),
  ),
);

@widgetbook.UseCase(name: 'Chat message', type: RefractionMarkupText)
Widget messageMarkupText(BuildContext context) => SizedBox(
  width: 340,
  child: RefractionMarkupText(
    '@Ada the **final** notes are at https://example.com/notes, thanks!',
    mode: RefractionMarkupMode.message,
    mentions: const [RefractionMention(id: 'ada', start: 0, end: 4)],
    onMentionTap: (_) {},
    onLinkTap: (_) {},
    style: TextStyle(color: context.refractionColors.foreground),
  ),
);
