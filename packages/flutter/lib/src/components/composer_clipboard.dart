import 'dart:typed_data';

import 'package:flutter/services.dart' show Clipboard;

/// One image representation per clipboard item; PNG takes precedence over JPEG.
class ComposerClipboardImage {
  const ComposerClipboardImage({
    required this.name,
    required this.contentType,
    required this.bytes,
  });

  /// The image number [number] of a paste, counted from 1, with the name every
  /// platform gives it: `clipboard-1.png`.
  ComposerClipboardImage.pasted({
    required int number,
    required this.contentType,
    required this.bytes,
  }) : name =
           'clipboard-$number.${contentType == 'image/jpeg' ? 'jpg' : 'png'}';

  final String name;
  final String contentType;
  final Uint8List bytes;
}

class ComposerClipboardPaste {
  const ComposerClipboardPaste({
    this.text,
    this.images = const [],
    this.files = const [],
  });
  final String? text;
  final List<ComposerClipboardImage> images;

  /// Every file that was pasted or dropped, of any type, images included.
  final List<ComposerClipboardImage> files;
}

/// An injected reader must only read in response to a paste gesture.
typedef ComposerClipboardReader = Future<ComposerClipboardPaste> Function();

/// Bounds materialization before the host's upload validation runs.
const int composerClipboardMaxImageBytes = 100 * 1024 * 1024;

/// Reads images, and the text beside them, from the clipboard of the device.
///
/// Flutter's own [Clipboard] has plain text only, and what reads images needs
/// native code. So this package has none, and an app that wants images to be
/// pasted on a phone or a desktop sets [instance] once, before `runApp`. The
/// `refraction_ui_clipboard` package has such a reader:
///
/// ```dart
/// void main() {
///   RefractionSuperClipboard.register();
///   runApp(const MyApp());
/// }
/// ```
///
/// A `RefractionComposer` in a browser needs none: the browser hands it the
/// images of a paste.
abstract class RefractionRichClipboard {
  const RefractionRichClipboard();

  /// The reader of this app, or null, with which only text is pasted.
  static RefractionRichClipboard? instance;

  /// What is on the clipboard now, or null where this reader cannot read it, so
  /// that its plain text is used.
  ///
  /// Called only when a person pastes. Throws when an image is larger than
  /// [maxImageBytes], best before all of it is in memory.
  Future<ComposerClipboardPaste?> read({
    int maxImageBytes = composerClipboardMaxImageBytes,
  });
}

/// Reads the clipboard with the app's [RefractionRichClipboard], and its plain
/// text with Flutter's [Clipboard] where there is none.
Future<ComposerClipboardPaste> readComposerClipboard({
  int maxImageBytes = composerClipboardMaxImageBytes,
}) async {
  final paste = await RefractionRichClipboard.instance?.read(
    maxImageBytes: maxImageBytes,
  );
  if (paste != null) return paste;
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  return ComposerClipboardPaste(text: data?.text);
}
