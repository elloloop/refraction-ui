import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

List<Widget> _parts(String title) => [
  RefractionCardHeader(
    children: [
      RefractionCardTitle(title),
      const RefractionCardDescription('Three of ten seats are left.'),
    ],
  ),
  const RefractionCardContent(
    child: Text('Invitations stay valid for a week.'),
  ),
  RefractionCardFooter(
    children: [
      RefractionButton(onPressed: () {}, child: const Text('Invite')),
      RefractionButton(
        variant: RefractionButtonVariant.outline,
        onPressed: () {},
        child: const Text('Copy link'),
      ),
    ],
  ),
];

@widgetbook.UseCase(name: 'With every part', type: RefractionCard)
Widget cardWithEveryPart(BuildContext context) =>
    RefractionCard(width: 360, children: _parts('Invite your team'));

@widgetbook.UseCase(name: 'Tones', type: RefractionCard)
Widget cardTones(BuildContext context) => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 16,
  children: [
    for (final variant in RefractionCardVariant.values)
      RefractionCard(
        width: 360,
        variant: variant,
        children: _parts(variant.name),
      ),
  ],
);

@widgetbook.UseCase(name: 'That can be pressed', type: RefractionCard)
Widget cardThatCanBePressed(BuildContext context) => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 16,
  children: [
    for (final size in [
      RefractionCardPadding.standard,
      RefractionCardPadding.compact,
    ])
      RefractionCard(
        width: 360,
        paddingSize: size,
        isLink: true,
        onTap: () {},
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            RefractionCardTitle('Billing', size: RefractionCardTitleSize.sm),
            RefractionCardDescription('Plans, invoices and payment methods'),
          ],
        ),
      ),
  ],
);

@widgetbook.UseCase(name: 'In your own style', type: RefractionCard)
Widget cardInYourOwnStyle(BuildContext context) => RefractionCard(
  width: 360,
  style: RefractionCardStyle(
    borderRadius: BorderRadius.zero,
    borderWidth: 2,
    borderColor: context.refractionTheme.colors.foreground,
    shadow: const [],
    padding: 16,
    titleStyleLg: const TextStyle(fontWeight: FontWeight.w800),
  ),
  children: const [
    RefractionCardHeader(
      children: [
        RefractionCardTitle(
          'Invite your team',
          size: RefractionCardTitleSize.lg,
        ),
        RefractionCardDescription('Three of ten seats are left.'),
      ],
    ),
    RefractionCardContent(child: Text('Invitations stay valid for a week.')),
  ],
);
