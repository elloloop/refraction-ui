import 'dart:async';

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _trigger(void Function(BuildContext) open) => Builder(
  builder: (context) => RefractionButton(
    variant: RefractionButtonVariant.outline,
    onPressed: () => open(context),
    child: const Text('Give feedback'),
  ),
);

final Map<String, WidgetBuilder> examples = {
  'default': (context) =>
      _trigger((context) => RefractionFeedbackDialog.show(context: context)),
  'described': (context) => _trigger(
    (context) => RefractionFeedbackDialog.show(
      context: context,
      title: 'Tell us what went wrong while you were exporting your workspace',
      description:
          'Ada Lovelace and her team read every message that is sent from this page.',
      commentPlaceholder: 'What did you expect to happen?',
      emailPlaceholder: 'Where can we reach you?',
      cancelText: 'Not now',
      submitText: 'Send feedback',
    ),
  ),
  'video': (context) => _trigger(
    (context) => RefractionFeedbackDialog.show(
      context: context,
      type: RefractionFeedbackType.video,
    ),
  ),
  'failing': (context) => _trigger(
    (context) => RefractionFeedbackDialog.show(
      context: context,
      onSubmit: (data) async => throw Exception('offline'),
    ),
  ),
  'sending': (context) => _trigger(
    (context) => RefractionFeedbackDialog.show(
      context: context,
      onSubmit: (data) => Completer<void>().future,
    ),
  ),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _trigger(
      (context) => showDialog<void>(
        context: context,
        builder: (context) => const Directionality(
          textDirection: TextDirection.rtl,
          child: Center(child: RefractionFeedbackDialog()),
        ),
      ),
    ),
  ),
};
