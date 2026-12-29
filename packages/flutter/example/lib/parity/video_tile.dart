import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'package:refraction_ui_media/refraction_ui_media.dart';

/// A small square bitmap of two colours, the same bytes on both sides.
String _face() {
  const size = 16;
  final bytes = Uint8List(54 + size * size * 3);
  final view = ByteData.sublistView(bytes);
  bytes.setAll(0, [66, 77]);
  view.setUint32(2, bytes.length, Endian.little);
  view.setUint32(10, 54, Endian.little);
  view.setUint32(14, 40, Endian.little);
  view.setInt32(18, size, Endian.little);
  view.setInt32(22, size, Endian.little);
  view.setUint16(26, 1, Endian.little);
  view.setUint16(28, 24, Endian.little);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      bytes.setAll(
        54 + (y * size + x) * 3,
        x < y ? [50, 160, 220] : [120, 60, 170],
      );
    }
  }
  return 'data:image/bmp;base64,${base64Encode(bytes)}';
}

const _media = SizedBox.expand(child: ColoredBox(color: Color(0xFF2A6F97)));

Widget _column(List<Widget> children, {double width = 320}) => SizedBox(
  width: width,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: children,
  ),
);

final Map<String, WidgetBuilder> examples = {
  'states': (context) => _column(const [
    RefractionVideoTile(name: 'Ada Lovelace'),
    RefractionVideoTile(
      name: 'Grace Hopper',
      micState: RefractionVideoTileMicState.muted,
    ),
    RefractionVideoTile(name: 'Alan Turing', speaking: true),
    RefractionVideoTile(name: 'Edsger Dijkstra', pinned: true),
  ], width: 280),
  'badges': (context) => _column(const [
    RefractionVideoTile(name: 'Ada Lovelace', handRaised: true),
    RefractionVideoTile(
      name: 'Grace Hopper',
      screenShare: true,
      mediaSlot: _media,
    ),
    RefractionVideoTile(
      name: 'Alan Turing',
      micState: RefractionVideoTileMicState.muted,
      speaking: true,
      pinned: true,
      handRaised: true,
      screenShare: true,
    ),
  ]),
  'avatar': (context) =>
      _column([RefractionVideoTile(name: 'Ada Lovelace', avatarUrl: _face())]),
  'media': (context) => _column(const [
    RefractionVideoTile(
      name: 'Grace Hopper',
      mediaSlot: _media,
      speaking: true,
    ),
  ]),
  'extras': (context) => _column([
    RefractionVideoTile(
      name: 'Ada Lovelace',
      reaction: const Text('+1'),
      menu: RefractionButton(
        size: RefractionButtonSize.sm,
        variant: RefractionButtonVariant.ghost,
        onPressed: () {},
        child: const Text('Menu'),
      ),
    ),
  ]),
  'small': (context) => _column(const [
    RefractionVideoTile(name: 'Ada Lovelace'),
    RefractionVideoTile(
      name: 'Grace',
      micState: RefractionVideoTileMicState.muted,
      handRaised: true,
    ),
  ], width: 128),
  'long': (context) => _column(const [
    RefractionVideoTile(
      name: 'Augusta Ada King, Countess of Lovelace, first of the programmers',
      micState: RefractionVideoTileMicState.muted,
      pinned: true,
    ),
  ], width: 240),
  'right-to-left': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [
      RefractionVideoTile(
        name: 'Ada Lovelace',
        micState: RefractionVideoTileMicState.muted,
        handRaised: true,
        pinned: true,
        reaction: Text('+1'),
      ),
    ]),
  ),
};
