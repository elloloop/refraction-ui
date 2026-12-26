import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';
import 'package:refraction_ui/src/internal/picker_surface.dart';
import 'choice_helper.dart';
import 'open_sweep.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  const cityItems = [
    DropdownMenuItem(value: 'sf', child: Text('San Francisco')),
    DropdownMenuItem(value: 'nyc', child: Text('New York')),
    DropdownMenuItem(value: 'tk', child: Text('Tokyo')),
  ];

  group('RefractionSelect', () {
    testWidgets('shows the placeholder when no value is selected', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionSelect<String>(
            items: cityItems,
            placeholder: 'Choose a city',
          ),
        ),
      );

      expect(find.text('Choose a city'), findsOneWidget);
    });

    testWidgets('opening the dropdown and picking an item emits onChanged', (
      WidgetTester tester,
    ) async {
      String? selected = 'sf';
      await tester.pumpWidget(
        buildApp(
          RefractionSelect<String>(
            items: cityItems,
            value: selected,
            onChanged: (value) => selected = value,
          ),
        ),
      );

      expect(find.text('San Francisco'), findsOneWidget);

      await tester.tap(find.byType(RefractionSelect<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New York').last);
      await tester.pumpAndSettle();

      expect(selected, 'nyc');
    });

    testWidgets('disabled select does not open the dropdown', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionSelect<String>(
            items: cityItems,
            placeholder: 'Choose a city',
            disabled: true,
          ),
        ),
      );

      await tester.tap(find.byType(RefractionSelect<String>));
      await tester.pumpAndSettle();

      expect(find.text('New York'), findsNothing);
    });

    testWidgets('writes its value and its placeholder in the theme font', (
      WidgetTester tester,
    ) async {
      Future<String?> familyOf(String? value, String text) async {
        await tester.pumpWidget(
          MaterialApp(
            home: RefractionTheme(
              data: RefractionThemeData.light().copyWith(fontFamily: 'Example'),
              child: Scaffold(
                body: RefractionSelect<String>(
                  value: value,
                  items: cityItems,
                  placeholder: 'Choose a city',
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        );
        return paragraph.text.style?.fontFamily;
      }

      expect(await familyOf(null, 'Choose a city'), 'Example');
      expect(await familyOf('nyc', 'New York'), 'Example');
    });
  });

  group('RefractionSelect list', () {
    final chosen = <String?>[];
    setUp(chosen.clear);

    const numbered = [
      DropdownMenuItem(value: 'one', child: Text('One')),
      DropdownMenuItem(value: 'two', enabled: false, child: Text('Two')),
      DropdownMenuItem(value: 'three', child: Text('Three')),
      DropdownMenuItem(value: 'four', child: Text('Four')),
    ];

    Widget select({
      String? value,
      List<DropdownMenuItem<String>> items = numbered,
      RefractionSelectStyle? style,
      ValueChanged<String?>? onChanged,
    }) => RefractionSelect<String>(
      items: items,
      value: value,
      style: style,
      placeholder: 'Choose a number',
      onChanged: onChanged ?? chosen.add,
    );

    /// The rows that are drawn as the one the pointer or the keyboard is on.
    List<String> active(WidgetTester tester) => [
      for (final row in tester.widgetList<MenuRow>(find.byType(MenuRow)))
        if (row.active)
          tester
              .widget<Text>(
                find.descendant(
                  of: find.byWidget(row),
                  matching: find.byType(Text),
                ),
              )
              .data!,
    ];

    testWidgets('each opening key opens it on the choice or an end', (
      tester,
    ) async {
      for (final (key, value, on) in [
        (LogicalKeyboardKey.enter, null, 'One'),
        (LogicalKeyboardKey.space, null, 'One'),
        (LogicalKeyboardKey.arrowDown, null, 'One'),
        (LogicalKeyboardKey.arrowUp, null, 'Four'),
        (LogicalKeyboardKey.arrowUp, 'three', 'Three'),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(themed(select(value: value), width: 240));
        await press(tester, LogicalKeyboardKey.tab);
        await press(tester, key);
        await tester.pumpAndSettle();
        expect(active(tester), [on], reason: '${key.keyLabel} on $value');
      }
    });

    testWidgets('the arrows, Home and End pass over what is disabled', (
      tester,
    ) async {
      await tester.pumpWidget(themed(select(), width: 240));
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      for (final (key, on) in [
        (LogicalKeyboardKey.arrowDown, 'Three'),
        (LogicalKeyboardKey.arrowDown, 'Four'),
        (LogicalKeyboardKey.arrowDown, 'One'),
        (LogicalKeyboardKey.arrowUp, 'Four'),
        (LogicalKeyboardKey.home, 'One'),
        (LogicalKeyboardKey.end, 'Four'),
      ]) {
        await press(tester, key);
        expect(active(tester), [on], reason: key.keyLabel);
      }
      await press(tester, LogicalKeyboardKey.space);
      expect(chosen, ['four']);
      expect(find.byType(MenuRow), findsNothing);
    });

    testWidgets('the pointer and the keyboard move the same highlight', (
      tester,
    ) async {
      await tester.pumpWidget(themed(select(), width: 240));
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await hover(tester, find.text('Three'));
      expect(active(tester), ['Three']);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(active(tester), ['Four']);
    });

    testWidgets('a press on a disabled one does nothing', (tester) async {
      await tester.pumpWidget(themed(select(), width: 240));
      await tester.tap(find.text('Choose a number'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();
      expect(chosen, isEmpty);
      expect(find.text('Two'), findsOneWidget);
    });

    testWidgets('Tab closes it and goes on to the next field', (tester) async {
      final next = FocusNode();
      addTearDown(next.dispose);
      await tester.pumpWidget(
        themed(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              select(),
              TextButton(
                focusNode: next,
                onPressed: () {},
                child: const Text('Next'),
              ),
            ],
          ),
          width: 240,
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.byType(MenuRow), findsNothing);
      expect(next.hasFocus, isTrue);
    });

    testWidgets('the ring shows for the keyboard and while it is open', (
      tester,
    ) async {
      final colors = RefractionThemeData.minimalLight().colors;
      await tester.pumpWidget(themed(select(), width: 240));
      final trigger = find.text('Choose a number');
      expect(ring(drawnBox(tester, trigger)), isNull);

      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(ring(drawnBox(tester, trigger))?.color, colors.ring);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(ring(drawnBox(tester, trigger)), isNull);

      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(ring(drawnBox(tester, trigger))?.color, colors.ring);
    });

    testWidgets('it opens on the side with room and stays in the window', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final many = [
        for (var i = 0; i < 40; i++)
          DropdownMenuItem(value: '$i', child: Text('Row $i')),
      ];
      for (final (alignment, below) in [
        (Alignment.topCenter, true),
        (Alignment.bottomCenter, false),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          themed(
            Align(
              alignment: alignment,
              child: SizedBox(width: 200, child: select(items: many)),
            ),
          ),
        );
        final trigger = tester.getRect(find.byType(RefractionSelect<String>));
        await tester.tap(find.text('Choose a number'));
        await tester.pumpAndSettle();
        final list = tester.getRect(find.byType(PickerListSurface));
        expect(list.width, trigger.width);
        expect(list.top, greaterThanOrEqualTo(0));
        expect(list.bottom, lessThanOrEqualTo(400));
        below
            ? expect(list.top, trigger.bottom + 4)
            : expect(list.bottom, trigger.top - 4);
      }
    });

    testWidgets('a long list opens at the choice and follows the keyboard', (
      tester,
    ) async {
      final many = [
        for (var i = 0; i < 40; i++)
          DropdownMenuItem(value: '$i', child: Text('Row $i')),
      ];
      await tester.pumpWidget(
        themed(select(items: many, value: '30'), width: 240),
      );
      await tester.tap(find.text('Row 30'));
      await tester.pumpAndSettle();
      void shows(String text) {
        final list = tester.getRect(find.byType(PickerListSurface));
        final row = tester.getRect(find.text(text).last);
        expect(row.top, greaterThanOrEqualTo(list.top), reason: text);
        expect(row.bottom, lessThanOrEqualTo(list.bottom), reason: text);
      }

      shows('Row 30');
      await press(tester, LogicalKeyboardKey.home);
      shows('Row 0');
      await press(tester, LogicalKeyboardKey.end);
      shows('Row 39');
      await press(tester, LogicalKeyboardKey.arrowUp);
      shows('Row 38');
    });

    testWidgets('it closes when it can no longer be opened', (tester) async {
      await tester.pumpWidget(themed(select(), width: 240));
      await tester.tap(find.text('Choose a number'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(themed(select(items: const []), width: 240));
      await tester.pumpAndSettle();
      expect(find.byType(MenuRow), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a screen reader hears what it is and what is chosen', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themed(select(value: 'three'), width: 240));
      expect(
        tester.getSemantics(find.text('Three')),
        isSemantics(
          label: 'Three',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasExpandedState: true,
          isExpanded: false,
        ),
      );
      await tester.tap(find.text('Three'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Three').last),
        isSemantics(label: 'Three', isButton: true, isSelected: true),
      );
      expect(
        tester.getSemantics(find.text('Two')),
        isSemantics(label: 'Two', hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets("its style goes before the theme's, which goes before tokens", (
      tester,
    ) async {
      final tokens = RefractionThemeData.minimalLight();
      const own = Color(0xFF123456);
      const branded = Color(0xFF654321);
      Future<BoxDecoration> drawn({bool inTheme = false, bool ownOne = false}) {
        return tester
            .pumpWidget(
              themed(
                select(
                  style: ownOne
                      ? const RefractionSelectStyle(borderColor: own)
                      : null,
                ),
                width: 240,
                theme: inTheme
                    ? tokens.copyWith(
                        componentStyles: const [
                          RefractionSelectStyle(
                            borderColor: branded,
                            background: branded,
                            height: 60,
                          ),
                        ],
                      )
                    : tokens,
              ),
            )
            .then((_) => tester.pumpAndSettle())
            .then((_) => look(drawnBox(tester, find.text('Choose a number'))));
      }

      final plain = await drawn();
      expect(plain.border!.top.color, tokens.colors.input);
      expect(plain.color, tokens.colors.background);

      final themedLook = await drawn(inTheme: true);
      expect(themedLook.border!.top.color, branded);
      expect(themedLook.color, branded);
      expect(tester.getSize(find.byType(RefractionSelect<String>)).height, 60);

      final both = await drawn(inTheme: true, ownOne: true);
      expect(both.border!.top.color, own);
      expect(both.color, branded);
    });

    testWidgets('a wrong choice has the outline and the words of an error', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final colors = RefractionThemeData.minimalLight().colors;
      final trigger = find.text('Choose a number');
      Widget number({
        bool invalid = false,
        String? error,
        RefractionSelectStyle? style,
      }) => themed(
        RefractionField(
          label: 'Number',
          error: error,
          child: RefractionSelect<String>(
            items: numbered,
            placeholder: 'Choose a number',
            invalid: invalid,
            style: style,
            onChanged: (_) {},
          ),
        ),
        width: 240,
      );
      SemanticsValidationResult said() =>
          tester.getSemantics(trigger).getSemanticsData().validationResult;

      await tester.pumpWidget(number());
      expect(outline(drawnBox(tester, trigger)).color, colors.input);
      expect(said(), SemanticsValidationResult.none);

      for (final wrong in [
        number(invalid: true),
        number(error: 'Choose one of them.'),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(wrong);
        expect(
          outline(drawnBox(tester, trigger)).color,
          colors.destructiveText,
        );
        expect(said(), SemanticsValidationResult.invalid);
      }

      const own = Color(0xFF123456);
      await tester.pumpWidget(
        number(
          invalid: true,
          style: const RefractionSelectStyle(invalidColor: own),
        ),
      );
      expect(outline(drawnBox(tester, trigger)).color, own);
      handle.dispose();
    });

    testWidgets('the app can move the focus to it', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        themed(
          RefractionSelect<String>(
            items: numbered,
            focusNode: node,
            onChanged: chosen.add,
          ),
          width: 240,
        ),
      );
      node.requestFocus();
      await tester.pump();
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(active(tester), ['One']);
      await press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(node.hasFocus, isTrue);
    });

    testWidgets('one that is only read is filled, not faded', (tester) async {
      final data = RefractionThemeData.minimalLight();
      const own = Color(0xFF123456);
      for (final (style, fill) in [
        (null, data.colors.muted),
        (const RefractionSelectStyle(readOnlyBackground: own), own),
      ]) {
        await tester.pumpWidget(
          themed(
            RefractionSelect<String>(
              items: numbered,
              value: 'three',
              style: style,
            ),
            width: 240,
          ),
        );
        await tester.pumpAndSettle();
        expect(look(drawnBox(tester, find.text('Three'))).color, fill);
        expect(
          tester
              .widget<Opacity>(
                find
                    .ancestor(
                      of: find.text('Three'),
                      matching: find.byType(Opacity),
                    )
                    .first,
              )
              .opacity,
          1,
        );
      }
    });

    expectReadableInEveryTheme(
      'a select that is wrong, and one that is only read',
      () => Column(
        children: [
          RefractionSelect<String>(
            items: numbered,
            value: 'three',
            invalid: true,
            onChanged: (_) {},
          ),
          const RefractionSelect<String>(items: numbered, value: 'three'),
        ],
      ),
    );

    expectReadableInEveryTheme(
      'every size of a select, empty and chosen',
      () => Column(
        children: [
          for (final size in [null, ...RefractionSelectSize.values])
            for (final value in [null, 'three'])
              Padding(
                padding: const EdgeInsets.all(4),
                child: RefractionSelect<String>(
                  items: numbered,
                  value: value,
                  size: size,
                  placeholder: 'Choose a number',
                  onChanged: (_) {},
                ),
              ),
        ],
      ),
    );

    expectReadableWhenOpen(
      'an open select',
      () => RefractionSelect<String>(
        items: [
          for (final item in numbered)
            if (item.enabled) item,
        ],
        value: 'three',
        onChanged: (_) {},
      ),
      (tester) => tester.tap(find.byType(RefractionSelect<String>)),
    );
  });
}
