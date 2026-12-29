import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/button_look.dart';

import 'choice_helper.dart';

import 'line_icon_find.dart';

void main() {
  final light = RefractionThemeData.light();
  final dark = RefractionThemeData.dark();
  final toggle = find.byType(RefractionThemeToggle);

  Widget app(
    RefractionThemeToggle child, {
    ThemeMode mode = ThemeMode.light,
    ValueChanged<ThemeMode>? onModeChanged,
  }) => RefractionThemeProvider(
    light: light,
    dark: dark,
    initialMode: mode,
    onModeChanged: onModeChanged,
    child: MaterialApp(
      home: Scaffold(body: Center(child: child)),
    ),
  );

  ThemeMode mode(WidgetTester tester) =>
      RefractionThemeProvider.of(tester.element(toggle)).mode;

  RefractionThemeData shown(WidgetTester tester) =>
      tester.element(toggle).refractionTheme;

  group('segmented', () {
    testWidgets('is a group of three radios, each with its name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(const RefractionThemeToggle()));
      final group = tester.getSemantics(
        find.byType(RefractionSegmentedControl<ThemeMode>),
      );
      expect(group.role, SemanticsRole.radioGroup);
      expect(group.label, 'Theme');
      for (final (name, chosen) in [
        ('Light', true),
        ('Dark', false),
        ('System', false),
      ]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(name)),
          isSemantics(
            label: name,
            isInMutuallyExclusiveGroup: true,
            hasCheckedState: true,
            isChecked: chosen,
            hasTapAction: true,
          ),
          reason: name,
        );
        expect(find.text(name), findsNothing);
      }
      handle.dispose();
    });

    testWidgets('its segments are square, with an icon of 16 pixels', (
      tester,
    ) async {
      await tester.pumpWidget(app(const RefractionThemeToggle()));
      final segments = find.byType(AnimatedContainer);
      expect(segments, findsNWidgets(3));
      for (var i = 0; i < 3; i++) {
        expect(tester.getSize(segments.at(i)), const Size.square(32));
      }
      expect(
        tester.getSize(findLineIcon(RefractionIcons.moon)),
        const Size.square(16),
      );
    });

    testWidgets('a press changes the theme', (tester) async {
      final modes = <ThemeMode>[];
      await tester.pumpWidget(
        app(const RefractionThemeToggle(), onModeChanged: modes.add),
      );
      expect(shown(tester), same(light));
      await tester.tap(findLineIcon(RefractionIcons.moon));
      await tester.pumpAndSettle();
      expect(modes, [ThemeMode.dark]);
      expect(shown(tester), same(dark));
    });

    testWidgets('the arrow keys go round it, Home and End to its ends', (
      tester,
    ) async {
      await tester.pumpWidget(app(const RefractionThemeToggle()));
      await press(tester, LogicalKeyboardKey.tab);
      for (final (key, chosen) in [
        (LogicalKeyboardKey.arrowLeft, ThemeMode.system),
        (LogicalKeyboardKey.home, ThemeMode.light),
        (LogicalKeyboardKey.arrowRight, ThemeMode.dark),
        (LogicalKeyboardKey.end, ThemeMode.system),
        (LogicalKeyboardKey.arrowDown, ThemeMode.light),
      ]) {
        await press(tester, key);
        expect(mode(tester), chosen, reason: key.debugName);
      }
    });
  });

  group('dropdown', () {
    const menu = RefractionThemeToggle(
      variant: RefractionThemeToggleVariant.dropdown,
    );
    final button = find.byType(RefractionIconButton);

    Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    bool focused(WidgetTester tester, String row) =>
        Focus.of(tester.element(find.text(row))).hasPrimaryFocus;

    testWidgets('a screen reader hears of one button and whether it is open', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(menu));
      final named = find.bySemanticsLabel('Toggle theme');
      Matcher spoken({required bool open}) => isSemantics(
        label: 'Toggle theme',
        isButton: true,
        hasExpandedState: true,
        isExpanded: open,
        hasTapAction: true,
      );
      expect(tester.getSemantics(named), spoken(open: false));
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(named), spoken(open: true));
      handle.dispose();
    });

    testWidgets('its rows are radios with a check at the chosen one', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(menu, mode: ThemeMode.dark));
      await tester.tap(button);
      await tester.pumpAndSettle();
      for (final (name, chosen) in [
        ('Light', false),
        ('Dark', true),
        ('System', false),
      ]) {
        expect(
          tester.getSemantics(find.text(name)),
          isSemantics(
            label: name,
            isInMutuallyExclusiveGroup: true,
            hasCheckedState: true,
            isChecked: chosen,
            hasTapAction: true,
          ),
          reason: name,
        );
      }
      // Every row keeps the room of the check; one shows it.
      expect(findLineIcon(RefractionIcons.check), findsNWidgets(3));
      final check = find.descendant(
        of: find.byWidgetPredicate((w) => w is Visibility && w.visible),
        matching: findLineIcon(RefractionIcons.check),
      );
      expect(check, findsOneWidget);
      expect(
        tester.getCenter(check).dy,
        moreOrLessEquals(tester.getCenter(find.text('Dark')).dy, epsilon: 1),
      );
      expect(
        tester.getTopLeft(check).dx,
        greaterThan(tester.getTopRight(find.text('Dark')).dx),
      );
      handle.dispose();
    });

    testWidgets('a press opens it at the chosen row, under a named menu', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(menu, mode: ThemeMode.dark));
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(focused(tester, 'Dark'), isTrue);
      expect(find.bySemanticsLabel('Theme'), findsOneWidget);
      expect(find.text('Toggle theme'), findsNothing);
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(focused(tester, 'System'), isTrue);
      handle.dispose();
    });

    testWidgets('its button has no tooltip', (tester) async {
      await tester.pumpWidget(app(menu));
      expect(tester.widget<RefractionIconButton>(button).showTooltip, isFalse);
    });

    testWidgets('choosing closes it, changes the theme and the icon', (
      tester,
    ) async {
      await tester.pumpWidget(app(menu));
      expect(findLineIcon(RefractionIcons.sun), findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(find.text('Dark'), findsNothing);
      expect(findLineIcon(RefractionIcons.sun), findsNothing);
      expect(findLineIcon(RefractionIcons.moon), findsOneWidget);
      expect(shown(tester), same(dark));
    });

    testWidgets('a key opens it at the chosen row, and Escape goes back', (
      tester,
    ) async {
      await tester.pumpWidget(app(menu, mode: ThemeMode.dark));
      await key(tester, LogicalKeyboardKey.tab);
      await key(tester, LogicalKeyboardKey.enter);
      expect(focused(tester, 'Dark'), isTrue);
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(focused(tester, 'System'), isTrue);
      expect(mode(tester), ThemeMode.dark);
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.text('System'), findsNothing);

      await key(tester, LogicalKeyboardKey.enter);
      await key(tester, LogicalKeyboardKey.home);
      await key(tester, LogicalKeyboardKey.enter);
      expect(mode(tester), ThemeMode.light);
      expect(find.text('Light'), findsNothing);
    });

    testWidgets('its button keeps the look of a hovered one while it is open', (
      tester,
    ) async {
      Color? fill() => tester
          .widget<ButtonBox>(
            find.descendant(of: button, matching: find.byType(ButtonBox)),
          )
          .decoration
          .color;
      await tester.pumpWidget(app(menu));
      expect(fill(), Colors.transparent);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(fill(), light.colors.accent);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
      expect(fill(), Colors.transparent);
    });
  });

  testWidgets('says the words it is given', (tester) async {
    const labels = RefractionThemeToggleLabels(
      theme: 'Thema',
      toggle: 'Thema wechseln',
      light: 'Hell',
      dark: 'Dunkel',
      system: 'Gerät',
    );
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(const RefractionThemeToggle(labels: labels)));
    expect(
      tester
          .getSemantics(find.byType(RefractionSegmentedControl<ThemeMode>))
          .label,
      'Thema',
    );
    for (final name in ['Hell', 'Dunkel', 'Gerät']) {
      expect(find.bySemanticsLabel(name), findsOneWidget);
    }

    await tester.pumpWidget(
      app(
        const RefractionThemeToggle(
          variant: RefractionThemeToggleVariant.dropdown,
          labels: labels,
        ),
      ),
    );
    expect(find.bySemanticsLabel('Thema wechseln'), findsOneWidget);
    await tester.tap(find.byType(RefractionIconButton));
    await tester.pumpAndSettle();
    for (final name in ['Hell', 'Dunkel', 'Gerät']) {
      expect(find.text(name), findsOneWidget);
    }
    handle.dispose();
  });

  testWidgets('a style changes its measures and parts', (tester) async {
    const fill = Color(0xFF102030);
    const style = RefractionThemeToggleStyle(
      itemWidth: 44,
      iconSize: 20,
      segmentedControl: RefractionSegmentedControlStyle(background: fill),
      button: RefractionIconButtonStyle(
        button: RefractionButtonStyle(background: fill),
      ),
    );
    await tester.pumpWidget(app(const RefractionThemeToggle(style: style)));
    expect(tester.getSize(find.byType(AnimatedContainer).first).width, 44);
    expect(
      tester.getSize(findLineIcon(RefractionIcons.moon)),
      const Size.square(20),
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color == fill,
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(
      app(
        const RefractionThemeToggle(
          variant: RefractionThemeToggleVariant.dropdown,
          style: style,
        ),
      ),
    );
    expect(
      tester.widget<ButtonBox>(find.byType(ButtonBox)).decoration.color,
      fill,
    );
    expect(
      tester.getSize(findLineIcon(RefractionIcons.sun)),
      const Size.square(20),
    );
  });

  test('a style is completed by another one', () {
    final merged =
        const RefractionThemeToggleStyle(
          itemWidth: 44,
          menu: RefractionMenuStyle(iconSize: 18),
        ).merge(
          const RefractionThemeToggleStyle(
            itemWidth: 30,
            iconSize: 12,
            menu: RefractionMenuStyle(iconSize: 10, itemHeight: 40),
          ),
        );
    expect(merged.itemWidth, 44);
    expect(merged.iconSize, 12);
    expect(merged.menu?.iconSize, 18);
    expect(merged.menu?.itemHeight, 40);
  });
}
