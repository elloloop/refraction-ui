import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/press_look.dart';

import 'widget_test_helper.dart';
import 'theme_sweep.dart';

const _row = 50.0;

/// A list of rows, 300 high, with the button under it.
class _Messages extends StatelessWidget {
  const _Messages(
    this.controller,
    this.count, {
    this.reverse = false,
    this.jumpTo = RefractionJumpTarget.latest,
    this.style,
    this.still = false,
    this.announces = true,
  });

  final RefractionJumpToLatestController controller;
  final int count;
  final bool reverse;
  final RefractionJumpTarget jumpTo;
  final RefractionJumpToLatestStyle? style;
  final bool still;
  final bool announces;

  @override
  Widget build(BuildContext context) => themed(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: still, supportsAnnounce: announces),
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
              RefractionJumpToLatest(
                controller: controller,
                jumpTo: jumpTo,
                style: style,
              ),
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
    double threshold = 32,
  }) {
    final controller = RefractionJumpToLatestController(
      scrollController: scroll,
      keys: keys,
      count: count,
      stickToEnd: stickToEnd,
      threshold: threshold,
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

  group('while the newest item is being written', () {
    /// Ten rows, and a last one that is [last] high.
    Future<void> show(
      WidgetTester tester,
      RefractionJumpToLatestController controller,
      double last,
    ) => tester.pumpWidget(
      themed(
        Column(
          children: [
            SizedBox(
              height: 300,
              child: ListView(
                controller: scroll,
                physics: const ClampingScrollPhysics(),
                children: [
                  for (var i = 0; i < 10; i++)
                    SizedBox(height: _row, child: Text('row $i')),
                  SizedBox(height: last),
                ],
              ),
            ),
            RefractionJumpToLatest(controller: controller),
          ],
        ),
      ),
    );

    testWidgets('a list at its end goes on to the new end', (tester) async {
      final controller = make(count: 11, stickToEnd: true);
      await show(tester, controller, 20);
      await tester.pumpAndSettle();
      expect(scroll.offset, 0, reason: 'it opens where the app opens it');
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();

      for (final last in [40.0, 60.0, 400.0]) {
        await show(tester, controller, last);
        await tester.pumpAndSettle();
        expect(scroll.offset, 10 * _row + last - 300);
        expect(shown(tester), isFalse);
      }
    });

    testWidgets('a reader who scrolled up is left alone', (tester) async {
      final controller = make(count: 11, stickToEnd: true);
      await show(tester, controller, 20);
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();

      // A few pixels are enough.
      final place = scroll.offset - 10;
      scroll.jumpTo(place);
      await tester.pumpAndSettle();
      expect(controller.atEnd, isTrue);
      await show(tester, controller, 40);
      await tester.pumpAndSettle();
      expect(scroll.offset, place);
      await show(tester, controller, 200);
      await tester.pumpAndSettle();
      expect(scroll.offset, place);
      expect(shown(tester), isTrue);

      // Back at the end, it goes on.
      await tester.tap(find.byType(RefractionJumpToLatest));
      await tester.pumpAndSettle();
      await show(tester, controller, 300);
      await tester.pumpAndSettle();
      expect(scroll.offset, scroll.position.maxScrollExtent);
    });

    testWidgets('without stickToEnd the button shows', (tester) async {
      final controller = make(count: 11);
      await show(tester, controller, 20);
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
      final place = scroll.offset;
      expect(shown(tester), isFalse);
      await show(tester, controller, 100);
      await tester.pumpAndSettle();
      expect(scroll.offset, place);
      expect(shown(tester), isTrue);
    });
  });

  testWidgets('a reader who takes hold of the list on its way keeps it', (
    tester,
  ) async {
    final controller = make(count: 40, stickToEnd: true);
    await tester.pumpWidget(_Messages(controller, 40));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(RefractionJumpToLatest));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    await tester.pump();
    final place = scroll.offset;
    expect(place, inExclusiveRange(0, scroll.position.maxScrollExtent - 32));
    await tester.pump(const Duration(seconds: 1));
    await finger.up();
    await tester.pumpAndSettle();
    expect(scroll.offset, place);
    expect(shown(tester), isTrue);
  });

  testWidgets('a list that is pulled past its end is at its end', (
    tester,
  ) async {
    final controller = make(count: 20);
    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    scroll.position.correctPixels(scroll.position.maxScrollExtent + 60);
    controller.measure();
    expect(controller.atEnd, isTrue);
    await tester.pumpAndSettle();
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
      _Messages(controller, 20, jumpTo: RefractionJumpTarget.firstUnread),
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

  testWidgets('its style sets the room by the arrow and the pace', (
    tester,
  ) async {
    final controller = make(count: 20);
    double gap() =>
        tester.getTopLeft(find.text('Jump to latest')).dx -
        tester.getTopRight(find.byType(RefractionIcon)).dx;
    double down() =>
        tester.getTopLeft(find.byType(PressLook)).dy -
        tester.getTopLeft(find.byType(RefractionJumpToLatest)).dy;
    AnimatedOpacity fade() => tester.widget(find.byType(AnimatedOpacity));

    await tester.pumpWidget(_Messages(controller, 20));
    await tester.pumpAndSettle();
    expect(gap(), 6);
    expect(down(), 0);
    expect(fade().duration, const Duration(milliseconds: 200));
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(down(), 8);

    const slow = Duration(milliseconds: 500);
    const style = RefractionJumpToLatestStyle(gap: 12, duration: slow);
    await tester.pumpWidget(_Messages(controller, 20, style: style));
    await tester.pumpAndSettle();
    expect(gap(), 12);
    expect(fade().duration, slow);

    await tester.pumpWidget(
      _Messages(controller, 20, style: style, still: true),
    );
    await tester.pumpAndSettle();
    expect(down(), 0);
    expect(fade().duration, Duration.zero);
  });

  testWidgets('the keyboard is back at the list once the button hides', (
    tester,
  ) async {
    final controller = make(count: 20);
    final list = FocusNode();
    addTearDown(list.dispose);
    await tester.pumpWidget(
      themed(
        Column(
          children: [
            Focus(
              focusNode: list,
              child: SizedBox(
                height: 300,
                child: ListView.builder(
                  controller: scroll,
                  itemExtent: _row,
                  itemCount: 20,
                  itemBuilder: (_, i) => Text('row $i'),
                ),
              ),
            ),
            RefractionJumpToLatest(controller: controller),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    list.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(list.hasFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(shown(tester), isFalse);
    expect(list.hasPrimaryFocus, isTrue);
  });

  test('a threshold or a count below nothing is nothing', () {
    final controller = make(count: -3, threshold: -8);
    expect(controller.threshold, 0);
    controller.updateCount(-1);
    expect(controller.newCount, 0);
  });

  test('target is the old name of jumpTo', () {
    final controller = make(count: 3);
    final old = RefractionJumpToLatest(
      controller: controller,
      // ignore: deprecated_member_use_from_same_package
      target: RefractionJumpTarget.firstUnread,
    );
    expect(old.jumpTo, RefractionJumpTarget.firstUnread);
  });

  test('a controller without a list does nothing', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final controller = make(count: 3);
    await controller.jump();
    controller.measure();
    expect(controller.atEnd, isTrue);
  });

  expectReadableInEveryTheme('a button to the newest message', () {
    final scroll = ScrollController(initialScrollOffset: 100);
    final controller = RefractionJumpToLatestController(
      scrollController: scroll,
      count: 20,
    );
    return SizedBox(
      height: 400,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          ListView.builder(
            controller: scroll,
            itemExtent: _row,
            itemCount: 20,
            itemBuilder: (_, i) => const SizedBox(),
          ),
          RefractionJumpToLatest(controller: controller),
        ],
      ),
    );
  });

  testWidgets('its own style wins over the theme, and that over its button', (
    tester,
  ) async {
    const button = Color(0xFF112233);
    const brand = Color(0xFF445566);
    const own = Color(0xFF778899);
    final controller = make(count: 20);
    Future<BoxDecoration> show({
      RefractionJumpToLatestStyle? theme,
      RefractionJumpToLatestStyle? style,
    }) async {
      await tester.pumpWidget(
        themed(
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: scroll,
                  itemExtent: _row,
                  itemCount: 20,
                  itemBuilder: (_, i) => Text('row $i'),
                ),
              ),
              RefractionJumpToLatest(controller: controller, style: style),
            ],
          ),
          theme: RefractionThemeData.light().copyWith(
            componentStyles: [
              const RefractionButtonStyle(background: button),
              ?theme,
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester
              .widget<Container>(
                find.descendant(
                  of: find.byType(RefractionJumpToLatest),
                  matching: find.byType(Container),
                ),
              )
              .decoration!
          as BoxDecoration;
    }

    expect((await show()).color, button);
    const square = BorderRadius.zero;
    const theme = RefractionJumpToLatestStyle(
      background: brand,
      borderRadius: square,
    );
    expect((await show(theme: theme)).color, brand);
    final box = await show(
      theme: theme,
      style: const RefractionJumpToLatestStyle(background: own),
    );
    expect(box.color, own);
    expect(box.borderRadius, square);
  });
}
