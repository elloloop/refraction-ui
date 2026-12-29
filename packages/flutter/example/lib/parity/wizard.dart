import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _steps = [
  RefractionWizardStep(id: 'account', label: 'Account'),
  RefractionWizardStep(id: 'profile', label: 'Profile'),
  RefractionWizardStep(id: 'preferences', label: 'Preferences', optional: true),
  RefractionWizardStep(id: 'review', label: 'Review'),
];

const _long = [
  RefractionWizardStep(id: '1', label: 'Your account'),
  RefractionWizardStep(id: '2', label: 'The people you work with'),
  RefractionWizardStep(
    id: '3',
    label: 'What you want to be told about',
    optional: true,
  ),
  RefractionWizardStep(id: '4', label: 'Payment'),
  RefractionWizardStep(id: '5', label: 'Address for the invoice'),
  RefractionWizardStep(id: '6', label: 'Review and send'),
];

Widget _content(BuildContext context, int index) =>
    Text('Tell us about step ${index + 1}.');

void _nothing() {}

final Map<String, WidgetBuilder> examples = {
  'vertical': (_) => const RefractionWizard(
    steps: _steps,
    onComplete: _nothing,
    builder: _content,
  ),
  'horizontal': (_) => const RefractionWizard(
    steps: _steps,
    orientation: RefractionWizardOrientation.horizontal,
    defaultStep: 2,
    builder: _content,
  ),
  'last': (_) => const RefractionWizard(
    steps: _steps,
    defaultStep: 3,
    onComplete: _nothing,
    builder: _content,
  ),
  'open-finished': (_) => const RefractionWizard(
    steps: _steps,
    defaultStep: 2,
    openFinishedSteps: true,
    builder: _content,
  ),
  'loading': (_) => const RefractionWizard(
    steps: _steps,
    defaultStep: 2,
    isLoading: true,
    loadingLabel: 'Sending…',
    builder: _content,
  ),
  'long': (_) => const RefractionWizard(
    steps: _long,
    orientation: RefractionWizardOrientation.horizontal,
    defaultStep: 4,
    builder: _content,
  ),
  'long-vertical': (_) => const RefractionWizard(
    steps: _long,
    defaultStep: 2,
    nextLabel: Text('Save and go on'),
    backLabel: Text('Go back'),
    skipLabel: Text('Not now'),
    builder: _content,
  ),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionWizard(steps: _steps, defaultStep: 1, builder: _content),
  ),
};
