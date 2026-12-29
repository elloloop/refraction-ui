import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _board(List<CursorData> cursors) => Container(
  height: 300,
  width: double.infinity,
  color: const Color(0x21888888),
  child: Stack(children: [RefractionLiveCursors(cursors: cursors)]),
);

const _team = [
  CursorData(id: 'ada', name: 'Ada Lovelace', x: 20, y: 30),
  CursorData(id: 'grace', name: 'Grace Hopper', x: 160, y: 90),
  CursorData(id: 'alan', name: 'Alan Turing', x: 60, y: 180),
];
const _edges = [
  CursorData(id: 'a', name: 'Near the end', x: 300, y: 20),
  CursorData(id: 'b', name: 'Near the bottom', x: 40, y: 285),
  CursorData(id: 'c', name: 'Before the start', x: -8, y: 120),
];
const _colors = [
  CursorData(id: 'a', name: 'Yellow', x: 20, y: 20, color: Color(0xFFFDE047)),
  CursorData(id: 'b', name: 'Black', x: 20, y: 80, color: Color(0xFF000000)),
  CursorData(id: 'c', name: 'White', x: 20, y: 140, color: Color(0xFFFFFFFF)),
  CursorData(id: 'd', name: 'Teal', x: 20, y: 200, color: Color(0xFF0F766E)),
];
const _names = [
  CursorData(
    id: 'a',
    name: 'Augusta Ada King, Countess of Lovelace',
    x: 20,
    y: 20,
  ),
  CursorData(id: 'b', name: 'أدا', x: 20, y: 90),
  CursorData(id: 'c', name: '', x: 20, y: 160),
];

final Map<String, WidgetBuilder> examples = {
  'team': (context) => _board(_team),
  'edges': (context) => _board(_edges),
  'colors': (context) => _board(_colors),
  'names': (context) => _board(_names),
  'rtl': (context) =>
      Directionality(textDirection: TextDirection.rtl, child: _board(_team)),
};
