import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Statuses', type: RefractionStepCard)
Widget defaultStepCard(BuildContext context) => SizedBox(
  width: 420,
  child: Column(
    spacing: 12,
    children: [
      for (final (icon, title, status) in const [
        (Icons.mic_none, 'Microphone', RefractionStepStatus.granted),
        (Icons.videocam_outlined, 'Camera', RefractionStepStatus.failed),
        (
          Icons.notifications_none,
          'Notifications',
          RefractionStepStatus.notDetermined,
        ),
      ])
        RefractionStepCard(
          icon: Icon(icon),
          title: title,
          status: status,
          expanded: false,
        ),
      const RefractionStepCard(
        icon: Icon(Icons.screen_share_outlined),
        title: 'Screen recording',
        reason: 'So that others can see your screen.',
        status: RefractionStepStatus.checking,
        liveHint: 'Waiting for the change in System Settings…',
        expanded: false,
      ),
    ],
  ),
);

@widgetbook.UseCase(name: 'With instructions', type: RefractionStepCard)
Widget expandedStepCard(BuildContext context) => SizedBox(
  width: 420,
  child: RefractionStepCard(
    icon: const Icon(Icons.keyboard_outlined),
    title: 'Keyboard shortcuts',
    reason: 'So that a shortcut works while another app is in front.',
    status: RefractionStepStatus.needed,
    instructionsTitle: 'On your computer',
    instructions: const [
      'Open **System Settings**.',
      'Choose **Privacy & Security**, then **Accessibility**.',
      'Turn the app on, then press {key}.',
    ],
    inline: const {'key': RefractionKeycap(legend: Text('Esc'))},
    actionLabel: 'Open settings',
    onAction: () {},
    troubleshooting: const ['Restart the app.', 'Ask your **administrator**.'],
  ),
);

@widgetbook.UseCase(name: 'Default', type: RefractionInstructionList)
Widget defaultInstructionList(BuildContext context) => const SizedBox(
  width: 420,
  child: RefractionInstructionList(
    title: 'Before you start',
    steps: ['Close the other calls.', 'Connect your **headphones**.'],
  ),
);
