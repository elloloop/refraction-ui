import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

final _light = RefractionThemeData.light();

const _photo = ComposerAttachment(
  kind: ComposerAttachmentKind.image,
  name: 'photo.png',
  status: ComposerAttachmentStatus.ready,
);
const _upload = ComposerAttachment(
  kind: ComposerAttachmentKind.file,
  name: 'plan.pdf',
  status: ComposerAttachmentStatus.uploading,
  progress: 0.6,
);
const _failed = ComposerAttachment(
  kind: ComposerAttachmentKind.video,
  name: 'clip.mov',
  status: ComposerAttachmentStatus.error,
  errorMessage: 'The file is too large',
);

RefractionComposerController _controller([String text = '', int? maxLength]) {
  final controller = RefractionComposerController(
    initialValue: text,
    maxLength: maxLength,
  );
  addTearDown(controller.dispose);
  return controller;
}

/// A composer whose list of mentions gives [resolve].
RefractionComposerController _mentions(
  List<ComposerCandidate> Function() resolve,
) {
  final controller = RefractionComposerController(
    triggers: [
      ComposerTrigger(id: 'mention', symbol: '@', resolve: (_) => resolve()),
    ],
  );
  addTearDown(controller.dispose);
  return controller;
}

Future<void> _openMenu(
  WidgetTester tester,
  RefractionComposerController controller,
) async {
  await tester.tap(find.byType(EditableText));
  controller.core.setValue(
    '@',
    selection: const ComposerSelection.collapsed(1),
  );
  await tester.pumpAndSettle();
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, [
  RefractionThemeData? data,
]) => tester.pumpWidget(
  MaterialApp(
    home: RefractionTheme(
      data: data ?? _light,
      child: Scaffold(
        body: Center(child: SizedBox(width: 360, child: child)),
      ),
    ),
  ),
);

/// The pill: the frame around the text field.
AnimatedContainer _pill(WidgetTester tester) => tester.widget(
  find
      .ancestor(
        of: find.byType(EditableText),
        matching: find.byType(AnimatedContainer),
      )
      .first,
);

BoxDecoration _box(WidgetTester tester) =>
    _pill(tester).decoration! as BoxDecoration;

void main() {
  expectReadableInEveryTheme('a composer in each of its states', () {
    final alarm = _controller('This failed to send')
      ..setError("Couldn't send. Check your connection.");
    final files = _controller()
      ..addAttachment(_photo)
      ..addAttachment(_upload)
      ..addAttachment(_failed);
    final mention = RefractionComposerController(
      initialValue: '@Ada see this',
      initialTokens: const [
        ComposerToken(type: 'mention', id: 'ada', display: '@Ada', start: 0),
      ],
    );
    addTearDown(mention.dispose);
    return Column(
      spacing: 8,
      children: [
        for (final surface in ComposerSurface.values) ...[
          RefractionComposer(surface: surface, onSubmit: (_) {}),
          RefractionComposer(
            surface: surface,
            controller: _controller('Only to be read'),
            readOnly: true,
          ),
        ],
        RefractionComposer(controller: mention),
        RefractionComposer(controller: alarm),
        RefractionComposer(controller: files, onAttachRequested: () {}),
        RefractionComposer(controller: _controller('a' * 20, 20)),
      ],
    );
  });

  testWidgets('the hint of one that is only read has a color of its own', (
    tester,
  ) async {
    const quiet = Color(0xFF112233);
    const usual = Color(0xFF445566);
    const style = RefractionComposerStyle(
      placeholderColor: usual,
      readOnlyPlaceholderColor: quiet,
    );
    Color? hint() => tester
        .widget<TextField>(find.byType(TextField))
        .decoration!
        .hintStyle!
        .color;
    await _pump(tester, const RefractionComposer(style: style));
    expect(hint(), usual);
    await _pump(tester, const RefractionComposer(readOnly: true, style: style));
    expect(hint(), quiet);
  });

  testWidgets('its own style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    await _pump(tester, const RefractionComposer());
    expect(_box(tester).color, _light.colors.background);
    expect(
      _box(tester).borderRadius,
      BorderRadius.circular(math.min(16, _light.borderRadius * 2)),
    );

    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = _light.copyWith(
      componentStyles: [
        RefractionComposerStyle(
          background: themed,
          foreground: themed,
          borderRadius: BorderRadius.circular(3),
          textStyle: const TextStyle(fontSize: 21),
        ),
      ],
    );
    await _pump(tester, const RefractionComposer(), data);
    await tester.pumpAndSettle();
    expect(_box(tester).color, themed);

    await _pump(
      tester,
      const RefractionComposer(style: RefractionComposerStyle(background: own)),
      data,
    );
    await tester.pumpAndSettle();
    expect(_box(tester).color, own);
    expect(_box(tester).borderRadius, BorderRadius.circular(3));
    final text = tester.widget<EditableText>(find.byType(EditableText)).style;
    expect(text.color, themed);
    expect(text.fontSize, 21);
  });

  testWidgets('the text grows with the body text of the theme', (tester) async {
    double size() =>
        tester.widget<EditableText>(find.byType(EditableText)).style.fontSize!;
    await _pump(tester, const RefractionComposer());
    final usual = size();
    await _pump(
      tester,
      const RefractionComposer(),
      _light.copyWith(
        typography: RefractionTypography(
          body: _light.resolvedTypography.body.copyWith(
            fontSize: _light.resolvedTypography.body.fontSize! * 1.25,
          ),
        ),
      ),
    );
    expect(size(), usual * 1.25);
  });

  testWidgets('the field stands above the buttons, which share one row', (
    tester,
  ) async {
    await _pump(tester, RefractionComposer(onAttachRequested: () {}));
    final field = tester.getRect(find.byType(EditableText));
    final attach = tester.getCenter(findLineIcon(RefractionIcons.paperclip));
    final send = tester.getCenter(findLineIcon(RefractionIcons.arrowUp));
    expect(attach.dy, moreOrLessEquals(send.dy, epsilon: 0.5));
    expect(attach.dy, greaterThan(field.bottom));
  });

  testWidgets('focus draws a ring, in the colour of a brand if it has one', (
    tester,
  ) async {
    const ring = Color(0xFF00AA00);
    BoxBorder? drawn() =>
        (_pill(tester).foregroundDecoration! as BoxDecoration).border;

    await _pump(tester, const RefractionComposer());
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect((drawn()! as Border).top.color, _light.colors.ring);

    await _pump(
      tester,
      const RefractionComposer(
        style: RefractionComposerStyle(focusRingColor: ring),
      ),
    );
    await tester.pumpAndSettle();
    expect((drawn()! as Border).top.color, ring);
  });

  testWidgets('a disabled composer is dimmed', (tester) async {
    double opacity() => tester
        .widget<Opacity>(
          find
              .ancestor(
                of: find.byType(EditableText),
                matching: find.byType(Opacity),
              )
              .last,
        )
        .opacity;
    await _pump(tester, const RefractionComposer());
    expect(opacity(), 1);
    await _pump(tester, const RefractionComposer(disabled: true));
    expect(opacity(), _light.disabledOpacity);
  });

  testWidgets('an error is outlined and read whole', (tester) async {
    final controller = _controller('Hello')..setError('No connection');
    await _pump(tester, RefractionComposer(controller: controller));
    await tester.pumpAndSettle();
    final ink = tester.widget<Text>(find.text('No connection')).style!.color;
    expect((_box(tester).border! as Border).top.color, ink);
  });

  testWidgets('a failed attachment says why, and a finger can remove it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final controller = _controller()
      ..addAttachment(_failed)
      ..addAttachment(_photo);
    await _pump(tester, RefractionComposer(controller: controller));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('The file is too large')), findsOne);

    final remove = find.bySemanticsLabel(
      const RefractionComposerStrings().removeAttachmentLabel('clip.mov'),
    );
    expect(tester.getSize(remove).shortestSide, greaterThanOrEqualTo(24));
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(controller.state.attachments.map((file) => file.name), [
      'photo.png',
    ]);
    handle.dispose();
  });

  testWidgets('the arrow keys bring a row of the list into view', (
    tester,
  ) async {
    final controller = _mentions(
      () => [
        for (var i = 0; i < 20; i++)
          ComposerCandidate(id: '$i', display: 'Person $i'),
      ],
    );
    await _pump(tester, RefractionComposer(controller: controller));
    await _openMenu(tester, controller);
    expect(find.text('Person 0').hitTestable(), findsOne);
    expect(find.text('Person 9').hitTestable(), findsNothing);

    for (var i = 0; i < 9; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    }
    await tester.pump();
    expect(find.text('Person 9').hitTestable(), findsOne);
    for (var i = 0; i < 9; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    }
    await tester.pump();
    expect(find.text('Person 0').hitTestable(), findsOne);
  });

  testWidgets('a list that fits does not scroll, and has the style of a menu', (
    tester,
  ) async {
    const paper = Color(0xFF102030);
    final controller = _mentions(
      () => const [
        ComposerCandidate(id: 'a', display: 'Ada', subtitle: '@ada'),
        ComposerCandidate(id: 'b', display: 'Ben', subtitle: '@ben'),
      ],
    );
    await _pump(
      tester,
      RefractionComposer(
        controller: controller,
        style: const RefractionComposerStyle(
          menu: RefractionMenuStyle(background: paper),
        ),
      ),
    );
    await _openMenu(tester, controller);
    final list = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(list.position.maxScrollExtent, 0);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color == paper,
      ),
      findsOne,
    );
    // The hints stand in a column at the end.
    expect(
      tester.getTopRight(find.text('@ada')).dx,
      tester.getTopRight(find.text('@ben')).dx,
    );
  });

  testWidgets('a list that did not load can be asked for again', (
    tester,
  ) async {
    var broken = true;
    final controller = _mentions(() {
      if (broken) throw StateError('offline');
      return const [ComposerCandidate(id: 'a', display: 'Ada')];
    });
    await _pump(tester, RefractionComposer(controller: controller));
    await _openMenu(tester, controller);
    broken = false;
    await tester.tap(find.byType(RefractionButton));
    await tester.pumpAndSettle();
    expect(find.text('Ada'), findsOne);
  });

  testWidgets('the list opens where there is room for it', (tester) async {
    final controller = _mentions(
      () => const [ComposerCandidate(id: 'a', display: 'Ada')],
    );
    tester.view.physicalSize = const Size(400, 260);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (place, above) in [
      (Alignment.topCenter, false),
      (Alignment.bottomCenter, true),
    ]) {
      await _pump(
        tester,
        SizedBox(
          height: 260,
          child: Align(
            alignment: place,
            child: RefractionComposer(controller: controller),
          ),
        ),
      );
      await _openMenu(tester, controller);
      expect(
        tester.getCenter(find.text('Ada')).dy <
            tester.getCenter(find.byType(EditableText)).dy,
        above,
        reason: '$place',
      );
      await tester.pumpWidget(const SizedBox());
      controller.core.setValue('');
    }
  });

  testWidgets('a pointer over a button shows a disc as large as the slot', (
    tester,
  ) async {
    await _pump(tester, RefractionComposer(onAttachRequested: () {}));
    Finder disc() => find.descendant(
      of: find.ancestor(
        of: findLineIcon(RefractionIcons.paperclip),
        matching: find.byType(IconButton),
      ),
      matching: find.byType(AnimatedContainer),
    );
    Color fill() =>
        (tester.widget<AnimatedContainer>(disc()).decoration! as BoxDecoration)
            .color!;
    expect(fill().a, 0);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(
      tester.getCenter(findLineIcon(RefractionIcons.paperclip)),
    );
    await tester.pumpAndSettle();
    expect(fill().a, greaterThan(0));
    expect(tester.getSize(disc()), const Size.square(28));
  });

  /// The disc of the button that shows [icon].
  BoxDecoration disc(WidgetTester tester, RefractionIconShape icon) =>
      tester
              .widget<AnimatedContainer>(
                find.descendant(
                  of: find.ancestor(
                    of: findLineIcon(icon),
                    matching: find.byType(IconButton),
                  ),
                  matching: find.byType(AnimatedContainer),
                ),
              )
              .decoration!
          as BoxDecoration;

  Color ink(WidgetTester tester, RefractionIconShape icon) =>
      IconTheme.of(tester.element(findLineIcon(icon))).color!;

  testWidgets('the send button is a filled disc, quiet with nothing to send', (
    tester,
  ) async {
    const arrow = RefractionIcons.arrowUp;
    final controller = _controller();
    await _pump(
      tester,
      RefractionComposer(
        controller: controller,
        surface: ComposerSurface.outlined,
      ),
    );
    expect(disc(tester, arrow).color, _light.colors.muted);

    controller.core.setValue('Hello');
    await tester.pumpAndSettle();
    expect(disc(tester, arrow).color, _light.colors.primary);
    expect(ink(tester, arrow), _light.colors.primaryForeground);

    controller.setBusy(true);
    await tester.pumpAndSettle();
    expect(disc(tester, RefractionIcons.stop).color, _light.colors.primary);
  });

  testWidgets('a brand colors the send button and makes it larger', (
    tester,
  ) async {
    const green = Color(0xFF0B6E4F);
    const red = Color(0xFFB00020);
    final controller = _controller('Hello');
    Widget composer(RefractionComposerStyle style) =>
        RefractionComposer(controller: controller, style: style);
    await _pump(tester, composer(const RefractionComposerStyle()));
    final usual = tester.getSize(find.byWidget(_pill(tester))).height;

    await _pump(
      tester,
      composer(
        RefractionComposerStyle(
          sendBackground: green,
          stopBackground: red,
          sendSize: 48,
          sendBorderRadius: BorderRadius.circular(6),
        ),
      ),
    );
    await tester.pumpAndSettle();
    const arrow = RefractionIcons.arrowUp;
    expect(disc(tester, arrow).color, green);
    expect(disc(tester, arrow).borderRadius, BorderRadius.circular(6));
    expect(ink(tester, arrow), Colors.white);
    expect(
      tester.getSize(find.byWidget(_pill(tester))).height,
      greaterThan(usual),
    );

    controller.setBusy(true);
    await tester.pumpAndSettle();
    expect(disc(tester, RefractionIcons.stop).color, red);
  });

  testWidgets('the older names of the colors still work', (tester) async {
    const color = Color(0xFF0B6E4F);
    const style = RefractionComposerStyle(
      // ignore: deprecated_member_use_from_same_package
      iconColor: color,
      // ignore: deprecated_member_use_from_same_package
      sendColor: color,
      // ignore: deprecated_member_use_from_same_package
      stopColor: color,
    );
    expect(style.actionForeground, color);
    expect(style.sendBackground, color);
    expect(style.stopBackground, color);
  });

  testWidgets('a part a style names less closely follows the nearer one', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final merged =
        const RefractionComposerStyle(
          background: own,
          sendBackground: own,
        ).merge(
          const RefractionComposerStyle(
            filledBackground: themed,
            sendHoverBackground: themed,
            hoverBorderColor: themed,
          ),
        );
    expect(merged.filledBackground, own);
    expect(merged.sendHoverBackground, own);
    expect(merged.hoverBorderColor, themed);
  });

  testWidgets('what is typed is spaced like the text around it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: Scaffold(body: RefractionComposer(onSubmit: (_) {})),
        ),
      ),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.style!.letterSpacing, 0);
    expect(field.decoration!.hintStyle!.letterSpacing, 0);
  });
}
