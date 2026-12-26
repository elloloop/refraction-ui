import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionStatGrid)
Widget statGridDefaultUseCase(BuildContext context) {
  return const RefractionStatGrid(
    items: [
      RefractionStatGridItem(
        value: Text('99.9%'),
        label: Text('Uptime guarantee with SLA.'),
      ),
      RefractionStatGridItem(
        value: Text('24/7'),
        label: Text('Customer support response time.'),
      ),
      RefractionStatGridItem(
        value: Text('10M+'),
        label: Text('API requests processed daily.'),
      ),
    ],
  );
}

@widgetbook.UseCase(name: 'Two Columns', type: RefractionStatGrid)
Widget statGridTwoColumnsUseCase(BuildContext context) {
  return const RefractionStatGrid(
    columns: 2,
    items: [
      RefractionStatGridItem(
        value: Text('\$1.2M'),
        label: Text('Saved in processing fees.'),
      ),
      RefractionStatGridItem(
        value: Text('150k'),
        label: Text('Active monthly developers.'),
      ),
    ],
  );
}

@widgetbook.UseCase(name: 'KPI cards', type: RefractionStatGrid)
Widget statGridCardsUseCase(BuildContext context) {
  return const RefractionStatGrid(
    variant: RefractionStatGridVariant.card,
    layout: RefractionStatGridLayout.labelFirst,
    columns: RefractionStatGrid.auto,
    items: [
      RefractionStatGridItem(
        value: Text(r'$48.2k'),
        label: Text('Revenue'),
        description: Text('+12% vs last month'),
        tone: RefractionStatTone.positive,
      ),
      RefractionStatGridItem(
        value: Text('1,284'),
        label: Text('Orders'),
        description: Text('+3% vs last month'),
      ),
      RefractionStatGridItem(
        value: Text('23'),
        label: Text('Refunds'),
        description: Text('1.8% of orders'),
        tone: RefractionStatTone.negative,
      ),
      RefractionStatGridItem(
        value: Text('7'),
        label: Text('Pending review'),
        description: Text('Over 48 hours old'),
        tone: RefractionStatTone.caution,
      ),
    ],
  );
}
