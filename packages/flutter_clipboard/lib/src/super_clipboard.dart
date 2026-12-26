import 'dart:async';
import 'dart:typed_data';

import 'package:refraction_ui/refraction_ui.dart';
import 'package:super_clipboard/super_clipboard.dart';

/// Reads images from the clipboard of the device with `super_clipboard`.
///
/// ```dart
/// void main() {
///   RefractionSuperClipboard.register();
///   runApp(const MyApp());
/// }
/// ```
///
/// Every `RefractionComposer` with `onImagesPasted` then takes the images a
/// person pastes. In a browser a composer does that without it.
class RefractionSuperClipboard extends RefractionRichClipboard {
  const RefractionSuperClipboard();

  /// Makes this the clipboard of the app.
  static void register() =>
      RefractionRichClipboard.instance = const RefractionSuperClipboard();

  @override
  Future<ComposerClipboardPaste?> read({
    int maxImageBytes = composerClipboardMaxImageBytes,
  }) async {
    final reader = await SystemClipboard.instance?.read();
    if (reader == null) return null;
    return readFrom(reader, maxImageBytes: maxImageBytes);
  }

  /// The text and the images of a [reader] the app already has, such as that of
  /// a paste event it handles itself.
  static Future<ComposerClipboardPaste> readFrom(
    ClipboardReader reader, {
    int maxImageBytes = composerClipboardMaxImageBytes,
  }) async {
    final text = await reader.readValue(Formats.plainText);
    final images = <ComposerClipboardImage>[];
    for (final item in reader.items) {
      final format = item.canProvide(Formats.png)
          ? Formats.png
          : item.canProvide(Formats.jpeg)
          ? Formats.jpeg
          : null;
      if (format == null) continue;
      final result = Completer<ComposerClipboardImage>();
      final progress = item.getFile(format, (file) async {
        try {
          final data = BytesBuilder(copy: false);
          await for (final chunk in file.getStream()) {
            if (data.length + chunk.length > maxImageBytes) {
              throw StateError('Clipboard image exceeds $maxImageBytes bytes.');
            }
            data.add(chunk);
          }
          result.complete(
            ComposerClipboardImage.pasted(
              number: images.length + 1,
              contentType: format == Formats.png ? 'image/png' : 'image/jpeg',
              bytes: data.takeBytes(),
            ),
          );
        } catch (error, stack) {
          result.completeError(error, stack);
        }
      }, onError: result.completeError);
      if (progress != null) images.add(await result.future);
    }
    return ComposerClipboardPaste(text: text, images: images);
  }
}
