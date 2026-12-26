import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// A picture of one colour, in place of a GIF from the web.
ImageProvider _picture(int red, int green, int blue) {
  // A bitmap of one pixel, with its colour at the end.
  final file = ByteData(58)
    ..setUint16(0, 0x424d)
    ..setUint32(2, 58, Endian.little)
    ..setUint32(10, 54, Endian.little)
    ..setUint32(14, 40, Endian.little)
    ..setInt32(18, 1, Endian.little)
    ..setInt32(22, 1, Endian.little)
    ..setUint16(26, 1, Endian.little)
    ..setUint16(28, 24, Endian.little)
    ..setUint32(34, 4, Endian.little)
    ..setUint8(54, blue)
    ..setUint8(55, green)
    ..setUint8(56, red);
  return MemoryImage(file.buffer.asUint8List());
}

final _results = [
  for (final (i, (name, width, height, red, green, blue)) in const [
    ('A cat that dances', 4.0, 3.0, 244, 162, 97),
    ('A dog in the rain', 1.0, 1.0, 42, 157, 143),
    ('Applause', 3.0, 4.0, 231, 111, 81),
    ('Fireworks', 16.0, 9.0, 38, 70, 83),
    ('A slow blink', 1.0, 1.0, 233, 196, 106),
    ('A high five', 4.0, 3.0, 110, 120, 200),
  ].indexed)
    RefractionGifItem(
      id: '$i',
      preview: _picture(red, green, blue),
      width: width,
      height: height,
      alt: name,
      badge: i == 1 ? 'In review' : null,
    ),
];

@widgetbook.UseCase(name: 'Default', type: RefractionGifPicker)
Widget defaultGifPicker(BuildContext context) => RefractionGifPicker(
  results: _results,
  onSelected: (_) {},
  hasMore: true,
  onLoadMore: () {},
  attribution: const Text('Powered by your provider'),
);

@widgetbook.UseCase(name: 'Loading', type: RefractionGifPicker)
Widget loadingGifPicker(BuildContext context) => RefractionGifPicker(
  results: const [],
  status: RefractionGifStatus.loading,
  size: RefractionGifPickerSize.sm,
  onSelected: (_) {},
);

@widgetbook.UseCase(name: 'After an error', type: RefractionGifPicker)
Widget failedGifPicker(BuildContext context) => RefractionGifPicker(
  results: const [],
  status: RefractionGifStatus.error,
  size: RefractionGifPickerSize.sm,
  onRetry: () {},
  onSelected: (_) {},
);

@widgetbook.UseCase(name: 'Branded', type: RefractionGifPicker)
Widget brandedGifPicker(BuildContext context) => RefractionGifPicker(
  results: _results,
  onSelected: (_) {},
  style: RefractionGifPickerStyle(
    menu: RefractionMenuStyle(borderRadius: BorderRadius.circular(28)),
    search: RefractionInputStyle(borderRadius: BorderRadius.circular(999)),
    badge: const RefractionBadgeStyle(
      background: Colors.black,
      foreground: Colors.white,
    ),
    padding: 16,
    maxHeight: 416,
    itemGap: 12,
    itemBorderRadius: BorderRadius.circular(16),
  ),
);
