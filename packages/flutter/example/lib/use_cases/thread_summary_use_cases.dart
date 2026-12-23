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
