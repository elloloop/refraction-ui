// Prefix modes, sent messages, collapsed pastes and hints: the same rules as
// packages/composer/__tests__/agent-input.test.ts on the web.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

const shell = ComposerPrefixMode(
  id: 'shell',
  symbol: '!',
  label: 'Shell command',
  placeholder: 'Run a command',
);
const sent = [
  ComposerHistoryEntry(text: 'first'),
  ComposerHistoryEntry(text: 'git status', prefixMode: 'shell'),
  ComposerHistoryEntry(text: 'second'),
];
final long = [for (var i = 1; i <= 12; i++) 'line $i'].join('\n');
const piece = '[Pasted text #1 +12 lines]';

ComposerTrigger slash({List<String> modes = const []}) => ComposerTrigger(
  id: 'command',
  symbol: '/',
  scope: ComposerTriggerScope.startOfMessage,
  prefixModes: modes,
  resolve: (query) => [
    for (final one in const [
      ComposerCandidate(id: 'review', display: 'review', hint: '<number>'),
      ComposerCandidate(id: 'blank', display: 'blank', hint: '  '),
      ComposerCandidate(id: 'plain', display: 'plain'),
    ])
      if (one.display.startsWith(query)) one,
  ],
);

ComposerCore make({
  List<ComposerTrigger> triggers = const [],
  List<ComposerPrefixMode> modes = const [shell],
  List<ComposerHistoryEntry> history = sent,
  int maxHistory = 500,
  int? maxLength,
  ComposerDraftStore? store,
}) {
  final core = ComposerCore(
    triggers: triggers,
    prefixModes: modes,
    history: history,
    maxHistory: maxHistory,
    maxLength: maxLength,
    collapsePastes: const ComposerPasteCollapse(),
    draftStore: store,
    draftKey: store == null ? null : 'draft',
  );
  addTearDown(core.destroy);
  return core;
}

void type(ComposerCore core, String text) {
  for (final letter in text.split('')) {
    final ComposerState(:value, :selection) = core.state;
    core.setValue(
      value.replaceRange(selection.start, selection.end, letter),
      selection: ComposerSelection.collapsed(selection.start + 1),
    );
  }
}

void caret(ComposerCore core, int offset) =>
    core.setSelection(ComposerSelection.collapsed(offset));

void main() {
  group('prefix modes', () {
    test('the symbol typed first switches the mode on and is not kept', () {
      final core = make();
      type(core, '!ls');
      expect(core.state.prefixMode, 'shell');
      expect(core.state.value, 'ls');
      expect(core.state.selection, const ComposerSelection.collapsed(2));
      final submission = core.submit()!;
      expect(submission.prefixMode, 'shell');
      expect(submission.plainText, 'ls');
      expect(core.state.prefixMode, isNull);
    });

    test('so does a text that starts with it', () {
      final core = make()..setValue('!git log');
      expect(core.state.prefixMode, 'shell');
      expect(core.state.value, 'git log');
      expect(core.state.selection, const ComposerSelection.collapsed(7));
    });

    test('the symbol stays elsewhere, and in what the host writes', () {
      final core = make();
      type(core, 'a!');
      expect(core.state.value, 'a!');
      core
        ..clear()
        ..insertTextAtCursor('!x');
      expect(core.state.value, '!x');
      expect(core.state.prefixMode, isNull);
      final empty = make(
        modes: const [ComposerPrefixMode(id: 'none', symbol: '', label: '')],
      );
      type(empty, 'a');
      empty.setPrefixMode('none');
      expect(empty.state.prefixMode, isNull);
    });

    test('is left in the empty field only, or by the host', () {
      final core = make();
      expect(core.exitPrefixMode(), isFalse);
      type(core, '!a');
      expect(core.exitPrefixMode(), isFalse);
      core.setValue('');
      expect(core.exitPrefixMode(), isTrue);
      expect(core.state.prefixMode, isNull);
      core.setPrefixMode('unknown');
      expect(core.state.prefixMode, isNull);
      core.setPrefixMode('shell');
      expect(core.state.prefixMode, 'shell');
      core
        ..setPrefixMode(null)
        ..setReadOnly(true)
        ..setPrefixMode('shell');
      expect(core.state.prefixMode, isNull);
    });

    test('only the triggers that list it arm inside', () {
      final without = make(triggers: [slash()]);
      type(without, '!/');
      expect(without.state.suggestion.isOpen, isFalse);
      final listed = make(
        triggers: [
          slash(modes: ['shell']),
        ],
      );
      type(listed, '!/');
      expect(listed.state.suggestion.isOpen, isTrue);
    });

    test('is kept in the draft; one that is gone is dropped', () {
      final store = ComposerInMemoryDraftStore();
      type(make(store: store)..setValue(''), '!ls');
      final first = make(store: store);
      type(first, '!ls');
      first.flushDraft();
      expect(make(store: store).state.prefixMode, 'shell');
      expect(make(store: store, modes: const []).state.prefixMode, isNull);
    });

    test('editing a sent message puts it aside', () {
      final core = make();
      type(core, '!ls');
      core
        ..beginEdit(value: 'one', messageId: '1')
        ..beginEdit(value: 'two', messageId: '2');
      expect(core.state.prefixMode, isNull);
      core.cancelEdit();
      expect(core.state.prefixMode, 'shell');
      expect(core.state.value, 'ls');
      core
        ..beginEdit(value: 'one', messageId: '1')
        ..submit();
      expect(core.state.prefixMode, 'shell');
      expect(core.state.value, 'ls');
      core.reset();
      expect(core.state.prefixMode, isNull);
    });
  });

  group('sent messages', () {
    test('go back one by one, and forward to the draft', () {
      final core = make();
      type(core, 'draft');
      expect(core.historyNext(), isFalse);
      expect(core.historyPrevious(), isTrue);
      expect(core.state.value, 'second');
      expect(core.state.browsingHistory, isTrue);
      expect(core.historyPrevious(), isTrue);
      expect(core.state.value, 'git status');
      expect(core.state.prefixMode, 'shell');
      expect(core.historyPrevious(), isTrue);
      expect(core.historyPrevious(), isFalse);
      expect(core.state.value, 'first');
      expect(core.historyNext(), isTrue);
      expect(core.historyNext(), isTrue);
      expect(core.historyNext(), isTrue);
      expect(core.state.value, 'draft');
      expect(core.state.prefixMode, isNull);
      expect(core.state.browsingHistory, isFalse);
    });

    test('bring back a draft with a collapsed paste', () {
      final core = make()..collapsePaste(long);
      core
        ..historyPrevious()
        ..historyNext();
      expect(core.state.value, piece);
      expect(core.serialize().plainText, long);
    });

    test('stay where another use of the key comes first', () {
      expect(make(history: const []).historyPrevious(), isFalse);
      final core = make(triggers: [slash()]);
      core.setValue('one\ntwo');
      expect(core.historyPrevious(), isFalse);
      caret(core, 2);
      expect(core.historyPrevious(), isTrue);
      core
        ..clear()
        ..setValue('abc')
        ..setSelection(const ComposerSelection(start: 0, end: 2));
      expect(core.historyPrevious(), isFalse);
      core.clear();
      type(core, '/');
      expect(core.historyPrevious(), isFalse);
      core
        ..clear()
        ..setComposing(true);
      expect(core.historyPrevious(), isFalse);
      core
        ..setComposing(false)
        ..setReadOnly(true);
      expect(core.historyPrevious(), isFalse);
      core
        ..setReadOnly(false)
        ..setDisabled(true);
      expect(core.historyPrevious(), isFalse);
    });

    test('an old message of several lines is left at its last line', () {
      final core =
          make(
              history: const [
                ComposerHistoryEntry(text: 'a\nb'),
                ComposerHistoryEntry(text: 'c'),
              ],
            )
            ..historyPrevious()
            ..historyPrevious();
      caret(core, 0);
      expect(core.historyNext(), isFalse);
      caret(core, 3);
      expect(core.historyNext(), isTrue);
    });

    test('an edit makes the old message the draft', () {
      final core = make()..historyPrevious();
      type(core, '!');
      expect(core.state.browsingHistory, isFalse);
      expect(core.state.value, 'second!');
      core
        ..historyPrevious()
        ..historyNext();
      expect(core.state.value, 'second!');
    });

    test('what is sent joins them once, and the oldest go first', () {
      final core = make(history: const [], maxHistory: 2);
      for (final text in ['a', 'b', 'b', 'c']) {
        core
          ..setValue(text)
          ..submit();
      }
      core.openHistorySearch();
      expect(
        [for (final one in core.state.historySearch.matches) one.text],
        ['c', 'b'],
      );
      final none = make(maxHistory: 0);
      expect(none.historyPrevious(), isFalse);
      final blank = make(history: const [])
        ..addAttachment(
          const ComposerAttachment(
            kind: ComposerAttachmentKind.file,
            name: 'a.pdf',
          ),
        )
        ..submit();
      expect(blank.historyPrevious(), isFalse);
    });

    test('another list replaces them, also while searching', () {
      final core = make()..historyPrevious();
      core.setHistory(const [ComposerHistoryEntry(text: 'new')]);
      expect(core.state.browsingHistory, isFalse);
      core
        ..openHistorySearch()
        ..setHistorySearchQuery('old')
        ..setHistory(const [ComposerHistoryEntry(text: 'an old one')]);
      expect(core.state.historySearch.matches.single.text, 'an old one');
    });
  });

  group('the search', () {
    test('finds the newest first, each once, whatever the case', () {
      final core = make(
        history: const [
          ComposerHistoryEntry(text: 'Fix it'),
          ComposerHistoryEntry(text: 'other'),
          ComposerHistoryEntry(text: 'fix that'),
          ComposerHistoryEntry(text: 'Fix it'),
        ],
      );
      expect(core.openHistorySearch(), isTrue);
      expect(core.historyPrevious(), isFalse);
      core.setHistorySearchQuery('FIX');
      expect(
        [for (final one in core.state.historySearch.matches) one.text],
        ['Fix it', 'fix that'],
      );
      core.moveHistorySearchPrevious();
      expect(core.state.historySearch.activeIndex, 1);
      core.moveHistorySearchNext();
      expect(core.state.historySearch.activeIndex, 0);
      core.moveHistorySearchNext();
      expect(core.acceptHistorySearch(), isTrue);
      expect(core.state.value, 'fix that');
      expect(core.state.historySearch.isOpen, isFalse);
    });

    test('takes a message back into its mode', () {
      final core = make()
        ..openHistorySearch()
        ..setHistorySearchQuery('git')
        ..acceptHistorySearch();
      expect(core.state.prefixMode, 'shell');
    });

    test('without a match the field stays', () {
      final core = make();
      type(core, 'draft');
      core
        ..openHistorySearch()
        ..setHistorySearchQuery('zzz')
        ..moveHistorySearchNext();
      expect(core.acceptHistorySearch(), isFalse);
      expect(core.state.value, 'draft');
      core
        ..openHistorySearch()
        ..closeHistorySearch()
        ..closeHistorySearch()
        ..setHistorySearchQuery('a')
        ..moveHistorySearchPrevious();
      expect(core.acceptHistorySearch(), isFalse);
      expect(core.state.historySearch.isOpen, isFalse);
    });

    test('stays closed while the field takes no input', () {
      expect((make()..setComposing(true)).openHistorySearch(), isFalse);
      expect((make()..setReadOnly(true)).openHistorySearch(), isFalse);
      expect((make()..setDisabled(true)).openHistorySearch(), isFalse);
    });
  });

  group('long pastes', () {
    test('are one piece that stands for the whole text', () {
      final core = make();
      type(core, ' a');
      expect(core.collapsePaste(long), isTrue);
      expect(core.state.value, ' a$piece');
      expect(core.collapsePaste(long), isTrue);
      expect(core.state.value, contains('#2'));
      final submission = core.submit()!;
      expect(submission.plainText, 'a$long$long');
      for (final token in submission.tokens) {
        expect(
          submission.plainText.substring(token.start, token.end),
          token.display,
        );
      }
      core.collapsePaste(long);
      expect(core.state.value, piece);
    });

    test('are long by lines or by letters; others stay as they are', () {
      expect(make().collapsePaste('x' * 1000), isTrue);
      expect(make().collapsePaste('x' * 999), isFalse);
      expect(make().collapsePaste('\r\n' * 20), isFalse);
      expect(make().collapsePaste('a\r\n' * 8), isFalse);
      expect((make()..setComposing(true)).collapsePaste(long), isFalse);
      final off = ComposerCore();
      addTearDown(off.destroy);
      expect(off.collapsePaste(long), isFalse);
    });

    test('take the place of the selection, or are refused whole', () {
      final core = make()
        ..setValue('one two')
        ..setSelection(const ComposerSelection(start: 4, end: 7))
        ..collapsePaste(long);
      expect(core.state.value, 'one $piece');
      final full = make(maxLength: 5);
      expect(full.collapsePaste(long), isTrue);
      expect(full.state.value, isEmpty);
    });

    test('are copied as the whole text', () {
      final core = make()
        ..setValue('a ')
        ..collapsePaste(long);
      expect(core.expandedSelection, isNull);
      core.setSelection(
        ComposerSelection(start: 0, end: core.state.value.length),
      );
      expect(core.expandedSelection, 'a $long');
    });

    test('come back with undo and redo', () {
      final core = make()
        ..collapsePaste(long)
        ..setValue('')
        ..setValue(piece);
      expect(core.serialize().plainText, long);
    });

    test('reach the validator in full', () {
      final controller = RefractionComposerController(
        collapsePastes: const ComposerPasteCollapse(),
      );
      addTearDown(controller.dispose);
      controller.core.collapsePaste(long);
      String? seen;
      controller.trySubmit((text, tokens) {
        seen = text;
        return const ComposerValidationResult.valid();
      });
      expect(seen, long);
    });
  });

  group('hints', () {
    test('show behind the command until somebody types there', () {
      final core = make(triggers: [slash()]);
      type(core, '/rev');
      core.applySuggestion();
      expect(core.state.hint, '<number>');
      type(core, ' ');
      expect(core.state.hint, '<number>');
      caret(core, 0);
      expect(core.state.hint, isNull);
      caret(core, 8);
      type(core, '4');
      expect(core.state.hint, isNull);
      core.setValue('');
      expect(core.state.hint, isNull);
    });

    test('are not there for a command without one', () {
      for (final command in ['/blank', '/plain']) {
        final core = make(triggers: [slash()]);
        type(core, command);
        core.applySuggestion();
        expect(core.state.hint, isNull);
      }
    });
  });

  test('a core that is gone does nothing', () {
    final core = make()..destroy();
    core
      ..setPrefixMode('shell')
      ..setHistory(const [])
      ..closeHistorySearch();
    expect(core.exitPrefixMode(), isFalse);
    expect(core.historyPrevious(), isFalse);
    expect(core.openHistorySearch(), isFalse);
    expect(core.acceptHistorySearch(), isFalse);
    expect(core.collapsePaste(long), isFalse);
  });

  group('in the app', () {
    late List<ComposerSubmission> submissions;
    String? clipboard;
    setUp(() {
      submissions = [];
      clipboard = null;
    });

    Widget app({List<ComposerHistoryEntry> history = sent}) => MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: RefractionComposer(
              triggers: [slash()],
              prefixModes: const [shell],
              history: history,
              collapsePastes: const ComposerPasteCollapse(),
              submitOnEnter: true,
              onSubmit: submissions.add,
            ),
          ),
        ),
      ),
    );

    Future<void> mount(WidgetTester tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          switch (call.method) {
            case 'Clipboard.setData':
              clipboard = (call.arguments as Map)['text'] as String;
            case 'Clipboard.getData':
              return {'text': clipboard};
            case 'Clipboard.hasStrings':
              return {'value': clipboard != null};
          }
          return null;
        },
      );
      await tester.pumpWidget(app());
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
    }

    TextEditingController field(WidgetTester tester) =>
        tester.widget<TextField>(find.byType(TextField).first).controller!;

    Future<void> ctrl(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
    }

    testWidgets('a mode shows its name and its hint, and can be left', (
      tester,
    ) async {
      await mount(tester);
      await tester.enterText(find.byType(TextField), '!');
      await tester.pumpAndSettle();
      expect(field(tester).text, isEmpty);
      expect(find.text('Shell command'), findsOneWidget);
      expect(find.text('Run a command'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pumpAndSettle();
      expect(find.text('Shell command'), findsNothing);
      await tester.enterText(find.byType(TextField), '!');
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Leave Shell command'));
      await tester.pumpAndSettle();
      expect(find.text('Shell command'), findsNothing);
    });

    testWidgets('the arrow keys go through what was sent', (tester) async {
      await mount(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(field(tester).text, 'second');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(field(tester).text, isEmpty);
    });

    testWidgets('Ctrl+R searches what was sent', (tester) async {
      await mount(tester);
      await ctrl(tester, LogicalKeyboardKey.keyR);
      expect(find.byType(TextField), findsNWidgets(2));
      await tester.enterText(find.byType(TextField).last, 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No sent message holds "zzz"'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(field(tester).text, 'git status');
      expect(find.text('Shell command'), findsOneWidget);
      expect(submissions, isEmpty);
      // The field has the keys again.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(submissions.single.prefixMode, 'shell');
    });

    testWidgets('the search takes a press, Escape and a press elsewhere', (
      tester,
    ) async {
      await mount(tester);
      await ctrl(tester, LogicalKeyboardKey.keyR);
      await tester.tap(find.text('first'));
      await tester.pumpAndSettle();
      expect(field(tester).text, 'first');
      await ctrl(tester, LogicalKeyboardKey.keyR);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      await ctrl(tester, LogicalKeyboardKey.keyR);
      expect(find.byType(TextField), findsNWidgets(2));
      await tester.tapAt(const Offset(700, 20));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(field(tester).text, 'first');
    });

    testWidgets('the search can be open before the composer is there', (
      tester,
    ) async {
      final controller = RefractionComposerController(history: sent)
        ..openHistorySearch();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.light(),
            child: Scaffold(body: RefractionComposer(controller: controller)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('git status'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(controller.state.value, 'second');
    });

    testWidgets('another list of sent messages replaces the first', (
      tester,
    ) async {
      await mount(tester);
      await tester.pumpWidget(
        app(history: const [ComposerHistoryEntry(text: 'new one')]),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      expect(field(tester).text, 'new one');
    });

    testWidgets('a long paste is one piece, and is copied and cut whole', (
      tester,
    ) async {
      await mount(tester);
      clipboard = long;
      await ctrl(tester, LogicalKeyboardKey.keyV);
      expect(field(tester).text, piece);
      clipboard = null;
      await ctrl(tester, LogicalKeyboardKey.keyA);
      await ctrl(tester, LogicalKeyboardKey.keyC);
      expect(clipboard, long);
      expect(field(tester).text, piece);
      clipboard = null;
      await ctrl(tester, LogicalKeyboardKey.keyX);
      expect(clipboard, long);
      expect(field(tester).text, isEmpty);
      clipboard = 'short';
      await ctrl(tester, LogicalKeyboardKey.keyV);
      expect(field(tester).text, 'short');
      await ctrl(tester, LogicalKeyboardKey.keyA);
      await ctrl(tester, LogicalKeyboardKey.keyX);
      expect(clipboard, 'short');
      expect(field(tester).text, isEmpty);
    });

    testWidgets('the hint starts where the command ends', (tester) async {
      await mount(tester);
      await tester.enterText(find.byType(TextField), '/rev');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      final ghost = find.text('/review <number>', findRichText: true);
      expect(ghost, findsOneWidget);
      final shown = tester.renderObject<RenderBox>(ghost);
      final editor = tester
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable;
      expect(
        shown.localToGlobal(Offset.zero),
        editor.localToGlobal(Offset.zero),
      );
      expect(shown.size.height, editor.size.height);
      await tester.enterText(find.byType(TextField), '/review 4');
      await tester.pumpAndSettle();
      expect(ghost, findsNothing);
    });
  });
}
