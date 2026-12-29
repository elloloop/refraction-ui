import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui_media/refraction_ui_media.dart';

import 'on_picture.dart';

import 'line_icon_find.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets(
    'RefractionVideoTile displays name and initials fallback when mediaSlot is null',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(const RefractionVideoTile(name: 'Sarah Connor')),
      );

      expect(find.text('Sarah Connor'), findsOneWidget);
      // Initials: SC
      expect(find.text('SC'), findsOneWidget);
    },
  );

  testWidgets('takes the initials of the first and the last word', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionVideoTile(name: 'Ludwig van Beethoven')),
    );
    expect(find.text('LB'), findsOneWidget);
  });

  testWidgets('RefractionVideoTile displays mediaSlot when provided', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Sarah Connor',
          mediaSlot: Text('Custom Video Feed'),
        ),
      ),
    );

    expect(find.text('Sarah Connor'), findsOneWidget);
    expect(find.text('SC'), findsNothing);
    expect(find.text('Custom Video Feed'), findsOneWidget);
  });

  testWidgets('RefractionVideoTile displays mic off icon when muted', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Sarah Connor',
          micState: RefractionVideoTileMicState.muted,
        ),
      ),
    );

    expect(findLineIcon(RefractionIcons.tileMuted), findsOneWidget);
  });

  testWidgets('RefractionVideoTile displays reaction badge', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(name: 'Sarah Connor', reaction: Text('🔥')),
      ),
    );

    expect(find.text('🔥'), findsOneWidget);
  });

  Border edge(WidgetTester tester) =>
      (tester
                      .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                      .decoration!
                  as BoxDecoration)
              .border!
          as Border;

  final colors = RefractionThemeData.minimalLight().colors;

  testWidgets('says the name and the states, and marks each one', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Ada Lovelace',
          speaking: true,
          pinned: true,
          handRaised: true,
          micState: RefractionVideoTileMicState.muted,
          reaction: Text('yes'),
        ),
      ),
    );

    for (final said in [
      'Ada Lovelace',
      'Speaking',
      'Microphone muted',
      'Hand raised',
      'Pinned',
    ]) {
      expect(find.bySemanticsLabel(said), findsOneWidget, reason: said);
    }
    expect(find.bySemanticsLabel('AL'), findsNothing);
    expect(find.bySemanticsLabel('yes'), findsNothing);
    expect(findLineIcon(RefractionIcons.tileSpeaking), findsOneWidget);
    expect(findLineIcon(RefractionIcons.tileHand), findsOneWidget);
    expect(findLineIcon(RefractionIcons.tilePin), findsOneWidget);
    expect(edge(tester).top.color, colors.success);
  });

  testWidgets('draws the edge for a pin, and none for an idle tile', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionVideoTile(name: 'Ada', pinned: true)),
    );
    expect(edge(tester).top.color, colors.primary);

    await tester.pumpWidget(
      buildTestApp(const RefractionVideoTile(name: 'Ada')),
    );
    await tester.pumpAndSettle();
    expect(edge(tester).top.color.a, 0);
  });

  testWidgets('names a shared screen apart from the camera, in any words', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Ada',
          screenShare: true,
          labels: RefractionVideoTileLabels(screenShare: 'Sharing'),
        ),
      ),
    );

    expect(find.text('Ada (Sharing)'), findsOneWidget);
    expect(findLineIcon(RefractionIcons.tileScreen), findsOneWidget);
  });

  testWidgets('keeps its menu pressable and fills the parent when asked', (
    tester,
  ) async {
    var pressed = 0;
    final tile = RefractionVideoTile(name: 'Ada', fill: true, handRaised: true);
    await tester.pumpWidget(
      buildTestApp(
        SizedBox(
          width: 200,
          height: 300,
          child: tile.copyWith(
            menu: TextButton(
              onPressed: () => pressed++,
              child: const Text('More'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('More'));
    expect(pressed, 1);
    expect(tester.getSize(find.byType(RefractionVideoTile)).height, 300);
  });

  testWidgets('falls back to initials when the avatar cannot load', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Ada Lovelace',
          avatarUrl: 'https://example.invalid/a.png',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AL'), findsOneWidget);
  });

  testWidgets('fits a long name in a small right-to-left tile at large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: MediaQueryData(
              textScaler: TextScaler.linear(2),
              disableAnimations: true,
            ),
            child: SizedBox(
              width: 144,
              height: 81,
              child: RefractionVideoTile(
                name: 'Augusta Ada King, Countess of Lovelace',
                speaking: true,
                handRaised: true,
                pinned: true,
                micState: RefractionVideoTileMicState.muted,
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(findLineIcon(RefractionIcons.tileSpeaking)).dx,
      greaterThan(tester.getCenter(findLineIcon(RefractionIcons.tileMuted)).dx),
    );
  });

  const busy = RefractionVideoTile(
    name: 'Ada Lovelace',
    speaking: true,
    pinned: true,
    handRaised: true,
    screenShare: true,
    micState: RefractionVideoTileMicState.muted,
    reaction: Text('yes'),
    menu: RefractionIconButton(
      icon: Icon(Icons.more_horiz),
      label: 'More',
      onPressed: _nothing,
    ),
  );

  expectReadableOnAnyPicture(
    'what lies on a tile',
    () => busy,
    () => [
      find.text('Ada Lovelace (Presenting)'),
      findLineIcon(RefractionIcons.tileSpeaking),
      findLineIcon(RefractionIcons.tileScreen),
      findLineIcon(RefractionIcons.tileMuted),
      findLineIcon(RefractionIcons.tilePin),
      findLineIcon(RefractionIcons.tileHand),
      find.byIcon(Icons.more_horiz),
    ],
  );

  expectReadableInEveryTheme(
    'a tile with a face and one without',
    () => const Column(
      children: [
        busy,
        RefractionVideoTile(name: 'Ada'),
      ],
    ),
    size: const Size(400, 500),
  );

  testWidgets('keeps the avatar in the middle, and above the name', (
    tester,
  ) async {
    Future<(Rect, Rect)> at(double width, double height) async {
      await tester.pumpWidget(
        buildTestApp(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              height: height,
              child: const RefractionVideoTile(name: 'Ada', fill: true),
            ),
          ),
        ),
      );
      final avatar = find.byType(RefractionAvatar);
      return (
        avatar.evaluate().isEmpty ? Rect.zero : tester.getRect(avatar),
        tester.getRect(find.text('Ada')),
      );
    }

    var (avatar, name) = await at(640, 360);
    expect(avatar.center, const Offset(320, 180));
    expect(avatar.width, 112);

    // It grows with the room above the name, not with the whole tile.
    (avatar, _) = await at(400, 240);
    expect(avatar.width, 72);

    (avatar, name) = await at(144, 81);
    expect(avatar.width, greaterThanOrEqualTo(24));
    expect(avatar.bottom, lessThan(name.top));

    // Too small to tell anything.
    (avatar, _) = await at(90, 50);
    expect(avatar, Rect.zero);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.minimalLight();
    final themed = light.copyWith(
      componentStyles: [
        RefractionVideoTileStyle(
          background: light.colors.secondary,
          speakingEdgeColor: light.colors.info,
          nameBackground: light.colors.primary,
          badgeSize: 40,
          avatar: const RefractionAvatarStyle(size: 50),
          menuButton: RefractionIconButtonStyle(
            dimension: 30,
            button: RefractionButtonStyle(background: light.colors.warning),
          ),
        ),
      ],
    );
    Future<void> pump(
      RefractionThemeData data, [
      RefractionVideoTileStyle? style,
    ]) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: RefractionTheme(
            data: data,
            child: Scaffold(
              body: RefractionVideoTile(
                name: 'Ada',
                speaking: true,
                pinned: true,
                style: style,
                menu: busy.menu,
              ),
            ),
          ),
        ),
      ),
    );
    Color ground() => tester
        .widget<ColoredBox>(
          find
              .descendant(
                of: find.byType(RefractionVideoTile),
                matching: find.byType(ColoredBox),
              )
              .first,
        )
        .color;
    double badge() => tester
        .getSize(
          find
              .ancestor(
                of: findLineIcon(RefractionIcons.tilePin),
                matching: find.byType(Container),
              )
              .first,
        )
        .width;
    Color menu() => fillAround(tester, find.byIcon(Icons.more_horiz));

    await pump(light);
    expect(ground(), light.colors.muted);
    expect(edge(tester).top.color, light.colors.success);
    expect(
      fillAround(tester, find.text('Ada')),
      light.colors.background.withValues(alpha: 0.9),
    );
    expect(badge(), 28);
    expect(menu(), light.colors.background.withValues(alpha: 0.9));

    await pump(themed);
    await tester.pumpAndSettle();
    expect(ground(), light.colors.secondary);
    expect(edge(tester).top.color, light.colors.info);
    expect(fillAround(tester, find.text('Ada')), light.colors.primary);
    expect(badge(), 40);
    expect(tester.getSize(find.byType(RefractionAvatar)).width, 50);
    expect(menu(), light.colors.warning);

    await pump(
      themed,
      RefractionVideoTileStyle(
        nameBackground: light.colors.muted,
        badgeSize: 20,
        menuButton: RefractionIconButtonStyle(
          button: RefractionButtonStyle(background: light.colors.destructive),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(ground(), light.colors.secondary);
    expect(fillAround(tester, find.text('Ada')), light.colors.muted);
    expect(badge(), 20);
    expect(menu(), light.colors.destructive);
  });

  testWidgets('lines a menu button up with the badges', (tester) async {
    for (final target in [28.0, 36.0, 44.0]) {
      await tester.pumpWidget(
        buildTestApp(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 320,
              child: RefractionVideoTile(
                name: 'Ada',
                pinned: true,
                handRaised: true,
                menu: RefractionIconButton(
                  icon: const Icon(Icons.more_horiz),
                  label: 'More',
                  minTapTarget: target,
                  onPressed: _nothing,
                ),
              ),
            ),
          ),
        ),
      );
      const row = 8 + 28 / 2;
      for (final icon in [
        findLineIcon(RefractionIcons.tileHand),
        findLineIcon(RefractionIcons.tilePin),
        find.byIcon(Icons.more_horiz),
      ]) {
        expect(tester.getCenter(icon).dy, row, reason: '$target');
      }
      expect(tester.getCenter(find.byIcon(Icons.more_horiz)).dx, 320 - row);
    }
  });

  testWidgets('keeps the menu apart from the badges', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Ada',
          pinned: true,
          menu: SizedBox(key: ValueKey('menu'), width: 28, height: 28),
        ),
      ),
    );
    final pin = find.ancestor(
      of: findLineIcon(RefractionIcons.tilePin),
      matching: find.byType(Container),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('menu'))).dx,
      tester.getTopRight(pin.first).dx + 4,
    );
  });

  testWidgets('draws every badge to one measure', (tester) async {
    Future<void> pump([RefractionVideoTileStyle? style]) => tester.pumpWidget(
      buildTestApp(
        RefractionVideoTile(
          name: 'Ada',
          pinned: true,
          handRaised: true,
          reaction: const Text('!'),
          style: style,
        ),
      ),
    );
    Finder badge(Finder inside) =>
        find.ancestor(of: inside, matching: find.byType(Container)).first;
    BoxDecoration look(Finder inside) =>
        tester.widget<Container>(badge(inside)).decoration! as BoxDecoration;
    final pin = findLineIcon(RefractionIcons.tilePin);
    final hand = findLineIcon(RefractionIcons.tileHand);
    final reaction = find.text('!');

    await pump();
    for (final inside in [pin, hand, reaction]) {
      expect(tester.getSize(badge(inside)).height, 28);
      expect(look(inside).border, isNull);
    }
    expect(tester.widget<RefractionIcon>(pin).size, 16);
    expect(tester.widget<RefractionIcon>(hand).size, 16);
    expect(DefaultTextStyle.of(tester.element(reaction)).style.fontSize, 16);
    expect(look(reaction).color, look(pin).color);

    await pump(
      RefractionVideoTileStyle(
        badgeSize: 42,
        badgeRadius: BorderRadius.circular(6),
        badgeBackground: colors.card,
      ),
    );
    for (final inside in [pin, hand, reaction]) {
      expect(tester.getSize(badge(inside)).height, 42);
      expect(look(inside).borderRadius, BorderRadius.circular(6));
    }
    expect(tester.widget<RefractionIcon>(pin).size, 24);
    expect(DefaultTextStyle.of(tester.element(reaction)).style.fontSize, 24);
    expect(look(reaction).color, colors.card);
    expect(look(pin).color, colors.card);
  });

  testWidgets('takes the time of the edge from the style, then the theme', (
    tester,
  ) async {
    Duration time() => tester
        .widget<AnimatedContainer>(find.byType(AnimatedContainer))
        .duration;
    await tester.pumpWidget(
      buildTestApp(const RefractionVideoTile(name: 'Ada')),
    );
    expect(time(), RefractionThemeData.minimalLight().motionDuration);

    const slow = RefractionVideoTileStyle(duration: Duration(seconds: 1));
    await tester.pumpWidget(
      buildTestApp(const RefractionVideoTile(name: 'Ada', style: slow)),
    );
    expect(time(), const Duration(seconds: 1));

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: const RefractionVideoTile(name: 'Ada', style: slow),
          ),
        ),
      ),
    );
    expect(time(), Duration.zero);
  });

  testWidgets('leaves a menu button that has a fill as it is', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionVideoTile(
          name: 'Ada',
          menu: RefractionIconButton(
            icon: Icon(Icons.close),
            label: 'Remove',
            variant: RefractionButtonVariant.destructive,
            onPressed: _nothing,
          ),
        ),
      ),
    );
    expect(fillAround(tester, find.byIcon(Icons.close)), colors.destructive);
  });

  testWidgets('keeps the initials their size, and orders a name by its words', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: RefractionVideoTile(name: '\u05d3\u05e0\u05d4 Smith'),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('\u05d3\u05e0\u05d4 Smith')).textDirection,
      TextDirection.rtl,
    );
    final initials = tester.element(find.text('\u05d3S'));
    expect(MediaQuery.textScalerOf(initials), TextScaler.noScaling);
  });

  testWidgets('leaves the circle of a tile without a name empty', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(const RefractionVideoTile(name: '')));
    expect(find.text('?'), findsNothing);
    expect(find.byType(RefractionAvatar), findsOneWidget);
  });

  testWidgets('names a badge under the pointer', (tester) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionVideoTile(name: 'Ada', handRaised: true)),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(
      tester.getCenter(findLineIcon(RefractionIcons.tileHand)),
    );
    // Past the wait before a tooltip shows.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Hand raised'), findsOneWidget);
  });
}

void _nothing() {}
