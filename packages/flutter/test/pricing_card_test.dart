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
                    of: find.byType(RefractionPricingCard),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

TextStyle _text(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!;

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionPricingCard renders all fields correctly', (
    WidgetTester tester,
  ) async {
    bool ctaPressed = false;

    await tester.pumpWidget(
      buildTestApp(
        RefractionPricingCard(
          badge: 'BEST_VALUE',
          name: 'PRO_PLAN',
          price: r'$99',
          period: '/ yr',
          description: 'PLAN_DESC',
          features: const ['FEATURE_1', 'FEATURE_2'],
          cta: 'CTA_LABEL',
          onCtaPressed: () {
            ctaPressed = true;
          },
        ),
      ),
    );

    expect(find.text('BEST_VALUE'), findsOneWidget);
    expect(find.text('PRO_PLAN'), findsOneWidget);
    expect(find.text(r'$99'), findsOneWidget);
    expect(find.text('/ yr'), findsOneWidget);
    expect(find.text('PLAN_DESC'), findsOneWidget);
    expect(find.text('FEATURE_1'), findsOneWidget);
    expect(find.text('FEATURE_2'), findsOneWidget);
    expect(find.text('CTA_LABEL'), findsOneWidget);

    await tester.tap(find.text('CTA_LABEL'));
    await tester.pump();
    expect(ctaPressed, isTrue);
  });

  RefractionPricingCard plan({
    String name = 'Pro',
    String? badge,
    bool featured = false,
    List<String> features = const ['Unlimited projects'],
    RefractionPricingCardStyle? style,
  }) => RefractionPricingCard(
    name: name,
    badge: badge,
    price: r'$29',
    period: '/ month',
    features: features,
    cta: 'Choose $name',
    featured: featured,
    onCtaPressed: () {},
    style: style,
  );

  expectReadableInEveryTheme(
    'a pricing card',
    () => Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: RefractionPricingCard(
              name: 'Starter',
              price: 'Free',
              description: 'For side projects.',
              features: const ['5 projects', 'Community support'],
              cta: 'Get started',
              ctaVariant: RefractionPricingCtaVariant.outline,
              onCtaPressed: () {},
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: plan(badge: 'Most popular', featured: true)),
          const SizedBox(width: 16),
          SizedBox(
            width: 220,
            child: RefractionPricingCard(
              name: 'Business for larger teams',
              badge: 'Best value this year',
              price: r'$1,249.50',
              period: '/ workspace and month, billed yearly',
              features: const ['Single sign-on with every identity provider'],
              cta: 'Talk to sales',
              featured: true,
              onCtaPressed: () {},
            ),
          ),
        ],
      ),
    ),
  );

  testWidgets('has no button, and no room for one, without a label', (
    tester,
  ) async {
    await _pump(
      tester,
      const RefractionPricingCard(
        name: 'Starter',
        price: 'Free',
        features: ['5 projects'],
      ),
      RefractionThemeData.light(),
    );
    expect(find.byType(RefractionButton), findsNothing);
    expect(
      tester.getBottomLeft(find.byType(RefractionPricingCard)).dy -
          tester.getBottomLeft(find.text('5 projects')).dy,
      RefractionThemeData.light().cardPadding + 1,
    );
  });

  testWidgets('a screen reader hears the plan as a group, and its name as a '
      'heading of your level', (tester) async {
    final handle = tester.ensureSemantics();
    Widget card({int? headingLevel}) => RefractionPricingCard(
      name: 'Pro',
      headingLevel: headingLevel,
      price: r'$29',
      features: const ['Unlimited projects'],
    );
    await _pump(tester, card(headingLevel: 2), RefractionThemeData.light());
    expect(find.bySemanticsLabel('Pro'), findsNWidgets(2));
    expect(
      tester.getSemantics(find.text('Pro')),
      isSemantics(label: 'Pro', isHeader: true),
    );
    expect(tester.getSemantics(find.text('Pro')).headingLevel, 2);
    expect(find.bySemanticsLabel('Unlimited projects'), findsOneWidget);

    await _pump(tester, card(), RefractionThemeData.light());
    expect(
      tester.getSemantics(find.text('Pro')),
      isSemantics(label: 'Pro', isHeader: false),
    );
    handle.dispose();
  });

  testWidgets('its name, price and features take the text color of the style', (
    tester,
  ) async {
    await _pump(
      tester,
      plan(
        style: const RefractionPricingCardStyle(
          foreground: _own,
          featureStyle: TextStyle(color: _themed),
        ),
      ),
      RefractionThemeData.light(),
    );
    expect(_text(tester, 'Pro').color, _own);
    expect(_text(tester, r'$29').color, _own);
    expect(_text(tester, 'Unlimited projects').color, _themed);
  });

  testWidgets('own style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.light();
    final themed = light.copyWith(
      componentStyles: const [
        RefractionPricingCardStyle(
          background: _themed,
          borderWidth: 3,
          priceStyle: TextStyle(fontSize: 50),
          badgeStyle: RefractionBadgeStyle(background: _themed),
        ),
      ],
    );
    Color? badge() =>
        (tester
                    .widget<Container>(
                      find.descendant(
                        of: find.byType(RefractionBadge),
                        matching: find.byType(Container),
                      ),
                    )
                    .decoration!
                as BoxDecoration)
            .color;

    await _pump(tester, plan(badge: 'New'), light);
    expect(_box(tester).color, light.colors.card);
    expect(_box(tester).borderRadius, BorderRadius.circular(light.radiusLg));
    expect(badge(), light.colors.primarySoft);

    await _pump(tester, plan(badge: 'New'), themed);
    expect(_box(tester).color, _themed);
    expect(_text(tester, r'$29').fontSize, 50);
    expect(badge(), _themed);

    await _pump(
      tester,
      plan(
        badge: 'New',
        style: const RefractionPricingCardStyle(
          background: _own,
          priceStyle: TextStyle(fontWeight: FontWeight.w300),
          badgeStyle: RefractionBadgeStyle(background: _own),
        ),
      ),
      themed,
    );
    expect(_box(tester).color, _own);
    expect(_box(tester).border!.top.width, 3);
    expect(_text(tester, r'$29').fontWeight, FontWeight.w300);
    expect(_text(tester, r'$29').fontSize, 50);
    expect(badge(), _own);
  });

  testWidgets('names, prices and buttons line up across a row', (tester) async {
    await _pump(
      tester,
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: plan(name: 'A')),
            Expanded(
              child: plan(
                name: 'B',
                badge: 'New',
                featured: true,
                features: const ['One', 'Two', 'Three'],
              ),
            ),
          ],
        ),
      ),
      RefractionThemeData.light(),
    );
    double y(Finder found) => tester.getCenter(found).dy;
    expect(y(find.text('A')), y(find.text('B')));
    expect(y(find.text(r'$29').first), y(find.text(r'$29').last));
    expect(y(find.text('Choose A')), y(find.text('Choose B')));
  });

  testWidgets('the badge stands beside a short name and above a long one', (
    tester,
  ) async {
    final light = RefractionThemeData.light();
    await _pump(tester, plan(badge: 'New'), light);
    expect(
      tester.getCenter(find.text('New')).dy,
      tester.getCenter(find.text('Pro')).dy,
    );

    const long = 'Business for the larger teams';
    await _pump(tester, plan(name: long, badge: 'New'), light);
    expect(
      tester.getBottomLeft(find.text('New')).dy,
      lessThan(tester.getTopLeft(find.text(long)).dy),
    );
  });
}
