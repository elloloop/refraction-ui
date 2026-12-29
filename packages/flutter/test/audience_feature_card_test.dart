import 'package:flutter/material.dart';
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
            .widget<Container>(
              find
                  .descendant(
                    of: find.byType(RefractionAudienceFeatureCard),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('the kicker keeps its proportions at the size of the theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionTheme(
          data: RefractionThemeData.light().copyWith(
            typography: const RefractionTypography(
              kicker: TextStyle(fontSize: 20),
            ),
          ),
          child: const RefractionAudienceFeatureCard(
            kicker: Text('For teams'),
            title: Text('Title'),
            body: Text('Body'),
          ),
        ),
      ),
    );
    final style = DefaultTextStyle.of(
      tester.element(find.text('FOR TEAMS')),
    ).style;
    expect(style.height, 16 / 20);
    expect(style.letterSpacing, 0.08 * 20);
  });

  testWidgets(
    'RefractionAudienceFeatureCard renders kicker, title, body, and footer',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const RefractionAudienceFeatureCard(
            kicker: Text('CARD_KICKER'),
            title: Text('CARD_TITLE'),
            body: Text('CARD_BODY'),
            footer: Text('CARD_FOOTER'),
          ),
        ),
      );

      expect(find.text('CARD_KICKER'), findsOneWidget);
      expect(find.text('CARD_TITLE'), findsOneWidget);
      expect(find.text('CARD_BODY'), findsOneWidget);
      expect(find.text('CARD_FOOTER'), findsOneWidget);
    },
  );

  expectReadableInEveryTheme(
    'an audience card',
    () => const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          RefractionAudienceFeatureCard(
            kicker: Text('FOR TEAMS'),
            title: Text('Plan together'),
            body: Text('One board for everybody.'),
            footer: Text('Free during beta'),
          ),
          SizedBox(height: 16),
          SizedBox(
            width: 220,
            child: RefractionAudienceFeatureCard(
              title: Text('Everything that changed since your last visit'),
              body: Text('Fourteen files were moved to the shared workspace.'),
            ),
          ),
        ],
      ),
    ),
  );

  testWidgets('own style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const card = RefractionAudienceFeatureCard(
      title: Text('Title'),
      body: Text('Body'),
    );
    TextStyle title() =>
        DefaultTextStyle.of(tester.element(find.text('Title'))).style;
    final light = RefractionThemeData.light();
    final themed = light.copyWith(
      componentStyles: const [
        RefractionAudienceFeatureCardStyle(
          background: _themed,
          borderWidth: 3,
          titleStyle: TextStyle(fontSize: 30),
        ),
      ],
    );

    await _pump(tester, card, light);
    expect(_box(tester).color, light.colors.card);
    expect(_box(tester).borderRadius, BorderRadius.circular(light.radiusLg));

    await _pump(tester, card, themed);
    expect(_box(tester).color, _themed);
    expect(title().fontSize, 30);

    await _pump(
      tester,
      const RefractionAudienceFeatureCard(
        title: Text('Title'),
        body: Text('Body'),
        style: RefractionAudienceFeatureCardStyle(
          background: _own,
          titleStyle: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      themed,
    );
    expect(_box(tester).color, _own);
    expect(_box(tester).border!.top.width, 3);
    expect(title().fontWeight, FontWeight.w900);
    expect(title().fontSize, 30);
  });

  testWidgets('its title is a heading, and nothing else is said', (
    tester,
  ) async {
    Future<void> show(int? level) => _pump(
      tester,
      RefractionAudienceFeatureCard(
        title: const Text('Title'),
        headingLevel: level ?? 3,
        body: const Text('Body'),
        style: const RefractionAudienceFeatureCardStyle(foreground: _own),
      ),
      RefractionThemeData.light(),
    );
    await show(null);
    expect(tester.getSemantics(find.text('Title')).headingLevel, 3);
    expect(find.bySemanticsLabel(RegExp('Audience')), findsNothing);
    expect(
      DefaultTextStyle.of(tester.element(find.text('Title'))).style.color,
      _own,
    );
    await show(2);
    expect(tester.getSemantics(find.text('Title')).headingLevel, 2);
  });

  testWidgets('footers line up in cards of one height', (tester) async {
    await _pump(
      tester,
      const IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: RefractionAudienceFeatureCard(
                title: Text('Short'),
                body: Text('Text'),
                footer: Text('One'),
              ),
            ),
            Expanded(
              child: RefractionAudienceFeatureCard(
                title: Text('Long'),
                body: Text('A text that needs more than one line here'),
                footer: Text('Two'),
              ),
            ),
          ],
        ),
      ),
      RefractionThemeData.light(),
    );
    expect(
      tester.getTopLeft(find.text('One')).dy,
      tester.getTopLeft(find.text('Two')).dy,
    );
  });

  testWidgets('is named by its title, shows the kicker in capitals and takes '
      'the width there is', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const RefractionAudienceFeatureCard(
        kicker: Text('For teams'),
        title: Text('Ship'),
        body: Text('Together'),
        footer: Text('Free'),
      ),
      RefractionThemeData.light(),
    );
    expect(find.text('FOR TEAMS'), findsOneWidget);
    expect(find.bySemanticsLabel('For teams'), findsOneWidget);
    expect(tester.getSemantics(find.text('Together')).label, 'Together');
    expect(find.bySemanticsLabel('Ship'), findsWidgets);
    expect(
      tester.getSize(find.byType(RefractionAudienceFeatureCard)).width,
      320,
    );
    handle.dispose();
  });

  testWidgets('long words stay inside at twice the text size, and it reads '
      'from the right', (tester) async {
    await tester.pumpWidget(
      _small(
        const RefractionAudienceFeatureCard(
          kicker: Text('For teams'),
          title: Text('Donaudampfschifffahrtsgesellschaftskapitaensmuetze'),
          body: Text('Donaudampfschifffahrtsgesellschaftskapitaensmuetze'),
        ),
        direction: TextDirection.rtl,
        scale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getTopRight(find.text('FOR TEAMS')).dx, greaterThan(160));
  });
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
