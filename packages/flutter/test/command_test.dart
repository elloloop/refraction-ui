import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

RefractionCommandGroup _group(
  String heading,
  List<String> labels, [
  void Function(String)? choose,
]) => RefractionCommandGroup(
  heading: heading,
  items: [
    for (final label in labels)
      RefractionCommandItem(
        label: label,
        icon: const Icon(Icons.circle_outlined),
        shortcut: 'Ctrl+K',
        onSelected: () => choose?.call(label),
      ),
  ],
);

void main() {
  Finder row(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(MenuRow));
  bool active(WidgetTester tester, String label) =>
      tester.widget<MenuRow>(row(label)).active;

  expectReadableInEveryTheme(
    'a palette with and without results',
    () => Column(
      children: [
        RefractionCommand(
          groups: [
            _group('Suggestions', ['Calendar', 'Contacts']),
            _group('Settings', ['Profile']),
          ],
        ),
        const RefractionCommand(groups: []),
      ],
    ),
  );

  expectReadableInEveryTheme(
    'a command menu',
    () => RefractionCommandMenu(
      groups: [
        _group('Suggestions', ['Calendar', 'Contacts']),
      ],
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const fromTheme = Color(0xFF445566);
    final data = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionCommandStyle(placeholderColor: fromTheme, fieldHeight: 61),
      ],
    );
    Color? hint() => tester
        .widget<TextField>(find.byType(TextField))
        .decoration!
        .hintStyle!
        .color;
    Future<void> pump(RefractionThemeData? theme, RefractionCommandStyle? s) =>
        tester.pumpWidget(
          themed(
            RefractionCommand(
              groups: [
                _group('Suggestions', ['Calendar']),
              ],
              style: s,
            ),
            theme: theme,
          ),
        );

    await pump(null, null);
    expect(hint(), RefractionThemeData.minimalLight().colors.placeholder);
    final heading = tester.getTopLeft(find.text('Suggestions')).dy;
    await pump(data, null);
    expect(hint(), fromTheme);
    expect(
      tester.getTopLeft(find.text('Suggestions')).dy,
      isNot(moreOrLessEquals(heading)),
    );
    await pump(data, const RefractionCommandStyle(placeholderColor: own));
    expect(hint(), own);
  });

  testWidgets('the list follows the arrows, and starts again at the end', (
    tester,
  ) async {
    final labels = [for (var i = 0; i < 40; i++) 'Command $i'];
    await tester.pumpWidget(
      themed(RefractionCommand(groups: [_group('All', labels)])),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    final list = tester.getRect(find.byType(RefractionCommand));

    for (var i = 0; i < 25; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(active(tester, 'Command 25'), isTrue);
    final shown = tester.getRect(row('Command 25'));
    expect(shown.top, greaterThanOrEqualTo(list.top));
    expect(shown.bottom, lessThanOrEqualTo(list.bottom));

    for (var i = 25; i < 40; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(active(tester, 'Command 0'), isTrue);
    expect(
      tester.getRect(find.text('All')).top,
      greaterThanOrEqualTo(list.top),
    );
  });

  testWidgets('a mouse and the arrows share one highlighted row', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionCommand(
          groups: [
            _group('All', ['One', 'Two', 'Three'], chosen.add),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await hover(tester, find.text('Two'));
    expect(active(tester, 'One'), isFalse);
    expect(active(tester, 'Two'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(active(tester, 'Two'), isFalse);
    expect(active(tester, 'Three'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(chosen, ['Three']);
  });
}
