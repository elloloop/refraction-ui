import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import '../widget_test_helper.dart';

/// Words that can be selected take a press on them, so a row that answers a
/// press has to keep its words out of the selection.
void main() {
  testWidgets('a tap on the marked words of a combobox row chooses it', (
    tester,
  ) async {
    final chosen = <String?>[];
    await tester.pumpWidget(
      themed(
        RefractionCombobox<String>(
          items: const [
            RefractionComboboxItem(value: 'apple', label: 'Apple'),
            RefractionComboboxItem(value: 'banana', label: 'Banana'),
          ],
          marksMatches: true,
          placeholder: 'Choose a fruit',
          searchPlaceholder: 'Search fruit',
          onChanged: chosen.add,
        ),
      ),
    );
    await tester.tap(find.byType(RefractionCombobox<String>));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'ban');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Banana', findRichText: true));
    await tester.pumpAndSettle();

    expect(chosen, ['banana']);
  });

  testWidgets('a tap on the words of a command dialog result chooses it', (
    tester,
  ) async {
    final chosen = <String>[];
    late BuildContext inside;
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) {
            inside = context;
            return const SizedBox();
          },
        ),
      ),
    );
    unawaited(
      RefractionCommandDialog.show(
        inside,
        onSearch: (query) => const [
          RefractionCommandDialogGroup(
            heading: 'People',
            items: [
              RefractionCommandDialogItem(id: 'alan', label: 'Alan Turing'),
            ],
          ),
        ],
        onSelected: (item) => chosen.add(item.id),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alan Turing', findRichText: true));
    await tester.pumpAndSettle();

    expect(chosen, ['alan']);
  });
}
