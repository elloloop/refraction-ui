import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Vertical', type: RefractionSteps)
Widget verticalSteps(BuildContext context) {
  return const Padding(
    padding: EdgeInsets.all(24.0),
    child: RefractionSteps(
      currentStep: 1,
      steps: [
        RefractionStepItem(
          title: Text('Personal Info'),
          description: Text('Enter your personal details.'),
        ),
        RefractionStepItem(
          title: Text('Account Settings'),
          description: Text('Configure your account preferences.'),
        ),
        RefractionStepItem(
          title: Text('Confirm'),
          description: Text('Review and submit your data.'),
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Horizontal', type: RefractionSteps)
Widget horizontalSteps(BuildContext context) {
  return const Padding(
    padding: EdgeInsets.all(24.0),
    child: RefractionSteps(
      orientation: Axis.horizontal,
      currentStep: 2,
      steps: [
        RefractionStepItem(title: Text('Cart')),
        RefractionStepItem(title: Text('Shipping')),
        RefractionStepItem(title: Text('Payment')),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Back to finished steps', type: RefractionSteps)
Widget pressableSteps(BuildContext context) => const _PressableSteps();

/// Goes back to a finished step on a press; the ones ahead stay closed.
class _PressableSteps extends StatefulWidget {
  const _PressableSteps();

  @override
  State<_PressableSteps> createState() => _PressableStepsState();
}

class _PressableStepsState extends State<_PressableSteps> {
  int _current = 2;

  @override
  Widget build(BuildContext context) {
    const titles = ['Account', 'Shipping', 'Payment', 'Review'];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: RefractionSteps(
        currentStep: _current,
        onStepTap: (index) => setState(() => _current = index),
        steps: [
          for (final (index, title) in titles.indexed)
            RefractionStepItem(
              title: Text(title),
              indicator: index < _current ? const Icon(Icons.check) : null,
              enabled: index <= _current,
            ),
        ],
      ),
    );
  }
}

@widgetbook.UseCase(name: 'Branded', type: RefractionSteps)
Widget brandedSteps(BuildContext context) {
  final colors = context.refractionColors;
  return Padding(
    padding: const EdgeInsets.all(24),
    child: RefractionSteps(
      currentStep: 1,
      style: RefractionStepsStyle(
        indicatorSize: 28,
        indicatorRadius: BorderRadius.circular(6),
        indicatorBorderWidth: 0,
        indicatorBackground: colors.muted,
        connectorWidth: 1,
        stepGap: 20,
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
      steps: const [
        RefractionStepItem(
          title: Text('Account'),
          description: Text('Sign in or create an account.'),
        ),
        RefractionStepItem(
          title: Text('Shipping'),
          description: Text('Where should we deliver?'),
        ),
        RefractionStepItem(
          title: Text('Payment'),
          description: Text('Pay by card or bank transfer.'),
        ),
      ],
    ),
  );
}
