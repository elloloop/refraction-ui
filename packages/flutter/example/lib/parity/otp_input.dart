import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 320),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: children,
  ),
);

/// A code field that holds [code] at first.
class _Otp extends StatefulWidget {
  const _Otp({
    this.code = '',
    this.length = 6,
    this.size = RefractionInputSize.defaultSize,
    this.type = RefractionOtpInputType.number,
    this.invalid = false,
    this.enabled = true,
  });

  final String code;
  final int length;
  final RefractionInputSize size;
  final RefractionOtpInputType type;
  final bool invalid;
  final bool enabled;

  @override
  State<_Otp> createState() => _OtpState();
}

class _OtpState extends State<_Otp> {
  late final _controller = TextEditingController(text: widget.code);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefractionOtpInput(
    controller: _controller,
    length: widget.length,
    size: widget.size,
    type: widget.type,
    invalid: widget.invalid,
    enabled: widget.enabled,
  );
}

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column(const [
    _Otp(),
    _Otp(code: '604'),
    _Otp(code: '604318'),
    _Otp(code: '111111', invalid: true),
    _Otp(code: '604318', enabled: false),
    _Otp(length: 8),
  ]),
  'one': (_) => _column(const [_Otp()]),
  'sizes': (_) => _column(const [
    _Otp(code: '12', size: RefractionInputSize.sm),
    _Otp(code: '12'),
    _Otp(code: '12', size: RefractionInputSize.lg),
  ]),
  'letters': (_) =>
      _column(const [_Otp(type: RefractionOtpInputType.text, length: 4)]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [_Otp(code: '604')]),
  ),
};
