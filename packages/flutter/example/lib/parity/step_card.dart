import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _nothing() {}

Widget _narrow(Widget child) => SizedBox(width: 320, child: child);

Widget _column(List<Widget> children) => _narrow(
  Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: children,
  ),
);

Widget _needed() => const RefractionStepCard(
  icon: MailIcon(),
  title: 'Email access',
  reason: 'So that the app can send your notes.',
  status: RefractionStepStatus.needed,
  instructionsTitle: 'To allow it',
  instructions: [
    'Open **System Settings**.',
    'Turn the app on under **Mail**.',
  ],
  actionLabel: 'Open settings',
  onAction: _nothing,
  troubleshooting: [
    'Restart the app after you turn it on.',
    'Ask your administrator if the switch is grey.',
  ],
);

final Map<String, WidgetBuilder> examples = {
  'needed': (_) => _narrow(_needed()),
  'statuses': (_) => _column([
    for (final status in RefractionStepStatus.values)
      RefractionStepCard(
        icon: const MailIcon(),
        title: 'Mail',
        status: status,
        expanded: false,
      ),
  ]),
  'checking': (_) => _column(const [
    RefractionStepCard(
      title: 'Microphone',
      reason: 'So that others can hear you.',
      status: RefractionStepStatus.checking,
      liveHint: 'Waiting for the change in System Settings…',
      actionLabel: 'Open settings',
    ),
    RefractionStepCard(
      title: 'Camera',
      status: RefractionStepStatus.failed,
      statusLabel: 'Refused',
      liveHint: 'Not shown.',
    ),
  ]),
  'onetip': (_) => _narrow(
    const RefractionStepCard(
      title: 'Screen recording',
      status: RefractionStepStatus.granted,
      troubleshooting: ['Quit the app and open it **again**.'],
      troubleshootingTitle: 'Still stuck?',
    ),
  ),
  'long': (_) => const SizedBox(
    width: 288,
    child: RefractionStepCard(
      icon: MailIcon(),
      title: 'Access to every mailbox of the analytical engine workshop',
      reason:
          'Ada Lovelace and Grace Hopper wrote these notes together over several long afternoons.',
      statusLabel: 'Waiting for your administrator to say yes',
      instructions: [
        'Open **System Settings**, then **Privacy and Security**, then scroll down until you see the list of apps.',
      ],
      actionLabel: 'Open the privacy and security settings of this computer',
      onAction: _nothing,
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _narrow(_needed()),
  ),
};
