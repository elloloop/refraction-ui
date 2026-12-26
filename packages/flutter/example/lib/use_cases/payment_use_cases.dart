import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default', type: RefractionPayment)
Widget defaultPayment(BuildContext context) {
  return const RefractionPayment(
    items: [
      RefractionPaymentItem(
        id: '1',
        name: 'Premium Subscription',
        price: 19.99,
      ),
      RefractionPaymentItem(id: '2', name: 'Setup Fee', price: 5.00),
    ],
    taxAmount: 2.0,
    shippingAmount: 0.0,
    paymentMethods: [
      RefractionPaymentMethod(id: 'card', title: 'Credit Card'),
      RefractionPaymentMethod(id: 'paypal', title: 'PayPal'),
    ],
  );
}

@widgetbook.UseCase(name: 'Processing', type: RefractionPayment)
Widget processingPayment(BuildContext context) {
  return const RefractionPayment(
    items: [
      RefractionPaymentItem(
        id: '1',
        name: 'Premium Subscription',
        price: 19.99,
      ),
    ],
    isProcessing: true,
  );
}

@widgetbook.UseCase(name: 'With Error', type: RefractionPayment)
Widget errorPayment(BuildContext context) {
  return const RefractionPayment(
    items: [
      RefractionPaymentItem(
        id: '1',
        name: 'Premium Subscription',
        price: 19.99,
      ),
    ],
    errorText: 'Payment failed. Please try again.',
  );
}

const _order = RefractionPayment(
  items: [
    RefractionPaymentItem(
      id: 'plan',
      name: 'Team plan',
      description: 'Billed every month',
      price: 12,
      quantity: 3,
    ),
    RefractionPaymentItem(id: 'setup', name: 'Setup', price: 5),
  ],
  taxAmount: 3.28,
  paymentMethods: [
    RefractionPaymentMethod(
      id: 'card',
      title: 'Card',
      description: 'Ending in 4242',
      icon: Icon(Icons.credit_card_outlined),
    ),
    RefractionPaymentMethod(
      id: 'bank',
      title: 'Bank transfer',
      icon: Icon(Icons.account_balance_outlined),
    ),
  ],
  onSubmit: _pay,
);

void _pay() {}

@widgetbook.UseCase(name: 'Default', type: RefractionPaymentCard)
Widget defaultPaymentCard(BuildContext context) {
  return SingleChildScrollView(
    child: RefractionPaymentCard(
      title: 'Payment details',
      description: 'Enter your card to complete the purchase.',
      footer: [
        const RefractionButton(onPressed: _pay, child: Text(r'Pay $49.00')),
      ],
      children: const [
        RefractionField(label: 'Card number', child: RefractionInput()),
        Row(
          spacing: 16,
          children: [
            Expanded(
              child: RefractionField(label: 'Expiry', child: RefractionInput()),
            ),
            Expanded(
              child: RefractionField(label: 'CVC', child: RefractionInput()),
            ),
          ],
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'With Order', type: RefractionPaymentCard)
Widget orderPaymentCard(BuildContext context) {
  return const SingleChildScrollView(
    child: RefractionPaymentCard(title: 'Checkout', children: [_order]),
  );
}

@widgetbook.UseCase(name: 'Disabled', type: RefractionPaymentCard)
Widget disabledPaymentCard(BuildContext context) {
  return const SingleChildScrollView(
    child: RefractionPaymentCard(
      title: 'Checkout',
      enabled: false,
      children: [_order],
    ),
  );
}
