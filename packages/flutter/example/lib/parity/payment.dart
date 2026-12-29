import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _nothing() {}

/// A plain bank card, drawn as in the React example.
class _CardIcon extends StatelessWidget {
  const _CardIcon();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 24),
      painter: _CardPainter(theme.color ?? const Color(0xFF000000)),
    );
  }
}

class _CardPainter extends CustomPainter {
  final Color color;

  const _CardPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRect(const Rect.fromLTWH(2, 5, 20, 14), stroke);
    canvas.drawLine(const Offset(2, 10), const Offset(22, 10), stroke);
  }

  @override
  bool shouldRepaint(_CardPainter oldDelegate) => oldDelegate.color != color;
}

const _items = [
  RefractionPaymentItem(
    id: 'pro',
    name: 'Pro plan',
    description: 'Billed every year',
    price: 1200,
  ),
  RefractionPaymentItem(id: 'seat', name: 'Extra seat', price: 15, quantity: 3),
];
const _one = [RefractionPaymentItem(id: 'book', name: 'A book', price: 20)];
const _methods = [
  RefractionPaymentMethod(
    id: 'card',
    title: 'Card',
    description: 'Visa or Mastercard',
    icon: _CardIcon(),
  ),
  RefractionPaymentMethod(
    id: 'invoice',
    title: 'Invoice',
    description: 'Sent by email',
    icon: MailIcon(),
  ),
  RefractionPaymentMethod(id: 'bank', title: 'Bank transfer'),
];

Widget _checkout({bool enabled = true}) => RefractionPaymentCard(
  title: 'Checkout',
  description: 'Choose how you want to pay.',
  enabled: enabled,
  children: [
    RefractionPayment(
      items: _one,
      paymentMethods: _methods.sublist(0, 2),
      onSubmit: _nothing,
    ),
  ],
);

final Map<String, WidgetBuilder> examples = {
  'checkout': (_) => _checkout(),
  'disabled': (_) => _checkout(enabled: false),
  'summary': (_) => const RefractionPaymentCard(
    children: [
      RefractionPayment(
        items: _items,
        taxAmount: 99.6,
        shippingAmount: 5,
        onSubmit: _nothing,
      ),
    ],
  ),
  'methods': (_) => const RefractionPaymentCard(
    children: [
      RefractionPayment(
        items: [],
        paymentMethods: _methods,
        initialPaymentMethodId: 'invoice',
        onSubmit: _nothing,
      ),
    ],
  ),
  'card': (_) => const RefractionPaymentCard(
    title: 'Payment details',
    description: 'Enter your card to complete the purchase.',
    footer: [
      RefractionButton(onPressed: _nothing, child: Text(r'Pay $49.00')),
      RefractionButton(onPressed: null, child: Text('Pay later')),
    ],
    children: [Text('The card fields of your provider go here.')],
  ),
  'rtl': (_) =>
      Directionality(textDirection: TextDirection.rtl, child: _checkout()),
};
