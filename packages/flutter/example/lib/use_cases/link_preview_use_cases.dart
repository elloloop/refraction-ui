import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _page = RefractionLinkMetadata(
  url: 'https://www.example.com/notes',
  siteName: 'Example Journal',
  title: 'Notes on the analytical engine',
  description:
      'What the machine can do, what it cannot, and how to tell the two apart.',
);

@widgetbook.UseCase(name: 'Full', type: RefractionLinkPreview)
Widget defaultLinkPreview(BuildContext context) =>
    RefractionLinkPreview(metadata: _page, onOpen: (_) {});

@widgetbook.UseCase(name: 'Compact', type: RefractionLinkPreview)
Widget compactLinkPreview(BuildContext context) => RefractionLinkPreview(
  metadata: _page,
  variant: RefractionLinkPreviewVariant.compact,
  onOpen: (_) {},
  onDismiss: () {},
);
