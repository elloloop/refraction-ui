import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Video call', type: RefractionIncomingCallCard)
Widget defaultIncomingCallCard(BuildContext context) =>
    RefractionIncomingCallCard(
      callerName: 'Ada Lovelace',
      kind: RefractionIncomingCallKind.video,
      detail: 'Design review',
      // A time the story holds still; leave it out to see the card count.
      timeout: const Duration(seconds: 30),
      remaining: const Duration(seconds: 25),
      autofocus: false,
      onAccept: () {},
      onDecline: () {},
    );
