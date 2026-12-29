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
  late RefractionTTSContextValue tts;
  late RefractionMockTTSProvider mock;
  final seen = <bool>[];

  Widget app({bool speakOnInit = false}) => RefractionTTSProvider(
    providers: {'mock': mock, 'broken': BrokenTTS()},
    child: Builder(
      builder: (context) {
        tts = RefractionTTSProvider.of(context);
        seen.add(tts.isSpeaking);
        return speakOnInit
            ? _OnInit(() => tts.speak('early'))
            : const SizedBox();
      },
    ),
  );

  setUp(() {
    mock = createMockTTSProvider();
    seen.clear();
  });

  testWidgets('speaks until the latest speech ends', (tester) async {
    var ended = 0;
    await tester.pumpWidget(app());
    expect(tts.providers, ['mock', 'broken']);
    tts.speak('one', RefractionTTSOptions(voice: 'v', onEnd: () => ended++));
    tts.speak('two');
    await tester.pump();
    expect(seen.last, isTrue);
    expect(mock.speakCalls.first.opts!.voice, 'v');

    // The replaced speech ends: the newer one still runs.
    mock.speakCalls.first.opts!.onEnd!();
    expect(ended, 1);
    expect(tts.isSpeaking, isTrue);
    mock.speakCalls.last.opts!.onEnd!();
    await tester.pump();
    expect(seen.last, isFalse);
  });

  testWidgets('stop ends the speaking', (tester) async {
    await tester.pumpWidget(app());
    tts.speak('one');
    tts.stop();
    expect(tts.isSpeaking, isFalse);
    expect(mock.stopCalls, 1);
  });

  testWidgets('a failure to speak is not speaking', (tester) async {
    await tester.pumpWidget(app());
    expect(
      () => tts.speak('x', const RefractionTTSOptions(provider: 'broken')),
      stateError('no voice'),
    );
    expect(tts.isSpeaking, isFalse);
  });

  testWidgets('takes a call made while building', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpWidget(app(speakOnInit: true));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(seen.last, isTrue);
  });

  testWidgets('says nothing once it is gone', (tester) async {
    await tester.pumpWidget(app());
    tts.speak('one');
    await tester.pumpWidget(const SizedBox());
    mock.speakCalls.single.opts!.onEnd!();
    expect(tester.takeException(), isNull);
  });

  testWidgets('is needed above the widget that asks', (tester) async {
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          expect(
            () => RefractionTTSProvider.of(context),
            stateError('useTTS must be used within a <RefractionTTSProvider>'),
          );
          return const SizedBox();
        },
      ),
    );
  });
}
