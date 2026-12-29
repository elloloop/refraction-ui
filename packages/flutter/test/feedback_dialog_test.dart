import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'opened.dart';
import 'theme_sweep.dart';

void main() {
  expectReadableInEveryTheme(
    'a feedback form',
    () => Opened(
      (context) => RefractionFeedbackDialog.show(
        context: context,
        description: 'What works, and what gets in the way?',
      ),
    ),
  );

  testWidgets('the words of thanks are readable in every theme', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(name),
          home: RefractionTheme(
            data: data,
            child: const Scaffold(body: RefractionFeedbackDialog()),
          ),
        ),
      );
      await tester.enterText(
        find.byKey(const Key('feedback-comment-input')),
        'Good',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('feedback-submit-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('feedback-success-message')), findsOneWidget);
      final result = await textContrastGuideline.evaluate(tester);
      expect(result.passed, isTrue, reason: '$name: ${result.reason}');
    }
    handle.dispose();
  });

  testWidgets('its style beats the theme\'s dialogs, which beat the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const kind = Color(0xFF223344);
    const dialogs = Color(0xFF445566);
    Future<Material> box(
      List<RefractionComponentStyle<dynamic>> styles, [
      RefractionFeedbackDialogStyle? style,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light().copyWith(componentStyles: styles),
            child: Scaffold(body: RefractionFeedbackDialog(style: style)),
          ),
        ),
      );
      return tester
          .widgetList<Material>(
            find.descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            ),
          )
          .firstWhere((material) => material.color != Colors.transparent);
    }

    const branded = RefractionDialogStyle(
      background: dialogs,
      borderRadius: BorderRadius.zero,
      borderWidth: 0,
    );
    expect(
      (await box(const [])).color,
      RefractionThemeData.light().colors.popover,
    );
    expect((await box(const [branded])).color, dialogs);
    final own2 = await box(const [
      branded,
      RefractionFeedbackDialogStyle(
        dialog: RefractionDialogStyle(background: kind),
      ),
    ]);
    expect(own2.color, kind);
    expect(own2.shape, const RoundedRectangleBorder());
    expect(
      (await box(
        const [branded],
        const RefractionFeedbackDialogStyle(
          dialog: RefractionDialogStyle(background: own),
        ),
      )).color,
      own,
    );
  });

  testWidgets('Tab goes past the field that only a bot fills in', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: const Scaffold(body: RefractionFeedbackDialog()),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('feedback-email-input')));
    await tester.pump();
    FocusManager.instance.primaryFocus!.nextFocus();
    await tester.pump();
    final honeypot = tester.state<EditableTextState>(
      find.descendant(
        of: find.byKey(const Key('feedback-honeypot-input')),
        matching: find.byType(EditableText),
      ),
    );
    expect(honeypot.widget.focusNode.hasFocus, isFalse);
  });

  testWidgets('its fields scroll where a keyboard leaves little room', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 220);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: Opened(
              (context) => RefractionFeedbackDialog.show(context: context),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getBottomLeft(find.byKey(const Key('feedback-submit-button'))).dy,
      lessThan(480 - 220),
    );
  });

  Future<void> open(
    WidgetTester tester, {
    FutureOr<void> Function(RefractionFeedbackData data)? onSubmit,
    RefractionFeedbackDialogStyle? style,
    Size window = const Size(800, 600),
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Scaffold(
            body: Opened(
              (context) => RefractionFeedbackDialog.show(
                context: context,
                onSubmit: onSubmit,
                style: style,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final comment = find.byKey(const Key('feedback-comment-input'));
  final submit = find.byKey(const Key('feedback-submit-button'));
  final close = find.byKey(const Key('feedback-close-button'));

  testWidgets('the focus goes to the comment, then along with the feedback', (
    tester,
  ) async {
    var tries = 0;
    await open(
      tester,
      onSubmit: (_) => tries++ == 0 ? throw StateError('offline') : null,
    );
    EditableText field() => tester.widget<EditableText>(
      find.descendant(of: comment, matching: find.byType(EditableText)),
    );
    expect(field().focusNode.hasFocus, isTrue);

    await tester.enterText(comment, 'Search is slow');
    await tester.pump();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    const message = 'Your feedback could not be sent. Please try again.';
    expect(find.text(message), findsOneWidget);
    expect(
      tester.takeAnnouncements().map((said) => said.message),
      contains(message),
    );
    expect(field().controller.text, 'Search is slow');
    final around = tester
        .widget<Focus>(
          find.ancestor(of: submit, matching: find.byType(Focus)).first,
        )
        .focusNode!;
    expect(around.hasFocus, isTrue);

    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text(message), findsNothing);
    expect(
      tester.takeAnnouncements().map((said) => said.message),
      contains('Thank you for your feedback!'),
    );
    expect(
      tester
          .widget<Focus>(
            find.ancestor(of: close, matching: find.byType(Focus)).first,
          )
          .focusNode!
          .hasFocus,
      isTrue,
    );
  });

  testWidgets('its fields have names, and the keyboard for an address', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    expect(find.bySemanticsLabel(RegExp('Feedback comment')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Email')), findsOneWidget);
    expect(
      tester
          .widget<RefractionInput>(
            find.byKey(const Key('feedback-email-input')),
          )
          .keyboardType,
      TextInputType.emailAddress,
    );
    handle.dispose();
  });

  testWidgets('keeps what was written until it is sent', (tester) async {
    final sent = <String>[];
    var sending = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => RefractionFeedbackDialog.show(
                  context: context,
                  onSubmit: (data) {
                    sent.add(data.comment);
                    return sending.future;
                  },
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    Future<void> show() async {
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    String written() => tester
        .widget<EditableText>(
          find.descendant(of: comment, matching: find.byType(EditableText)),
        )
        .controller
        .text;

    await show();
    await tester.enterText(comment, 'Search is slow');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(comment, findsNothing);
    await show();
    expect(written(), 'Search is slow');

    // It can be left while it is sent, and says so when shown again.
    await tester.tap(submit);
    await tester.pump();
    await tester.tap(find.byKey(const Key('feedback-cancel-button')));
    await tester.pumpAndSettle();
    expect(comment, findsNothing);
    await show();
    expect(find.text('Submitting...'), findsOneWidget);
    await tester.tap(find.byKey(const Key('feedback-cancel-button')));
    await tester.pumpAndSettle();

    // It fails while nothing shows it: the words are still there.
    sending.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    await show();
    expect(written(), 'Search is slow');
    // And that it could not be sent.
    expect(find.byKey(const Key('feedback-error-message')), findsOneWidget);

    sending = Completer<void>()..complete();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    await tester.tap(close);
    await tester.pumpAndSettle();
    await show();
    expect(written(), isEmpty);
    expect(sent, ['Search is slow', 'Search is slow']);

    // Who leaves while it is sent gets the thanks all the same.
    sending = Completer<void>();
    await tester.enterText(comment, 'Thanks');
    await tester.pump();
    await tester.tap(submit);
    await tester.pump();
    await tester.tap(find.byKey(const Key('feedback-cancel-button')));
    await tester.pumpAndSettle();
    sending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Thank you for your feedback!'), findsOneWidget);
    await tester.tap(close);
    await tester.pumpAndSettle();
    await show();
    expect(written(), isEmpty);
  });

  testWidgets('a send that ends while the dialog closes still says thanks', (
    tester,
  ) async {
    final sending = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => RefractionFeedbackDialog.show(
                  context: context,
                  onSubmit: (_) => sending.future,
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(comment, 'Thanks');
    await tester.pump();
    await tester.tap(submit);
    await tester.pump();
    await tester.tap(find.byKey(const Key('feedback-cancel-button')));
    // The closing has begun and the dialog is still in the tree: it goes with
    // the next frame, as on the web.
    expect(comment, findsOneWidget);
    sending.complete();
    await tester.idle();
    await tester.pumpAndSettle();
    expect(find.text('Thank you for your feedback!'), findsOneWidget);
  });

  testWidgets('a screen reader is told how it ended', (tester) async {
    final handle = tester.ensureSemantics();
    var tries = 0;
    await open(
      tester,
      onSubmit: (_) => tries++ == 0 ? throw StateError('offline') : null,
    );
    await tester.enterText(comment, 'Search is slow');
    await tester.pump();
    Iterable<SemanticsRole?> rolesAround(Finder of) => tester
        .widgetList<Semantics>(
          find.ancestor(of: of, matching: find.byType(Semantics)),
        )
        .map((around) => around.properties.role);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(
      rolesAround(find.byKey(const Key('feedback-error-message'))),
      contains(SemanticsRole.alert),
    );
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(
      rolesAround(find.byKey(const Key('feedback-success-message'))),
      contains(SemanticsRole.status),
    );
    // The form's name has gone with its title.
    expect(find.bySemanticsLabel('Send Feedback'), findsNothing);
    handle.dispose();
  });

  testWidgets('its measures are those of its style', (tester) async {
    await open(tester);
    expect(tester.getSize(comment).height, 112);
    final title = tester.getBottomLeft(find.text('Send Feedback')).dy;
    expect(tester.getTopLeft(comment).dy - title, closeTo(20, 1));

    await tester.pumpWidget(const SizedBox());
    await open(
      tester,
      onSubmit: (_) => throw StateError('offline'),
      style: const RefractionFeedbackDialogStyle(
        commentHeight: 160,
        errorStyle: TextStyle(color: Color(0xFF112233)),
      ),
    );
    expect(tester.getSize(comment).height, 160);
    await tester.enterText(comment, 'Search is slow');
    await tester.pump();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const Key('feedback-error-message')))
          .style!
          .color,
      const Color(0xFF112233),
    );
  });

  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  group('RefractionFeedbackDialog', () {
    testWidgets('Test case 1', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'My Custom Title 1')),
      );
      expect(find.text('My Custom Title 1'), findsOneWidget);
      expect(find.byKey(const Key('feedback-comment-input')), findsOneWidget);
      expect(find.byKey(const Key('feedback-email-input')), findsOneWidget);
      expect(find.text('Submit'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });
    testWidgets('Test case 2', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(description: 'Detailed desc')),
      );
      expect(find.text('Detailed desc'), findsOneWidget);
    });
    testWidgets('Test case 3', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionFeedbackDialog(
            commentPlaceholder: 'Type comment here',
          ),
        ),
      );
      final textarea = tester.widget<RefractionTextarea>(
        find.byKey(const Key('feedback-comment-input')),
      );
      expect(textarea.placeholder, 'Type comment here');
    });
    testWidgets('Test case 4', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionFeedbackDialog(emailPlaceholder: 'Enter email'),
        ),
      );
      final input = tester.widget<RefractionInput>(
        find.byKey(const Key('feedback-email-input')),
      );
      expect(input.placeholder, 'Enter email');
    });
    testWidgets('Test case 5', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(submitText: 'Send Now')),
      );
      expect(find.text('Send Now'), findsOneWidget);
    });
    testWidgets('Test case 6', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(cancelText: 'Nevermind')),
      );
      expect(find.text('Nevermind'), findsOneWidget);
    });
    testWidgets('Test case 7', (WidgetTester tester) async {
      // Submit disabled when empty
      await tester.pumpWidget(buildApp(const RefractionFeedbackDialog()));
      final submitBtn = tester.widget<RefractionButton>(
        find.byKey(const Key('feedback-submit-button')),
      );
      expect(submitBtn.onPressed == null, true);
    });
    testWidgets('Test case 8', (WidgetTester tester) async {
      // Submit enabled when comment typed
      await tester.pumpWidget(buildApp(const RefractionFeedbackDialog()));
      await tester.enterText(
        find.byKey(const Key('feedback-comment-input')),
        'This is great',
      );
      await tester.pumpAndSettle();
      final submitBtn = tester.widget<RefractionButton>(
        find.byKey(const Key('feedback-submit-button')),
      );
      expect(submitBtn.onPressed == null, false);
    });
    testWidgets('Test case 9', (WidgetTester tester) async {
      // Honeypot test: if honeypot filled, submit does not call onSubmit
      bool submitted = false;
      await tester.pumpWidget(
        buildApp(RefractionFeedbackDialog(onSubmit: (d) => submitted = true)),
      );
      await tester.enterText(
        find.byKey(const Key('feedback-comment-input')),
        'This is great',
      );
      await tester.enterText(
        find.byKey(const Key('feedback-honeypot-input')),
        'bot data',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('feedback-submit-button')));
      await tester.pumpAndSettle();
      expect(submitted, false);
    });
    testWidgets('Test case 10', (WidgetTester tester) async {
      // Successful submit sets submitted state
      RefractionFeedbackData? data;
      await tester.pumpWidget(
        buildApp(RefractionFeedbackDialog(onSubmit: (d) => data = d)),
      );
      await tester.enterText(
        find.byKey(const Key('feedback-comment-input')),
        'Awesome tool',
      );
      await tester.enterText(
        find.byKey(const Key('feedback-email-input')),
        'test@test.com',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('feedback-submit-button')));
      await tester.pumpAndSettle();
      expect(data?.comment, 'Awesome tool');
      expect(data?.email, 'test@test.com');
      expect(data?.type, RefractionFeedbackType.general);
      expect(find.byKey(const Key('feedback-success-message')), findsOneWidget);
      expect(find.byKey(const Key('feedback-close-button')), findsOneWidget);
    });
    testWidgets('Test case 11', (WidgetTester tester) async {
      // Submitting state (async onSubmit)
      final completer = Completer<void>();
      await tester.pumpWidget(
        buildApp(
          RefractionFeedbackDialog(
            onSubmit: (d) => completer.future,
            submittingText: 'Sending...',
          ),
        ),
      );
      await tester.enterText(
        find.byKey(const Key('feedback-comment-input')),
        'Async test',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('feedback-submit-button')));
      await tester.pump();
      // The button says so in words, and no spinner does.
      expect(find.text('Sending...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      completer.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('feedback-success-message')), findsOneWidget);
    });
    testWidgets('Test case 12', (WidgetTester tester) async {
      // Exception in onSubmit restores state
      await tester.pumpWidget(
        buildApp(
          RefractionFeedbackDialog(
            onSubmit: (d) => throw Exception('error'),
            submitText: 'Submit',
          ),
        ),
      );
      await tester.enterText(
        find.byKey(const Key('feedback-comment-input')),
        'Error test',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('feedback-submit-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('feedback-success-message')), findsNothing);
      expect(find.text('Submit'), findsOneWidget);
    });
    testWidgets('Test case 13', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Modal Title 13')),
      );
      expect(find.text('Modal Title 13'), findsOneWidget);
    });
    testWidgets('Test case 14', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 14')),
      );
      expect(find.text('Title 14'), findsOneWidget);
    });
    testWidgets('Test case 15', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 15')),
      );
      expect(find.text('Title 15'), findsOneWidget);
    });
    testWidgets('Test case 16', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 16')),
      );
      expect(find.text('Title 16'), findsOneWidget);
    });
    testWidgets('Test case 17', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 17')),
      );
      expect(find.text('Title 17'), findsOneWidget);
    });
    testWidgets('Test case 18', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 18')),
      );
      expect(find.text('Title 18'), findsOneWidget);
    });
    testWidgets('Test case 19', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 19')),
      );
      expect(find.text('Title 19'), findsOneWidget);
    });
    testWidgets('Test case 20', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 20')),
      );
      expect(find.text('Title 20'), findsOneWidget);
    });
    testWidgets('Test case 21', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 21')),
      );
      expect(find.text('Title 21'), findsOneWidget);
    });
    testWidgets('Test case 22', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 22')),
      );
      expect(find.text('Title 22'), findsOneWidget);
    });
    testWidgets('Test case 23', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 23')),
      );
      expect(find.text('Title 23'), findsOneWidget);
    });
    testWidgets('Test case 24', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 24')),
      );
      expect(find.text('Title 24'), findsOneWidget);
    });
    testWidgets('Test case 25', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 25')),
      );
      expect(find.text('Title 25'), findsOneWidget);
    });
    testWidgets('Test case 26', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 26')),
      );
      expect(find.text('Title 26'), findsOneWidget);
    });
    testWidgets('Test case 27', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 27')),
      );
      expect(find.text('Title 27'), findsOneWidget);
    });
    testWidgets('Test case 28', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 28')),
      );
      expect(find.text('Title 28'), findsOneWidget);
    });
    testWidgets('Test case 29', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 29')),
      );
      expect(find.text('Title 29'), findsOneWidget);
    });
    testWidgets('Test case 30', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 30')),
      );
      expect(find.text('Title 30'), findsOneWidget);
    });
    testWidgets('Test case 31', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 31')),
      );
      expect(find.text('Title 31'), findsOneWidget);
    });
    testWidgets('Test case 32', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 32')),
      );
      expect(find.text('Title 32'), findsOneWidget);
    });
    testWidgets('Test case 33', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 33')),
      );
      expect(find.text('Title 33'), findsOneWidget);
    });
    testWidgets('Test case 34', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 34')),
      );
      expect(find.text('Title 34'), findsOneWidget);
    });
    testWidgets('Test case 35', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 35')),
      );
      expect(find.text('Title 35'), findsOneWidget);
    });
    testWidgets('Test case 36', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 36')),
      );
      expect(find.text('Title 36'), findsOneWidget);
    });
    testWidgets('Test case 37', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 37')),
      );
      expect(find.text('Title 37'), findsOneWidget);
    });
    testWidgets('Test case 38', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 38')),
      );
      expect(find.text('Title 38'), findsOneWidget);
    });
    testWidgets('Test case 39', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 39')),
      );
      expect(find.text('Title 39'), findsOneWidget);
    });
    testWidgets('Test case 40', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 40')),
      );
      expect(find.text('Title 40'), findsOneWidget);
    });
    testWidgets('Test case 41', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 41')),
      );
      expect(find.text('Title 41'), findsOneWidget);
    });
    testWidgets('Test case 42', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 42')),
      );
      expect(find.text('Title 42'), findsOneWidget);
    });
    testWidgets('Test case 43', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 43')),
      );
      expect(find.text('Title 43'), findsOneWidget);
    });
    testWidgets('Test case 44', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 44')),
      );
      expect(find.text('Title 44'), findsOneWidget);
    });
    testWidgets('Test case 45', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 45')),
      );
      expect(find.text('Title 45'), findsOneWidget);
    });
    testWidgets('Test case 46', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 46')),
      );
      expect(find.text('Title 46'), findsOneWidget);
    });
    testWidgets('Test case 47', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 47')),
      );
      expect(find.text('Title 47'), findsOneWidget);
    });
    testWidgets('Test case 48', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 48')),
      );
      expect(find.text('Title 48'), findsOneWidget);
    });
    testWidgets('Test case 49', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 49')),
      );
      expect(find.text('Title 49'), findsOneWidget);
    });
    testWidgets('Test case 50', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 50')),
      );
      expect(find.text('Title 50'), findsOneWidget);
    });
    testWidgets('Test case 51', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 51')),
      );
      expect(find.text('Title 51'), findsOneWidget);
    });
    testWidgets('Test case 52', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 52')),
      );
      expect(find.text('Title 52'), findsOneWidget);
    });
    testWidgets('Test case 53', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 53')),
      );
      expect(find.text('Title 53'), findsOneWidget);
    });
    testWidgets('Test case 54', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 54')),
      );
      expect(find.text('Title 54'), findsOneWidget);
    });
    testWidgets('Test case 55', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionFeedbackDialog(title: 'Title 55')),
      );
      expect(find.text('Title 55'), findsOneWidget);
    });
  });
}
