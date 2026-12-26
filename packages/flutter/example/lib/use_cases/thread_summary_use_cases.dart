import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionThreadSummary)
Widget defaultThreadSummary(BuildContext context) => RefractionThreadSummary(
  label: '12 replies',
  detail: 'Last reply 2 hours ago',
  participants: const [
    RefractionThreadParticipant(name: 'Ada Lovelace'),
    RefractionThreadParticipant(name: 'Alan Turing'),
    RefractionThreadParticipant(name: 'Grace Hopper'),
  ],
  onPressed: () {},
);

/// No faces, no detail, disabled, a narrow column and larger faces.
@widgetbook.UseCase(name: 'Everything', type: RefractionThreadSummary)
Widget everyThreadSummary(BuildContext context) {
  const people = [
    RefractionThreadParticipant(name: 'Ada Lovelace'),
    RefractionThreadParticipant(name: 'Alan Turing'),
    RefractionThreadParticipant(name: 'Grace Hopper'),
    RefractionThreadParticipant(name: 'Joan Clarke'),
  ];
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      RefractionThreadSummary(label: '1 reply', onPressed: () {}),
      RefractionThreadSummary(
        label: '4 replies',
        detail: 'Last reply just now',
        participants: people,
        maxAvatars: 4,
        style: const RefractionThreadSummaryStyle(avatarSize: 32),
        onPressed: () {},
      ),
      const RefractionThreadSummary(
        label: '4 replies',
        detail: 'Thread locked',
        participants: people,
        onPressed: null,
      ),
      SizedBox(
        width: 200,
        child: RefractionThreadSummary(
          label: '12 replies',
          detail: 'Last reply yesterday',
          participants: people,
          onPressed: () {},
        ),
      ),
    ],
  );
}

@widgetbook.UseCase(name: 'Branded', type: RefractionThreadSummary)
Widget brandedThreadSummary(BuildContext context) {
  final colors = context.refractionTheme.colors;
  return RefractionThreadSummary(
    label: '12 replies',
    detail: 'Last reply 2 hours ago',
    participants: const [
      RefractionThreadParticipant(name: 'Ada Lovelace'),
      RefractionThreadParticipant(name: 'Alan Turing'),
    ],
    onPressed: () {},
    style: RefractionThreadSummaryStyle(
      background: colors.primarySoft,
      foreground: colors.primarySoftForeground,
      detailStyle: TextStyle(color: colors.primarySoftForeground),
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      gap: 12,
    ),
  );
}
