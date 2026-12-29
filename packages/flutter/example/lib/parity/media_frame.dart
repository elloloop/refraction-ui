import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// A 24-bit bitmap of four colour fields and a white diagonal, the same bytes on both sides.
Uint8List _picture(int width, int height) {
  final row = (width * 3 / 4).ceil() * 4;
  final bytes = Uint8List(54 + row * height);
  final view = ByteData.sublistView(bytes);
  bytes.setAll(0, [66, 77]);
  view.setUint32(2, bytes.length, Endian.little);
  view.setUint32(10, 54, Endian.little);
  view.setUint32(14, 40, Endian.little);
  view.setInt32(18, width, Endian.little);
  view.setInt32(22, height, Endian.little);
  view.setUint16(26, 1, Endian.little);
  view.setUint16(28, 24, Endian.little);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final line = (x * height - y * width).abs() < width * 3;
      final colour = line
          ? [255, 255, 255]
          : x < width / 2
          ? (y < height / 2 ? [180, 90, 40] : [70, 150, 60])
          : (y < height / 2 ? [50, 160, 220] : [120, 60, 170]);
      bytes.setAll(54 + y * row + x * 3, colour);
    }
  }
  return bytes;
}

final _photo = _picture(320, 200);

Widget _column(List<Widget> children, {double width = 320}) => SizedBox(
  width: width,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: children,
  ),
);

Widget _narrow(double width, Widget child) => Align(
  alignment: AlignmentDirectional.centerStart,
  child: SizedBox(width: width, child: child),
);

final Map<String, WidgetBuilder> examples = {
  'ratios': (context) => _column([
    const RefractionMediaFrame(aspectRatio: 16 / 9, label: Text('16:9')),
    _narrow(160, const RefractionMediaFrame(label: Text('Square'))),
    _narrow(
      120,
      const RefractionMediaFrame(aspectRatio: 9 / 16, label: Text('9:16')),
    ),
  ]),
  'labels': (context) => _column(const [
    RefractionMediaFrame(aspectRatio: 2, label: Text('Top start')),
    RefractionMediaFrame(
      aspectRatio: 2,
      label: Text('Top end'),
      labelAlignment: AlignmentDirectional.topEnd,
    ),
    RefractionMediaFrame(
      aspectRatio: 2,
      label: Text('Bottom start'),
      labelAlignment: AlignmentDirectional.bottomStart,
    ),
    RefractionMediaFrame(
      aspectRatio: 2,
      label: Text('Bottom end'),
      labelAlignment: AlignmentDirectional.bottomEnd,
      tone: RefractionMediaFrameTone.tertiary,
    ),
  ], width: 280),
  'media': (context) => _column([
    RefractionMediaFrame(
      aspectRatio: 4 / 3,
      label: const Text('1080×1080 · PNG'),
      child: Image.memory(
        _photo,
        fit: BoxFit.cover,
        semanticLabel: 'Four colour fields',
      ),
    ),
  ]),
  'long': (context) => _column(const [
    RefractionMediaFrame(
      aspectRatio: 16 / 9,
      label: Text(
        'A very long caption that names the format, size and date of the render',
      ),
    ),
  ], width: 200),
  'content': (context) => _column(const [
    RefractionMediaFrame(
      aspectRatio: 16 / 9,
      tone: RefractionMediaFrameTone.tertiary,
      label: Text('00:42'),
      child: Center(child: Text('Preview')),
    ),
  ]),
  'right-to-left': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [
      RefractionMediaFrame(aspectRatio: 2, label: Text('Top start')),
      RefractionMediaFrame(
        aspectRatio: 2,
        label: Text('Bottom end'),
        labelAlignment: AlignmentDirectional.bottomEnd,
      ),
    ]),
  ),
};
