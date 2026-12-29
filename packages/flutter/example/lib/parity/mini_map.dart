import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _items = [
  MiniMapItem(id: 'a', x: 0, y: 0, width: 160, height: 80),
  MiniMapItem(id: 'b', x: 320, y: 120, width: 160, height: 80),
  MiniMapItem(id: 'c', x: 80, y: 320, width: 240, height: 80),
  MiniMapItem(id: 'd', x: 600, y: 360, width: 120, height: 120),
];
const _view = MiniMapRect(x: 40, y: 40, width: 320, height: 240);

class _Movable extends StatefulWidget {
  const _Movable();

  @override
  State<_Movable> createState() => _MovableState();
}

class _MovableState extends State<_Movable> {
  MiniMapRect _viewport = _view;

  @override
  Widget build(BuildContext context) => RefractionMiniMap(
    items: _items,
    viewport: _viewport,
    onViewportChange: (centre) => setState(
      () => _viewport = MiniMapRect(
        x: centre.dx - _viewport.width / 2,
        y: centre.dy - _viewport.height / 2,
        width: _viewport.width,
        height: _viewport.height,
      ),
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => const RefractionMiniMap(items: _items),
  'viewport': (_) => const RefractionMiniMap(items: _items, viewport: _view),
  'movable': (_) => const _Movable(),
  'sizes': (_) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      RefractionMiniMap(
        items: _items,
        width: 320,
        height: 80,
        viewport: MiniMapRect(x: -200, y: -200, width: 1400, height: 1000),
      ),
      RefractionMiniMap(items: _items, width: 100, height: 200, padding: 16),
    ],
  ),
  'points': (_) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      RefractionMiniMap(
        items: [
          MiniMapItem(id: 'a', x: 0, y: 0),
          MiniMapItem(id: 'b', x: 400, y: 100),
          MiniMapItem(id: 'c', x: 200, y: 300),
        ],
      ),
      RefractionMiniMap(items: [MiniMapItem(id: 'only', x: 5, y: 5)]),
      RefractionMiniMap(items: []),
    ],
  ),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: Align(
      alignment: Alignment.topRight,
      child: RefractionMiniMap(items: _items, viewport: _view),
    ),
  ),
};
