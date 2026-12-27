import 'package:example/layouts/plans_and_billing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

Future<void> show(
  WidgetTester tester, {
  PlansAndBillingState state = PlansAndBillingState.ready,
  double width = 1280,
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RefractionTheme(
      data: dark ? RefractionThemeData.dark() : RefractionThemeData.light(),
      child: MaterialApp(home: PlansAndBillingLayout(state: state)),
    ),
  );
  await tester.pump();
}

Finder button(String label) => find.widgetWithText(RefractionButton, label);

/// Presses the last button with this label: the one in the dialog, when a
/// dialog is open.
Future<void> press(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pump();
  // The dialog opens, or the server answers and the dialog closes.
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
}

void main() {
  for (final width in [390.0, 768.0, 1280.0]) {
    for (final dark in [false, true]) {
      for (final state in PlansAndBillingState.values) {
        testWidgets('fits ${width.toInt()} px, ${dark ? 'dark' : 'light'}, '
            '${state.name}', (tester) async {
          await show(tester, state: state, width: width, dark: dark);
          expect(tester.takeException(), isNull);
          expect(find.text('Plan and billing'), findsOneWidget);
          expect(find.text('Invoices'), findsOneWidget);
        });
      }
    }

    testWidgets('fits the plans and every dialog in ${width.toInt()} px', (
      tester,
    ) async {
      await show(tester, width: width);
      for (final (open, close) in [
        ('Change seats', 'Keep 8 seats'),
        ('Change card', 'Cancel'),
        ('Cancel plan', 'Keep Team'),
      ]) {
        await press(tester, open);
        expect(find.text(close), findsOneWidget);
        await press(tester, close);
        expect(find.text(close), findsNothing);
      }
      await press(tester, 'Change plan');
      for (final plan in ['Switch to Basic', 'Switch to Business']) {
        await press(tester, plan);
        expect(find.text('Paid with'), findsOneWidget);
        await press(tester, 'Cancel');
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('says what a larger plan costs before it changes', (
    tester,
  ) async {
    await show(tester);
    await press(tester, 'Change plan');
    await press(tester, 'Switch to Business');
    expect(find.text(r'$48.00'), findsOneWidget);
    expect(find.text(r'$192.00 a month'), findsOneWidget);

    await press(tester, r'Pay $48.00 and switch');
    expect(
      find.textContaining(r'$48.00 was charged to the card ending in 4242'),
      findsOneWidget,
    );
    expect(find.text(r'$192.00'), findsOneWidget);
    expect(find.text('No limit on Business'), findsOneWidget);
    expect(find.textContaining('INV-1043'), findsOneWidget);
  });

  testWidgets('starts a smaller plan at the renewal, and takes it back', (
    tester,
  ) async {
    await show(tester);
    await press(tester, 'Change plan');
    await press(tester, 'Switch to Basic');
    expect(find.text(r'$0.00'), findsOneWidget);
    expect(find.textContaining('Basic includes 20 GB'), findsOneWidget);
    await press(tester, 'Switch on 1 March 2027');
    expect(find.text(r'$48.00'), findsOneWidget);

    await press(tester, 'Undo this change');
    expect(find.textContaining('You stay on Team'), findsOneWidget);
    expect(button('Undo this change'), findsNothing);
  });

  testWidgets('takes the days left off the price of a year', (tester) async {
    await show(tester);
    await press(tester, 'Change plan');
    await press(tester, 'Yearly');
    await press(tester, 'Switch to yearly');
    expect(find.text(r'$912.00'), findsOneWidget);
    expect(find.text(r'$960.00 a year'), findsOneWidget);
  });

  testWidgets('goes back from the plans to the overview', (tester) async {
    await show(tester);
    await press(tester, 'Change plan');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(button('Change plan'), findsOneWidget);
  });

  testWidgets('sells seats, but never fewer than are in use', (tester) async {
    await show(tester);
    await press(tester, 'Change seats');
    await tester.enterText(find.byType(EditableText), '6');
    await tester.pump();
    expect(find.textContaining('7 members use a seat'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), '7');
    await tester.pump();
    expect(button('Remove 1 seat on 1 March 2027'), findsOneWidget);

    for (var more = 0; more < 2; more++) {
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
    }
    await press(tester, r'Pay $6.00 and add 1 seat');
    expect(find.text('7 of 9'), findsOneWidget);
  });

  testWidgets('changes the card without charging it', (tester) async {
    await show(tester);
    await press(tester, 'Change card');
    expect(find.byType(EditableText), findsNothing);
    await press(tester, 'Save card');
    expect(find.textContaining('Nothing was charged today'), findsOneWidget);
    expect(find.textContaining('Card ending in 1881'), findsOneWidget);
  });

  testWidgets('cancels in one step, and resumes', (tester) async {
    await show(tester);
    await press(tester, 'Cancel plan');
    await press(tester, 'Cancel plan');
    expect(find.text('Nothing due'), findsOneWidget);
    expect(button('Cancel plan'), findsNothing);

    await press(tester, 'Resume plan');
    expect(button('Cancel plan'), findsOneWidget);
  });

  testWidgets('opens an invoice', (tester) async {
    await show(tester);
    final open = find.byIcon(Icons.receipt_long_outlined).first;
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.text('Invoice INV-1042'), findsOneWidget);
  });

  testWidgets('starts a plan from a trial that has no card', (tester) async {
    await show(tester, state: PlansAndBillingState.empty);
    expect(find.text('No invoices yet'), findsOneWidget);
    expect(button('Cancel plan'), findsNothing);
    await press(tester, 'Choose a plan');
    await press(tester, 'Choose Team');
    await press(tester, r'Pay $24.00 and start');
    expect(find.textContaining('Card ending in 1881'), findsOneWidget);
    expect(find.text('No invoices yet'), findsNothing);
  });

  group('when a payment failed', () {
    testWidgets('says why the plan waits, and lets people leave', (
      tester,
    ) async {
      await show(tester, state: PlansAndBillingState.error);
      expect(
        find.text('Your February payment did not go through'),
        findsOneWidget,
      );
      expect(
        tester.widget<RefractionButton>(button('Change plan')).onPressed,
        isNull,
      );
      expect(
        find.text('You can change plan once the February invoice is paid.'),
        findsOneWidget,
      );
      expect(
        tester.widget<RefractionButton>(button('Cancel plan')).onPressed,
        isNotNull,
      );
    });

    testWidgets('says that the card was declined again', (tester) async {
      await show(tester, state: PlansAndBillingState.error);
      await press(tester, 'Try this card again');
      expect(
        find.textContaining('declined the card ending in 4242 again'),
        findsOneWidget,
      );
    });

    testWidgets('is paid with another card', (tester) async {
      await show(tester, state: PlansAndBillingState.error);
      await press(tester, 'Change card');
      await press(tester, r'Save card and pay $96.00');
      expect(
        find.textContaining('The February invoice is paid'),
        findsOneWidget,
      );
      expect(
        tester.widget<RefractionButton>(button('Change plan')).onPressed,
        isNotNull,
      );
    });

    testWidgets('loads only the invoices again', (tester) async {
      await show(tester, state: PlansAndBillingState.error);
      expect(find.text('Invoices could not be loaded'), findsOneWidget);
      final retry = button('Try again');
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('Unpaid'), findsOneWidget);
    });
  });
}
