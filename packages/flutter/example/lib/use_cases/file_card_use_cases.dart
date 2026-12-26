import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'States', type: RefractionFileCard)
Widget defaultFileCard(BuildContext context) => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 8,
  children: [
    RefractionFileCard(
      name: 'quarterly-report-of-the-analytical-engine-society.pdf',
      mimeType: 'application/pdf',
      sizeBytes: 2516582,
      onOpen: () {},
      onDownload: () {},
    ),
    RefractionFileCard(
      name: 'lecture.mp4',
      sizeBytes: 48000000,
      duration: const Duration(minutes: 3, seconds: 5),
      dimensions: const Size(1920, 1080),
      status: RefractionFileCardStatus.uploading,
      progress: 0.45,
      onCancel: () {},
    ),
    RefractionFileCard(
      name: 'recording.webm',
      sizeBytes: 8400000,
      status: RefractionFileCardStatus.uploading,
      onCancel: () {},
    ),
    RefractionFileCard(
      name: 'measurements.csv',
      sizeBytes: 5300,
      status: RefractionFileCardStatus.failed,
      onRetry: () {},
    ),
  ],
);
