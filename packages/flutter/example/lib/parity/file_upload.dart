import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _listed = [
  RefractionFileEntry(
    id: 'a',
    name: 'notes.pdf',
    size: 245760,
    type: 'application/pdf',
    progress: 1,
    status: RefractionFileStatus.complete,
  ),
  RefractionFileEntry(
    id: 'b',
    name: 'engine.png',
    size: 2621440,
    type: 'image/png',
    progress: 0.45,
    status: RefractionFileStatus.uploading,
  ),
  RefractionFileEntry(
    id: 'c',
    name: 'tables.zip',
    size: 15728640,
    type: 'application/zip',
    progress: 0.3,
    status: RefractionFileStatus.error,
    error: 'The file is too large',
  ),
  RefractionFileEntry(
    id: 'd',
    name: 'draft.txt',
    size: 512,
    type: 'text/plain',
    status: RefractionFileStatus.error,
  ),
  RefractionFileEntry(id: 'e', name: 'waiting.csv', size: 0, type: 'text/csv'),
];

const _long = [
  RefractionFileEntry(
    id: 'l',
    name:
        'Notes by Ada Lovelace on the sketch of the analytical engine, final revision.pdf',
    size: 1288490189,
    type: 'application/pdf',
    progress: 0.7,
    status: RefractionFileStatus.uploading,
  ),
  RefractionFileEntry(
    id: 'm',
    name:
        'averyveryveryveryveryveryveryveryveryveryverylongfilenamewithoutanyspaces.png',
    size: 2048,
    type: 'image/png',
    status: RefractionFileStatus.error,
    error:
        'The connection was lost while the file was on its way, so it did not arrive',
  ),
];

class _Listed extends StatefulWidget {
  const _Listed({
    required this.start,
    this.accept,
    this.maxSize,
    this.disabled = false,
  });

  final List<RefractionFileEntry> start;
  final String? accept;
  final int? maxSize;
  final bool disabled;

  @override
  State<_Listed> createState() => _ListedState();
}

class _ListedState extends State<_Listed> {
  late List<RefractionFileEntry> _files = widget.start;

  @override
  Widget build(BuildContext context) => RefractionFileUpload(
    files: _files,
    accept: widget.accept,
    maxSize: widget.maxSize,
    disabled: widget.disabled,
    onTapDropZone: () {},
    onFilesChange: (files) => setState(() => _files = files),
    onRetryFile: (_) {},
  );
}

final Map<String, WidgetBuilder> examples = {
  'empty': (context) =>
      RefractionFileUpload(files: const [], onTapDropZone: () {}),
  'hints': (context) => RefractionFileUpload(
    files: const [],
    accept: 'image/*,.pdf,.docx',
    maxSize: 10485760,
    onTapDropZone: () {},
  ),
  'files': (context) => const _Listed(start: _listed),
  'long': (context) => const _Listed(
    start: _long,
    accept: 'application/vnd.ms-excel,text/plain,application/json',
    maxSize: 500,
  ),
  'disabled': (context) =>
      _Listed(start: _listed.sublist(0, 1), disabled: true, maxSize: 1048576),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _Listed(
      start: _listed.sublist(0, 3),
      accept: '.pdf',
      maxSize: 10485760,
    ),
  ),
};
