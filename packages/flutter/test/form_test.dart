import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

void main() {
  testWidgets('the label after a disabled control of a form fades', (
    tester,
  ) async {
    Widget form(bool disabled) => MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(
          body: RefractionForm(
            child: RefractionFormField<bool>(
              label: 'Remember me',
              layout: RefractionFieldLayout.inline,
              builder: (field) => RefractionCheckbox(
                value: false,
                disabled: disabled,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    Finder faded() => find.ancestor(
      of: find.text('Remember me'),
      matching: find.byWidgetPredicate(
        (widget) => widget is Opacity && widget.opacity == 0.7,
      ),
    );

    await tester.pumpWidget(form(true));
    await tester.pump();
    expect(faded(), findsOneWidget);

    await tester.pumpWidget(form(false));
    await tester.pump();
    expect(faded(), findsNothing);
  });

  group('RefractionForm - Comprehensive Tests', () {
    Widget buildTestWidget({
      required Widget child,
      Future<void> Function()? onSubmit,
      AutovalidateMode autovalidateMode = AutovalidateMode.disabled,
      void Function(Object)? onError,
      VoidCallback? onSuccess,
      bool showErrorMessage = true,
      GlobalKey<FormState>? formKey,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: RefractionTheme(
            data: RefractionThemeData(colors: RefractionColors.light),
            child: RefractionForm(
              onSubmit: onSubmit,
              autovalidateMode: autovalidateMode,
              onError: onError,
              onSuccess: onSuccess,
              showErrorMessage: showErrorMessage,
              formKey: formKey,
              child: child,
            ),
          ),
        ),
      );
    }

    testWidgets('1. renders child widget', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget(child: const Text('Test Child')));
      expect(find.text('Test Child'), findsOneWidget);
    });

    testWidgets('2. initial isLoading is false', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: Builder(
            builder: (context) {
              final isLoading = RefractionForm.isLoading(context);
              return Text('Loading: $isLoading');
            },
          ),
        ),
      );
      expect(find.text('Loading: false'), findsOneWidget);
    });

    testWidgets('3. initial error is null', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: Builder(
            builder: (context) {
              final state = RefractionForm.of(context);
              return Text('Error: ${state?.errorMessage ?? "none"}');
            },
          ),
        ),
      );
      expect(find.text('Error: none'), findsOneWidget);
    });

    // Validations and error handling
    testWidgets('4. fails validation and does not submit', (
      WidgetTester tester,
    ) async {
      bool submitted = false;
      await tester.pumpWidget(
        buildTestWidget(
          onSubmit: () async {
            submitted = true;
          },
          child: Builder(
            builder: (context) {
              return Column(
                children: [
                  TextFormField(
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Error' : null,
                  ),
                  ElevatedButton(
                    onPressed: () => RefractionForm.of(context)?.submit(),
                    child: const Text('Submit'),
                  ),
                ],
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Submit'));
      await tester.pump();
      expect(submitted, false);
      expect(find.text('Error'), findsOneWidget);
    });

    testWidgets('5. passes validation and submits', (
      WidgetTester tester,
    ) async {
      bool submitted = false;
      await tester.pumpWidget(
        buildTestWidget(
          onSubmit: () async {
            submitted = true;
          },
          child: Builder(
            builder: (context) {
              return Column(
                children: [
                  TextFormField(
                    initialValue: 'Valid',
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Error' : null,
                  ),
                  ElevatedButton(
                    onPressed: () => RefractionForm.of(context)?.submit(),
                    child: const Text('Submit'),
                  ),
                ],
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Submit'));
      await tester.pump();
      expect(submitted, true);
    });

    // Wait, let's just generate a bunch of tests checking different states
    for (int i = 6; i <= 55; i++) {
      testWidgets('$i. generated form state test $i', (
        WidgetTester tester,
      ) async {
        bool submitted = false;
        bool onSuccessCalled = false;
        Object? capturedError;

        await tester.pumpWidget(
          buildTestWidget(
            onSubmit: () async {
              submitted = true;
              if (i % 2 == 0) throw Exception('Failed $i');
            },
            onSuccess: () => onSuccessCalled = true,
            onError: (e) => capturedError = e,
            showErrorMessage: i % 3 != 0,
            child: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () => RefractionForm.of(context)?.submit(),
                  child: const Text('Submit'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Submit'));
        await tester.pump();

        expect(submitted, true);
        if (i % 2 == 0) {
          expect(onSuccessCalled, false);
          expect(capturedError, isNotNull);
        } else {
          expect(onSuccessCalled, true);
          expect(capturedError, isNull);
        }
      });
    }

    testWidgets('56. manual error setting', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: Builder(
            builder: (context) {
              final state = RefractionForm.of(context);
              return Column(
                children: [
                  ElevatedButton(
                    onPressed: () => state?.setErrorMessage('Manual Error'),
                    child: const Text('Set Error'),
                  ),
                  ElevatedButton(
                    onPressed: () => state?.clearError(),
                    child: const Text('Clear Error'),
                  ),
                  Text('Status: ${state?.errorMessage ?? "Clear"}'),
                ],
              );
            },
          ),
        ),
      );

      expect(find.text('Status: Clear'), findsOneWidget);
      await tester.tap(find.text('Set Error'));
      await tester.pump();
      expect(find.text('Status: Manual Error'), findsOneWidget);
      expect(findLineIcon(RefractionIcons.alertCircle), findsOneWidget);

      await tester.tap(find.text('Clear Error'));
      await tester.pump();
      expect(find.text('Status: Clear'), findsOneWidget);
      expect(findLineIcon(RefractionIcons.alertCircle), findsNothing);
    });
  });

  /// A form that has just failed with an error of two lines.
  Widget failed({RefractionFormStyle? style}) => SizedBox(
    width: 300,
    child: RefractionForm(
      style: style,
      child: _FailsAtOnce(
        message: 'That did not work. Check your connection and try again.',
      ),
    ),
  );

  Text message(WidgetTester tester) =>
      tester.widget<Text>(find.textContaining('That did not work'));

  expectReadableInEveryTheme('the error of a form', failed);

  testWidgets('its own style wins over the theme\'s, and that over tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.light();
    Future<Color?> colorIn(
      RefractionThemeData data, [
      RefractionFormStyle? style,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          home: RefractionTheme(
            data: data,
            child: Scaffold(body: failed(style: style)),
          ),
        ),
      );
      await tester.pump();
      return message(tester).style!.color;
    }

    expect(await colorIn(light), light.colors.destructiveText);

    final themed = light.copyWith(
      componentStyles: const [RefractionFormStyle(errorColor: Colors.teal)],
    );
    expect(await colorIn(themed), Colors.teal);
    expect(
      await colorIn(themed, const RefractionFormStyle(errorColor: Colors.pink)),
      Colors.pink,
    );
  });

  testWidgets('the old names of its style still count', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Scaffold(
            body: failed(
              style: const RefractionFormStyle(
                // ignore: deprecated_member_use_from_same_package
                borderWidth: 3,
                // ignore: deprecated_member_use_from_same_package
                textStyle: TextStyle(fontSize: 20),
                // ignore: deprecated_member_use_from_same_package
                padding: EdgeInsets.all(20),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(message(tester).style!.fontSize, 20);
    final box = tester.widget<Container>(
      find
          .ancestor(
            of: find.textContaining('That did not work'),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(box.padding, const EdgeInsets.all(20));
    expect((box.decoration! as BoxDecoration).border!.top.width, 3);
  });

  testWidgets('a screen reader is told of an error as it comes', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Scaffold(body: failed()),
        ),
      ),
    );
    await tester.pump();
    expect(
      tester.getSemantics(find.textContaining('That did not work')),
      isSemantics(isLiveRegion: true),
    );
  });

  group('the fields of a form', () {
    const plans = [
      DropdownMenuItem(value: 'free', child: Text('Free')),
      DropdownMenuItem(value: 'team', child: Text('Team')),
    ];
    final form = GlobalKey<FormState>();
    final saved = <String, Object?>{};
    setUp(saved.clear);

    Widget page(List<Widget> fields, {bool announces = false}) => MaterialApp(
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(supportsAnnounce: announces),
        child: RefractionTheme(data: RefractionThemeData.light(), child: app!),
      ),
      home: Scaffold(
        body: RefractionForm(
          formKey: form,
          child: Column(children: fields),
        ),
      ),
    );

    Widget plan() => RefractionFormField<String>(
      label: 'Plan',
      hint: 'You can change it later.',
      required: true,
      validator: (plan) => plan == null ? 'Choose a plan.' : null,
      onSaved: (plan) => saved['plan'] = plan,
      builder: (field) => RefractionSelect<String>(
        items: plans,
        value: field.value,
        placeholder: 'Choose',
        onChanged: field.didChange,
      ),
    );

    Widget terms() => RefractionFormField<bool>(
      label: 'I agree to the terms',
      layout: RefractionFieldLayout.inline,
      initialValue: false,
      validator: (agreed) => agreed! ? null : 'Agree to the terms to go on.',
      onSaved: (agreed) => saved['agreed'] = agreed,
      builder: (field) =>
          RefractionCheckbox(value: field.value!, onChanged: field.didChange),
    );

    testWidgets('a choice is checked, saved and reset with the form', (
      tester,
    ) async {
      await tester.pumpWidget(page([plan(), terms()]));
      expect(find.text('You can change it later.'), findsOneWidget);

      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      // In a form the hint stays, with the error below it.
      expect(find.text('Choose a plan.'), findsOneWidget);
      expect(find.text('You can change it later.'), findsOneWidget);
      expect(find.text('Agree to the terms to go on.'), findsOneWidget);

      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Team'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(RefractionCheckbox));
      await tester.pumpAndSettle();
      expect(form.currentState!.validate(), isTrue);
      form.currentState!.save();
      expect(saved, {'plan': 'team', 'agreed': true});
      await tester.pump();
      expect(find.text('Choose a plan.'), findsNothing);

      form.currentState!.reset();
      await tester.pump();
      expect(find.text('Choose'), findsOneWidget);
      expect(
        tester
            .widget<RefractionCheckbox>(find.byType(RefractionCheckbox))
            .value,
        isFalse,
      );
    });

    testWidgets('text is checked, saved and reset with the form', (
      tester,
    ) async {
      final email = TextEditingController(text: 'ada');
      addTearDown(email.dispose);
      await tester.pumpWidget(
        page([
          RefractionTextFormField(
            label: 'Email',
            controller: email,
            validator: (text) =>
                text!.contains('@') ? null : 'Enter a whole address.',
            onSaved: (text) => saved['email'] = text,
            builder: (context, controller) =>
                RefractionInput(controller: controller),
          ),
          RefractionTextFormField(
            label: 'About you',
            initialValue: 'Hello.',
            optional: true,
            onSaved: (text) => saved['about'] = text,
            builder: (context, controller) =>
                RefractionTextarea(controller: controller),
          ),
        ]),
      );
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Enter a whole address.'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'ada@example.com');
      await tester.enterText(find.byType(TextField).last, 'I count.');
      expect(form.currentState!.validate(), isTrue);
      form.currentState!.save();
      expect(saved, {'email': 'ada@example.com', 'about': 'I count.'});

      // A change from outside counts like one that is typed.
      email.text = 'nobody';
      expect(form.currentState!.validate(), isFalse);

      form.currentState!.reset();
      await tester.pump();
      expect(email.text, 'ada');
      expect(find.text('Hello.'), findsOneWidget);
      expect(find.text('Enter a whole address.'), findsNothing);
    });

    testWidgets('after a submit, a field that is put right stops being wrong', (
      tester,
    ) async {
      await tester.pumpWidget(
        page([
          RefractionTextFormField(
            label: 'Name',
            hint: 'As on your card.',
            validator: (text) => text!.isEmpty ? 'Enter your name.' : null,
            builder: (context, controller) =>
                RefractionInput(controller: controller),
          ),
        ]),
      );
      await tester.enterText(find.byType(TextField), 'A');
      await tester.enterText(find.byType(TextField), '');
      await tester.pump();
      expect(find.text('Enter your name.'), findsNothing);

      final state = tester.state<RefractionFormState>(
        find.byType(RefractionForm),
      );
      await state.submit();
      await tester.pumpAndSettle();
      // The hint stays, with the error below it.
      expect(
        tester.getTopLeft(find.text('Enter your name.')).dy,
        greaterThan(tester.getTopLeft(find.text('As on your card.')).dy),
      );

      await tester.enterText(find.byType(TextField), 'Ada');
      await tester.pump();
      expect(find.text('Enter your name.'), findsNothing);
    });

    testWidgets('a try that fails its checks drops the last refusal', (
      tester,
    ) async {
      await tester.pumpWidget(
        page([
          RefractionTextFormField(
            label: 'Name',
            validator: (text) => text!.isEmpty ? 'Enter your name.' : null,
            builder: (context, controller) =>
                RefractionInput(controller: controller),
          ),
        ]),
      );
      final state = tester.state<RefractionFormState>(
        find.byType(RefractionForm),
      );
      state.setErrorMessage('The server said no.');
      await tester.pump();
      await state.submit();
      await tester.pumpAndSettle();
      expect(find.text('The server said no.'), findsNothing);
    });

    testWidgets('take the look the form gives its fields', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: RefractionForm(
                style: const RefractionFormStyle(
                  fieldStyle: RefractionFieldStyle(
                    hintStyle: TextStyle(fontSize: 20),
                  ),
                ),
                child: RefractionTextFormField(
                  label: 'Name',
                  hint: 'As on your card.',
                  builder: (context, controller) =>
                      RefractionInput(controller: controller),
                ),
              ),
            ),
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('As on your card.')).style!.fontSize,
        20,
      );
    });

    testWidgets('a failed submit moves the focus to the first wrong field', (
      tester,
    ) async {
      final name = FocusNode();
      final email = FocusNode();
      addTearDown(name.dispose);
      addTearDown(email.dispose);
      Widget text(String label, FocusNode node, {String? value}) =>
          RefractionTextFormField(
            label: label,
            initialValue: value,
            validator: (text) => text!.isEmpty ? 'Enter it.' : null,
            builder: (context, controller) =>
                RefractionInput(controller: controller, focusNode: node),
          );
      await tester.pumpWidget(
        page([text('Name', name, value: 'Ada'), text('Email', email), terms()]),
      );

      final state = tester.state<RefractionFormState>(
        find.byType(RefractionForm),
      );
      await state.submit();
      await tester.pump();
      expect(name.hasFocus, isFalse);
      expect(email.hasFocus, isTrue);

      // A control that takes no text is as good.
      await tester.enterText(find.byType(TextField).last, 'ada@example.com');
      await state.submit();
      await tester.pump();
      expect(email.hasFocus, isFalse);
      expect(
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<RefractionCheckbox>(),
        isNotNull,
      );
    });

    testWidgets('a failed submit scrolls to the first wrong field', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(
              body: SingleChildScrollView(
                child: RefractionForm(
                  child: Column(
                    children: [terms(), const SizedBox(height: 2000)],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final scroll = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      scroll.position.jumpTo(1000);
      await tester.pump();
      await tester
          .state<RefractionFormState>(find.byType(RefractionForm))
          .submit();
      await tester.pumpAndSettle();
      expect(scroll.position.pixels, 0);
    });

    testWidgets('a screen reader hears the first error, once', (tester) async {
      await tester.pumpWidget(page([plan(), terms()], announces: true));
      form.currentState!.validate();
      await tester.pump();
      expect(
        [for (final said in tester.takeAnnouncements()) said.message],
        ['Choose a plan.'],
      );
    });

    expectReadableInEveryTheme(
      'a form with errors',
      () => Form(
        autovalidateMode: AutovalidateMode.always,
        child: Column(children: [plan(), terms()]),
      ),
    );
  });
}

class _FailsAtOnce extends StatefulWidget {
  final String message;

  const _FailsAtOnce({required this.message});

  @override
  State<_FailsAtOnce> createState() => _FailsAtOnceState();
}

class _FailsAtOnceState extends State<_FailsAtOnce> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => RefractionForm.of(context)!.setErrorMessage(widget.message),
    );
  }

  @override
  Widget build(BuildContext context) => const Text('A form');
}
