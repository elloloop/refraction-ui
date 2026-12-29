import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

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
        RefractionInputGroup(
          children: [
            const RefractionInputGroupText(child: Text('https://')),
            const RefractionInput(placeholder: 'example.com'),
            const RefractionInputGroupText(child: Text('/about')),
            RefractionInputGroupButton(
              onPressed: () {},
              child: const Text('Check'),
            ),
          ],
        ),
        const RefractionInputGroup(
          children: [
            RefractionInputGroupText(child: Text('Only read')),
            RefractionInput(placeholder: 'Nothing yet', readOnly: true),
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
      // Each of the two lines between them has a pixel of its own.
      320 - addon.width - button.width - 2 * _light.borderWidth,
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
          // Half over the outline and half outside of the group.
          outer: BorderRadius.circular(
            _light.radiusSm + 1,
          ).toRRect(whole.inflate(1)),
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

  testWidgets('words read on into the input, with no line between', (
    tester,
  ) async {
    await _pump(
      tester,
      const RefractionInputGroup(
        children: [
          RefractionInputGroupText(child: Text('https://')),
          RefractionInput(placeholder: 'name'),
          RefractionInputGroupText(child: Text('.com')),
        ],
      ),
    );
    final group = tester.getRect(find.byType(RefractionInputGroup));
    final before = tester.getRect(find.text('https://'));
    final after = tester.getRect(find.text('.com'));
    final typed = tester.getRect(find.byType(EditableText));
    expect(before.left - group.left, _light.spacingMd);
    // The input has no outline of its own, so no room for one either.
    expect(typed.left - before.right, _light.spacingSm);
    expect(after.left - typed.right, _light.spacingSm);
    expect(group.right - after.right, _light.spacingMd);
    expect(_lines(tester), 0);
    expect(
      DefaultTextStyle.of(tester.element(find.text('https://'))).style.color,
      _light.colors.mutedForeground,
    );
  });

  testWidgets('words read on into the input from the right too', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionInputGroup(
          children: [
            RefractionInputGroupText(child: Text('kg')),
            RefractionInput(),
          ],
        ),
        direction: TextDirection.rtl,
        width: 320,
      ),
    );
    final data = RefractionThemeData.minimalLight();
    expect(
      tester.getRect(find.text('kg')).left -
          tester.getRect(find.byType(EditableText)).right,
      data.spacingSm,
    );
  });

  testWidgets('a line stands beside every addon and button, and between two '
      'inputs', (tester) async {
    await _pump(
      tester,
      RefractionInputGroup(
        children: [
          const RefractionInputGroupText(child: Text('From')),
          const RefractionInput(),
          const RefractionInput(),
          const RefractionInputGroupAddon(child: Text('kg')),
          RefractionInputGroupButton(onPressed: () {}, child: const Text('Go')),
        ],
      ),
    );
    expect(_lines(tester), 3);

    await _pump(
      tester,
      const RefractionInputGroup(
        orientation: RefractionInputGroupOrientation.vertical,
        children: [
          RefractionInputGroupText(child: Text('Name')),
          RefractionInput(),
          RefractionInput(),
        ],
      ),
    );
    expect(_lines(tester), 2);
  });

  testWidgets('its button is pressed by a tap and by the keyboard, and rings '
      'itself alone', (tester) async {
    var presses = 0;
    await _pump(
      tester,
      RefractionInputGroup(
        children: [
          const RefractionInput(),
          RefractionInputGroupButton(
            onPressed: () => presses++,
            child: const Text('Copy'),
          ),
        ],
      ),
    );
    await tester.tap(find.text('Copy'));
    expect(presses, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 2);
    // One ring, a pixel beyond the button and its line, and not the group's.
    final group = tester.getRect(find.byType(RefractionInputGroup));
    final button = tester
        .getRect(find.byType(RefractionInputGroupButton))
        .shift(-group.topLeft);
    final around = Rect.fromLTRB(
      button.left - _light.borderWidth - 1,
      button.top - 1,
      button.right + 1,
      button.bottom + 1,
    );
    expect(
      _frame(tester),
      paints..something(
        (method, arguments) =>
            _isRing(method, arguments) &&
            _near((arguments.first as RRect).outerRect, around),
      ),
    );
  });

  testWidgets('its button answers to the pointer, and not when disabled', (
    tester,
  ) async {
    Widget group(VoidCallback? onPressed) => RefractionInputGroup(
      style: const RefractionInputGroupStyle(
        buttonHoverBackground: Colors.teal,
        disabledOpacity: 0.3,
      ),
      children: [
        const RefractionInput(),
        RefractionInputGroupButton(
          onPressed: onPressed,
          semanticLabel: 'Copy',
          child: const Icon(Icons.copy),
        ),
      ],
    );
    Color? fill() =>
        (tester.widget<AnimatedContainer>(_buttonBox).decoration!
                as BoxDecoration)
            .color;
    double opacity() => tester
        .widget<Opacity>(
          find.descendant(
            of: find.byType(RefractionInputGroupButton),
            matching: find.byType(Opacity),
          ),
        )
        .opacity;

    await _pump(tester, group(() {}));
    expect(fill()!.a, 0);
    expect(opacity(), 1);
    await hover(tester, find.byType(RefractionInputGroupButton));
    expect(fill(), Colors.teal);

    final semantics = tester.ensureSemantics();
    await _pump(tester, group(null));
    expect(fill()!.a, 0);
    expect(opacity(), 0.3);
    expect(
      tester.getSemantics(find.byType(RefractionInputGroupButton)),
      isSemantics(
        label: 'Copy',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
    semantics.dispose();
  });

  testWidgets('is as high as an input of any size, with a button in it', (
    tester,
  ) async {
    await _pump(
      tester,
      RefractionInputGroup(
        children: [
          const RefractionInputGroupAddon(child: Text('@')),
          const RefractionInput(size: RefractionInputSize.sm),
          RefractionInputGroupButton(onPressed: () {}, child: const Text('Go')),
          RefractionButton(onPressed: () {}, child: const Text('Claim')),
        ],
      ),
    );
    for (final part in [
      RefractionInputGroup,
      RefractionInputGroupAddon,
      RefractionInputGroupButton,
      RefractionButton,
    ]) {
      expect(tester.getSize(find.byType(part)).height, _light.controlHeightSm);
    }
  });

  testWidgets('a row whose text can only be read is filled as a whole', (
    tester,
  ) async {
    Widget group({required bool readOnly}) => RefractionInputGroup(
      children: [
        const RefractionInputGroupText(child: Text('https://')),
        RefractionInput(readOnly: readOnly),
      ],
    );
    await _pump(tester, group(readOnly: false));
    expect(_frame(tester), _filledWith(_light.colors.background));

    await _pump(tester, group(readOnly: true));
    await tester.pumpAndSettle();
    expect(_frame(tester), _filledWith(_light.colors.muted));
    expect(_frame(tester), isNot(_filledWith(_light.elevationSm!.first.color)));
    expect(_fieldFill(tester), isNull);
    // It does not answer to the pointer.
    await hover(tester, find.byType(RefractionInputGroup));
    expect(_frame(tester), paints..drrect(color: _light.colors.input));
  });

  testWidgets('in a column only the input that is read is filled', (
    tester,
  ) async {
    await _pump(
      tester,
      const RefractionInputGroup(
        orientation: RefractionInputGroupOrientation.vertical,
        children: [RefractionInput(readOnly: true), Text('Second')],
      ),
    );
    expect(_frame(tester), _filledWith(_light.colors.background));
    expect(_fieldFill(tester), _light.colors.muted);
  });

  testWidgets('has the soft shadow of a field', (tester) async {
    await _pump(tester, _address);
    expect(_frame(tester), _filledWith(_light.elevationSm!.first.color));
  });

  testWidgets('shows what is wrong before what is right, in its own colors', (
    tester,
  ) async {
    const style = RefractionInputGroupStyle(
      validColor: Colors.teal,
      invalidColor: Colors.pink,
    );
    const valid = RefractionInput(
      validationState: RefractionInputValidationState.valid,
    );
    await _pump(
      tester,
      const RefractionInputGroup(style: style, children: [valid]),
    );
    expect(_frame(tester), paints..drrect(color: Colors.teal));

    await _pump(
      tester,
      const RefractionInputGroup(
        style: style,
        children: [
          valid,
          RefractionInput(
            validationState: RefractionInputValidationState.invalid,
          ),
        ],
      ),
    );
    expect(_frame(tester), paints..drrect(color: Colors.pink));
  });

  testWidgets('says what the whole group is', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const RefractionInputGroup(
        semanticLabel: 'Price range',
        children: [
          RefractionInput(placeholder: 'From'),
          Text('to'),
        ],
      ),
    );
    expect(find.bySemanticsLabel('Price range'), findsOneWidget);
    expect(find.bySemanticsLabel('to'), findsOneWidget);
    semantics.dispose();
  });
}

/// How many lines the group draws between its parts.
int _lines(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(RefractionInputGroup),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              switch ((widget.decoration as BoxDecoration).border) {
                BorderDirectional(:final start) => start.width > 0,
                Border(:final top, :final bottom) =>
                  widget.position == DecorationPosition.foreground &&
                      top.width > 0 &&
                      bottom.width == 0,
                _ => false,
              },
        ),
      ),
    )
    .length;

final _buttonBox = find.descendant(
  of: find.byType(RefractionInputGroupButton),
  matching: find.byType(AnimatedContainer),
);

Color? _fieldFill(WidgetTester tester) =>
    (tester
                .widget<AnimatedContainer>(
                  find.descendant(
                    of: find.byType(RefractionInput),
                    matching: find.byType(AnimatedContainer),
                  ),
                )
                .decoration!
            as BoxDecoration)
        .color;

/// Whether the group paints a fill or a shadow in [color].
PaintPattern _filledWith(Color color) => paints
  ..something(
    (method, arguments) =>
        method == #drawRRect &&
        (arguments.last as Paint).color.toARGB32() == color.toARGB32(),
  );

bool _near(Rect a, Rect b) =>
    (a.topLeft - b.topLeft).distance < 0.01 &&
    (a.bottomRight - b.bottomRight).distance < 0.01;

bool _isRing(Symbol method, List<dynamic> arguments) =>
    method == #drawDRRect &&
    // A paint keeps its color less exactly than the theme does.
    (arguments.last as Paint).color.toARGB32() == _light.colors.ring.toARGB32();
