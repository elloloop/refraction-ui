import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

Widget _column(List<Widget> children) => SizedBox(
  width: 320,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: children,
  ),
);

List<RefractionSegmentedControlItem<String>> _items(List<String> names) => [
  for (final name in names)
    RefractionSegmentedControlItem(value: name, label: name),
];

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => _column([
    RefractionSegmentedControl<String>(
      semanticLabel: 'Period',
      initialValue: 'Day',
      items: _items(['Day', 'Week', 'Month']),
    ),
  ]),
  'none': (_) => _column([
    RefractionSegmentedControl<String>(
      semanticLabel: 'Period',
      items: _items(['Day', 'Week', 'Month']),
    ),
  ]),
  'small': (_) => _column([
    RefractionSegmentedControl<String>(
      semanticLabel: 'View',
      size: RefractionSegmentedControlSize.sm,
      initialValue: 'List',
      items: _items(['List', 'Grid']),
    ),
  ]),
  'icons': (_) => _column(const [
    RefractionSegmentedControl<String>(
      semanticLabel: 'Kind',
      initialValue: 'New',
      items: [
        RefractionSegmentedControlItem(
          value: 'New',
          label: 'New',
          icon: PlusIcon(),
        ),
        RefractionSegmentedControlItem(
          value: 'Messages',
          label: 'Messages',
          icon: MailIcon(),
        ),
      ],
    ),
    RefractionSegmentedControl<String>(
      semanticLabel: 'Short kind',
      size: RefractionSegmentedControlSize.sm,
      initialValue: 'Add',
      items: [
        RefractionSegmentedControlItem(
          value: 'Add',
          label: 'Add',
          icon: PlusIcon(),
          showLabel: false,
        ),
        RefractionSegmentedControlItem(
          value: 'Post',
          label: 'Post',
          icon: MailIcon(),
          showLabel: false,
        ),
      ],
    ),
  ]),
  'disabled': (_) => _column(const [
    RefractionSegmentedControl<String>(
      semanticLabel: 'Layout',
      initialValue: 'Table',
      items: [
        RefractionSegmentedControlItem(value: 'Table', label: 'Table'),
        RefractionSegmentedControlItem(
          value: 'Board',
          label: 'Board',
          disabled: true,
        ),
        RefractionSegmentedControlItem(value: 'Calendar', label: 'Calendar'),
      ],
    ),
  ]),
  'many': (_) => _column([
    RefractionSegmentedControl<String>(
      semanticLabel: 'Month',
      initialValue: 'January',
      items: _items(['January', 'February', 'March', 'April', 'May', 'June']),
    ),
  ]),
  'field': (_) => SizedBox(
    width: 320,
    child: RefractionField(
      label: 'Billing',
      hint: 'You can change it later.',
      child: RefractionSegmentedControl<String>(
        initialValue: 'Monthly',
        items: _items(['Monthly', 'Yearly']),
      ),
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      RefractionSegmentedControl<String>(
        semanticLabel: 'תקופה',
        initialValue: 'יום',
        items: _items(['יום', 'שבוע', 'חודש']),
      ),
    ]),
  ),
};
