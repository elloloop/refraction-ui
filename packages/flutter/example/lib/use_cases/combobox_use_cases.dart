import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionCombobox)
Widget defaultComboboxUseCase(BuildContext context) {
  return const _ComboboxDemo();
}

@widgetbook.UseCase(name: 'Disabled', type: RefractionCombobox)
Widget disabledComboboxUseCase(BuildContext context) {
  return const RefractionCombobox<String>(
    disabled: true,
    value: null,
    items: [RefractionComboboxItem(value: '1', label: 'Item 1')],
  );
}

const _cities = [
  RefractionComboboxItem(value: 'amsterdam', label: 'Amsterdam'),
  RefractionComboboxItem(value: 'barcelona', label: 'Barcelona'),
  RefractionComboboxItem(value: 'copenhagen', label: 'Copenhagen'),
  RefractionComboboxItem(value: 'dublin', label: 'Dublin'),
  RefractionComboboxItem(value: 'geneva', label: 'Geneva', disabled: true),
  RefractionComboboxItem(value: 'lisbon', label: 'Lisbon'),
];

@widgetbook.UseCase(name: 'A field to type in', type: RefractionCombobox)
Widget typingComboboxUseCase(BuildContext context) => const SizedBox(
  width: 240,
  child: RefractionField(
    label: 'City',
    child: RefractionCombobox<String>.field(
      items: _cities,
      initialValue: 'dublin',
      placeholder: 'Search cities…',
      emptyText: 'No city matches.',
      marksMatches: true,
    ),
  ),
);

@widgetbook.UseCase(name: 'States', type: RefractionCombobox)
Widget comboboxStates(BuildContext context) => SizedBox(
  width: 240,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      for (final (size, label) in [
        (RefractionComboboxSize.sm, 'Small'),
        (RefractionComboboxSize.defaultSize, 'Default'),
        (RefractionComboboxSize.lg, 'Large'),
      ])
        RefractionField(
          label: label,
          child: RefractionCombobox<String>(
            items: _cities,
            initialValue: 'barcelona',
            size: size,
          ),
        ),
      const RefractionField(
        label: 'Invalid',
        error: 'Choose a city to go on.',
        child: RefractionCombobox<String>(
          items: _cities,
          placeholder: 'Choose a city',
        ),
      ),
      const RefractionField(
        label: 'Disabled',
        child: RefractionCombobox<String>.field(
          items: _cities,
          value: 'barcelona',
          disabled: true,
        ),
      ),
    ],
  ),
);

class _ComboboxDemo extends StatefulWidget {
  const _ComboboxDemo();

  @override
  State<_ComboboxDemo> createState() => _ComboboxDemoState();
}

class _ComboboxDemoState extends State<_ComboboxDemo> {
  String? _selectedValue;

  @override
  Widget build(BuildContext context) {
    return RefractionCombobox<String>(
      value: _selectedValue,
      onChanged: (val) => setState(() => _selectedValue = val),
      placeholder: 'Select framework...',
      items: const [
        RefractionComboboxItem(value: 'nextjs', label: 'Next.js'),
        RefractionComboboxItem(value: 'sveltekit', label: 'SvelteKit'),
        RefractionComboboxItem(value: 'nuxtjs', label: 'Nuxt.js'),
        RefractionComboboxItem(value: 'remix', label: 'Remix'),
        RefractionComboboxItem(value: 'astro', label: 'Astro'),
      ],
    );
  }
}
