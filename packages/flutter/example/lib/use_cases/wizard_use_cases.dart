import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default (Vertical)', type: RefractionWizard)
Widget defaultWizard(BuildContext context) {
  return const _WizardDemo(orientation: RefractionWizardOrientation.vertical);
}

@widgetbook.UseCase(name: 'Horizontal', type: RefractionWizard)
Widget horizontalWizard(BuildContext context) {
  return const _WizardDemo(orientation: RefractionWizardOrientation.horizontal);
}

class _WizardDemo extends StatefulWidget {
  final RefractionWizardOrientation orientation;

  const _WizardDemo({required this.orientation});

  @override
  State<_WizardDemo> createState() => _WizardDemoState();
}

class _WizardDemoState extends State<_WizardDemo> {
  int _step = 0;

  final List<RefractionWizardStep> _steps = const [
    RefractionWizardStep(id: 'account', label: 'Create Account'),
    RefractionWizardStep(
      id: 'profile',
      label: 'Profile Settings',
      optional: true,
    ),
    RefractionWizardStep(id: 'billing', label: 'Billing Details'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: RefractionWizard(
        steps: _steps,
        step: _step,
        orientation: widget.orientation,
        onStepChange: (index) {
          setState(() {
            _step = index;
          });
        },
        onComplete: () {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Wizard Completed!')));
        },
        builder: (context, index) {
          switch (index) {
            case 0:
              return const Text('Step 1: Enter email and password');
            case 1:
              return const Text('Step 2 (Optional): Add photo and bio');
            case 2:
              return const Text('Step 3: Enter credit card details');
            default:
              return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}

@widgetbook.UseCase(name: 'Sending the answers', type: RefractionWizard)
Widget sendingWizard(BuildContext context) => const _SendingWizard();

/// Its finished steps open on a press, and the end takes a moment.
class _SendingWizard extends StatefulWidget {
  const _SendingWizard();

  @override
  State<_SendingWizard> createState() => _SendingWizardState();
}

class _SendingWizardState extends State<_SendingWizard> {
  bool _sending = false;

  Future<void> _send() async {
    setState(() => _sending = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: RefractionWizard(
      steps: const [
        RefractionWizardStep(id: 'address', label: 'Address'),
        RefractionWizardStep(id: 'gift', label: 'Gift note', optional: true),
        RefractionWizardStep(id: 'payment', label: 'Payment'),
      ],
      defaultStep: 2,
      openFinishedSteps: true,
      isLoading: _sending,
      loadingLabel: 'Placing your order…',
      completeLabel: const Text('Place order'),
      onComplete: _send,
      builder: (context, index) => Text(
        const [
          'Where should it go?',
          'Do you want to add a note?',
          'How do you want to pay?',
        ][index],
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Many steps in little room', type: RefractionWizard)
Widget narrowWizard(BuildContext context) => SizedBox(
  width: 360,
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: RefractionWizard(
      defaultStep: 3,
      orientation: RefractionWizardOrientation.horizontal,
      steps: [
        for (final label in ['Goal', 'Region', 'Team', 'Plan', 'Pay', 'Done'])
          RefractionWizardStep(id: label, label: label),
      ],
      builder: (context, index) => Text('Step ${index + 1} of 6'),
    ),
  ),
);

@widgetbook.UseCase(name: 'Branded', type: RefractionWizard)
Widget brandedWizard(BuildContext context) {
  final colors = context.refractionColors;
  return Padding(
    padding: const EdgeInsets.all(16),
    child: RefractionWizard(
      defaultStep: 1,
      openFinishedSteps: true,
      style: RefractionWizardStyle(
        stepGap: 28,
        steps: RefractionStepsStyle(
          indicatorSize: 28,
          indicatorRadius: BorderRadius.circular(6),
          indicatorBorderWidth: 0,
          indicatorBackground: colors.muted,
          connectorWidth: 1,
          states: {
            RefractionStepState.completed: RefractionStepsStyle(
              indicatorForeground: colors.successText,
              connectorColor: colors.successText,
            ),
            RefractionStepState.current: RefractionStepsStyle(
              indicatorBackground: colors.foreground,
              indicatorForeground: colors.background,
            ),
          },
        ),
      ),
      steps: const [
        RefractionWizardStep(id: 'goal', label: 'Goal'),
        RefractionWizardStep(id: 'team', label: 'Your team', optional: true),
        RefractionWizardStep(id: 'account', label: 'Account'),
      ],
      child: const Text('You can change this later in the settings.'),
    ),
  );
}
