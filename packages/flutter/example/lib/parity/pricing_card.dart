import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _nothing() {}

Widget _pro() => const RefractionPricingCard(
  featured: true,
  badge: 'Most popular',
  name: 'Pro',
  headingLevel: 3,
  price: r'$29',
  period: '/ month',
  description: 'For teams that ship every week.',
  features: [
    'Unlimited projects',
    'Priority support',
    'Audit log for every change',
  ],
  cta: 'Start free trial',
  onCtaPressed: _nothing,
);

final Map<String, WidgetBuilder> examples = {
  'plans': (_) => RefractionCardGrid(
    columns: 2,
    children: [
      const RefractionPricingCard(
        name: 'Starter',
        headingLevel: 3,
        price: r'$9',
        period: '/ month',
        description: 'For one person.',
        features: ['3 projects', 'Email support'],
        cta: 'Choose Starter',
        ctaVariant: RefractionPricingCtaVariant.outline,
        onCtaPressed: _nothing,
      ),
      _pro(),
    ],
  ),
  'bare': (_) => const SizedBox(
    width: 320,
    child: RefractionPricingCard(
      name: 'Free',
      price: 'Free',
      period: 'forever',
      features: [],
    ),
  ),
  'single': (_) => SizedBox(width: 320, child: _pro()),
  'long': (_) => const SizedBox(
    width: 288,
    child: RefractionPricingCard(
      featured: true,
      badge: 'Best value for large teams',
      name: 'Enterprise with everything included',
      price: r'$12,499.00',
      period: 'per organisation per year, billed annually',
      description:
          'Everything in Pro, and the controls that a large organisation asks for before it signs.',
      features: [
        'Single sign-on with your own identity provider and automatic provisioning of accounts',
        'A named contact',
      ],
      cta: 'Talk to us about a plan that fits your organisation',
      onCtaPressed: _nothing,
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(width: 320, child: _pro()),
  ),
};
