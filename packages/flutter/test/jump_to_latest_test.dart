import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

const _row = 50.0;

/// A list of rows, 300 high, with the button under it.
class _Messages extends StatelessWidget {
  const _Messages(
    this.controller,
    this.count, {
    this.reverse = false,
    this.target = RefractionJumpTarget.latest,
    this.still = false,
    this.announces = true,
  });

  final RefractionJumpToLatestController controller;
  final int count;
  final bool reverse;
  final RefractionJumpTarget target;
  final bool still;
  final bool announces;

  @override
  Widget build(BuildContext context) => themed(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: still, supportsAnnounce: announces),
        child: SizedBox(
          height: 360,
          child: Column(
            children: [
              SizedBox(
                height: 300,
                child: ListView.builder(
                  controller: controller.scrollController,
                  reverse: reverse,
                  itemExtent: _row,
                  itemCount: count,
                  itemBuilder: (_, i) => Text('row $i'),
                ),
              ),
              RefractionJumpToLatest(controller: controller, target: target),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  late ScrollController scroll;

  setUp(() => scroll = ScrollController());
  tearDown(() => scroll.dispose());

  RefractionJumpToLatestController make({
    List<Object>? keys,
    int count = 0,
    bool stickToEnd = false,
    RefractionScrollToItem? scrollToItem,
  }) {
    final controller = RefractionJumpToLatestController(
      scrollController: scroll,
      keys: keys,
      count: count,
      stickToEnd: stickToEnd,
      scrollToItem: scrollToItem,
    );
    addTearDown(controller.dispose);
    return controller;
  }

  bool shown(WidgetTester tester) =>
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity == 1;

  testWidgets('it shows only while the newest item is out of view', (
    tester,
  ) async {
    final controller = make(count: 20);
    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    expect(controller.atEnd, isFalse);
    expect(shown(tester), isTrue);
    expect(find.text('Jump to latest'), findsOneWidget);

    // Near the end is at the end.
    scroll.jumpTo(scroll.position.maxScrollExtent - 33);
    await tester.pumpAndSettle();
    expect(shown(tester), isTrue);
    scroll.jumpTo(scroll.position.maxScrollExtent - 32);
    await tester.pumpAndSettle();
    expect(shown(tester), isFalse);
    expect(find.semantics.byLabel('Jump to latest'), findsNothing);
  });

  testWidgets('a press goes to the newest item', (tester) async {
    final controller = make(count: 20);
    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(RefractionJumpToLatest));
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.atEnd, isFalse, reason: 'it scrolls there');
    await tester.pumpAndSettle();
    expect(scroll.offset, scroll.position.maxScrollExtent);
    expect(controller.atEnd, isTrue);
  });

  testWidgets('it goes there at once for a reader who wants less motion', (
    tester,
  ) async {
    final controller = make(count: 20);
    await tester.pumpWidget(_Messages(controller, 20, still: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(RefractionJumpToLatest));
    await tester.pump();
    expect(scroll.offset, scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(shown(tester), isFalse);
  });

  testWidgets('it counts what came in while the reader was elsewhere', (
    tester,
  ) async {
    final keys = [for (var i = 0; i < 20; i++) 'k$i'];
    final controller = make(keys: keys);
    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    expect(controller.firstUnreadIndex, isNull);

    controller.updateKeys([...keys, 'a']);
    await tester.pump();
    expect(find.text('1 new message'), findsOneWidget);

    // Older messages above are not new.
    controller.updateKeys(['old', ...keys, 'a', 'b']);
    await tester.pump();
    expect(find.text('2 new messages'), findsOneWidget);
    expect(controller.firstUnreadKey, 'a');
    expect(controller.firstUnreadIndex, 21);

    // One that is taken back is no longer counted.
    controller.updateKeys(['old', ...keys, 'b']);
    await tester.pump();
    expect(controller.newCount, 1);
    expect(controller.firstUnreadKey, 'b');

    // The same messages change nothing.
    var told = 0;
    controller.addListener(() => told++);
    controller.updateKeys(['old', ...keys, 'b']);
    expect(told, 0);

    // Another conversation has nothing in common.
    controller.updateKeys(['x', 'y']);
    expect(controller.newCount, 0);

    await tester.pumpAndSettle();
  });

  testWidgets('messages that fill an empty list are new', (tester) async {
    final controller = make(keys: []);
    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    controller.updateKeys(['a', 'b']);
    expect(controller.newCount, 2);
    await tester.pumpAndSettle();
  });

  testWidgets('without keys it counts how many more there are', (tester) async {
    final controller = make(count: 20);
    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    controller.updateCount(23);
    expect(controller.newCount, 3);
    expect(controller.firstUnreadKey, isNull);
    expect(controller.firstUnreadIndex, 20);
    controller.updateCount(23);
    expect(controller.newCount, 3);
    controller.updateCount(2);
    expect(controller.newCount, 2, reason: 'never more than there are');
    await tester.pumpAndSettle();
  });

  testWidgets('at the end nothing is new, and the count goes away there', (
    tester,
  ) async {
    final controller = make(count: 20);
    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    controller.updateCount(22);
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(controller.newCount, 0);

    controller.updateCount(23);
    expect(controller.newCount, 0);
    await tester.pumpAndSettle();
  });

  testWidgets('it stays at the end when more comes in', (tester) async {
    final controller = make(count: 20, stickToEnd: true);
    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();

    await tester.pumpWidget(_Messages(controller, 30));
    controller.updateCount(30);
    await tester.pumpAndSettle();
    expect(scroll.offset, 30 * _row - 300);
    expect(controller.atEnd, isTrue);

    // Not when the reader is elsewhere.
    scroll.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.pumpWidget(_Messages(controller, 40));
    controller.updateCount(40);
    await tester.pumpAndSettle();
    expect(scroll.offset, 0);
    expect(controller.newCount, 10);
  });

  testWidgets('the newest item of a reversed list is at its start', (
    tester,
  ) async {
    final controller = make(count: 20);
    await tester.pumpWidget(_Messages(controller, 20, reverse: true));
    await tester.pumpAndSettle();
    expect(controller.atEnd, isTrue);
    scroll.jumpTo(200);
    await tester.pumpAndSettle();
    expect(shown(tester), isTrue);
    await tester.tap(find.byType(RefractionJumpToLatest));
    await tester.pumpAndSettle();
    expect(scroll.offset, 0);
  });

  testWidgets('a press can go to the first new item', (tester) async {
    final asked = <Object?>[];
    final controller = make(
      keys: [for (var i = 0; i < 20; i++) i],
      scrollToItem: (key, index, {required animate}) =>
          asked.addAll([key, index, animate]),
    );
    await tester.pumpWidget(
      _Messages(controller, 20, target: RefractionJumpTarget.firstUnread),
    );
    await tester.pumpAndSettle();
    controller.updateKeys([for (var i = 0; i < 22; i++) i]);
    await tester.pump();
    await tester.tap(find.byType(RefractionJumpToLatest));
    await tester.pumpAndSettle();
    expect(asked, [20, 20, true]);
    expect(controller.newCount, 0);

    // With nothing new it goes to the newest.
    await tester.tap(find.byType(RefractionJumpToLatest));
    await tester.pumpAndSettle();
    expect(scroll.offset, scroll.position.maxScrollExtent);
    expect(asked, hasLength(3));
  });

  testWidgets('a screen reader hears one number for messages in a burst', (
    tester,
  ) async {
    final controller = make(count: 20);
    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    controller.updateCount(21);
    await tester.pump(const Duration(milliseconds: 500));
    controller.updateCount(23);
    await tester.pump(const Duration(milliseconds: 499));
    expect(tester.takeAnnouncements(), isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.takeAnnouncements().map((a) => a.message), [
      '3 new messages',
    ]);

    // Nothing is said once they have been read.
    controller.updateCount(24);
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(tester.takeAnnouncements(), isEmpty);
  });

  testWidgets('it is a live region where nothing can be announced', (
    tester,
  ) async {
    final controller = make(count: 20);
    await tester.pumpWidget(_Messages(controller, 20, announces: false));
    await tester.pumpAndSettle();
    controller.updateCount(21);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeAnnouncements(), isEmpty);
    expect(
      tester.getSemantics(find.text('1 new message')),
      isSemantics(isLiveRegion: true, isButton: true),
    );
  });

  testWidgets('it looks again when the window changes', (tester) async {
    addTearDown(tester.view.reset);
    final controller = make(count: 20);
    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    scroll.position.correctPixels(scroll.position.maxScrollExtent);
    tester.view.physicalSize = const Size(2000, 2000);
    await tester.pumpAndSettle();
    expect(controller.atEnd, isTrue);
  });

  testWidgets('it can be told while the app builds', (tester) async {
    final controller = make(count: 20);
    Widget app(int count) => Builder(
      builder: (context) {
        controller.updateCount(count);
        return _Messages(controller, count);
      },
    );
    await tester.pumpWidget(app(20));
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(21));
    await tester.pumpAndSettle();
    expect(find.text('1 new message'), findsOneWidget);
  });

  testWidgets('it follows another controller', (tester) async {
    final first = make(count: 20);
    await tester.pumpWidget(_Messages(first, 20));
    await tester.pumpAndSettle();
    first.updateCount(21);
    final second = make(count: 20);
    await tester.pumpWidget(_Messages(second, 20));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Jump to latest'), findsOneWidget);
    expect(tester.takeAnnouncements(), isEmpty);
    second.updateCount(22);
    await tester.pump();
    expect(find.text('2 new messages'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  testWidgets('it shows where the keyboard and the mouse are', (tester) async {
    final controller = make(count: 20);
    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    BoxDecoration box() =>
        tester
                .widget<Container>(
                  find.descendant(
                    of: find.byType(RefractionJumpToLatest),
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;
    final plain = box();
    // The keyboard first: Flutter does not tell a widget when a mouse that
    // is plugged in changes the highlight mode.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(box().boxShadow!.length, plain.boxShadow!.length + 2);
    expect(box().color, plain.color);
    await hover(tester, find.byType(RefractionJumpToLatest));
    expect(box().color, isNot(plain.color));
  });

  test('a controller without a list does nothing', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final controller = make(count: 3);
    await controller.jump();
    controller.measure();
    expect(controller.atEnd, isTrue);
  });
}
