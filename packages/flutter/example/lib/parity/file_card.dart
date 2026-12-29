import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _act() {}

Widget _column(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: children,
);

final Map<String, WidgetBuilder> examples = {
  'kinds': (context) => _column(const [
    RefractionFileCard(
      name: 'notes.pdf',
      mimeType: 'application/pdf',
      sizeBytes: 245760,
    ),
    RefractionFileCard(
      name: 'engine.png',
      mimeType: 'image/png',
      sizeBytes: 2621440,
      dimensions: Size(1920, 1080),
    ),
    RefractionFileCard(
      name: 'lecture.mp4',
      mimeType: 'video/mp4',
      sizeBytes: 1288490189,
      duration: Duration(seconds: 3725),
    ),
    RefractionFileCard(
      name: 'interview.mp3',
      sizeBytes: 5242880,
      duration: Duration(seconds: 65),
    ),
    RefractionFileCard(name: 'tables.zip', sizeBytes: 0),
    RefractionFileCard(name: 'engine.dart', sizeBytes: 1023),
    RefractionFileCard(name: 'accounts.xlsx'),
    RefractionFileCard(name: 'mystery'),
  ]),
  'kindsMore': (context) => _column(const [
    RefractionFileCard(name: 'letter.docx', sizeBytes: 1048575),
    RefractionFileCard(name: 'talk.pptx', sizeBytes: 1536),
    RefractionFileCard(name: 'readme.txt', sizeBytes: 12),
  ]),
  'states': (context) => _column(const [
    RefractionFileCard(
      name: 'engine.png',
      sizeBytes: 2621440,
      status: RefractionFileCardStatus.uploading,
      progress: 0.45,
      onCancel: _act,
    ),
    RefractionFileCard(
      name: 'notes.pdf',
      sizeBytes: 245760,
      status: RefractionFileCardStatus.uploading,
      onCancel: _act,
    ),
    RefractionFileCard(
      name: 'tables.zip',
      sizeBytes: 15728640,
      status: RefractionFileCardStatus.failed,
      error: 'The file is too large',
      onRetry: _act,
    ),
    RefractionFileCard(
      name: 'draft.txt',
      sizeBytes: 512,
      status: RefractionFileCardStatus.failed,
      onRetry: _act,
    ),
    RefractionFileCard(
      name: 'accounts.xlsx',
      sizeBytes: 40960,
      onDownload: _act,
    ),
  ]),
  'open': (context) => _column(const [
    RefractionFileCard(
      name: 'notes.pdf',
      sizeBytes: 245760,
      onOpen: _act,
      onDownload: _act,
    ),
  ]),
  'long': (context) => _column(const [
    RefractionFileCard(
      name:
          'Notes by Ada Lovelace on the sketch of the analytical engine, final revision.pdf',
      sizeBytes: 245760,
      onDownload: _act,
    ),
    RefractionFileCard(
      name: 'averyveryveryveryveryveryverylongfilename.backup-2026-01-01',
      maxNameLength: 200,
    ),
    RefractionFileCard(
      name: 'short-limit-name.png',
      maxNameLength: 12,
      status: RefractionFileCardStatus.failed,
      error:
          'The connection was lost while the file was on its way, so it did not arrive',
      onRetry: _act,
    ),
  ]),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [
      RefractionFileCard(
        name: 'notes.pdf',
        sizeBytes: 245760,
        onOpen: _act,
        onDownload: _act,
      ),
      RefractionFileCard(
        name: 'engine.png',
        sizeBytes: 2621440,
        status: RefractionFileCardStatus.uploading,
        progress: 0.45,
        onCancel: _act,
      ),
    ]),
  ),
};
