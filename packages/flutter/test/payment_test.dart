import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart' show hover, themed;

import 'line_icon_find.dart';

void main() {
  Widget buildPayment({
    List<RefractionPaymentItem>? items,
    List<RefractionPaymentMethod>? paymentMethods,
    double taxAmount = 0.0,
    double shippingAmount = 0.0,
    String? initialPaymentMethodId,
    ValueChanged<String>? onPaymentMethodChanged,
    VoidCallback? onSubmit,
    String submitButtonText = 'Pay',
    bool isProcessing = false,
    String? errorText,
    String currency = 'USD',
    String currencySymbol = '\$',
  }) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.fintechDark(),
        child: Scaffold(
          body: SingleChildScrollView(
            child: RefractionPayment(
              items: items ?? [],
              paymentMethods: paymentMethods ?? [],
              taxAmount: taxAmount,
              shippingAmount: shippingAmount,
              initialPaymentMethodId: initialPaymentMethodId,
              onPaymentMethodChanged: onPaymentMethodChanged,
              onSubmit: onSubmit,
              submitButtonText: submitButtonText,
              isProcessing: isProcessing,
              errorText: errorText,
              currency: currency,
              currencySymbol: currencySymbol,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('an amount takes the sign of its currency, in thousands', (
    tester,
  ) async {
    for (final (currency, written) in [
      ('USD', r'$1,349.60'),
      ('EUR', '€1,349.60'),
      ('JPY', '¥1,350'),
      ('CHF', 'CHF\u00a01,349.60'),
      ('CLP', 'CLP\u00a01,350'),
      ('KWD', 'KWD\u00a01,349.600'),
    ]) {
      await tester.pumpWidget(
        themed(
          RefractionPayment(
            currency: currency,
            items: const [
              RefractionPaymentItem(id: '1', name: 'Plan', price: 1349.6),
            ],
            paymentMethods: const [],
          ),
          width: 480,
        ),
      );
      expect(find.text(written), findsWidgets, reason: currency);
    }
  });

  testWidgets('a chosen method is kept while the methods are loaded anew', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    const methods = [
      RefractionPaymentMethod(id: 'card', title: 'Card'),
      RefractionPaymentMethod(id: 'bank', title: 'Bank', description: 'Slow'),
    ];
    Widget payment(List<RefractionPaymentMethod> offered) => themed(
      RefractionPayment(
        items: const [],
        paymentMethods: offered,
        initialPaymentMethodId: 'bank',
      ),
      width: 480,
    );
    await tester.pumpWidget(payment([]));
    await tester.pumpWidget(payment([]));
    await tester.pumpWidget(payment(methods));
    expect(
      tester.getSemantics(find.text('Bank')),
      isSemantics(isChecked: true),
    );
    // The line height of what is said under a method, as on the web.
    expect(tester.widget<Text>(find.text('Slow')).style!.height, 1.375);
    handle.dispose();
  });

  testWidgets('the chosen method is the one your code gives', (tester) async {
    String? asked;
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        RefractionPayment(
          items: const [],
          paymentMethods: const [
            RefractionPaymentMethod(id: 'card', title: 'Card'),
            RefractionPaymentMethod(id: 'bank', title: 'Bank'),
          ],
          paymentMethodId: 'card',
          onPaymentMethodChanged: (id) => asked = id,
        ),
        width: 480,
      ),
    );
    await tester.tap(find.text('Bank'));
    await tester.pumpAndSettle();
    expect(asked, 'bank');
    expect(
      tester.getSemantics(find.text('Card')),
      isSemantics(isChecked: true),
    );
    handle.dispose();
  });

  group('RefractionPayment - Layout and Rendering', () {
    testWidgets('renders Order Summary when items are provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(id: '1', name: 'Item 1', price: 10.0),
          ],
        ),
      );

      expect(find.text('Order Summary'), findsOneWidget);
      expect(find.text('Item 1'), findsOneWidget);
    });

    testWidgets('does not render Order Summary when items are empty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildPayment(items: []));

      expect(find.text('Order Summary'), findsNothing);
    });

    testWidgets('renders Subtotal correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(id: '1', name: 'Item 1', price: 10.0),
            const RefractionPaymentItem(id: '2', name: 'Item 2', price: 20.0),
          ],
        ),
      );

      expect(find.text('Subtotal'), findsOneWidget);
      expect(find.text('\$30.00'), findsWidgets);
    });

    testWidgets('renders multiple quantities correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(
              id: '1',
              name: 'Item 1',
              price: 10.0,
              quantity: 3,
            ),
          ],
        ),
      );

      expect(find.text('\$30.00'), findsWidgets);
    });

    testWidgets('renders description if provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(
              id: '1',
              name: 'Item 1',
              description: 'Test desc',
              price: 10.0,
            ),
          ],
        ),
      );

      expect(find.text('Test desc'), findsOneWidget);
    });

    testWidgets('calculates Subtotal with floating points accurately', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(id: '1', name: 'Item 1', price: 10.50),
            const RefractionPaymentItem(id: '2', name: 'Item 2', price: 20.25),
          ],
        ),
      );

      expect(find.text('\$30.75'), findsWidgets);
    });

    testWidgets('renders Tax if greater than 0', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(id: '1', name: 'Item 1', price: 10.0),
          ],
          taxAmount: 2.0,
        ),
      );

      expect(find.text('Tax'), findsOneWidget);
      expect(find.text('\$2.00'), findsWidgets);
    });

    testWidgets('does not render Tax if 0', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(id: '1', name: 'Item 1', price: 10.0),
          ],
          taxAmount: 0.0,
        ),
      );

      expect(find.text('Tax'), findsNothing);
    });

    testWidgets('renders Shipping if greater than 0', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(id: '1', name: 'Item 1', price: 10.0),
          ],
          shippingAmount: 5.0,
        ),
      );

      expect(find.text('Shipping'), findsOneWidget);
      expect(find.text('\$5.00'), findsOneWidget);
    });

    testWidgets('does not render Shipping if 0', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(id: '1', name: 'Item 1', price: 10.0),
          ],
          shippingAmount: 0.0,
        ),
      );

      expect(find.text('Shipping'), findsNothing);
    });

    testWidgets('calculates Total correctly with tax and shipping', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(id: '1', name: 'Item 1', price: 10.0),
          ],
          taxAmount: 2.50,
          shippingAmount: 5.0,
        ),
      );

      expect(find.text('Total'), findsOneWidget);
      // button total also matches, so it might be 2 instances of $17.50
      expect(find.text('\$17.50'), findsWidgets);
    });

    testWidgets('formats currency according to currency symbol provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(id: '1', name: 'Item 1', price: 10.0),
          ],
          currencySymbol: '€',
        ),
      );

      expect(find.text('€10.00'), findsWidgets);
    });

    testWidgets('renders Payment Method section when methods are provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          paymentMethods: [
            const RefractionPaymentMethod(id: 'card', title: 'Credit Card'),
          ],
        ),
      );

      expect(find.text('Payment Method'), findsOneWidget);
      expect(find.text('Credit Card'), findsOneWidget);
    });

    testWidgets(
      'does not render Payment Method section when methods are empty',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildPayment(paymentMethods: []));

        expect(find.text('Payment Method'), findsNothing);
      },
    );

    testWidgets('renders multiple payment methods', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          paymentMethods: [
            const RefractionPaymentMethod(id: 'card', title: 'Credit Card'),
            const RefractionPaymentMethod(id: 'paypal', title: 'PayPal'),
          ],
        ),
      );

      expect(find.text('Credit Card'), findsOneWidget);
      expect(find.text('PayPal'), findsOneWidget);
    });

    testWidgets('renders payment method description if provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          paymentMethods: [
            const RefractionPaymentMethod(
              id: 'card',
              title: 'Credit Card',
              description: 'Ends in 4242',
            ),
          ],
        ),
      );

      expect(find.text('Ends in 4242'), findsOneWidget);
    });

    testWidgets('renders payment method icon if provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          paymentMethods: [
            const RefractionPaymentMethod(
              id: 'card',
              title: 'Credit Card',
              icon: Icon(Icons.credit_card),
            ),
          ],
        ),
      );

      expect(find.byIcon(Icons.credit_card), findsOneWidget);
    });
  });

  group('RefractionPayment - State and Interactivity', () {
    testWidgets('selects first payment method by default if none provided', (
      WidgetTester tester,
    ) async {
      String? selectedMethod;
      await tester.pumpWidget(
        buildPayment(
          paymentMethods: [
            const RefractionPaymentMethod(id: 'card', title: 'Credit Card'),
            const RefractionPaymentMethod(id: 'paypal', title: 'PayPal'),
          ],
          onPaymentMethodChanged: (id) => selectedMethod = id,
        ),
      );

      // Initial state is internally set to 'card', but onChanged is not called on init
      expect(selectedMethod, isNull);

      // We can verify visually by checking container decoration, but gesture detector is easier:
      await tester.tap(find.text('PayPal'));
      await tester.pump();

      expect(selectedMethod, 'paypal');
    });

    testWidgets('respects initialPaymentMethodId', (WidgetTester tester) async {
      String? selectedMethod;
      await tester.pumpWidget(
        buildPayment(
          paymentMethods: [
            const RefractionPaymentMethod(id: 'card', title: 'Credit Card'),
            const RefractionPaymentMethod(id: 'paypal', title: 'PayPal'),
          ],
          initialPaymentMethodId: 'paypal',
          onPaymentMethodChanged: (id) => selectedMethod = id,
        ),
      );

      await tester.tap(find.text('Credit Card'));
      await tester.pump();

      expect(selectedMethod, 'card');
    });

    testWidgets(
      'does not fire onPaymentMethodChanged if same method is tapped',
      (WidgetTester tester) async {
        int callCount = 0;
        await tester.pumpWidget(
          buildPayment(
            paymentMethods: [
              const RefractionPaymentMethod(id: 'card', title: 'Credit Card'),
              const RefractionPaymentMethod(id: 'paypal', title: 'PayPal'),
            ],
            initialPaymentMethodId: 'card',
            onPaymentMethodChanged: (id) => callCount++,
          ),
        );

        await tester.tap(find.text('Credit Card'));
        await tester.pump();

        expect(callCount, 0);
      },
    );

    testWidgets('calls onSubmit when submit button is pressed', (
      WidgetTester tester,
    ) async {
      bool submitted = false;
      await tester.pumpWidget(buildPayment(onSubmit: () => submitted = true));

      await tester.tap(find.byType(RefractionButton));
      await tester.pump();

      expect(submitted, isTrue);
    });

    testWidgets('disables submit button when isProcessing is true', (
      WidgetTester tester,
    ) async {
      bool submitted = false;
      await tester.pumpWidget(
        buildPayment(onSubmit: () => submitted = true, isProcessing: true),
      );

      await tester.tap(find.byType(RefractionButton));
      await tester.pump();

      expect(submitted, isFalse);
    });

    testWidgets('renders CircularProgressIndicator when isProcessing is true', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildPayment(isProcessing: true));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('does not render error text if null', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildPayment(errorText: null));

      expect(findLineIcon(RefractionIcons.errorCircle), findsNothing);
    });

    testWidgets('renders error text if provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildPayment(errorText: 'Payment failed. Please try again.'),
      );

      expect(find.text('Payment failed. Please try again.'), findsOneWidget);
      expect(findLineIcon(RefractionIcons.errorCircle), findsOneWidget);
    });
  });

  group('RefractionPayment - Extensive Edge Cases', () {
    testWidgets('handles 50 items smoothly', (WidgetTester tester) async {
      final items = List.generate(
        50,
        (i) => RefractionPaymentItem(id: '$i', name: 'Item $i', price: 1.0),
      );

      await tester.pumpWidget(buildPayment(items: items));

      expect(find.text('Item 0'), findsOneWidget);
      // Items might be off screen depending on the list, but it's a Column, so it will overflow if not scrollable.
      // We don't have SingleChildScrollView in buildPayment, so it might overflow, but we can just check if widget is built.
    });

    testWidgets('handles negative quantities or prices (refunds)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(id: '1', name: 'Purchase', price: 50.0),
            const RefractionPaymentItem(
              id: '2',
              name: 'Discount',
              price: -10.0,
            ),
          ],
        ),
      );

      expect(find.text('\$-10.00'), findsOneWidget);
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('\$40.00'), findsWidgets); // Total + button
    });

    testWidgets('handles zero prices correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(
              id: '1',
              name: 'Free Trial',
              price: 0.0,
            ),
          ],
        ),
      );

      expect(find.text('\$0.00'), findsWidgets);
    });

    testWidgets('calculates tax accurately with negative subtotals', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildPayment(
          items: [
            const RefractionPaymentItem(id: '1', name: 'Refund', price: -50.0),
          ],
          taxAmount: -5.0,
        ),
      );

      // -50 subtotal + -5 tax = -55
      expect(find.text('\$-55.00'), findsWidgets);
    });

    testWidgets(
      'updates selected payment method gracefully when paymentMethods change',
      (WidgetTester tester) async {
        String? selectedMethod;

        final methods1 = [
          const RefractionPaymentMethod(id: 'method1', title: 'Method 1'),
          const RefractionPaymentMethod(id: 'method2', title: 'Method 2'),
        ];
        final methods2 = [
          const RefractionPaymentMethod(id: 'method3', title: 'Method 3'),
          const RefractionPaymentMethod(id: 'method4', title: 'Method 4'),
        ];

        final GlobalKey stateKey = GlobalKey();

        Widget buildTestPayment(List<RefractionPaymentMethod> methods) {
          return MaterialApp(
            home: Scaffold(
              body: RefractionTheme(
                data: RefractionThemeData.fintechDark(),
                child: SingleChildScrollView(
                  child: RefractionPayment(
                    key: stateKey,
                    items: const [],
                    paymentMethods: methods,
                    onPaymentMethodChanged: (id) => selectedMethod = id,
                  ),
                ),
              ),
            ),
          );
        }

        await tester.pumpWidget(buildTestPayment(methods1));

        await tester.tap(find.text('Method 2'));
        await tester.pump();
        expect(selectedMethod, 'method2');

        // Now update the methods list so 'method2' is no longer present
        await tester.pumpWidget(buildTestPayment(methods2));

        // Tap Method 4 so we change it from the defaulted Method 3
        await tester.tap(find.text('Method 4'));
        await tester.pump();

        expect(selectedMethod, 'method4');
      },
    );

    for (int i = 1; i <= 20; i++) {
      testWidgets('Parametrized item test: $i item(s)', (
        WidgetTester tester,
      ) async {
        final items = List.generate(
          i,
          (index) => RefractionPaymentItem(
            id: 'id_$index',
            name: 'Item $index',
            price: 10.0,
          ),
        );

        await tester.pumpWidget(buildPayment(items: items));
        expect(find.text('\$${(i * 10).toStringAsFixed(2)}'), findsWidgets);
      });
    }

    testWidgets('Custom submit button text', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildPayment(
          submitButtonText: 'Confirm Purchase',
          items: [
            const RefractionPaymentItem(id: '1', name: 'Test', price: 10.0),
          ],
        ),
      );

      expect(find.text('Confirm Purchase - \$10.00'), findsOneWidget);
    });

    testWidgets('currency symbol combinations', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildPayment(
          currencySymbol: '£',
          items: [
            const RefractionPaymentItem(id: '1', name: 'Test', price: 50.0),
          ],
          taxAmount: 5.0,
        ),
      );

      expect(find.text('£50.00'), findsWidgets);
      expect(find.text('£5.00'), findsOneWidget);
      expect(find.text('£55.00'), findsWidgets); // Total
    });
  });

  RefractionPayment checkout({
    ValueChanged<String>? onMethod,
    VoidCallback? onSubmit,
    String? error,
    bool processing = false,
    RefractionPaymentStyle? style,
  }) => RefractionPayment(
    items: const [
      RefractionPaymentItem(
        id: 'plan',
        name: 'Team plan',
        description: 'Billed every month',
        price: 12,
        quantity: 3,
      ),
      RefractionPaymentItem(id: 'setup', name: 'Setup', price: 20),
    ],
    taxAmount: 4.5,
    shippingAmount: 5,
    paymentMethods: const [
      RefractionPaymentMethod(
        id: 'card',
        title: 'Card',
        description: 'Ends in 4242',
        icon: Icon(Icons.credit_card),
      ),
      RefractionPaymentMethod(id: 'bank', title: 'Bank transfer'),
      RefractionPaymentMethod(id: 'invoice', title: 'Invoice'),
    ],
    onPaymentMethodChanged: onMethod,
    onSubmit: onSubmit ?? () {},
    errorText: error,
    isProcessing: processing,
    style: style,
  );

  Widget page(Widget child, {RefractionThemeData? theme}) =>
      themed(SingleChildScrollView(child: child), theme: theme);

  /// The box around the method called [name].
  AnimatedContainer method(WidgetTester tester, String name) =>
      drawnBox(tester, find.text(name));

  expectReadableInEveryTheme(
    'a checkout, and one that failed',
    () => Column(
      spacing: 24,
      children: [
        checkout(),
        checkout(error: 'Your card was declined.'),
      ],
    ),
    size: const Size(480, 1800),
  );

  testWidgets('says how many of an item there are, and only then', (
    tester,
  ) async {
    await tester.pumpWidget(page(checkout()));
    expect(find.text(r'3 × $12.00'), findsOneWidget);
    expect(find.textContaining('×'), findsOneWidget);
  });

  testWidgets('its items stand as far apart as its style says', (tester) async {
    Future<double> room([RefractionPaymentStyle? style]) async {
      await tester.pumpWidget(
        page(
          RefractionPayment(
            items: const [
              RefractionPaymentItem(id: 'a', name: 'Plan', price: 10),
              RefractionPaymentItem(id: 'b', name: 'Seats', price: 5),
            ],
            style: style,
          ),
        ),
      );
      return tester.getRect(find.text('Seats')).top -
          tester.getRect(find.text('Plan')).bottom;
    }

    expect(await room(), 12);
    expect(await room(const RefractionPaymentStyle(itemSpacing: 30)), 30);
  });

  testWidgets('its words and amounts are written in your own way', (
    tester,
  ) async {
    await tester.pumpWidget(
      page(
        RefractionPayment(
          items: const [
            RefractionPaymentItem(id: 'a', name: 'Plan', price: 10),
          ],
          taxAmount: 2,
          shippingAmount: 3,
          paymentMethods: const [
            RefractionPaymentMethod(id: 'card', title: 'Karte'),
          ],
          submitButtonText: 'Zahlen',
          formatAmount: (amount) =>
              '${amount.toStringAsFixed(2).replaceAll('.', ',')} €',
          labels: const RefractionPaymentLabels(
            orderSummary: 'Übersicht',
            paymentMethod: 'Zahlungsart',
            subtotal: 'Zwischensumme',
            tax: 'Steuer',
            shipping: 'Versand',
            total: 'Summe',
          ),
        ),
      ),
    );
    for (final word in [
      'Übersicht',
      'Zahlungsart',
      'Zwischensumme',
      'Steuer',
      'Versand',
      'Summe',
      '2,00 €',
      '15,00 €',
      'Zahlen - 15,00 €',
    ]) {
      expect(find.text(word), findsOneWidget, reason: word);
    }
  });

  group('RefractionPaymentCard', () {
    Widget card({
      bool enabled = true,
      VoidCallback? onPay,
      RefractionPaymentStyle? style,
    }) => RefractionPaymentCard(
      title: 'Payment details',
      description: 'Enter your card.',
      enabled: enabled,
      style: style,
      footer: [
        RefractionButton(onPressed: onPay ?? () {}, child: const Text('Pay')),
        const Text('Cancel at any time.'),
      ],
      children: const [Text('Number'), Text('Expiry')],
    );

    Container surface(WidgetTester tester) => tester.widget<Container>(
      find
          .descendant(
            of: find.byType(RefractionPaymentCard),
            matching: find.byType(Container),
          )
          .first,
    );

    expectReadableInEveryTheme(
      'a card around a checkout',
      () => RefractionPaymentCard(
        title: 'Checkout',
        description: 'Pay by card or by transfer.',
        children: [checkout()],
      ),
      size: const Size(480, 1200),
    );

    testWidgets('stands its parts apart as on the web', (tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(page(card()));
      double above(String text) => tester.getTopLeft(find.text(text)).dy;
      double below(String text) => tester.getBottomLeft(find.text(text)).dy;
      final box = tester.getRect(
        find.byWidgetPredicate((widget) => widget == surface(tester)),
      );
      expect(box.width, 448);
      expect(above('Enter your card.') - below('Payment details'), 6);
      expect(above('Number') - below('Enter your card.'), 24);
      expect(above('Expiry') - below('Number'), 16);
      expect(
        tester.getTopLeft(find.byType(RefractionButton)).dy - below('Expiry'),
        24,
      );
      expect(
        above('Cancel at any time.') -
            tester.getBottomLeft(find.byType(RefractionButton)).dy,
        12,
      );
      expect(
        tester.getSemantics(find.text('Payment details')),
        isSemantics(isHeader: true),
      );
    });

    testWidgets('lets nobody pay a second time while it is not enabled', (
      tester,
    ) async {
      var paid = 0;
      await tester.pumpWidget(page(card(onPay: () => paid++)));
      await tester.tap(find.text('Pay'));
      expect(paid, 1);

      await tester.pumpWidget(page(card(enabled: false, onPay: () => paid++)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pay'), warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(paid, 1);
      expect(
        tester
            .widget<AnimatedOpacity>(find.byType(AnimatedOpacity).first)
            .opacity,
        lessThan(1),
      );
    });

    testWidgets('takes every part of its look from its style', (tester) async {
      await tester.pumpWidget(
        page(
          card(
            enabled: false,
            style: const RefractionPaymentStyle(
              background: Color(0xFF112233),
              borderColor: Color(0xFF445566),
              borderWidth: 3,
              borderRadius: BorderRadius.all(Radius.circular(28)),
              shadow: [],
              padding: EdgeInsets.all(32),
              width: 300,
              disabledOpacity: 0.25,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final decoration = surface(tester).decoration! as BoxDecoration;
      expect(decoration.color, const Color(0xFF112233));
      expect(
        decoration.border,
        Border.all(color: const Color(0xFF445566), width: 3),
      );
      expect(decoration.borderRadius, BorderRadius.circular(28));
      expect(decoration.boxShadow, isEmpty);
      expect(
        tester
            .getSize(
              find.byWidgetPredicate((widget) => widget == surface(tester)),
            )
            .width,
        300,
      );
      expect(
        tester
            .widget<AnimatedOpacity>(find.byType(AnimatedOpacity).first)
            .opacity,
        0.25,
      );
    });
  });

  testWidgets('stops at the methods once, and the arrow keys choose', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(page(checkout(onMethod: chosen.add)));
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(chosen, ['bank']);
    await press(tester, LogicalKeyboardKey.end);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(chosen, ['bank', 'invoice', 'card']);

    // On to the button.
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(chosen, hasLength(3));
  });

  testWidgets('a chosen method takes no more room than the others', (
    tester,
  ) async {
    await tester.pumpWidget(page(checkout()));
    final before = tester.getRect(find.text('Bank transfer'));
    await tester.tap(find.text('Bank transfer'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Bank transfer')), before);
    final colors = RefractionThemeData.minimalLight().colors;
    expect(ring(method(tester, 'Bank transfer'))?.color, colors.primary);
    expect(ring(method(tester, 'Invoice')), isNull);
  });

  testWidgets('a method lights up under the pointer', (tester) async {
    await tester.pumpWidget(page(checkout()));
    final before = look(method(tester, 'Invoice')).color;
    await hover(tester, find.text('Invoice'));
    expect(look(method(tester, 'Invoice')).color, isNot(before));
  });

  testWidgets('tells a screen reader what costs how much, and which method is '
      'chosen', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(page(checkout()));
    expect(
      tester.getSemantics(find.text('Setup')),
      isSemantics(label: 'Setup\n\$20.00'),
    );
    expect(
      tester.getSemantics(find.text('Order Summary')),
      isSemantics(isHeader: true),
    );
    expect(
      tester.getSemantics(find.text('Card')),
      isSemantics(
        label: 'Card\nEnds in 4242',
        isInMutuallyExclusiveGroup: true,
        hasCheckedState: true,
        isChecked: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Invoice')),
      isSemantics(isInMutuallyExclusiveGroup: true, isChecked: false),
    );
    semantics.dispose();
  });

  testWidgets('its style comes before the theme\'s, which comes before the '
      'tokens', (tester) async {
    const mine = Color(0xFF102030);
    const themes = Color(0xFF405060);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionPaymentStyle(
          methodBackground: themes,
          methodBorderColor: themes,
          totalStyle: TextStyle(color: themes),
        ),
      ],
    );
    await tester.pumpWidget(
      page(
        checkout(style: const RefractionPaymentStyle(methodBackground: mine)),
        theme: data,
      ),
    );
    expect(look(method(tester, 'Invoice')).color, mine);
    expect(outline(method(tester, 'Invoice')).color, themes);
    expect(tester.widget<Text>(find.text('Total')).style!.color, themes);
    // A hover color left out follows the fill that was set.
    await hover(tester, find.text('Invoice'));
    expect(look(method(tester, 'Invoice')).color, mine);
  });

  testWidgets('a card that is not enabled is neither read nor animated '
      'under reduced motion', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: RefractionPaymentCard(title: 'Checkout', enabled: false),
        ),
        width: 400,
      ),
    );
    expect(find.bySemanticsLabel('Checkout'), findsNothing);
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).duration,
      Duration.zero,
    );
    handle.dispose();
  });

  testWidgets('long words at twice the text size fit a narrow screen, right '
      'to left too', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        themed(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: const SingleChildScrollView(
                child: RefractionPayment(
                  items: [
                    RefractionPaymentItem(
                      id: '1',
                      name: 'A plan with a very long name that has to wrap',
                      description: 'Billed every month until it is cancelled',
                      price: 12.5,
                    ),
                  ],
                  paymentMethods: [
                    RefractionPaymentMethod(
                      id: 'bank',
                      title: 'A transfer from your bank account',
                    ),
                  ],
                ),
              ),
            ),
          ),
          direction: direction,
          width: 320,
        ),
      );
      expect(tester.takeException(), isNull, reason: '$direction');
    }
  });
}
