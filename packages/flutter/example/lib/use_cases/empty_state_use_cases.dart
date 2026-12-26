import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default', type: RefractionEmptyState)
Widget defaultEmptyState(BuildContext context) {
  return SizedBox(
    width: 360,
    child: RefractionEmptyState(
      icon: const Icon(Icons.inbox_outlined),
      title: const Text('No messages yet'),
      description: const Text('When someone writes to you, it shows up here.'),
      actions: [
        RefractionButton(onPressed: () {}, child: const Text('Refresh')),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Tones', type: RefractionEmptyState)
Widget toneEmptyState(BuildContext context) {
  return const SingleChildScrollView(
    child: SizedBox(
      width: 360,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RefractionEmptyState(
            icon: Icon(Icons.folder_outlined),
            title: Text('No files yet'),
            description: Text('Files you upload will show up here.'),
          ),
          RefractionEmptyState(
            icon: Icon(Icons.check),
            tone: RefractionEmptyStateTone.success,
            title: Text('All caught up'),
            description: Text('You have answered every request.'),
          ),
          RefractionEmptyState(
            icon: Icon(Icons.warning_amber_outlined),
            tone: RefractionEmptyStateTone.warning,
            title: Text('Storage almost full'),
            description: Text('Free up room or choose a bigger plan.'),
          ),
          RefractionEmptyState(
            icon: Icon(Icons.warning_amber_outlined),
            tone: RefractionEmptyStateTone.danger,
            title: Text('Could not load messages'),
            description: Text('Check your connection and try again.'),
          ),
        ],
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Branded', type: RefractionEmptyState)
Widget brandedEmptyState(BuildContext context) {
  final colors = context.refractionTheme.colors;
  return SizedBox(
    width: 400,
    child: RefractionEmptyState(
      bordered: true,
      icon: const Icon(Icons.inbox_outlined),
      title: const Text('No messages yet'),
      description: const Text('When someone writes to you, it shows up here.'),
      actions: [
        RefractionButton(onPressed: () {}, child: const Text('Write one')),
      ],
      style: RefractionEmptyStateStyle(
        background: colors.primarySoft,
        borderWidth: 0,
        borderRadius: BorderRadius.circular(32),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
        chipSize: 72,
        chipRadius: BorderRadius.circular(20),
        iconSize: 36,
        iconBackground: colors.primary,
        iconColor: colors.primaryForeground,
        iconGap: 24,
        foreground: colors.primarySoftForeground,
        titleStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        descriptionColor: colors.primarySoftForeground,
        descriptionStyle: const TextStyle(fontSize: 16),
        descriptionWidth: 256,
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Confirmation card', type: RefractionConfirmationCard)
Widget confirmationCard(BuildContext context) {
  return const SizedBox(
    width: 360,
    child: RefractionConfirmationCard(
      icon: Icon(Icons.mark_email_read_outlined),
      tone: RefractionEmptyStateTone.success,
      title: Text('Check your email'),
      description: Text('We sent a confirmation link to your inbox.'),
    ),
  );
}
