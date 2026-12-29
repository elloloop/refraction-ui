import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'fakes.dart';

/// Calls [run] while the tree is being built.
class _OnInit extends StatefulWidget {
  const _OnInit(this.run);

  final VoidCallback run;

  @override
  State<_OnInit> createState() => _OnInitState();
}

class _OnInitState extends State<_OnInit> {
  @override
  void initState() {
    super.initState();
    widget.run();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  late RefractionAIContextValue ai;
  final seen = <bool>[];

  Widget app(
    Map<String, RefractionAIProviderInterface>? providers, {
    bool callOnInit = false,
  }) => RefractionAIProvider(
    providers: providers,
    child: Builder(
      builder: (context) {
        ai = RefractionAIProvider.of(context);
        seen.add(ai.isGenerating);
        return callOnInit
            ? _OnInit(() => unawaited(ai.generateText('p')))
            : const SizedBox();
      },
    ),
  );

  setUp(seen.clear);

  testWidgets('says it is generating until the last call ends', (tester) async {
    final a = Completer<void>();
    final b = Completer<void>();
    await tester.pumpWidget(
      app({'a': FakeAI('a', gate: a), 'b': FakeAI('b', gate: b)}),
    );
    expect(ai.providers, ['a', 'b']);

    final text = ai.generateText('p');
    final json = ai.generateJSON<String>(
      'p',
      const RefractionGenerateOptions(provider: 'b'),
    );
    await tester.pump();
    expect(seen.last, isTrue);

    a.complete();
    expect(await text, 'a');
    expect(ai.isGenerating, isTrue);
    b.complete();
    expect(await json, 'b');
    await tester.pump();
    expect(seen.last, isFalse);
  });

  testWidgets('stops saying so after a failure', (tester) async {
    await tester.pumpWidget(app(null));
    expect(ai.providers, isEmpty);
    await expectLater(ai.generateText('p'), throwsStateError);
    expect(ai.isGenerating, isFalse);
  });

  testWidgets('takes a call made while building', (tester) async {
    final gate = Completer<void>();
    final providers = {'a': FakeAI('a', gate: gate)};
    await tester.pumpWidget(app(providers));
    await tester.pumpWidget(app(providers, callOnInit: true));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(seen.last, isTrue);
    gate.complete();
    await tester.pump();
  });

  testWidgets('says nothing once it is gone', (tester) async {
    final gate = Completer<void>();
    await tester.pumpWidget(app({'a': FakeAI('a', gate: gate)}));
    final text = ai.generateText('p');
    await tester.pumpWidget(const SizedBox());
    gate.complete();
    expect(await text, 'a');
    expect(tester.takeException(), isNull);
  });

  testWidgets('is needed above the widget that asks', (tester) async {
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          expect(
            () => RefractionAIProvider.of(context),
            stateError('useAI must be used within an <RefractionAIProvider>'),
          );
          return const SizedBox();
        },
      ),
    );
  });
}
