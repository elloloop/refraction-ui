import 'package:flutter/semantics.dart';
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

  testWidgets('the price stands on the side the reader starts at', (
    tester,
  ) async {
    Future<void> show(TextDirection direction) => _pump(
      tester,
      Directionality(
        textDirection: direction,
        child: const RefractionPricingCard(
          name: 'Pro',
          price: r'$29',
          period: '/ month',
          features: [],
        ),
      ),
      RefractionThemeData.light(),
    );
    await show(TextDirection.ltr);
    expect(
      tester.getTopLeft(find.text('/ month')).dx,
      tester.getTopRight(find.text(r'$29')).dx + 6,
    );
    await show(TextDirection.rtl);
    expect(
      tester.getTopRight(find.text('/ month')).dx,
      tester.getTopLeft(find.text(r'$29')).dx - 6,
    );
  });

  testWidgets('its features are a list, read apart from the price', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const RefractionPricingCard(
        name: 'Pro',
        price: r'$29',
        description: 'For teams',
        features: ['One', 'Two'],
      ),
      RefractionThemeData.light(),
    );
    expect(tester.getSemantics(find.text('For teams')).label, 'For teams');
    expect(
      tester.getSemantics(find.text('One')),
      isSemantics(label: 'One', role: SemanticsRole.listItem),
    );
    handle.dispose();
  });

  testWidgets('a label on two lines keeps room above and below it', (
    tester,
  ) async {
    await _pump(
      tester,
      RefractionPricingCard(
        name: 'Pro',
        price: r'$29',
        features: const [],
        cta: 'Talk to us about a plan that fits your whole organisation',
        onCtaPressed: () {},
      ),
      RefractionThemeData.light(),
    );
    final label = find.text(
      'Talk to us about a plan that fits your whole organisation',
    );
    expect(
      tester.getSize(find.byType(RefractionButton)).height,
      tester.getSize(label).height + 16,
    );
  });

  testWidgets('long words stay inside at twice the text size', (tester) async {
    await tester.pumpWidget(
      _small(
        const RefractionPricingCard(
          name: 'Donaudampfschifffahrtsgesellschaftskapitaensmuetze',
          badge: 'Most popular',
          price: r'$1,000,000,000',
          period: 'for each person and month',
          description: 'Donaudampfschifffahrtsgesellschaftskapitaensmuetze',
          features: ['Donaudampfschifffahrtsgesellschaftskapitaensmuetze'],
        ),
        scale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    // What does not fit beside the price stands below it.
    expect(
      tester.getTopLeft(find.text('for each person and month')).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.text(r'$1,000,000,000')).dy,
      ),
    );
  });

  testWidgets('a call to action with an address is a link', (tester) async {
    final handle = tester.ensureSemantics();
    var pressed = 0;
    await _pump(
      tester,
      RefractionPricingCard(
        name: 'Pro',
        price: r'$29',
        features: const [],
        cta: 'Subscribe',
        ctaHref: '/subscribe',
        onCtaPressed: () => pressed++,
      ),
      RefractionThemeData.light(),
    );
    expect(
      tester.getSemantics(find.text('Subscribe')),
      isSemantics(label: 'Subscribe', isLink: true, isButton: false),
    );
    // Outside of a browser the app opens the address.
    await tester.tap(find.text('Subscribe'));
    expect(pressed, 1);
    handle.dispose();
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
