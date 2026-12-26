import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

final _light = RefractionThemeData.light();

Future<void> _pump(
  WidgetTester tester,
  Widget child, [
  RefractionThemeData? data,
]) => tester.pumpWidget(
  MaterialApp(
    home: RefractionTheme(
      data: data ?? _light,
      child: Scaffold(
        body: Center(child: SizedBox(width: 320, child: child)),
      ),
    ),
  ),
);

/// The one frame, which the group paints over its parts.
RenderObject _frame(WidgetTester tester) => tester.renderObject(
  find
      .descendant(
        of: find.byType(RefractionInputGroup),
        matching: find.byWidgetPredicate(
          (widget) => widget is CustomPaint && widget.foregroundPainter != null,
        ),
      )
      .first,
);

Color? _fill(WidgetTester tester, Type of) => tester
    .widgetList<Container>(
      find.descendant(of: find.byType(of), matching: find.byType(Container)),
    )
    .map((box) => (box.decoration as BoxDecoration?)?.color)
    .nonNulls
    .firstOrNull;

const _address = RefractionInputGroup(
  children: [
    RefractionInputGroupAddon(child: Text('https://')),
    RefractionInput(placeholder: 'example.com'),
  ],
);

void main() {
  expectReadableInEveryTheme(
    'input groups in every state',
    () => Column(
      spacing: 8,
      children: [
        _address,
        const RefractionInputGroup(
          children: [
            RefractionInputGroupAddon(child: Icon(Icons.alternate_email)),
            RefractionInput(
              placeholder: 'Invalid',
              validationState: RefractionInputValidationState.invalid,
            ),
            RefractionInputGroupAddon(child: Text('.com')),
          ],
        ),
        RefractionInputGroup(
          children: [
            const RefractionInput(placeholder: 'you@example.com'),
            RefractionButton(onPressed: () {}, child: const Text('Subscribe')),
          ],
        ),
        const RefractionInputGroup(
          orientation: RefractionInputGroupOrientation.vertical,
          children: [
            RefractionInput(placeholder: 'First name'),
            RefractionInput(placeholder: 'Last name'),
          ],
        ),
      ],
    ),
  );

  testWidgets('an addon and a button take only the room they need', (
    tester,
  ) async {
    await _pump(
      tester,
      RefractionInputGroup(
        children: [
          const RefractionInputGroupAddon(child: Text('@')),
          const RefractionInput(placeholder: 'name'),
          RefractionButton(onPressed: () {}, child: const Text('Claim')),
        ],
      ),
    );
    final addon = tester.getSize(find.byType(RefractionInputGroupAddon));
    final button = tester.getSize(find.byType(RefractionButton));
    expect(
      addon.width,
      tester.getSize(find.text('@')).width + _light.spacingMd * 2,
    );
    expect(
      tester.getSize(find.byType(RefractionInput)).width,
      320 - addon.width - button.width,
    );
  });

  testWidgets('is exactly as high as the input alone', (tester) async {
    await _pump(tester, _address);
    expect(
      tester.getSize(find.byType(RefractionInputGroup)).height,
      _light.controlHeightMd,
    );
    expect(
      tester.getSize(find.byType(RefractionInputGroupAddon)).height,
      _light.controlHeightMd,
    );
  });

  testWidgets('one ring lies around the whole group while its input has the '
      'focus', (tester) async {
    await _pump(tester, _address);
    final corners = BorderRadius.circular(_light.radiusSm);
    final whole =
        Offset.zero & tester.getSize(find.byType(RefractionInputGroup));
    RRect inside(double width) => corners.toRRect(whole).deflate(width);
    final outline = paints
      ..drrect(
        outer: corners.toRRect(whole),
        inner: inside(_light.borderWidth),
        color: _light.colors.input,
      );
    expect(_frame(tester), outline);
    expect(_frame(tester), isNot(paints..something(_isRing)));

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(
      _frame(tester),
      paints
        ..drrect(color: _light.colors.input)
        ..drrect(
          outer: corners.toRRect(whole),
          inner: inside(_light.focusRingWidth),
          color: _light.colors.ring,
        ),
    );
    final field = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(RefractionInput),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect((field.foregroundDecoration! as BoxDecoration).border, isNull);
  });

  testWidgets('shows that its input is invalid, and stops when it is not', (
    tester,
  ) async {
    Widget group(RefractionInputValidationState? state) => RefractionInputGroup(
      children: [
        const RefractionInputGroupAddon(child: Text('@')),
        RefractionInput(validationState: state),
      ],
    );
    await _pump(tester, group(RefractionInputValidationState.invalid));
    expect(
      _frame(tester),
      paints..drrect(color: _light.colors.destructiveText),
    );
    await _pump(tester, group(null));
    expect(_frame(tester), paints..drrect(color: _light.colors.input));
  });

  testWidgets('its outline darkens under the pointer', (tester) async {
    await _pump(tester, _address);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(
      location: tester.getCenter(find.byType(RefractionInputGroupAddon)),
    );
    await tester.pump();
    expect(
      _frame(tester),
      paints..drrect(color: _light.colors.foreground.withValues(alpha: 0.25)),
    );
    await mouse.removePointer();
  });

  testWidgets('its own style wins over the theme\'s, and that over tokens', (
    tester,
  ) async {
    await _pump(tester, _address);
    expect(_fill(tester, RefractionInputGroupAddon), _light.colors.muted);

    final themed = _light.copyWith(
      componentStyles: const [
        RefractionInputGroupStyle(
          addonBackground: Colors.teal,
          borderColor: Colors.teal,
        ),
      ],
    );
    await _pump(tester, _address, themed);
    expect(_fill(tester, RefractionInputGroupAddon), Colors.teal);
    expect(_frame(tester), paints..drrect(color: Colors.teal));

    await _pump(
      tester,
      const RefractionInputGroup(
        style: RefractionInputGroupStyle(addonBackground: Colors.pink),
        children: [
          RefractionInputGroupAddon(child: Text('https://')),
          RefractionInput(),
        ],
      ),
      themed,
    );
    expect(_fill(tester, RefractionInputGroupAddon), Colors.pink);
    expect(_frame(tester), paints..drrect(color: Colors.teal));
  });
}

bool _isRing(Symbol method, List<dynamic> arguments) =>
    method == #drawDRRect &&
    (arguments.last as Paint).color == _light.colors.ring;
