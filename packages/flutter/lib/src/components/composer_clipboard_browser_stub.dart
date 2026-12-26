import 'package:flutter/services.dart' show TextSelection;

import 'composer_clipboard.dart';

/// There is no paste event outside a browser.
void Function() listenToBrowserPaste(
  void Function(ComposerClipboardReader read) onPaste,
) => () {};

TextSelection? composerBrowserClipboardSelection(String expectedText) => null;
