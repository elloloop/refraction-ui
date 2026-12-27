import 'package:example/layouts/step_by_step.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _phone = Size(390, 844);
const _desktop = Size(1280, 900);

final _themes = {
  'light': RefractionThemeData.minimalLight(),
  'dark': RefractionThemeData.minimalDark(),
};

Future<void> _show(
  WidgetTester tester, {
  StepByStepState state = StepByStepState.ready,
  Size size = _phone,
  RefractionThemeData? theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final data = theme ?? RefractionThemeData.minimalLight();
  await tester.pumpWidget(
    RefractionTheme(
      data: data,
      child: MaterialApp(
        home: RefractionTheme(
          data: data,
          child: StepByStepLayout(state: state),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _press(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

/// From the first step to the review, with a drop-off.
Future<void> _answerAll(
  WidgetTester tester, {
  String reason = 'I no longer need it',
  String offer = 'Refund to my card',
}) async {
  await _press(tester, 'Trail backpack, 28 L');
  await _press(tester, 'Enamel mugs, set of 2');
  await _press(tester, 'Continue');
  await _press(tester, reason);
  await _press(tester, 'Continue');
  await _press(tester, offer);
  await _press(tester, 'Continue');
  await _press(tester, 'Drop it off at a parcel shop');
  await _press(tester, 'Continue');
}

void main() {
  for (final MapEntry(key: mode, value: theme) in _themes.entries) {
    for (final size in [_phone, _desktop]) {
      for (final (state, text) in [
        (StepByStepState.ready, 'What are you sending back?'),
        (StepByStepState.empty, 'Nothing on this order can be returned'),
        (StepByStepState.error, 'We couldn’t book the return'),
      ]) {
        testWidgets('${state.name} fits ${size.width.toInt()} in $mode', (
          tester,
        ) async {
          await _show(tester, state: state, size: size, theme: theme);
          expect(tester.takeException(), isNull);
          expect(find.text(text), findsOneWidget);
        });
      }

      testWidgets('loading fits ${size.width.toInt()} in $mode', (
        tester,
      ) async {
        await _show(
          tester,
          state: StepByStepState.loading,
          size: size,
          theme: theme,
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(RefractionSkeleton), findsWidgets);
        expect(find.text('Continue'), findsNothing);
      });

      testWidgets('every step fits ${size.width.toInt()} in $mode', (
        tester,
      ) async {
        await _show(tester, size: size, theme: theme);
        await _answerAll(tester);
        expect(find.text('Check your return'), findsOneWidget);
        await _press(tester, 'Book the return');
        await tester.pumpAndSettle(const Duration(seconds: 1));
        expect(find.text('Your return is booked'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('books the return and says what happens next', (tester) async {
    await _show(tester);
    await _answerAll(tester);
    expect(find.text('You get back'), findsOneWidget);
    expect(find.text(r'$101.50'), findsOneWidget);

    await tester.ensureVisible(find.text('Book the return'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book the return'));
    await tester.pump();
    expect(find.text('Your return is booked'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Your return is booked'), findsOneWidget);
    expect(find.textContaining('R-20418'), findsOneWidget);
    expect(find.text('Pack the 2 items in one parcel'), findsOneWidget);
    expect(find.text('Drop it off by 28 March'), findsOneWidget);
    expect(find.text(r'Get $101.50 back'), findsOneWidget);
  });

  testWidgets('checks a step when it is left', (tester) async {
    await _show(tester);
    expect(find.text('Choose at least one item.'), findsNothing);
    await _press(tester, 'Continue');
    expect(find.text('Choose at least one item.'), findsOneWidget);
    expect(find.text('What are you sending back?'), findsOneWidget);

    await _press(tester, 'Wool socks');
    expect(find.text('Choose at least one item.'), findsNothing);
    await _press(tester, 'Continue');
    await _press(tester, 'It arrived damaged or faulty');
    await _press(tester, 'Continue');
    expect(
      find.text('Say what is wrong with it. One sentence is enough.'),
      findsOneWidget,
    );
  });

  testWidgets('a pickup asks for a time and a phone number', (tester) async {
    await _show(tester);
    await _press(tester, 'Wool socks');
    await _press(tester, 'Continue');
    await _press(tester, 'It is not what I ordered');
    await _press(tester, 'Continue');
    await _press(tester, 'Send me the same again');
    await _press(tester, 'Continue');
    await _press(tester, 'Have it picked up');
    await _press(tester, 'Continue');
    expect(find.text('Choose a time for the pickup.'), findsOneWidget);
    expect(
      find.text('Enter a phone number with at least 8 digits.'),
      findsOneWidget,
    );

    await _press(tester, 'Choose a time');
    await _press(tester, 'Thursday 19 March, 9:00 to 13:00');
    await tester.enterText(find.byType(EditableText), '555 010 4477');
    await tester.pumpAndSettle();
    await _press(tester, 'Continue');
    expect(find.text('Check your return'), findsOneWidget);
    expect(find.textContaining('Phone 555 010 4477'), findsOneWidget);
  });

  testWidgets('goes back without losing answers', (tester) async {
    await _show(tester);
    await _press(tester, 'Enamel mugs, set of 2');
    await _press(tester, 'Continue');
    await _press(tester, 'Back');
    expect(find.text('Back'), findsNothing);
    expect(
      [
        for (final box in tester.widgetList<RefractionCheckbox>(
          find.byType(RefractionCheckbox),
        ))
          box.value,
      ],
      [false, true, false, false],
    );
  });

  testWidgets('the system’s Back goes one step back', (tester) async {
    await _show(tester);
    await _press(tester, 'Wool socks');
    await _press(tester, 'Continue');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('What are you sending back?'), findsOneWidget);
  });

  testWidgets('asks again when a changed answer takes a later one away', (
    tester,
  ) async {
    await _show(tester);
    await _answerAll(
      tester,
      reason: 'It is not what I ordered',
      offer: 'Send me the same again',
    );
    await tester.tap(find.text('Change').at(1));
    await tester.pumpAndSettle();
    await _press(tester, 'I no longer need it');
    await _press(tester, 'Continue');
    expect(find.textContaining('You had chosen a replacement'), findsOneWidget);

    await _press(tester, 'Store credit');
    await _press(tester, 'Save and review');
    expect(find.text('Check your return'), findsOneWidget);
  });

  testWidgets('opens a finished step from the list on a wide screen', (
    tester,
  ) async {
    await _show(tester, size: _desktop);
    await _press(tester, 'Review');
    expect(find.text('What are you sending back?'), findsOneWidget);

    await _press(tester, 'Wool socks');
    await _press(tester, 'Continue');
    expect(find.text('What is the reason for the return?'), findsOneWidget);
    await _press(tester, 'Items');
    expect(find.text('What are you sending back?'), findsOneWidget);
  });

  testWidgets('is left and resumed at the same step', (tester) async {
    await _show(tester);
    await _press(tester, 'Wool socks');
    await _press(tester, 'Continue');
    await _press(tester, 'It does not fit or suit me');
    await _press(tester, 'Save and exit');
    expect(find.text('Your return is saved'), findsOneWidget);
    expect(find.textContaining('step 2 of 5, Reason'), findsOneWidget);

    await _press(tester, 'Continue your return');
    expect(find.text('What is the reason for the return?'), findsOneWidget);
    await _press(tester, 'Continue');
    expect(find.text('What would you like instead?'), findsOneWidget);
  });

  testWidgets('keeps every answer when booking fails, and tries again', (
    tester,
  ) async {
    await _show(tester, state: StepByStepState.error);
    expect(find.text('Trail backpack, 28 L'), findsOneWidget);
    await _press(tester, 'Try again');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Your return is booked'), findsOneWidget);
  });
}
