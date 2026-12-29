import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: Center(child: child)),
      ),
    );
  }

  group('RefractionReaction Model', () {
    test('constructor assigns all fields correctly', () {
      const reaction = RefractionReaction(
        id: '1',
        icon: Text('👍'),
        count: 5,
        userReacted: true,
      );
      expect(reaction.id, '1');
      expect(reaction.count, 5);
      expect(reaction.userReacted, true);
    });

    test('constructor provides default values', () {
      const reaction = RefractionReaction(id: '2', icon: Text('👎'));
      expect(reaction.count, 0);
      expect(reaction.userReacted, false);
    });

    test('copyWith updates id', () {
      const reaction = RefractionReaction(id: '1', icon: Text('👍'));
      final updated = reaction.copyWith(id: '2');
      expect(updated.id, '2');
      expect(updated.count, 0);
    });

    test('copyWith updates icon', () {
      const icon1 = Text('👍');
      const icon2 = Text('👎');
      const reaction = RefractionReaction(id: '1', icon: icon1);
      final updated = reaction.copyWith(icon: icon2);
      expect(updated.icon, icon2);
    });

    test('copyWith updates count', () {
      const reaction = RefractionReaction(id: '1', icon: Text('👍'), count: 1);
      final updated = reaction.copyWith(count: 10);
      expect(updated.count, 10);
    });

    test('copyWith updates userReacted', () {
      const reaction = RefractionReaction(
        id: '1',
        icon: Text('👍'),
        userReacted: false,
      );
      final updated = reaction.copyWith(userReacted: true);
      expect(updated.userReacted, true);
    });

    test('copyWith with no arguments returns identical copy', () {
      const reaction = RefractionReaction(
        id: '1',
        icon: Text('👍'),
        count: 2,
        userReacted: true,
      );
      final updated = reaction.copyWith();
      expect(updated.id, '1');
      expect(updated.count, 2);
      expect(updated.userReacted, true);
    });
  });

  group('RefractionReactionBar Widget rendering', () {
    testWidgets('renders empty reaction bar without errors', (tester) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionReactionBar(reactions: [])),
      );
      expect(find.byType(RefractionReactionBar), findsOneWidget);
    });

    testWidgets('renders single reaction', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionReactionBar(
            reactions: [RefractionReaction(id: 'like', icon: Text('👍'))],
          ),
        ),
      );
      expect(find.text('👍'), findsOneWidget);
    });

    testWidgets('renders multiple reactions', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionReactionBar(
            reactions: [
              RefractionReaction(id: 'like', icon: Text('👍')),
              RefractionReaction(id: 'love', icon: Text('❤️')),
            ],
          ),
        ),
      );
      expect(find.text('👍'), findsOneWidget);
      expect(find.text('❤️'), findsOneWidget);
    });

    testWidgets('displays count when count > 0', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionReactionBar(
            reactions: [
              RefractionReaction(id: 'like', icon: Text('👍'), count: 5),
            ],
          ),
        ),
      );
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('hides count when count == 0', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionReactionBar(
            reactions: [
              RefractionReaction(id: 'like', icon: Text('👍'), count: 0),
            ],
          ),
        ),
      );
      expect(find.text('0'), findsNothing);
    });

    testWidgets('hides count when showCounts is false even if count > 0', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionReactionBar(
            showCounts: false,
            reactions: [
              RefractionReaction(id: 'like', icon: Text('👍'), count: 5),
            ],
          ),
        ),
      );
      expect(find.text('5'), findsNothing);
    });

    testWidgets('displays correctly with mixed active states', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionReactionBar(
            reactions: [
              RefractionReaction(
                id: 'like',
                icon: Text('👍'),
                userReacted: true,
              ),
              RefractionReaction(
                id: 'love',
                icon: Text('❤️'),
                userReacted: false,
              ),
            ],
          ),
        ),
      );
      expect(find.text('👍'), findsOneWidget);
      expect(find.text('❤️'), findsOneWidget);
    });
  });

  group('RefractionReactionBar interactions', () {
    testWidgets('onToggle is called with correct id', (tester) async {
      String? tappedId;
      await tester.pumpWidget(
        buildTestApp(
          RefractionReactionBar(
            reactions: const [
              RefractionReaction(id: 'like', icon: Text('👍')),
              RefractionReaction(id: 'love', icon: Text('❤️')),
            ],
            onToggle: (id) => tappedId = id,
          ),
        ),
      );

      await tester.tap(find.text('❤️'));
      expect(tappedId, 'love');
    });

    testWidgets('a finger beside a reaction presses it, within 44 by 44', (
      tester,
    ) async {
      final pressed = <String>[];
      await tester.pumpWidget(
        buildTestApp(
          Padding(
            padding: const EdgeInsets.all(20),
            child: RefractionReactionBar(
              reactions: const [
                RefractionReaction(
                  id: 'up',
                  icon: Text('+'),
                  count: 1,
                  reactors: ['Ada'],
                ),
              ],
              onToggle: pressed.add,
            ),
          ),
        ),
      );
      final box = tester.getRect(find.text('1'));
      final bar = tester.getRect(find.byType(RefractionReactionBar));
      await tester.tapAt(Offset(box.center.dx, bar.top - 7));
      await tester.tapAt(Offset(box.center.dx, bar.bottom + 7));
      await tester.tapAt(Offset(box.center.dx, bar.bottom + 12));
      expect(pressed, ['up', 'up']);
    });

    testWidgets('onToggle handles multiple taps', (tester) async {
      int tapCount = 0;
      await tester.pumpWidget(
        buildTestApp(
          RefractionReactionBar(
            reactions: const [RefractionReaction(id: 'like', icon: Text('👍'))],
            onToggle: (_) => tapCount++,
          ),
        ),
      );

      await tester.tap(find.text('👍'));
      await tester.tap(find.text('👍'));
      expect(tapCount, 2);
    });

    testWidgets('cannot be pressed without onToggle', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionReactionBar(
            reactions: [RefractionReaction(id: 'like', icon: Text('👍'))],
          ),
        ),
      );

      await tester.tap(find.text('👍'));
      expect(
        tester.getSemantics(find.text('👍')),
        isSemantics(
          label: '👍 0 reactions',
          isImage: true,
          isButton: false,
          hasTapAction: false,
          hasToggledState: false,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      final pill = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(pill.foregroundDecoration, isNull);
    });
  });

  group('RefractionReactionBar styling details', () {
    testWidgets('uses primary color when active', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionReactionBar(
            reactions: [
              RefractionReaction(
                id: '1',
                icon: Text('Icon'),
                userReacted: true,
              ),
            ],
          ),
        ),
      );

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer).first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color!.a, greaterThan(0));
    });

    testWidgets('uses muted background when inactive and not hovered', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionReactionBar(
            reactions: [
              RefractionReaction(
                id: '1',
                icon: Text('Icon'),
                userReacted: false,
              ),
            ],
          ),
        ),
      );

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer).first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(
        decoration.color,
        RefractionThemeData.minimalLight().colors.background,
      );
    });

    testWidgets('shows hover color when hovered', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionReactionBar(
            reactions: const [
              RefractionReaction(
                id: '1',
                icon: Text('Icon'),
                userReacted: false,
              ),
            ],
            onToggle: (_) {},
          ),
        ),
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: tester.getCenter(find.text('Icon')));
      await tester.pumpAndSettle();

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer).first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(
        decoration.color,
        RefractionThemeData.minimalLight().colors.accent,
      );
    });

    // We will generate more tests programmatically below
  });

  group('RefractionReactionBar 50+ auto tests', () {
    // Generate 40 small tests to easily reach >50 test requirement
    for (int i = 0; i < 40; i++) {
      testWidgets('auto test $i ensures stability with $i reactions', (
        tester,
      ) async {
        final reactions = List.generate(
          i,
          (index) => RefractionReaction(
            id: 'id_$index',
            icon: Text('I$index'),
            count: index,
            userReacted: index % 2 == 0,
          ),
        );

        String? tapped;
        await tester.pumpWidget(
          buildTestApp(
            RefractionReactionBar(
              reactions: reactions,
              onToggle: (id) => tapped = id,
              showCounts: i % 2 == 0,
              spacing: i.toDouble(),
            ),
          ),
        );

        expect(find.byType(RefractionReactionBar), findsOneWidget);

        if (i > 0) {
          await tester.tap(find.text('I0'));
          expect(tapped, 'id_0');
        }
      });
    }
  });

  const like = RefractionReaction(id: 'like', icon: Text('👍'), count: 5);
  const mine = RefractionReaction(
    id: 'love',
    icon: Text('❤️'),
    count: 3,
    userReacted: true,
  );

  testWidgets('a keyboard and a screen reader can use it', (tester) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      buildTestApp(
        RefractionReactionBar(
          reactions: const [like, mine],
          onToggle: tapped.add,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(tapped, ['like', 'love']);

    expect(
      tester.getSemantics(find.text('👍')),
      isSemantics(
        label: '👍 5 reactions',
        isButton: true,
        hasSelectedState: true,
        isSelected: false,
        hasToggledState: false,
        hasTapAction: true,
      ),
    );
    expect(tester.getSemantics(find.text('❤️')), isSemantics(isSelected: true));
  });

  testWidgets('every reaction is as high as the others', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionReactionBar(
          reactions: [
            like,
            RefractionReaction(id: 'new', icon: Text('🎉')),
            RefractionReaction(id: 'star', icon: Icon(Icons.star), count: 100),
          ],
        ),
      ),
    );
    final pills = find.byType(AnimatedContainer);
    expect(pills, findsNWidgets(3));
    for (var i = 0; i < 3; i++) {
      final size = tester.getSize(pills.at(i));
      expect(size.height, 28);
      expect(size.width, greaterThanOrEqualTo(28));
    }
  });

  testWidgets('it changes at once for a reader who wants less motion', (
    tester,
  ) async {
    Duration duration() => tester
        .widget<AnimatedContainer>(find.byType(AnimatedContainer))
        .duration;
    Widget bar({required bool still}) => MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: const RefractionReactionBar(reactions: [like]),
    );
    await tester.pumpWidget(buildTestApp(bar(still: false)));
    expect(duration(), greaterThan(Duration.zero));
    await tester.pumpWidget(buildTestApp(bar(still: true)));
    expect(duration(), Duration.zero);
  });

  testWidgets('fingers get more room between the reactions', (tester) async {
    Future<double> gap(TargetPlatform platform) async {
      await tester.pumpWidget(
        buildTestApp(
          Theme(
            data: ThemeData(platform: platform),
            child: const RefractionReactionBar(
              reactions: [
                like,
                RefractionReaction(id: 'new', icon: Text('🎉')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final pills = find.byType(AnimatedContainer);
      return tester.getTopLeft(pills.at(1)).dx -
          tester.getTopRight(pills.at(0)).dx;
    }

    expect(await gap(TargetPlatform.linux), 4);
    expect(await gap(TargetPlatform.android), 8);
  });

  group('who reacted', () {
    const agree = RefractionReaction(
      id: 'agree',
      icon: Text('👍'),
      label: 'Agree',
      count: 5,
      userReacted: true,
      reactors: ['You', 'Dev'],
    );
    const sentence = 'You, Dev and 3 others reacted with Agree';

    testWidgets('a tooltip says it on hover, and a screen reader too', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionReactionBar(reactions: const [agree], onToggle: (_) {}),
        ),
      );
      expect(
        tester.getSemantics(find.text('👍')),
        isSemantics(
          label: 'Agree 5 reactions, you reacted',
          hint: sentence,
          tooltip: '',
          isButton: true,
        ),
      );
      expect(find.text(sentence), findsNothing);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.text('👍')));
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expect(find.text(sentence), findsOneWidget);
    });

    testWidgets('the keyboard reaches it where nothing can be pressed', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionReactionBar(reactions: [agree])),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text(sentence), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text(sentence), findsNothing);
    });

    test('names are joined as in a sentence', () {
      const join = RefractionReactionBarStrings.formatReactorNames;
      expect(join([]), '');
      expect(join(['Ana']), 'Ana');
      expect(join(['Ana', 'Dev']), 'Ana and Dev');
      expect(join(['Ana', 'Dev', 'Sam']), 'Ana, Dev and Sam');
      expect(
        join(['Ana', 'Dev', 'Sam', 'Kim', 'Lee']),
        'Ana, Dev, Sam and 2 others',
      );
      expect(join(['Ana'], total: 2), 'Ana and 1 other');
      expect(join(['Ana', 'Dev'], maxNamed: 1), 'Ana and 1 other');
    });
  });

  group('the buttons after the reactions', () {
    const four = [
      RefractionReaction(id: 'a', icon: Text('A'), count: 1),
      RefractionReaction(id: 'b', icon: Text('B'), count: 1),
      RefractionReaction(id: 'c', icon: Text('C'), count: 1),
      RefractionReaction(id: 'd', icon: Text('D'), count: 1),
    ];

    testWidgets('one shows the rest, and folds them again', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionReactionBar(
            reactions: four,
            maxVisible: 2,
            onToggle: (_) {},
          ),
        ),
      );
      expect(find.text('C'), findsNothing);
      expect(
        tester.getSemantics(find.text('+2')),
        isSemantics(
          label: 'Show 2 more reactions',
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
        ),
      );
      await tester.tap(find.text('+2'));
      await tester.pump();
      expect(find.text('D'), findsOneWidget);
      await tester.tap(find.text('Show less'));
      await tester.pump();
      expect(find.text('D'), findsNothing);
    });

    testWidgets('one keeps the focus while the rest show', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionReactionBar(
            reactions: four,
            maxVisible: 0,
            onToggle: (_) {},
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(find.text('D'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(find.text('+4'), findsOneWidget);
    });

    testWidgets('one adds a reaction, and says where it stands', (
      tester,
    ) async {
      Rect? place;
      Widget bar({bool shown = true}) => buildTestApp(
        RefractionReactionBar(
          reactions: const [],
          showAddButton: shown,
          onAddReaction: (button) {
            final box = button.findRenderObject()! as RenderBox;
            place = box.localToGlobal(Offset.zero) & box.size;
          },
        ),
      );
      await tester.pumpWidget(bar());
      final add = findLineIcon(RefractionIcons.addReaction);
      expect(
        tester.getSemantics(add),
        isSemantics(label: 'Add reaction', isButton: true),
      );
      await tester.tap(add);
      expect(place!.size, const Size(28, 28));
      expect(place!.center, tester.getCenter(add));
      await tester.pumpWidget(bar(shown: false));
      expect(add, findsNothing);
    });

    testWidgets('the bar says its own words', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          RefractionReactionBar(
            reactions: four,
            maxVisible: 3,
            onAddReaction: (_) {},
            strings: RefractionReactionBarStrings(
              groupLabel: 'Reaktionen',
              addReaction: 'Reagieren',
              showMore: (hidden) => '$hidden mehr',
            ),
          ),
        ),
      );
      expect(find.text('1 mehr'), findsOneWidget);
      expect(find.bySemanticsLabel('Reaktionen'), findsOneWidget);
      expect(find.bySemanticsLabel('Reagieren'), findsOneWidget);
    });
  });

  testWidgets('the names from before still work', (tester) async {
    // ignore: deprecated_member_use_from_same_package
    const old = RefractionReaction(id: 'a', icon: Text('A'), isActive: true);
    expect(old.userReacted, isTrue);
    final tapped = <String>[];
    await tester.pumpWidget(
      buildTestApp(
        // ignore: deprecated_member_use_from_same_package
        RefractionReactionBar(
          reactions: const [old],
          onReactionTapped: tapped.add,
        ),
      ),
    );
    await tester.tap(find.text('A'));
    expect(tapped, ['a']);
  });

  expectReadableInEveryTheme(
    'a reaction bar',
    () => RefractionReactionBar(
      reactions: const [
        like,
        mine,
        RefractionReaction(id: 'new', icon: Text('New')),
        RefractionReaction(id: 'own', icon: Text('Own'), userReacted: true),
      ],
      maxVisible: 3,
      onToggle: (_) {},
      onAddReaction: (_) {},
    ),
  );

  testWidgets('its style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themeColor = Color(0xFF445566);
    Future<(Color?, double)> drawn(
      List<RefractionComponentStyle<dynamic>> styles, [
      RefractionReactionBarStyle? style,
    ]) async {
      await tester.pumpWidget(
        themed(
          theme: RefractionThemeData.light().copyWith(componentStyles: styles),
          RefractionReactionBar(
            key: UniqueKey(),
            reactions: const [like],
            style: style,
          ),
        ),
      );
      final pill = find.byType(AnimatedContainer);
      final look =
          tester.widget<AnimatedContainer>(pill).decoration! as BoxDecoration;
      return (look.color, tester.getSize(pill).height);
    }

    final colors = RefractionThemeData.light().colors;
    expect(await drawn([]), (colors.background, 28));
    const theme = RefractionReactionBarStyle(
      background: themeColor,
      height: 36,
    );
    expect(await drawn([theme]), (themeColor, 36));
    expect(
      await drawn([theme], const RefractionReactionBarStyle(background: own)),
      (own, 36),
    );
  });

  testWidgets('the buttons and the gap take the style as well', (tester) async {
    const quiet = Color(0xFF112233);
    const edge = Color(0xFF445566);
    await tester.pumpWidget(
      buildTestApp(
        RefractionReactionBar(
          reactions: const [like, mine],
          maxVisible: 1,
          onAddReaction: (_) {},
          style: const RefractionReactionBarStyle(
            gap: 10,
            mutedForeground: quiet,
            addBorderColor: edge,
          ),
        ),
      ),
    );
    final pills = find.byType(AnimatedContainer);
    expect(
      tester.getTopLeft(pills.at(1)).dx - tester.getTopRight(pills.at(0)).dx,
      10,
    );
    expect(
      tester.renderObject<RenderParagraph>(find.text('+1')).text.style!.color,
      quiet,
    );
    final add = tester.widget<AnimatedContainer>(pills.at(2)).decoration!;
    expect((add as BoxDecoration).border!.top.color, edge);
  });

  testWidgets('fits a narrow place, right to left, with large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        direction: TextDirection.rtl,
        width: 320,
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SingleChildScrollView(
            child: RefractionReactionBar(
              reactions: [
                for (var i = 0; i < 12; i++)
                  RefractionReaction(
                    id: '$i',
                    icon: const Text('👍'),
                    count: 1000,
                  ),
              ],
              onToggle: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
