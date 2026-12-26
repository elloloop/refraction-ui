import 'dart:js_interop';

import 'package:flutter/services.dart' show TextSelection;

import 'composer_clipboard.dart';

@JS('window')
external _Window get _window;

@JS('document.activeElement')
external _ClipboardInput? get _activeInput;

extension type _Window(JSObject _) implements JSObject {
  /// The listener of the composers. A hot restart keeps the page, so it is here
  /// for the next run to take off: it would paste into composers that are gone.
  external JSFunction? refractionComposerPaste;

  external void addEventListener(String type, JSFunction listener);
  external void removeEventListener(String type, JSFunction listener);
}

extension type _PasteEvent(JSObject _) implements JSObject {
  external _PastedData? get clipboardData;
  external void preventDefault();
}

extension type _PastedData(JSObject _) implements JSObject {
  external _FileList get files;
  external String getData(String format);
}

extension type _FileList(JSObject _) implements JSObject {
  external int get length;
  external _File? item(int index);
}

extension type _File(JSObject _) implements JSObject {
  external String get type;
  external int get size;
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

extension type _ClipboardInput(JSObject _) implements JSObject {
  external String? get value;
  external int? get selectionStart;
  external int? get selectionEnd;
  external String? get selectionDirection;
}

const _imageTypes = {'image/png', 'image/jpeg'};

final _composers = <void Function(ComposerClipboardReader read)>{};

/// Calls [onPaste] when a person pastes into the page, until the function it
/// returns is called.
///
/// Calling `read` takes the paste over from the browser, which then inserts
/// nothing itself. That works only before [onPaste] returns: the browser
/// empties the event after that. No permission is asked for, as this is what
/// the person has just pasted.
void Function() listenToBrowserPaste(
  void Function(ComposerClipboardReader read) onPaste,
) {
  if (_composers.isEmpty) _listen(_handle.toJS);
  _composers.add(onPaste);
  return () {
    _composers.remove(onPaste);
    if (_composers.isEmpty) _listen(null);
  };
}

void _listen(JSFunction? listener) {
  final before = _window.refractionComposerPaste;
  if (before != null) _window.removeEventListener('paste', before);
  if (listener != null) _window.addEventListener('paste', listener);
  _window.refractionComposerPaste = listener;
}

void _handle(_PasteEvent event) {
  final data = event.clipboardData;
  if (data == null) return;
  Future<ComposerClipboardPaste> read() {
    event.preventDefault();
    final files = data.files;
    return _read(data.getData('text/plain'), [
      for (var i = 0; i < files.length; i++) ?files.item(i),
    ]);
  }

  for (final onPaste in [..._composers]) {
    onPaste(read);
  }
}

Future<ComposerClipboardPaste> _read(String text, List<_File> files) async {
  final images = <ComposerClipboardImage>[];
  for (final file in files) {
    if (!_imageTypes.contains(file.type)) continue;
    if (file.size > composerClipboardMaxImageBytes) {
      throw StateError(
        'Clipboard image exceeds $composerClipboardMaxImageBytes bytes.',
      );
    }
    final buffer = await file.arrayBuffer().toDart;
    images.add(
      ComposerClipboardImage.pasted(
        number: images.length + 1,
        contentType: file.type,
        bytes: buffer.toDart.asUint8List(),
      ),
    );
  }
  return ComposerClipboardPaste(
    text: text.isEmpty ? null : text,
    images: images,
  );
}

/// Reads only the focused input's selection during a user paste gesture.
/// Text equality prevents taking a range from a different browser editor.
TextSelection? composerBrowserClipboardSelection(String expectedText) {
  final input = _activeInput;
  if (input == null || input.value != expectedText) return null;
  final start = input.selectionStart;
  final end = input.selectionEnd;
  if (start == null ||
      end == null ||
      start < 0 ||
      end < start ||
      end > expectedText.length) {
    return null;
  }
  final backward = input.selectionDirection == 'backward';
  return TextSelection(
    baseOffset: backward ? end : start,
    extentOffset: backward ? start : end,
  );
}
