import 'package:flutter/painting.dart' show Offset;
import 'package:flutter/services.dart' show TextSelection;

import 'composer_clipboard.dart';

/// There is no paste event outside a browser.
void Function() listenToBrowserPaste(
  void Function(ComposerClipboardReader read, bool hasFiles) onPaste,
) => () {};

/// Nor one for a copy.
void Function() listenToBrowserCopy(
  String? Function({required bool cut}) onCopy,
) => () {};

/// Nor are files dragged onto the app.
void Function() listenToBrowserDrop({
  required bool Function(Offset position) over,
  required void Function(bool held) onHeld,
  required void Function(ComposerClipboardReader read) onDrop,
}) => () {};

TextSelection? composerBrowserClipboardSelection(String expectedText) => null;
