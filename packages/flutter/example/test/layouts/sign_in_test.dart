import 'package:example/layouts/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _phone = Size(390, 844);
const _desktop = Size(1280, 800);

Future<void> _show(
  WidgetTester tester, {
  Size size = _desktop,
  RefractionThemeData? theme,
  SignInLayoutState state = SignInLayoutState.ready,
  SignInLayoutView view = SignInLayoutView.signIn,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RefractionTheme(
      data: theme ?? RefractionThemeData.refractionLight(),
      child: MaterialApp(
        home: SignInLayout(state: state, view: view),
      ),
    ),
  );
  await tester.pump();
}

/// The text field under a label.
Finder _field(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is RefractionField && widget.label == label,
  ),
  matching: find.byType(TextField),
);

Finder get _codeBoxes => find.descendant(
  of: find.byType(RefractionOtpInput),
  matching: find.byType(TextField),
);

String _textOf(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

bool _hasFocus(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).focusNode!.hasFocus;

/// Presses, and draws what follows from it.
Future<void> _press(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pump();
  await tester.pump();
}

/// Lets the time pass that the sample service takes to answer.
Future<void> _answer(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump();
}

/// A code that is pasted, or filled in by the phone, arrives in the first box.
Future<void> _enterCode(WidgetTester tester, String code) async {
  await tester.enterText(_codeBoxes.first, code);
  await tester.pump();
  await _answer(tester);
}

void main() {
  final themes = {
    'light': RefractionThemeData.refractionLight(),
    'dark': RefractionThemeData.refractionDark(),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final size in [_phone, _desktop]) {
      final where = '${size.width.round()} px in $name';

      for (final view in SignInLayoutView.values) {
        testWidgets('${view.name} fits $where', (tester) async {
          await _show(tester, size: size, theme: theme, view: view);
          expect(tester.takeException(), isNull);
          expect(find.text('Larkmere'), findsOneWidget);
        });
      }

      for (final state in SignInLayoutState.values) {
        testWidgets('the ${state.name} state fits $where', (tester) async {
          await _show(tester, size: size, theme: theme, state: state);
          expect(tester.takeException(), isNull);
          expect(find.text('Sign in to Larkmere'), findsOneWidget);
        });
      }
    }
  }

  testWidgets('signs in and says where the person lands', (tester) async {
    await _show(tester);
    await tester.enterText(_field('Email'), 'sam@example.com');
    await tester.enterText(_field('Password'), 'a long enough secret');
    await _press(tester, 'Sign in');
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RefractionButton &&
            widget.isLoading &&
            widget.semanticLabel == 'Signing in…',
      ),
      findsOneWidget,
    );
    await _answer(tester);
    expect(find.text('You are signed in'), findsOneWidget);
    expect(
      find.text('Next you see Spring launch plan, the page you asked for.'),
      findsOneWidget,
    );
  });

  testWidgets('says what is missing and goes to the first wrong field', (
    tester,
  ) async {
    await _show(tester);
    await _press(tester, 'Sign in');
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(_hasFocus(tester, _field('Email')), isTrue);

    await tester.enterText(_field('Email'), 'sam');
    await tester.pump();
    expect(find.text('Enter your email address'), findsNothing);
  });

  testWidgets('refuses without telling which was wrong, and keeps the email', (
    tester,
  ) async {
    await _show(tester);
    await tester.enterText(_field('Email'), 'sam@example.com');
    await tester.enterText(_field('Password'), 'wrong');
    await _press(tester, 'Sign in');
    await _answer(tester);
    expect(
      find.textContaining('The email or password is not right.'),
      findsOneWidget,
    );
    expect(_textOf(tester, _field('Email')), 'sam@example.com');
    expect(_textOf(tester, _field('Password')), isEmpty);
    expect(_hasFocus(tester, _field('Password')), isTrue);
  });

  testWidgets('signs in with a code, and empties the boxes after a wrong one', (
    tester,
  ) async {
    await _show(tester, size: _phone);
    await tester.enterText(_field('Email'), 'sam@example.com');
    await _press(tester, 'Email me a code');
    await _answer(tester);
    expect(
      find.textContaining(
        'If sam@example.com has an account, a 6-digit code is on its way.',
        findRichText: true,
      ),
      findsOneWidget,
    );

    await _enterCode(tester, '000000');
    expect(find.textContaining('That code is not right.'), findsOneWidget);
    expect(_textOf(tester, _codeBoxes.first), isEmpty);
    expect(_hasFocus(tester, _codeBoxes.first), isTrue);

    await _enterCode(tester, '482913');
    expect(find.text('You are signed in'), findsOneWidget);
  });

  testWidgets('sends another code only after a wait, longer the next time', (
    tester,
  ) async {
    await _show(tester, view: SignInLayoutView.code);
    expect(find.text('Send a new code in 0:30'), findsOneWidget);
    await _press(tester, 'Send a new code in 0:30');
    await _answer(tester);
    expect(find.textContaining('New code sent.'), findsNothing);

    await tester.pump(const Duration(seconds: 30));
    await _press(tester, 'Send a new code');
    await _answer(tester);
    expect(find.textContaining('New code sent.'), findsOneWidget);
    expect(find.text('Send a new code in 1:00'), findsOneWidget);
  });

  testWidgets('creates an account behind a code', (tester) async {
    await _show(tester, size: _phone);
    await _press(tester, 'Create an account');
    await tester.enterText(_field('Email'), 'new@example.com');
    await tester.enterText(_field('Password'), 'short');
    await _press(tester, 'Create account');
    expect(find.text('Use at least 12 characters'), findsOneWidget);

    await tester.enterText(_field('Password'), 'a long enough secret');
    await _press(tester, 'Create account');
    await _answer(tester);
    await _enterCode(tester, '482913');
    expect(find.text('Your account is ready'), findsOneWidget);
  });

  testWidgets('goes from a forgotten password over a code to a new one', (
    tester,
  ) async {
    await _show(tester);
    await tester.enterText(_field('Email'), 'sam@example.com');
    await _press(tester, 'Forgot password?');
    expect(_textOf(tester, _field('Email')), 'sam@example.com');
    await _press(tester, 'Send code');
    await _answer(tester);
    await _enterCode(tester, '482913');
    expect(find.text('Choose a new password'), findsOneWidget);

    await tester.enterText(_field('New password'), 'a long enough secret');
    await _press(tester, 'Save and sign in');
    await _answer(tester);
    expect(find.text('You are signed in'), findsOneWidget);
  });
}
