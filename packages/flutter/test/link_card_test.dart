import 'package:refraction_ui/src/internal/link_address.dart';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

const _own = Color(0xFF0B7A4B);
const _themed = Color(0xFF7A0B4B);

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  RefractionThemeData data,
) => tester.pumpWidget(
  MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: RefractionTheme(
        data: data,
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 320, child: child),
          ),
        ),
      ),
    ),
  ),
);

BoxDecoration _box(WidgetTester tester) =>
    tester
            .widget<AnimatedContainer>(
              find
                  .descendant(
                    of: find.byType(RefractionLinkCard),
                    matching: find.byType(AnimatedContainer),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

TextStyle _text(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

void main() {
  expectReadableInEveryTheme(
    'a link card',
    () => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          RefractionLinkCard(
            title: 'Documentation',
            description: 'How to add the components to an app.',
            url: 'docs.example.com',
            icon: const Icon(Icons.menu_book),
            onTap: () {},
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 220,
            child: RefractionLinkCard(
              title: 'Everything that changed in the shared workspace settings',
              url: 'docs.example.com/a/very/long/address/that/does/not/fit',
              onTap: () {},
            ),
          ),
        ],
      ),
    ),
  );

  testWidgets('own style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.light();
    final themed = light.copyWith(
      componentStyles: const [
        RefractionLinkCardStyle(
          background: _themed,
          borderWidth: 3,
          titleStyle: TextStyle(fontSize: 30),
        ),
      ],
    );

    await _pump(tester, RefractionLinkCard(title: 'Docs', onTap: () {}), light);
    expect(_box(tester).color, light.colors.card);
    expect(_box(tester).borderRadius, BorderRadius.circular(light.radiusLg));

    await _pump(
      tester,
      RefractionLinkCard(title: 'Docs', onTap: () {}),
      themed,
    );
    expect(_box(tester).color, _themed);
    expect(_box(tester).border!.top.width, 3);
    expect(_text(tester, 'Docs').fontSize, 30);

    await _pump(
      tester,
      RefractionLinkCard(
        title: 'Docs',
        onTap: () {},
        style: const RefractionLinkCardStyle(
          background: _own,
          titleStyle: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      themed,
    );
    expect(_box(tester).color, _own);
    expect(_box(tester).border!.top.width, 3);
    expect(_text(tester, 'Docs').fontWeight, FontWeight.w900);
    expect(_text(tester, 'Docs').fontSize, 30);
  });

  testWidgets('the keyboard reaches it and opens it', (tester) async {
    var opened = 0;
    await _pump(
      tester,
      RefractionLinkCard(title: 'Docs', onTap: () => opened++),
      RefractionThemeData.light(),
    );
    AnimatedContainer card() =>
        tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    final before = tester.getTopLeft(find.text('Docs'));
    expect(card().foregroundDecoration, isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(card().foregroundDecoration, isNotNull);
    expect(tester.getTopLeft(find.text('Docs')), before);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.tap(find.text('Docs'));
    expect(opened, 2);
  });

  testWidgets('the pointer lifts it', (tester) async {
    final light = RefractionThemeData.light();
    await _pump(tester, RefractionLinkCard(title: 'Docs', onTap: () {}), light);
    final resting = _box(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('Docs')));
    await tester.pumpAndSettle();
    expect(_box(tester).color, isNot(resting.color));
    expect(_box(tester).border!.top.color, isNot(resting.border!.top.color));
    expect(_box(tester).boxShadow, light.elevationMd);

    await _pump(
      tester,
      RefractionLinkCard(
        title: 'Docs',
        onTap: () {},
        style: const RefractionLinkCardStyle(
          hoverBackground: _own,
          hoverBorderColor: _themed,
          hoverShadow: [],
        ),
      ),
      light,
    );
    await tester.pumpAndSettle();
    expect(_box(tester).color, _own);
    expect(_box(tester).border!.top.color, _themed);
    expect(_box(tester).boxShadow, isEmpty);
  });

  testWidgets('it holds content of your own, in its own color', (tester) async {
    await _pump(
      tester,
      RefractionLinkCard(
        onTap: () {},
        style: const RefractionLinkCardStyle(
          foreground: _own,
          padding: EdgeInsets.all(3),
        ),
        child: const Text('Anything'),
      ),
      RefractionThemeData.light(),
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('Anything'))).style.color,
      _own,
    );
    expect(tester.getTopLeft(find.text('Anything')), const Offset(4, 4));
  });

  testWidgets('its parts stand as far from each other as told', (tester) async {
    Future<(double, double, double)> gaps([
      RefractionLinkCardStyle? style,
    ]) async {
      await _pump(
        tester,
        RefractionLinkCard(
          title: 'Docs',
          description: 'All of it',
          url: 'docs.example.com',
          icon: const SizedBox(key: Key('icon'), width: 20, height: 20),
          onTap: () {},
          style: style,
        ),
        RefractionThemeData.light(),
      );
      Rect at(Finder finder) => tester.getRect(finder);
      final title = at(find.text('Docs'));
      final description = at(find.text('All of it'));
      double round(double gap) => (gap * 10).round() / 10;
      return (
        round(title.left - at(find.byKey(const Key('icon'))).right),
        round(description.top - title.bottom),
        round(at(find.text('docs.example.com')).top - description.bottom),
      );
    }

    expect(await gaps(), (12, 4, 8));
    expect(
      await gaps(
        const RefractionLinkCardStyle(gap: 20, descriptionGap: 9, urlGap: 1),
      ),
      (20, 9, 1),
    );
  });

  testWidgets('without an action it is dimmed and does not react', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final light = RefractionThemeData.light();
    await _pump(tester, const RefractionLinkCard(title: 'Docs'), light);
    expect(
      tester.widget<Opacity>(find.byType(Opacity)).opacity,
      light.disabledOpacity,
    );
    expect(
      tester.getSemantics(find.text('Docs')),
      matchesSemantics(label: 'Docs', isLink: true, hasEnabledState: true),
    );
    handle.dispose();
  });

  testWidgets('with an address it is a link that the browser follows', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final browser = _Followed();
    debugLinkBrowser = browser;
    addTearDown(() => debugLinkBrowser = null);
    await _pump(
      tester,
      const RefractionLinkCard(title: 'Docs', href: '/docs'),
      RefractionThemeData.light(),
    );
    final node = tester.getSemantics(find.text('Docs'));
    expect(node, isSemantics(isLink: true, isEnabled: true));
    expect(node.getSemanticsData().linkUrl, Uri.parse('/docs'));
    await tester.tap(find.text('Docs'));
    expect(browser.followed, ['/docs']);
    handle.dispose();
  });

  testWidgets('an empty address takes no line', (tester) async {
    await _pump(
      tester,
      RefractionLinkCard(title: 'Docs', url: '', onTap: () {}),
      RefractionThemeData.light(),
    );
    expect(find.byType(RefractionIcon), findsNothing);
  });

  testWidgets('a title beside content of its own says where it leads', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      RefractionLinkCard(
        title: 'The guide',
        onTap: () {},
        child: const Text('Own'),
      ),
      RefractionThemeData.light(),
    );
    expect(
      tester.getSemantics(find.text('Own')),
      isSemantics(label: 'Own', hint: 'The guide'),
    );
    handle.dispose();
  });

  testWidgets('its icon stands where the reader starts', (tester) async {
    await tester.pumpWidget(
      _small(
        RefractionLinkCard(
          title: 'Docs',
          icon: const SizedBox(key: Key('icon'), width: 20, height: 20),
          onTap: () {},
        ),
        direction: TextDirection.rtl,
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('icon'))).dx,
      greaterThan(tester.getTopRight(find.text('Docs')).dx),
    );
  });

  testWidgets('long words stay inside at twice the text size', (tester) async {
    await tester.pumpWidget(
      _small(
        RefractionLinkCard(
          title: 'Donaudampfschifffahrtsgesellschaftskapitaensmuetze',
          description: 'Donaudampfschifffahrtsgesellschaftskapitaensmuetze',
          url: 'example.com/a/very/long/address/that/does/not/fit',
          onTap: () {},
        ),
        scale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('changes at once for a person who wants less motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _small(RefractionLinkCard(title: 'Docs', onTap: () {}), still: true),
    );
    expect(
      tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).duration,
      Duration.zero,
    );
  });
}

class _Followed implements LinkBrowser {
  final followed = <String>[];

  @override
  void follow(Uri address, {required bool newTab}) => followed.add('$address');

  @override
  void holdClicks() {}

  @override
  void pressedByKey() {}
}

Widget _small(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = 320,
  double scale = 1,
  bool still = false,
}) => MaterialApp(
  home: RefractionTheme(
    data: RefractionThemeData.light(),
    child: MediaQuery(
      data: MediaQueryData(
        textScaler: TextScaler.linear(scale),
        disableAnimations: still,
      ),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: SingleChildScrollView(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);
