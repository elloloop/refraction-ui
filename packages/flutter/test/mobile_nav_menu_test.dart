import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  const pages = ['Home', 'Classes', 'Shop'];
  final trigger = find.byType(RefractionMobileNavTrigger);
  final panel = find.byType(RefractionMobileNavContent);

  Widget menu({
    bool? isOpen,
    bool defaultOpen = false,
    ValueChanged<bool>? onOpenChange,
    ValueChanged<String>? onPage,
    RefractionMobileNavStyle? style,
    Widget? extra,
  }) => RefractionMobileNavMenu(
    isOpen: isOpen,
    defaultOpen: defaultOpen,
    onOpenChange: onOpenChange,
    style: style,
    children: [
      const RefractionMobileNavTrigger(),
      RefractionMobileNavContent(
        children: [
          for (final page in pages)
            RefractionMobileNavLink(
              label: page,
              icon: const Icon(Icons.circle_outlined),
              selected: page == 'Home',
              onPressed: () => onPage?.call(page),
            ),
          ?extra,
        ],
      ),
    ],
  );

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  String? focusedPage() => FocusManager.instance.primaryFocus!.context!
      .findAncestorWidgetOfExactType<RefractionMobileNavLink>()
      ?.label;

  bool onTrigger() =>
      FocusManager.instance.primaryFocus!.context!
          .findAncestorWidgetOfExactType<RefractionMobileNavTrigger>() !=
      null;

  testWidgets('its button opens the panel in the page and closes it', (
    tester,
  ) async {
    await tester.pumpWidget(themed(menu(), width: 320));
    expect(tester.getSize(trigger), const Size(44, 44));
    expect(tester.getSize(find.byIcon(Icons.menu)), const Size(24, 24));
    expect(
      tester.getSemantics(trigger),
      isSemantics(
        label: 'Toggle menu',
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
      ),
    );
    expect(find.bySemanticsLabel('Classes'), findsNothing);
    expect(tester.getSize(panel).height, 0);

    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(trigger), isSemantics(isExpanded: true));
    expect(find.byIcon(Icons.close), findsOneWidget);
    // Three links of 44, 8 around them and the line below.
    expect(tester.getSize(panel), const Size(320, 3 * 44 + 16 + 1));
    expect(
      tester.getSemantics(find.text('Home')),
      isSemantics(label: 'Home', isLink: true, isSelected: true),
    );

    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).height, 0);
  });

  testWidgets('a chosen link closes it', (tester) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      themed(menu(defaultOpen: true, onPage: chosen.add), width: 320),
    );
    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    expect(chosen, ['Shop']);
    expect(tester.getSize(panel).height, 0);
  });

  testWidgets('the arrow keys, Home and End go through the links, and Escape '
      'leads back', (tester) async {
    await tester.pumpWidget(themed(menu(defaultOpen: true), width: 320));
    await press(tester, LogicalKeyboardKey.tab);
    expect(onTrigger(), isTrue);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(focusedPage(), 'Home');
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(focusedPage(), 'Shop');
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(focusedPage(), 'Home');
    await press(tester, LogicalKeyboardKey.end);
    expect(focusedPage(), 'Shop');
    await press(tester, LogicalKeyboardKey.home);
    expect(focusedPage(), 'Home');
    await press(tester, LogicalKeyboardKey.escape);
    expect(onTrigger(), isTrue);
    expect(tester.getSize(panel).height, 0);

    // The keyboard does not find a closed panel.
    await press(tester, LogicalKeyboardKey.tab);
    expect(focusedPage(), isNull);
  });

  testWidgets('a field in the panel keeps its own arrow keys', (tester) async {
    await tester.pumpWidget(
      themed(
        menu(defaultOpen: true, extra: const Material(child: TextField())),
        width: 320,
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(focusedPage(), isNull);
  });

  testWidgets('its owner can hold the state', (tester) async {
    final wanted = <bool>[];
    await tester.pumpWidget(
      themed(menu(isOpen: false, onOpenChange: wanted.add), width: 320),
    );
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(wanted, [true]);
    expect(tester.getSize(panel).height, 0);

    await tester.pumpWidget(
      themed(menu(isOpen: true, onOpenChange: wanted.add), width: 320),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).height, greaterThan(0));
    await tester.tap(trigger);
    expect(wanted, [true, false]);
  });

  testWidgets('its style sets the button, the panel and the links', (
    tester,
  ) async {
    const fill = Color(0xFF112233);
    const ink = Color(0xFFDDEEFF);
    await tester.pumpWidget(
      themed(
        menu(
          defaultOpen: true,
          style: const RefractionMobileNavStyle(
            background: fill,
            foreground: ink,
            triggerSize: 52,
            triggerHoverBackground: ink,
            triggerHoverForeground: fill,
            linkHeight: 60,
            linkGap: 20,
            linkPadding: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            borderWidth: 0,
          ),
        ),
        width: 320,
      ),
    );
    Color? ofTrigger() =>
        IconTheme.of(tester.element(find.byIcon(Icons.close))).color;

    expect(tester.getSize(trigger), const Size(52, 52));
    expect(ofTrigger(), ink);
    expect(tester.getSize(panel).height, 3 * 60);
    final icon = tester.getRect(find.byIcon(Icons.circle_outlined).first);
    expect(icon.size, const Size(20, 20));
    expect(tester.getRect(find.text('Home')).left - icon.right, 20);

    await hover(tester, trigger);
    expect(ofTrigger(), fill);
  });

  testWidgets('it opens at once for a person who asked for less motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: menu(),
        ),
        width: 320,
      ),
    );
    await tester.tap(trigger);
    await tester.pump();
    await tester.pump();
    expect(tester.getSize(panel).height, 3 * 44 + 16 + 1);
  });

  expectReadableInEveryTheme(
    'a mobile nav menu',
    () => menu(defaultOpen: true),
  );
}
