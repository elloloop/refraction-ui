import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default', type: RefractionOtpInput)
Widget defaultOtpInput(BuildContext context) {
  return const RefractionOtpInput(length: 6);
}

@widgetbook.UseCase(name: 'Short', type: RefractionOtpInput)
Widget shortOtpInput(BuildContext context) {
  return const RefractionOtpInput(length: 4);
}

@widgetbook.UseCase(name: 'Sizes and states', type: RefractionOtpInput)
Widget otpInputStates(BuildContext context) => const _OtpInputStates();

class _OtpInputStates extends StatefulWidget {
  const _OtpInputStates();

  @override
  State<_OtpInputStates> createState() => _OtpInputStatesState();
}

class _OtpInputStatesState extends State<_OtpInputStates> {
  final _digits = TextEditingController(text: '604');
  final _refused = TextEditingController(text: '604318');
  final _letters = TextEditingController(text: 'K7QW');

  @override
  void dispose() {
    _digits.dispose();
    _refused.dispose();
    _letters.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 24,
    children: [
      for (final size in RefractionInputSize.values)
        RefractionField(
          label: switch (size) {
            RefractionInputSize.sm => 'Small',
            RefractionInputSize.defaultSize => 'Default',
            RefractionInputSize.lg => 'Large',
          },
          child: RefractionOtpInput(size: size, controller: _digits),
        ),
      RefractionField(
        label: 'Voucher',
        child: RefractionOtpInput(
          length: 5,
          type: RefractionOtpInputType.text,
          controller: _letters,
        ),
      ),
      RefractionField(
        label: 'Code from the email',
        error: 'This code has expired. Ask for a new one.',
        child: RefractionOtpInput(controller: _refused),
      ),
      RefractionField(
        label: 'Checking the code',
        child: RefractionOtpInput(controller: _refused, enabled: false),
      ),
    ],
  );
}
