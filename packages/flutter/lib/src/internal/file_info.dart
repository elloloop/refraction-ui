/// What a file is, told from its type and name, and how its facts read.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart' show StringCharacters;

/// The sort of file a [RefractionFileCard] shows.
enum RefractionFileKind {
  image,
  video,
  audio,
  pdf,
  archive,
  code,
  spreadsheet,
  document,
  presentation,
  text,
  other,
}

const _office = 'application/vnd.openxmlformats-officedocument';
const _open = 'application/vnd.oasis.opendocument';

const Map<RefractionFileKind, List<String>> _types = {
  RefractionFileKind.pdf: ['application/pdf'],
  RefractionFileKind.archive: [
    'application/zip',
    'application/x-zip-compressed',
    'application/gzip',
    'application/x-gzip',
    'application/x-tar',
    'application/x-7z-compressed',
    'application/x-rar-compressed',
    'application/vnd.rar',
    'application/x-bzip2',
    'application/x-xz',
  ],
  RefractionFileKind.code: [
    'application/json',
    'application/ld+json',
    'application/xml',
    'application/javascript',
    'application/typescript',
    'application/x-sh',
    'application/x-python-code',
    'application/sql',
    'application/x-yaml',
    'application/yaml',
    'application/toml',
    'text/html',
    'text/css',
    'text/javascript',
    'text/x-python',
    'text/x-typescript',
    'text/xml',
    'text/yaml',
    'text/x-shellscript',
  ],
  RefractionFileKind.spreadsheet: [
    'text/csv',
    'text/tab-separated-values',
    'application/vnd.ms-excel',
    '$_office.spreadsheetml.sheet',
    '$_open.spreadsheet',
    'application/vnd.apple.numbers',
  ],
  RefractionFileKind.document: [
    'application/msword',
    '$_office.wordprocessingml.document',
    '$_open.text',
    'application/rtf',
    'text/rtf',
    'application/vnd.apple.pages',
  ],
  RefractionFileKind.presentation: [
    'application/vnd.ms-powerpoint',
    '$_office.presentationml.presentation',
    '$_open.presentation',
    'application/vnd.apple.keynote',
  ],
};

const Map<RefractionFileKind, String> _extensions = {
  RefractionFileKind.image:
      'png jpg jpeg gif webp avif svg bmp ico heic heif tif tiff',
  RefractionFileKind.video: 'mp4 m4v mov webm mkv avi wmv ogv',
  RefractionFileKind.audio: 'mp3 wav ogg oga m4a aac flac opus weba',
  RefractionFileKind.pdf: 'pdf',
  RefractionFileKind.archive: 'zip gz tgz tar 7z rar bz2 xz',
  RefractionFileKind.code:
      'js mjs cjs jsx ts tsx json html htm css scss py rb go rs java kt swift '
      'c h cpp hpp cs php sh sql yaml yml toml xml dart vue astro',
  RefractionFileKind.spreadsheet: 'csv tsv xls xlsx ods numbers',
  RefractionFileKind.document: 'doc docx odt rtf pages',
  RefractionFileKind.presentation: 'ppt pptx odp key',
  RefractionFileKind.text: 'txt md markdown log',
};

/// The name without its extension, and the extension without its dot. A name
/// that only starts with a dot, or ends with one, has no extension.
({String base, String extension}) splitFileName(String name) {
  final dot = name.lastIndexOf('.');
  if (dot <= 0 || dot == name.length - 1) return (base: name, extension: '');
  return (base: name.substring(0, dot), extension: name.substring(dot + 1));
}

/// The kind of a file: by its media type, else by the extension of its name.
RefractionFileKind fileKind(String name, String? mimeType) {
  final extension = splitFileName(name).extension.toLowerCase();
  RefractionFileKind? named;
  for (final entry in _extensions.entries) {
    if (entry.value.split(' ').contains(extension)) named = entry.key;
  }

  final mime = (mimeType ?? '').split(';').first.trim().toLowerCase();
  if (mime.isEmpty || mime == 'application/octet-stream') {
    return named ?? RefractionFileKind.other;
  }
  for (final entry in _types.entries) {
    if (entry.value.contains(mime)) return entry.key;
  }
  return switch (mime.split('/').first) {
    'image' => RefractionFileKind.image,
    'video' => RefractionFileKind.video,
    'audio' => RefractionFileKind.audio,
    // "text/plain" is what a browser says of many source files.
    'text' => named ?? RefractionFileKind.text,
    _ => named ?? RefractionFileKind.other,
  };
}

/// File types whose own name is not how people call them.
const _typeNames = {
  'image/*': 'Images',
  'video/*': 'Videos',
  'audio/*': 'Audio',
  'text/*': 'Text',
  'text/plain': 'TXT',
  'image/svg+xml': 'SVG',
  'audio/mpeg': 'MP3',
  'video/quicktime': 'MOV',
  'application/msword': 'DOC',
  'application/vnd.ms-excel': 'XLS',
  'application/vnd.ms-powerpoint': 'PPT',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document':
      'DOCX',
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': 'XLSX',
  'application/vnd.openxmlformats-officedocument.presentationml.presentation':
      'PPTX',
  'application/vnd.oasis.opendocument.text': 'ODT',
  'application/vnd.oasis.opendocument.spreadsheet': 'ODS',
  'application/vnd.oasis.opendocument.presentation': 'ODP',
};

/// The types a file input takes as people say them: `image/*,.pdf` is
/// `Images, PDF`. A type it does not know stays as it is.
String acceptText(String accept) {
  final short = RegExp(r'^(?:\.|[a-z]+/)([a-z0-9]+)$', caseSensitive: false);
  return {
    for (final type in accept.split(',').map((type) => type.trim()))
      if (type.isNotEmpty)
        _typeNames[type.toLowerCase()] ??
            short.firstMatch(type)?[1]!.toUpperCase() ??
            type,
  }.join(', ');
}

/// A size such as `2.4 MB`, in units of [base] bytes; nothing for a size that
/// cannot be.
String fileSizeText(int bytes, {int base = 1024}) {
  if (bytes < 0) return '';
  const units = ['B', 'KB', 'MB', 'GB', 'TB', 'PB'];
  var value = bytes.toDouble();
  var unit = 0;
  // Compared as shown, so that 1023.96 KB reads 1 MB.
  while (unit < units.length - 1 &&
      (value * 10).round() / 10 >= base.toDouble()) {
    value /= base;
    unit++;
  }
  final tenths = (value * 10).round();
  final whole = '${tenths ~/ 10}'.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  final part = tenths % 10 == 0 ? '' : '.${tenths % 10}';
  return '$whole$part ${units[unit]}';
}

/// [name] shortened in the middle to [maxLength] characters as a reader counts
/// them, keeping the extension whenever some of the name can stay with it.
String truncateFileName(String name, int maxLength) {
  const ellipsis = '…';
  if (name.characters.length <= maxLength) return name;
  final limit = math.max(maxLength, 3);

  final parts = splitFileName(name);
  var tail = parts.extension.isEmpty ? '' : '.${parts.extension}';
  var base = parts.base;
  if (tail.isEmpty || limit - 1 - tail.characters.length < 1) {
    base = name;
    tail = '';
  }
  final keep = limit - 1 - tail.characters.length;
  final head = (keep / 2).ceil();
  final letters = base.characters;
  return '${letters.take(head)}$ellipsis'
      '${letters.takeLast(keep - head)}$tail';
}
