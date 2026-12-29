import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _nothing() {}

Widget _narrow(Widget child) => SizedBox(width: 320, child: child);

Widget _column(List<Widget> children) => _narrow(
  Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: children,
  ),
);

Widget _parts(String title, String description, String body) => RefractionCard(
  children: [
    RefractionCardHeader(
      children: [
        RefractionCardTitle(title),
        RefractionCardDescription(description),
      ],
    ),
    RefractionCardContent(child: Text(body)),
    const RefractionCardFooter(
      children: [
        RefractionButton(
          variant: RefractionButtonVariant.outline,
          onPressed: _nothing,
          child: Text('Cancel'),
        ),
        RefractionButton(onPressed: _nothing, child: Text('Save')),
      ],
    ),
  ],
);

final Map<String, WidgetBuilder> examples = {
  'parts': (_) => _narrow(
    _parts(
      'Account',
      'Manage your account settings.',
      'Your name is shown to everyone.',
    ),
  ),
  'variants': (_) => _column([
    for (final (variant, name) in const [
      (RefractionCardVariant.standard, 'default'),
      (RefractionCardVariant.subtle, 'subtle'),
      (RefractionCardVariant.tertiary, 'tertiary'),
    ])
      RefractionCard(
        variant: variant,
        children: [
          RefractionCardHeader(
            children: [
              RefractionCardTitle('The $name card'),
              const RefractionCardDescription('A surface for related content.'),
            ],
          ),
          const RefractionCardContent(child: Text('Twelve files changed.')),
        ],
      ),
  ]),
  'sizes': (_) => _column(const [
    RefractionCard(
      paddingSize: RefractionCardPadding.compact,
      child: RefractionCardTitle(
        'Small, compact',
        size: RefractionCardTitleSize.sm,
      ),
    ),
    RefractionCard(
      paddingSize: RefractionCardPadding.standard,
      child: RefractionCardTitle('Default title'),
    ),
    RefractionCard(
      paddingSize: RefractionCardPadding.standard,
      child: RefractionCardTitle(
        'Large title',
        size: RefractionCardTitleSize.lg,
      ),
    ),
  ]),
  'pressable': (_) => _narrow(
    const RefractionCard(
      paddingSize: RefractionCardPadding.standard,
      href: '#billing',
      onTap: _nothing,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RefractionCardTitle('Billing'),
          RefractionCardDescription('Invoices and payment methods.'),
        ],
      ),
    ),
  ),
  'partial': (_) => _column(const [
    RefractionCard(
      child: RefractionCardContent(child: Text('Only content in this card.')),
    ),
    RefractionCard(
      child: RefractionCardFooter(
        children: [
          RefractionButton(
            size: RefractionButtonSize.sm,
            onPressed: _nothing,
            child: Text('Only a footer'),
          ),
        ],
      ),
    ),
    RefractionCard(
      child: RefractionCardHeader(
        children: [RefractionCardTitle('Only a header')],
      ),
    ),
    RefractionCard(paddingSize: RefractionCardPadding.standard),
  ]),
  'long': (_) => _narrow(
    _parts(
      'The quarterly review of every project in the analytical engine workshop',
      'Ada Lovelace and Grace Hopper wrote these notes together over several long afternoons.',
      'Supercalifragilisticexpialidocious-and-an-unbroken-word-that-is-longer-than-the-card-itself.',
    ),
  ),
  'natural': (_) => const RefractionCard(
    paddingSize: RefractionCardPadding.standard,
    child: Text('A card without a width.'),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _narrow(
      _parts(
        'Account',
        'Manage your account settings.',
        'Your name is shown to everyone.',
      ),
    ),
  ),
};
