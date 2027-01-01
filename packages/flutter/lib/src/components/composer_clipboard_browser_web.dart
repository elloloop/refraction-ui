import 'dart:js_interop';

import 'package:flutter/services.dart' show TextSelection;
import 'package:flutter/painting.dart' show Offset;

import 'composer_clipboard.dart';

@JS('window')
external _Window get _window;

@JS('document.activeElement')
external _ClipboardInput? get _activeInput;

extension type _Window(JSObject _) implements JSObject {
  /// The listener of the composers. A hot restart keeps the page, so it is here
  /// for the next run to take off: it would paste into composers that are gone.
  external JSFunction? refractionComposerPaste;
  external JSFunction? refractionComposerCopy;
  external JSFunction? refractionComposerCut;
  external JSFunction? refractionComposerDragOver;
  external JSFunction? refractionComposerDragLeave;
  external JSFunction? refractionComposerDrop;

  external void addEventListener(String type, JSFunction listener);
  external void removeEventListener(String type, JSFunction listener);
}

extension type _PasteEvent(JSObject _) implements JSObject {
  external _PastedData? get clipboardData;
  external void preventDefault();
}

extension type _PastedData(JSObject _) implements JSObject {
  external _FileList get files;
  external JSArray<JSString> get types;
  external String getData(String format);
  external void setData(String format, String data);
}

extension type _DragEvent(JSObject _) implements JSObject {
  external _PastedData? get dataTransfer;
  external double get clientX;
  external double get clientY;
  external void preventDefault();
}

extension type _FileList(JSObject _) implements JSObject {
  external int get length;
  external _File? item(int index);
}

extension type _File(JSObject _) implements JSObject {
  external String get name;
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

final _composers =
    <void Function(ComposerClipboardReader read, bool hasFiles)>{};

/// Calls [onPaste] when a person pastes into the page, until the function it
/// returns is called.
///
/// `hasFiles` says whether files were pasted. Calling `read` takes the paste over from the browser, which then inserts
/// nothing itself. That works only before [onPaste] returns: the browser
/// empties the event after that. No permission is asked for, as this is what
/// the person has just pasted.
void Function() listenToBrowserPaste(
  void Function(ComposerClipboardReader read, bool hasFiles) onPaste,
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
    onPaste(read, data.files.length > 0);
  }
}

Future<ComposerClipboardPaste> _read(String text, List<_File> files) async {
  final images = <ComposerClipboardImage>[];
  final all = <ComposerClipboardImage>[];
  for (final file in files) {
    if (file.size > composerClipboardMaxImageBytes) {
      throw StateError(
        'Clipboard image exceeds $composerClipboardMaxImageBytes bytes.',
      );
    }
    final bytes = (await file.arrayBuffer().toDart).toDart.asUint8List();
    all.add(
      ComposerClipboardImage(
        name: file.name,
        contentType: file.type,
        bytes: bytes,
      ),
    );
    if (!_imageTypes.contains(file.type)) continue;
    images.add(
      ComposerClipboardImage.pasted(
        number: images.length + 1,
        contentType: file.type,
        bytes: bytes,
      ),
    );
  }
  return ComposerClipboardPaste(
    text: text.isEmpty ? null : text,
    images: images,
    files: all,
  );
}

final _copied = <String? Function({required bool cut})>{};

/// Asks [onCopy] what to put on the clipboard when a person copies or cuts,
/// until the function it returns is called. Null leaves it to the browser; with
/// any other answer the browser does nothing, so a cut is [onCopy]'s to do.
void Function() listenToBrowserCopy(
  String? Function({required bool cut}) onCopy,
) {
  if (_copied.isEmpty) _listenCopy(listening: true);
  _copied.add(onCopy);
  return () {
    _copied.remove(onCopy);
    if (_copied.isEmpty) _listenCopy(listening: false);
  };
}

void _listenCopy({required bool listening}) {
  // Those of a run before a hot restart are taken off first.
  if (_window.refractionComposerCopy case final before?) {
    _window.removeEventListener('copy', before);
  }
  if (_window.refractionComposerCut case final before?) {
    _window.removeEventListener('cut', before);
  }
  final copy = listening
      ? ((_PasteEvent event) => _handleCopy(event, cut: false)).toJS
      : null;
  final cut = listening
      ? ((_PasteEvent event) => _handleCopy(event, cut: true)).toJS
      : null;
  if (copy != null) _window.addEventListener('copy', copy);
  if (cut != null) _window.addEventListener('cut', cut);
  _window.refractionComposerCopy = copy;
  _window.refractionComposerCut = cut;
}

void _handleCopy(_PasteEvent event, {required bool cut}) {
  for (final onCopy in [..._copied]) {
    final text = onCopy(cut: cut);
    if (text == null) continue;
    event.clipboardData?.setData('text/plain', text);
    event.preventDefault();
    return;
  }
}

typedef _Target = ({
  bool Function(Offset position) over,
  void Function(bool held) onHeld,
  void Function(ComposerClipboardReader read) onDrop,
});

final _targets = <_Target>{};

/// Takes files and text that are dragged onto a composer, until the function it
/// returns is called. [over] says whether a place in the view is on it.
void Function() listenToBrowserDrop({
  required bool Function(Offset position) over,
  required void Function(bool held) onHeld,
  required void Function(ComposerClipboardReader read) onDrop,
}) {
  if (_targets.isEmpty) _listenDrop(listening: true);
  final target = (over: over, onHeld: onHeld, onDrop: onDrop);
  _targets.add(target);
  return () {
    _targets.remove(target);
    if (_targets.isEmpty) _listenDrop(listening: false);
  };
}

void _listenDrop({required bool listening}) {
  // Those of a run before a hot restart are taken off first.
  if (_window.refractionComposerDragOver case final before?) {
    _window.removeEventListener('dragover', before);
  }
  if (_window.refractionComposerDragLeave case final before?) {
    _window.removeEventListener('dragleave', before);
  }
  if (_window.refractionComposerDrop case final before?) {
    _window.removeEventListener('drop', before);
  }
  final over = listening ? _handleDragOver.toJS : null;
  final leave = listening ? _handleDragLeave.toJS : null;
  final drop = listening ? _handleDrop.toJS : null;
  if (over != null) _window.addEventListener('dragover', over);
  if (leave != null) _window.addEventListener('dragleave', leave);
  if (drop != null) _window.addEventListener('drop', drop);
  _window.refractionComposerDragOver = over;
  _window.refractionComposerDragLeave = leave;
  _window.refractionComposerDrop = drop;
}

bool _carries(_PastedData data) => data.types.toDart.any(
  (type) => type.toDart == 'Files' || type.toDart == 'text/plain',
);

void _handleDragOver(_DragEvent event) {
  final data = event.dataTransfer;
  if (data == null || !_carries(data)) return;
  final position = Offset(event.clientX, event.clientY);
  for (final target in [..._targets]) {
    final held = target.over(position);
    if (held) event.preventDefault();
    target.onHeld(held);
  }
}

void _handleDragLeave(_DragEvent event) {
  final position = Offset(event.clientX, event.clientY);
  for (final target in [..._targets]) {
    if (!target.over(position)) target.onHeld(false);
  }
}

void _handleDrop(_DragEvent event) {
  final data = event.dataTransfer;
  if (data == null) return;
  final position = Offset(event.clientX, event.clientY);
  for (final target in [..._targets]) {
    target.onHeld(false);
    if (!target.over(position)) continue;
    event.preventDefault();
    target.onDrop(() {
      final files = data.files;
      return _read(data.getData('text/plain'), [
        for (var i = 0; i < files.length; i++) ?files.item(i),
      ]);
    });
    return;
  }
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
