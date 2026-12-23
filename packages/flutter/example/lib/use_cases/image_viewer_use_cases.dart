import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionImageViewer)
Widget imageViewer(BuildContext context) => Center(
  child: RefractionButton(
    onPressed: () => RefractionImageViewer.show(
      context,
      images: const [
        RefractionImageViewerImage(
          image: NetworkImage('https://picsum.photos/id/10/1600/900'),
          alt: 'A forest path',
          caption: Text('A forest path'),
        ),
        RefractionImageViewerImage(
          image: NetworkImage('https://picsum.photos/id/29/1200/1600'),
          alt: 'Mountains',
        ),
      ],
    ),
    child: const Text('Look at the pictures'),
  ),
);
