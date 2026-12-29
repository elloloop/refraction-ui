import 'package:refraction_ui/src/internal/link_address.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

const _own = Color(0xFF0B7A4B);
const _themed = Color(0xFF7A0B4B);

const _parts = Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    RefractionCardHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RefractionCardTitle('Invite your team'),
          RefractionCardDescription('Three of ten seats are left.'),
        ],
      ),
    ),
    RefractionCardContent(child: Text('Invitations stay valid for a week.')),
    RefractionCardFooter(child: Text('Sent by email')),
  ],
);

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  RefractionThemeData data,
) => tester.pumpWidget(
  MaterialApp(
    home: RefractionTheme(
      data: data,
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  ),
);

BoxDecoration _box(WidgetTester tester) =>
    tester
            .widget<Container>(
              find.descendant(
                of: find.byType(RefractionCard),
                matching: find.byType(Container),
              ),
            )
            .decoration!
        as BoxDecoration;

TextStyle _text(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

EdgeInsets _room(WidgetTester tester, Type part) =>
    tester
            .widget<Padding>(
              find
                  .descendant(
                    of: find.byType(part),
                    matching: find.byType(Padding),
                  )
                  .first,
            )
            .padding
        as EdgeInsets;

void main() {
  expectReadableInEveryTheme(
    'a card with every part',
    () => const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          RefractionCard(width: 360, child: _parts),
          SizedBox(height: 16),
          RefractionCard(
            width: 240,
            padding: EdgeInsets.all(16),
            child: RefractionCardTitle(
              'Everything that changed in the shared workspace settings',
            ),
          ),
        ],
      ),
    ),
  );

  expectReadableInEveryTheme(
    'cards of every tone, that can be pressed',
    () => Column(
      children: [
        for (final variant in RefractionCardVariant.values)
          Padding(
            padding: const EdgeInsets.all(12),
            child: RefractionCard(
              variant: variant,
              width: 320,
              onTap: () {},
              child: _parts,
            ),
          ),
      ],
    ),
  );

  testWidgets('a tone colors the surface, the line, the shadow and the text', (
    tester,
  ) async {
    final light = RefractionThemeData.light();
    final colors = light.colors;
    Future<void> show(
      RefractionCardVariant variant, [
      RefractionCardStyle? style,
    ]) => _pump(
      tester,
      RefractionCard(variant: variant, style: style, child: _parts),
      light,
    );

    await show(RefractionCardVariant.standard);
    expect(_box(tester).color, colors.card);
    expect(_box(tester).boxShadow, light.elevationSm);

    await show(RefractionCardVariant.subtle);
    expect(_box(tester).color, colors.surfaceSubtle);
    expect(_box(tester).border!.top.color, colors.border);
    expect(_box(tester).boxShadow, isEmpty);

    await show(RefractionCardVariant.tertiary);
    expect(_box(tester).color, colors.tertiarySoft);
    expect(_box(tester).border!.top.color.a, 0);
    expect(_box(tester).boxShadow, isEmpty);
    for (final text in ['Invite your team', 'Three of ten seats are left.']) {
      expect(_text(tester, text).color, colors.tertiarySoftForeground);
    }

    const style = RefractionCardStyle(
      background: _themed,
      variants: {
        RefractionCardVariant.subtle: RefractionCardStyle(background: _own),
      },
    );
    await show(RefractionCardVariant.subtle, style);
    expect(_box(tester).color, _own);
    await show(RefractionCardVariant.tertiary, style);
    expect(_box(tester).color, _themed);
  });

  testWidgets('its own room is that of the parts, or a tighter one', (
    tester,
  ) async {
    final light = RefractionThemeData.light();
    Future<EdgeInsetsGeometry?> room(
      RefractionCardPadding size, [
      RefractionCardStyle? style,
    ]) async {
      await _pump(
        tester,
        RefractionCard(paddingSize: size, style: style, child: const Text('x')),
        light,
      );
      return tester.widget<Container>(find.byType(Container)).padding;
    }

    expect(await room(RefractionCardPadding.none), isNull);
    expect(
      await room(RefractionCardPadding.standard),
      EdgeInsets.all(light.spacingXl),
    );
    expect(
      await room(RefractionCardPadding.compact),
      EdgeInsets.all(light.spacingLg),
    );
    const style = RefractionCardStyle(padding: 9, compactPadding: 3);
    expect(
      await room(RefractionCardPadding.standard, style),
      const EdgeInsets.all(9),
    );
    expect(
      await room(RefractionCardPadding.compact, style),
      const EdgeInsets.all(3),
    );
  });

  testWidgets('the title has three sizes', (tester) async {
    final light = RefractionThemeData.light();
    final title = light.resolvedTypography.title.fontSize!;
    Future<double?> size(
      RefractionCardTitleSize size, [
      RefractionCardStyle? style,
    ]) async {
      await _pump(
        tester,
        RefractionCard(
          style: style,
          child: RefractionCardTitle('Seats', size: size),
        ),
        light,
      );
      return _text(tester, 'Seats').fontSize;
    }

    expect(await size(RefractionCardTitleSize.sm), closeTo(title * 0.8, 0.01));
    expect(await size(RefractionCardTitleSize.standard), title);
    expect(await size(RefractionCardTitleSize.lg), closeTo(title * 1.2, 0.01));

    // The size of the title in the middle is no size for the other two.
    const style = RefractionCardStyle(
      titleStyle: TextStyle(fontSize: 21),
      titleStyleLg: TextStyle(fontSize: 40),
    );
    expect(await size(RefractionCardTitleSize.standard, style), 21);
    expect(
      await size(RefractionCardTitleSize.sm, style),
      closeTo(title * 0.8, 0.01),
    );
    expect(await size(RefractionCardTitleSize.lg, style), 40);
  });

  testWidgets('its parts stand below each other, and the first has its room', (
    tester,
  ) async {
    await _pump(
      tester,
      const RefractionCard(
        style: RefractionCardStyle(padding: 10, headerGap: 7, footerGap: 5),
        children: [
          RefractionCardHeader(
            children: [
              SizedBox(key: Key('one'), width: 40, height: 20),
              SizedBox(key: Key('two'), width: 40, height: 20),
            ],
          ),
          RefractionCardContent(child: Text('Body')),
          RefractionCardFooter(
            children: [
              SizedBox(key: Key('a'), width: 40, height: 20),
              SizedBox(key: Key('b'), width: 40, height: 20),
            ],
          ),
        ],
      ),
      RefractionThemeData.light(),
    );
    Offset at(String key) => tester.getTopLeft(find.byKey(Key(key)));
    expect(at('two').dy - at('one').dy, 20 + 7);
    expect(at('b') - at('a'), const Offset(40 + 5, 0));
    expect(
      _room(tester, RefractionCardContent),
      const EdgeInsets.fromLTRB(10, 0, 10, 10),
    );

    // Without a header nothing else leaves the room at the top.
    for (final card in const [
      RefractionCard(
        style: RefractionCardStyle(padding: 10),
        child: RefractionCardContent(child: Text('Body')),
      ),
      RefractionCard(
        style: RefractionCardStyle(padding: 10),
        children: [RefractionCardContent(child: Text('Body'))],
      ),
    ]) {
      await _pump(tester, card, RefractionThemeData.light());
      expect(_room(tester, RefractionCardContent), const EdgeInsets.all(10));
    }
  });

  group('a card with onTap', () {
    testWidgets('is one button for the pointer, the keyboard and a reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var presses = 0;
      Widget card({bool isLink = false}) => RefractionCard(
        isLink: isLink,
        onTap: () => presses++,
        child: const Text('Billing'),
      );
      await _pump(tester, card(), RefractionThemeData.light());
      await tester.tap(find.text('Billing'));
      expect(presses, 1);
      expect(
        tester.getSemantics(find.text('Billing')),
        isSemantics(label: 'Billing', isButton: true, isLink: false),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(presses, 2);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AnimatedContainer>(find.byType(AnimatedContainer))
            .foregroundDecoration,
        isNotNull,
      );

      await _pump(tester, card(isLink: true), RefractionThemeData.light());
      expect(
        tester.getSemantics(find.text('Billing')),
        isSemantics(label: 'Billing', isButton: false, isLink: true),
      );
      handle.dispose();
    });

    testWidgets('answers to the pointer', (tester) async {
      final light = RefractionThemeData.light();
      BoxDecoration box() =>
          tester
                  .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                  .decoration!
              as BoxDecoration;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(700, 500));
      addTearDown(mouse.removePointer);

      Future<BoxDecoration> under(
        RefractionCardVariant variant, [
        RefractionCardStyle? style,
      ]) async {
        await mouse.moveTo(const Offset(700, 500));
        await _pump(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: RefractionCard(
              variant: variant,
              style: style,
              onTap: () {},
              child: const Text('Billing'),
            ),
          ),
          light,
        );
        await tester.pumpAndSettle();
        final still = box();
        await mouse.moveTo(tester.getCenter(find.text('Billing')));
        await tester.pumpAndSettle();
        expect(box().border!.top.color, isNot(still.border!.top.color));
        return box();
      }

      final standard = await under(RefractionCardVariant.standard);
      expect(standard.color, isNot(light.colors.card));
      expect(standard.boxShadow, light.elevationMd);
      final subtle = await under(RefractionCardVariant.subtle);
      expect(subtle.color, light.colors.surfaceSubtle);

      final own = await under(
        RefractionCardVariant.standard,
        const RefractionCardStyle(
          hoverBackground: _own,
          hoverBorderColor: _themed,
          hoverShadow: [],
        ),
      );
      expect(own.color, _own);
      expect(own.border!.top.color, _themed);
      expect(own.boxShadow, isEmpty);
    });

    testWidgets('changes at once for a person who wants less motion', (
      tester,
    ) async {
      Duration duration() => tester
          .widget<AnimatedContainer>(find.byType(AnimatedContainer))
          .duration;
      final card = RefractionCard(
        style: const RefractionCardStyle(duration: Duration(seconds: 1)),
        onTap: () {},
        child: const Text('x'),
      );
      await _pump(tester, card, RefractionThemeData.light());
      expect(duration(), const Duration(seconds: 1));
      await _pump(
        tester,
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: card,
        ),
        RefractionThemeData.light(),
      );
      expect(duration(), Duration.zero);
    });
  });

  testWidgets('own style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.light();
    final themed = light.copyWith(
      componentStyles: const [
        RefractionCardStyle(
          background: _themed,
          borderWidth: 3,
          padding: 10,
          titleStyle: TextStyle(fontSize: 30),
        ),
      ],
    );

    await _pump(tester, const RefractionCard(child: _parts), light);
    expect(_box(tester).color, light.colors.card);
    expect(_box(tester).borderRadius, BorderRadius.circular(light.radiusLg));
    expect(
      _room(tester, RefractionCardHeader),
      EdgeInsets.all(light.spacingXl),
    );
    expect(
      _text(tester, 'Invite your team').fontSize,
      light.resolvedTypography.title.fontSize,
    );

    await _pump(tester, const RefractionCard(child: _parts), themed);
    expect(_box(tester).color, _themed);
    expect(_box(tester).border!.top.width, 3);
    expect(_room(tester, RefractionCardHeader), const EdgeInsets.all(10));
    expect(_text(tester, 'Invite your team').fontSize, 30);

    await _pump(
      tester,
      const RefractionCard(
        style: RefractionCardStyle(
          background: _own,
          padding: 5,
          titleStyle: TextStyle(fontWeight: FontWeight.w900),
        ),
        child: _parts,
      ),
      themed,
    );
    expect(_box(tester).color, _own);
    expect(_box(tester).border!.top.width, 3);
    expect(_room(tester, RefractionCardHeader), const EdgeInsets.all(5));
    expect(
      _room(tester, RefractionCardContent),
      const EdgeInsets.fromLTRB(5, 0, 5, 5),
    );
    expect(_text(tester, 'Invite your team').fontWeight, FontWeight.w900);
    expect(_text(tester, 'Invite your team').fontSize, 30);
  });

  testWidgets('parameters of a part win over every style', (tester) async {
    await _pump(
      tester,
      const RefractionCard(
        style: RefractionCardStyle(
          padding: 5,
          titleStyle: TextStyle(fontSize: 30),
        ),
        child: RefractionCardHeader(
          padding: EdgeInsets.all(7),
          child: RefractionCardTitle('Seats', style: TextStyle(fontSize: 12)),
        ),
      ),
      RefractionThemeData.light(),
    );
    expect(_room(tester, RefractionCardHeader), const EdgeInsets.all(7));
    expect(_text(tester, 'Seats').fontSize, 12);
  });

  testWidgets('a card inside a card does not take its style', (tester) async {
    await _pump(
      tester,
      const RefractionCard(
        style: RefractionCardStyle(titleStyle: TextStyle(fontSize: 40)),
        child: RefractionCard(child: RefractionCardTitle('Inner')),
      ),
      RefractionThemeData.light(),
    );
    expect(_text(tester, 'Inner').fontSize, isNot(40));
  });

  group('the footer', () {
    Widget footer(
      Widget child, {
      MainAxisAlignment align = MainAxisAlignment.start,
      TextDirection direction = TextDirection.ltr,
    }) => Directionality(
      textDirection: direction,
      child: Align(
        alignment: Alignment.topLeft,
        child: RefractionCard(
          width: 300,
          style: const RefractionCardStyle(padding: 10),
          child: RefractionCardFooter(mainAxisAlignment: align, child: child),
        ),
      ),
    );
    const boxes = [
      SizedBox(key: Key('a'), width: 120, height: 20),
      SizedBox(key: Key('b'), width: 120, height: 20),
      SizedBox(key: Key('c'), width: 120, height: 20),
    ];
    Offset at(WidgetTester tester, String key) =>
        tester.getTopLeft(find.byKey(Key(key)));

    testWidgets('lets what does not fit go on to the next line', (
      tester,
    ) async {
      await _pump(
        tester,
        footer(const Wrap(children: boxes)),
        RefractionThemeData.light(),
      );
      expect(at(tester, 'b').dy, at(tester, 'a').dy);
      expect(at(tester, 'c').dx, at(tester, 'a').dx);
      expect(at(tester, 'c').dy, at(tester, 'a').dy + 20);

      await _pump(
        tester,
        footer(Text('A long sentence about this card. ' * 4)),
        RefractionThemeData.light(),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(Text)).width, lessThan(300));
    });

    testWidgets('puts what fits where it is told', (tester) async {
      Future<double> left(MainAxisAlignment align, TextDirection dir) async {
        await _pump(
          tester,
          footer(
            Row(children: [boxes.first]),
            align: align,
            direction: dir,
          ),
          RefractionThemeData.light(),
        );
        return at(tester, 'a').dx;
      }

      const ltr = TextDirection.ltr;
      final start = await left(MainAxisAlignment.start, ltr);
      final center = await left(MainAxisAlignment.center, ltr);
      final end = await left(MainAxisAlignment.end, ltr);
      expect(start, lessThan(center));
      expect(center, lessThan(end));
      expect(await left(MainAxisAlignment.end, TextDirection.rtl), start);
    });
  });

  testWidgets('a theme without lines draws none', (tester) async {
    await _pump(
      tester,
      const RefractionCard(child: Text('x')),
      RefractionThemeData.light().copyWith(borderWidth: 0),
    );
    expect(_box(tester).border, isNull);
  });

  testWidgets('a screen reader finds the title as a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const RefractionCard(child: _parts),
      RefractionThemeData.light(),
    );
    expect(
      tester.getSemantics(find.text('Invite your team')),
      matchesSemantics(label: 'Invite your team', isHeader: true),
    );
    expect(tester.getSemantics(find.text('Invite your team')).headingLevel, 3);

    await _pump(
      tester,
      const RefractionCard(
        child: RefractionCardTitle('Seats', headingLevel: 2),
      ),
      RefractionThemeData.light(),
    );
    expect(tester.getSemantics(find.text('Seats')).headingLevel, 2);
    handle.dispose();
  });

  testWidgets('it takes the width there is, and so do its parts', (
    tester,
  ) async {
    await _pump(
      tester,
      const RefractionCard(
        children: [RefractionCardContent(child: Text('Short'))],
      ),
      RefractionThemeData.light(),
    );
    final width = tester.getSize(find.byType(RefractionCard)).width;
    expect(
      width,
      tester.view.physicalSize.width / tester.view.devicePixelRatio,
    );
    expect(tester.getSize(find.byType(RefractionCardContent)).width, width - 2);
  });

  testWidgets('it keeps the size of the text around it', (tester) async {
    await _pump(
      tester,
      const DefaultTextStyle(
        style: TextStyle(fontSize: 19),
        child: RefractionCard(child: Text('Body')),
      ),
      RefractionThemeData.light(),
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('Body'))).style.fontSize,
      19,
    );
  });

  testWidgets('compact room follows the card padding of the theme', (
    tester,
  ) async {
    final theme = RefractionThemeData.light();
    await _pump(
      tester,
      const RefractionCard(
        paddingSize: RefractionCardPadding.compact,
        child: Text('Body'),
      ),
      theme,
    );
    expect(
      tester.getTopLeft(find.text('Body')).dx,
      theme.cardPadding / 1.5 + theme.borderWidth,
    );
  });

  testWidgets('an empty address makes no link of a card', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      RefractionCard(href: '', onTap: () {}, child: const Text('Billing')),
      RefractionThemeData.light(),
    );
    expect(
      tester.getSemantics(find.text('Billing')),
      isSemantics(label: 'Billing', isButton: true, isLink: false),
    );
    handle.dispose();
  });

  testWidgets('with an address it is a link to it', (tester) async {
    final handle = tester.ensureSemantics();
    final browser = _Followed();
    debugLinkBrowser = browser;
    addTearDown(() => debugLinkBrowser = null);
    await _pump(
      tester,
      const RefractionCard(
        href: '/billing',
        child: RefractionCardTitle('Billing'),
      ),
      RefractionThemeData.light(),
    );
    final node = tester.getSemantics(find.text('Billing'));
    expect(node, isSemantics(label: 'Billing', isLink: true, isHeader: false));
    expect(node.getSemanticsData().linkUrl, Uri.parse('/billing'));
    await tester.tap(find.text('Billing'));
    expect(browser.followed, ['/billing']);
    handle.dispose();
  });

  testWidgets('description, content and footer are read apart and in order', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      Directionality(
        textDirection: TextDirection.rtl,
        child: RefractionCard(
          children: [
            const RefractionCardHeader(
              children: [RefractionCardDescription('About')],
            ),
            const RefractionCardContent(child: Text('Body')),
            RefractionCardFooter(
              children: [
                RefractionButton(onPressed: () {}, child: const Text('Cancel')),
                RefractionButton(onPressed: () {}, child: const Text('Save')),
              ],
            ),
          ],
        ),
      ),
      RefractionThemeData.light(),
    );
    expect(tester.getSemantics(find.text('About')).label, 'About');
    final read = tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => node.label)
        .where((label) => label.isNotEmpty)
        .toList();
    expect(read, ['About', 'Body', 'Cancel', 'Save']);
    handle.dispose();
  });

  testWidgets('long words stay inside at twice the text size', (tester) async {
    await tester.pumpWidget(
      _small(
        const RefractionCard(
          children: [
            RefractionCardHeader(
              children: [
                RefractionCardTitle(
                  'Donaudampfschifffahrtsgesellschaftskapitaensmuetze',
                ),
                RefractionCardDescription(
                  'Donaudampfschifffahrtsgesellschaftskapitaensmuetze',
                ),
              ],
            ),
          ],
        ),
        scale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(RefractionCard)).width, 320);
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
