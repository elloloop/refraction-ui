import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  final light = RefractionThemeData.light();
  final dark = RefractionThemeData.dark();

  /// What the page under the provider last read.
  late RefractionThemeChoice choice;
  late RefractionThemeData shown;

  Widget app({
    ThemeMode initialMode = ThemeMode.system,
    ValueChanged<ThemeMode>? onModeChanged,
  }) => RefractionThemeProvider(
    light: light,
    dark: dark,
    initialMode: initialMode,
    onModeChanged: onModeChanged,
    child: Builder(
      builder: (context) {
        choice = RefractionThemeProvider.of(context);
        shown = context.refractionTheme;
        return const SizedBox.shrink();
      },
    ),
  );

  void device(WidgetTester tester, Brightness brightness) {
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }

  testWidgets('goes with the device until something else is chosen', (
    tester,
  ) async {
    device(tester, Brightness.dark);
    await tester.pumpWidget(app());
    expect(choice.mode, ThemeMode.system);
    expect(choice.resolved, Brightness.dark);
    expect(shown, same(dark));

    device(tester, Brightness.light);
    await tester.pump();
    expect(choice.resolved, Brightness.light);
    expect(shown, same(light));

    choice.setMode(ThemeMode.dark);
    await tester.pump();
    expect(choice.mode, ThemeMode.dark);
    expect(shown, same(dark));

    // The device's own setting no longer counts.
    device(tester, Brightness.dark);
    await tester.pump();
    device(tester, Brightness.light);
    await tester.pump();
    expect(shown, same(dark));
  });

  testWidgets('starts with the mode it is given', (tester) async {
    device(tester, Brightness.light);
    await tester.pumpWidget(app(initialMode: ThemeMode.dark));
    expect(choice.mode, ThemeMode.dark);
    expect(shown, same(dark));
  });

  testWidgets('tells of each new choice, once', (tester) async {
    final modes = <ThemeMode>[];
    await tester.pumpWidget(
      app(initialMode: ThemeMode.light, onModeChanged: modes.add),
    );
    choice.setMode(ThemeMode.light);
    choice.setMode(ThemeMode.dark);
    await tester.pump();
    choice.setMode(ThemeMode.dark);
    choice.setMode(ThemeMode.system);
    await tester.pump();
    expect(modes, [ThemeMode.dark, ThemeMode.system]);
  });

  testWidgets('its choice reaches a dialog', (tester) async {
    RefractionThemeChoice? inDialog;
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionThemeProvider(
          light: light,
          dark: dark,
          initialMode: ThemeMode.dark,
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) {
                  inDialog = RefractionThemeProvider.maybeOf(context);
                  return const SizedBox.shrink();
                },
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(inDialog?.mode, ThemeMode.dark);
  });

  testWidgets('there is no choice outside of it', (tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    expect(
      RefractionThemeProvider.maybeOf(tester.element(find.byType(SizedBox))),
      isNull,
    );
  });
}
