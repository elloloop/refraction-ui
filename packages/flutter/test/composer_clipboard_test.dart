import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'composer_interaction_test.dart'
    show app, mount, text, edit, expectSession;

class _RichClipboard extends RefractionRichClipboard {
  _RichClipboard(this.paste);
  final ComposerClipboardPaste? paste;
  int? limit;

  @override
  Future<ComposerClipboardPaste?> read({
    int maxImageBytes = composerClipboardMaxImageBytes,
  }) async {
    limit = maxImageBytes;
    return paste;
  }
}

void main() {
  /// The text on the clipboard of the device. Null is a clipboard with only an
  /// image on it, or with nothing: Flutter cannot tell the two apart.
  void deviceText(WidgetTester tester, String? value) {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => switch (call.method) {
        'Clipboard.getData' when value != null => {'text': value},
        'Clipboard.hasStrings' => {'value': value != null},
        _ => null,
      },
    );
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
  }

  _RichClipboard register(ComposerClipboardPaste? paste) {
    addTearDown(() => RefractionRichClipboard.instance = null);
    final clipboard = _RichClipboard(paste);
    RefractionRichClipboard.instance = clipboard;
    return clipboard;
  }

  Future<List<String?>> printed(Future<void> Function() body) async {
    final lines = <String?>[];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) => lines.add(message);
    try {
      await body();
    } finally {
      debugPrint = print;
    }
    return lines;
  }

  Future<void> showToolbar(WidgetTester tester) async {
    tester.state<EditableTextState>(find.byType(EditableText)).showToolbar();
    await tester.pumpAndSettle();
  }

  final image = ComposerClipboardImage(
    name: 'clipboard-1.png',
    contentType: 'image/png',
    bytes: Uint8List.fromList([1, 2, 3]),
  );
  Future<void> paste(WidgetTester tester) async {
    // Where the keys go: inside the field, whose own way to paste is used by a
    // composer that brings none.
    Actions.invoke(
      tester.state<EditableTextState>(find.byType(EditableText)).widget
          .focusNode
          .context!,
      const PasteTextIntent(SelectionChangedCause.keyboard),
    );
    await tester.pump();
  }

  testWidgets(
    'image paste stages once, preserves selected draft and input client',
    (tester) async {
      final staged = <ComposerClipboardImage>[];
      var sends = 0;
      final controller = RefractionComposerController();
      await mount(
        tester,
        RefractionComposer(
          controller: controller,
          onSubmit: (_) => sends++,
          onImagesPasted: staged.addAll,
          clipboardReader: () async => ComposerClipboardPaste(images: [image]),
        ),
      );
      await edit(
        tester,
        'before 🙂 after',
        selection: const TextSelection(baseOffset: 7, extentOffset: 9),
      );
      final value = text(tester).value;
      await paste(tester);
      expect(staged, [image]);
      expect(text(tester).value, value);
      expect(sends, 0);
      expectSession(tester);
    },
  );

  testWidgets(
    'mixed paste replaces selection through editor and supports undo',
    (tester) async {
      final staged = <ComposerClipboardImage>[];
      await mount(
        tester,
        RefractionComposer(
          onImagesPasted: staged.addAll,
          clipboardReader: () async =>
              ComposerClipboardPaste(text: '👨‍👩‍👧‍👦', images: [image]),
        ),
      );
      await edit(
        tester,
        'before word after',
        selection: const TextSelection(baseOffset: 11, extentOffset: 7),
      );
      await paste(tester);
      expect(text(tester).text, 'before 👨‍👩‍👧‍👦 after');
      expect(staged, [image]);
      expectSession(tester);
    },
  );

  for (final platform in [TargetPlatform.linux, TargetPlatform.macOS]) {
    testWidgets('mixed paste retains native undo on $platform', (tester) async {
      await mount(
        tester,
        RefractionComposer(
          onImagesPasted: (_) {},
          clipboardReader: () async =>
              ComposerClipboardPaste(text: '🙂', images: [image]),
        ),
      );
      await edit(
        tester,
        'before word after',
        selection: const TextSelection(baseOffset: 7, extentOffset: 11),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await paste(tester);
      expect(text(tester).text, 'before 🙂 after');
      final modifier = platform == TargetPlatform.macOS
          ? LogicalKeyboardKey.metaLeft
          : LogicalKeyboardKey.controlLeft;
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(modifier);
      await tester.pump();
      expect(text(tester).text, 'before word after');
      expectSession(tester);
    }, variant: TargetPlatformVariant({platform}));
  }

  testWidgets('late clipboard read cannot overwrite further typing', (
    tester,
  ) async {
    final pending = Completer<ComposerClipboardPaste>();
    final staged = <ComposerClipboardImage>[];
    await mount(
      tester,
      RefractionComposer(
        onImagesPasted: staged.addAll,
        clipboardReader: () => pending.future,
      ),
    );
    await edit(tester, 'draft');
    await paste(tester);
    await edit(tester, 'draft continued');
    pending.complete(ComposerClipboardPaste(text: 'old', images: [image]));
    await tester.pump();
    expect(text(tester).text, 'draft continued');
    expect(staged, isEmpty);
  });

  testWidgets('late clipboard read cannot overwrite a moved selection', (
    tester,
  ) async {
    final pending = Completer<ComposerClipboardPaste>();
    final staged = <ComposerClipboardImage>[];
    await mount(
      tester,
      RefractionComposer(
        onImagesPasted: staged.addAll,
        clipboardReader: () => pending.future,
      ),
    );
    await edit(tester, 'draft');
    await paste(tester);
    await edit(
      tester,
      'draft',
      selection: const TextSelection.collapsed(offset: 0),
    );
    pending.complete(ComposerClipboardPaste(text: 'old', images: [image]));
    await tester.pump();
    expect(text(tester).text, 'draft');
    expect(text(tester).selection, const TextSelection.collapsed(offset: 0));
    expect(staged, isEmpty);
  });

  testWidgets('read failure reports error while retaining draft', (
    tester,
  ) async {
    final errors = <Object>[];
    await mount(
      tester,
      RefractionComposer(
        onImagesPasted: (_) {},
        onPasteError: errors.add,
        clipboardReader: () async => throw StateError('permission denied'),
      ),
    );
    await edit(tester, 'draft');
    await paste(tester);
    expect(errors, hasLength(1));
    expect(text(tester).text, 'draft');
    expectSession(tester);
  });

  testWidgets('unmount drops a pending read without callback', (tester) async {
    final pending = Completer<ComposerClipboardPaste>();
    final staged = <ComposerClipboardImage>[];
    await mount(
      tester,
      RefractionComposer(
        onImagesPasted: staged.addAll,
        clipboardReader: () => pending.future,
      ),
    );
    await paste(tester);
    await tester.pumpWidget(app(const SizedBox()));
    pending.complete(ComposerClipboardPaste(images: [image]));
    await tester.pump();
    expect(staged, isEmpty);
    expect(tester.takeException(), isNull);
  });
  testWidgets('controller replacement drops read from previous conversation', (
    tester,
  ) async {
    final old = RefractionComposerController();
    final next = RefractionComposerController();
    final pending = Completer<ComposerClipboardPaste>();
    final staged = <ComposerClipboardImage>[];
    await mount(
      tester,
      RefractionComposer(
        controller: old,
        onImagesPasted: staged.addAll,
        clipboardReader: () => pending.future,
      ),
    );
    await paste(tester);
    await tester.pumpWidget(
      app(RefractionComposer(controller: next, onImagesPasted: staged.addAll)),
    );
    pending.complete(
      ComposerClipboardPaste(text: 'old draft', images: [image]),
    );
    await tester.pump();
    expect(next.state.value, isEmpty);
    expect(staged, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('native context Paste is offered for image-only clipboard', (
    tester,
  ) async {
    final staged = <ComposerClipboardImage>[];
    await mount(
      tester,
      RefractionComposer(
        onImagesPasted: staged.addAll,
        clipboardReader: () async => ComposerClipboardPaste(images: [image]),
      ),
    );
    await edit(tester, 'draft');
    final editor = tester.state<EditableTextState>(find.byType(EditableText));
    editor.showToolbar();
    await tester.pumpAndSettle();
    expect(find.text('Paste'), findsOneWidget);
    await tester.tap(find.text('Paste'));
    await tester.pumpAndSettle();
    expect(staged, [image]);
    expect(text(tester).text, 'draft');
    expectSession(tester);
  });

  group('without a RefractionRichClipboard', () {
    testWidgets('text is pasted with the keyboard and from the menu', (
      tester,
    ) async {
      deviceText(tester, ' 🙂');
      await mount(tester, RefractionComposer(onImagesPasted: (_) {}));
      await edit(tester, 'draft');
      final lines = await printed(() async {
        await paste(tester);
        await tester.pumpAndSettle();
        expect(text(tester).text, 'draft 🙂');
        await showToolbar(tester);
        await tester.tap(find.text('Paste'));
        await tester.pumpAndSettle();
      });
      expect(text(tester).text, 'draft 🙂 🙂');
      expect(lines, isEmpty);
      expectSession(tester);
    });

    testWidgets('pasting an image keeps the draft and says why, once', (
      tester,
    ) async {
      deviceText(tester, null);
      final staged = <ComposerClipboardImage>[];
      final errors = <Object>[];
      await mount(
        tester,
        RefractionComposer(
          onImagesPasted: staged.addAll,
          onPasteError: errors.add,
        ),
      );
      await edit(
        tester,
        'draft',
        selection: const TextSelection(baseOffset: 0, extentOffset: 5),
      );
      final value = text(tester).value;
      final lines = await printed(() async {
        await paste(tester);
        await tester.pumpAndSettle();
        await paste(tester);
        await tester.pumpAndSettle();
      });
      expect(lines.single, contains('RefractionSuperClipboard.register()'));
      expect(text(tester).value, value);
      expect(staged, isEmpty);
      expect(errors, isEmpty);
      expectSession(tester);
    });

    testWidgets('the menu has no Paste for an image, and says why', (
      tester,
    ) async {
      deviceText(tester, null);
      await mount(tester, RefractionComposer(onImagesPasted: (_) {}));
      await edit(tester, 'draft');
      final lines = await printed(() => showToolbar(tester));
      expect(find.text('Select all'), findsOneWidget);
      expect(find.text('Paste'), findsNothing);
      expect(lines.single, contains('refraction_ui_clipboard'));
    });

    testWidgets('a composer that takes no images says nothing', (tester) async {
      deviceText(tester, null);
      await mount(tester, const RefractionComposer());
      await edit(tester, 'draft');
      final lines = await printed(() async {
        await paste(tester);
        await showToolbar(tester);
      });
      expect(lines, isEmpty);
      expect(text(tester).text, 'draft');
    });
  });

  group('with a RefractionRichClipboard', () {
    testWidgets('an image and its text are pasted with the keyboard', (
      tester,
    ) async {
      final clipboard = register(
        ComposerClipboardPaste(text: ' 🙂', images: [image]),
      );
      final staged = <ComposerClipboardImage>[];
      await mount(tester, RefractionComposer(onImagesPasted: staged.addAll));
      await edit(tester, 'draft');
      final lines = await printed(() => paste(tester));
      expect(staged, [image]);
      expect(text(tester).text, 'draft 🙂');
      expect(clipboard.limit, composerClipboardMaxImageBytes);
      expect(lines, isEmpty);
      expectSession(tester);
    });

    testWidgets('the menu has Paste for an image', (tester) async {
      deviceText(tester, null);
      register(ComposerClipboardPaste(images: [image]));
      final staged = <ComposerClipboardImage>[];
      await mount(tester, RefractionComposer(onImagesPasted: staged.addAll));
      await edit(tester, 'draft');
      await showToolbar(tester);
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();
      expect(staged, [image]);
      expect(text(tester).text, 'draft');
      expectSession(tester);
    });

    testWidgets('text is pasted where it cannot read the clipboard', (
      tester,
    ) async {
      deviceText(tester, ' plain');
      register(null);
      await mount(tester, RefractionComposer(onImagesPasted: (_) {}));
      await edit(tester, 'draft');
      await paste(tester);
      await tester.pumpAndSettle();
      expect(text(tester).text, 'draft plain');
    });

    testWidgets("the composer's own reader comes first", (tester) async {
      final clipboard = register(const ComposerClipboardPaste(text: ' app'));
      await mount(
        tester,
        RefractionComposer(
          onImagesPasted: (_) {},
          clipboardReader: () async =>
              const ComposerClipboardPaste(text: ' own'),
        ),
      );
      await edit(tester, 'draft');
      await paste(tester);
      expect(text(tester).text, 'draft own');
      expect(clipboard.limit, isNull);
    });

    test('readComposerClipboard hands it the size limit', () async {
      final clipboard = register(ComposerClipboardPaste(images: [image]));
      final pasted = await readComposerClipboard(maxImageBytes: 2);
      expect(pasted.images, [image]);
      expect(clipboard.limit, 2);
    });
  });

  test('a pasted image is named by its place and kind', () {
    String name(int number, String contentType) =>
        ComposerClipboardImage.pasted(
          number: number,
          contentType: contentType,
          bytes: image.bytes,
        ).name;
    expect(name(1, 'image/png'), 'clipboard-1.png');
    expect(name(2, 'image/jpeg'), 'clipboard-2.jpg');
  });
}
