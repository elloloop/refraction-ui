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

@widgetbook.UseCase(name: 'Branded', type: RefractionMarkupText)
Widget brandedMarkupText(BuildContext context) {
  final colors = context.refractionColors;
  return SizedBox(
    width: 340,
    child: RefractionMarkupText(
      '@Ada merged `fix/tide-table` into `main`. See https://example.com/notes',
      mode: RefractionMarkupMode.message,
      mentions: const [RefractionMention(id: 'ada', start: 0, end: 4)],
      onMentionTap: (_) {},
      onLinkTap: (_) {},
      style: TextStyle(color: colors.foreground),
      markStyle: RefractionMarkupTextStyle(
        codeStyle: TextStyle(color: colors.secondaryForeground),
        codeBackground: colors.secondary,
        codeBorderRadius: BorderRadius.zero,
        codePadding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        mentionBackground: colors.foreground,
        mentionStyle: TextStyle(color: colors.background),
        mentionHoverBackground: colors.primary,
        mentionHoverStyle: TextStyle(color: colors.primaryForeground),
        mentionPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        mentionBorderRadius: BorderRadius.circular(8),
      ),
    ),
  );
}
