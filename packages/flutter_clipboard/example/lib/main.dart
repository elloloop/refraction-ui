import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui_clipboard/refraction_ui_clipboard.dart';

void main() {
  RefractionSuperClipboard.register();
  runApp(const ClipboardExample());
}

class ClipboardExample extends StatefulWidget {
  const ClipboardExample({super.key});

  @override
  State<ClipboardExample> createState() => _ClipboardExampleState();
}

class _ClipboardExampleState extends State<ClipboardExample> {
  final _controller = RefractionComposerController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// An app uploads the bytes here and shows how far it is.
  void _stage(List<ComposerClipboardImage> images) {
    for (final image in images) {
      _controller.addAttachment(
        ComposerAttachment(
          kind: ComposerAttachmentKind.image,
          name: image.name,
          sizeBytes: image.bytes.length,
          mimeType: image.contentType,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.light(),
      child: Scaffold(
        body: SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: RefractionComposer(
                controller: _controller,
                onImagesPasted: _stage,
                onSubmit: (_) {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
