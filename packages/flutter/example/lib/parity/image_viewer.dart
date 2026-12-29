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

final _wide = RefractionImageViewerImage(
  image: MemoryImage(_picture(640, 400)),
  alt: 'Four colour fields',
  caption: const Text('A wide picture'),
);
final _tall = RefractionImageViewerImage(
  image: MemoryImage(_picture(200, 500)),
  alt: 'Tall fields',
  caption: const Text('A tall picture'),
);
final _small = RefractionImageViewerImage(
  image: MemoryImage(_picture(120, 80)),
  alt: 'Small fields',
);

Widget _viewer(
  List<RefractionImageViewerImage> images, {
  bool loop = false,
  List<Widget> Function(BuildContext, int)? actions,
}) => Builder(
  builder: (context) => RefractionButton(
    onPressed: () => RefractionImageViewer.show(
      context,
      images: images,
      loop: loop,
      actions: actions,
    ),
    child: const Text('Open viewer'),
  ),
);

/// The viewer as [RefractionImageViewer.show] lays it, over the whole screen:
/// `show` opens above this example, out of reach of its direction.
Widget _overScreen(Widget viewer) => Builder(
  builder: (context) {
    final screen = MediaQuery.sizeOf(context);
    return SizedBox(
      width: screen.width - 48,
      height: screen.height - 48,
      child: OverflowBox(
        maxWidth: screen.width,
        maxHeight: screen.height,
        child: SizedBox(
          width: screen.width,
          height: screen.height,
          child: viewer,
        ),
      ),
    );
  },
);

final Map<String, WidgetBuilder> examples = {
  'single': (context) => _viewer([_wide]),
  'gallery': (context) => _viewer([_wide, _tall, _small]),
  'loop-and-actions': (context) => _viewer(
    [_wide, _tall],
    loop: true,
    actions: (context, index) => [
      RefractionButton(
        variant: RefractionButtonVariant.ghost,
        size: RefractionButtonSize.sm,
        onPressed: () {},
        child: const Text('Share'),
      ),
      RefractionButton(
        variant: RefractionButtonVariant.ghost,
        size: RefractionButtonSize.sm,
        onPressed: () {},
        child: const Text('Download'),
      ),
    ],
  ),
  'broken': (context) => _viewer([
    RefractionImageViewerImage(
      image: MemoryImage(Uint8List(4)),
      alt: 'A picture that is gone',
    ),
  ]),
  'long-caption': (context) => _viewer([
    RefractionImageViewerImage(
      image: _small.image,
      alt: 'Small fields',
      caption: Text(
        'A caption that goes on for a long time about four fields of colour and the white line that runs through them from one corner to the other. ' *
            4,
      ),
    ),
  ]),
  'right-to-left': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _overScreen(
      RefractionImageViewer(
        images: [_wide, _tall, _small],
        initialIndex: 1,
        onClose: () {},
        style: const RefractionImageViewerStyle(
          outlineWidth: 0,
          borderRadius: BorderRadius.zero,
        ),
      ),
    ),
  ),
};
