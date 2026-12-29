import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.light(),
      child: Scaffold(
        body: Align(
          alignment: Alignment.bottomLeft,
          child: SizedBox(width: 500, child: child),
        ),
      ),
    ),
  ),
);

RefractionComposerController _mentions(
  FutureOr<List<ComposerCandidate>> Function() resolve,
) {
  final controller = RefractionComposerController(
    triggers: [
      ComposerTrigger(id: 'mention', symbol: '@', resolve: (_) => resolve()),
    ],
  );
  addTearDown(controller.dispose);
  return controller;
}

Future<void> _open(
  WidgetTester tester,
  RefractionComposerController controller,
) async {
  await tester.tap(find.byType(EditableText));
  controller.core.setValue(
    '@',
    selection: const ComposerSelection.collapsed(1),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Finder _role(SemanticsRole role) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.role == role,
);

void main() {
  testWidgets('it is a form, and its list a menu of items', (tester) async {
    final controller = _mentions(
      () => const [ComposerCandidate(id: 'a', display: 'Ada')],
    );
    await _pump(tester, RefractionComposer(controller: controller));
    expect(_role(SemanticsRole.form), findsOneWidget);
    await _open(tester, controller);
    expect(_role(SemanticsRole.menu), findsOneWidget);
    expect(_role(SemanticsRole.menuItem), findsOneWidget);
  });

  testWidgets('the menu keeps its width, at the start of the composer', (
    tester,
  ) async {
    final controller = _mentions(
      () => const [ComposerCandidate(id: 'a', display: 'Ada')],
    );
    await _pump(tester, RefractionComposer(controller: controller));
    await _open(tester, controller);
    final menu = tester.getRect(_role(SemanticsRole.menu));
    expect(menu.width, 288);
    expect(menu.left, tester.getRect(find.byType(RefractionComposer)).left);
  });

  testWidgets('a list on its way says so in words', (tester) async {
    final waiting = Completer<List<ComposerCandidate>>();
    final controller = _mentions(() => waiting.future);
    await _pump(tester, RefractionComposer(controller: controller));
    await _open(tester, controller);
    expect(find.text('Loading suggestions…'), findsOneWidget);
    waiting.complete(const []);
    await tester.pumpAndSettle();
  });

  testWidgets('words head the list where a host has them', (tester) async {
    final controller = _mentions(
      () => const [ComposerCandidate(id: 'a', display: 'Ada')],
    );
    await _pump(
      tester,
      RefractionComposer(
        controller: controller,
        suggestionsHeading: (_) => 'Mentions',
      ),
    );
    await _open(tester, controller);
    expect(
      tester.getCenter(find.text('Mentions')).dy,
      lessThan(tester.getCenter(find.text('Ada')).dy),
    );
  });

  testWidgets('a pasted file that is not an image is staged', (tester) async {
    final controller = RefractionComposerController();
    addTearDown(controller.dispose);
    final added = <String>[];
    final file = ComposerClipboardImage(
      name: 'plan.pdf',
      contentType: 'application/pdf',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    await _pump(
      tester,
      RefractionComposer(
        controller: controller,
        clipboardReader: () async => ComposerClipboardPaste(files: [file]),
        onAttachmentAdd: (attachment, _) => added.add(attachment.name),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(added, ['plan.pdf']);
    expect(controller.state.attachments.single.name, 'plan.pdf');
  });
}
