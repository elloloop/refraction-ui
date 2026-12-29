import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _about = 'Notes that keep themselves in order.';

void _nothing() {}

Widget _box(Widget child) => SizedBox(width: 280, child: child);

Widget _cell({bool current = false}) => RefractionBrandNetworkCell(
  glyph: 'N',
  domain: 'notes.example',
  body: _about,
  current: current,
  onTap: _nothing,
);

final Map<String, WidgetBuilder> examples = {
  'single': (_) => _box(_cell()),
  'current': (_) => _box(_cell(current: true)),
  'pair': (_) => const SizedBox(
    width: 340,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(
            child: RefractionBrandNetworkCell(
              glyph: 'Ad',
              glyphBg: Color(0xFF1D4ED8),
              glyphColor: Color(0xFFFFFFFF),
              domain: 'ada.example',
              body: 'Sums.',
              linkLabel: 'Open',
              onTap: _nothing,
            ),
          ),
          Expanded(
            child: RefractionBrandNetworkCell(
              glyph: 'G',
              domain: 'grace.example',
              body: 'A compiler for everyday words, and more.',
              current: true,
              onTap: _nothing,
            ),
          ),
        ],
      ),
    ),
  ),
  'long': (_) => _box(
    const RefractionBrandNetworkCell(
      glyph: 'ENGINE',
      domain: 'the-analytical-engine-society.example',
      body:
          'A long description that runs over several lines, to see how the text wraps inside the cell and how far apart the lines stand.',
      linkLabel: 'Read all about the society',
      current: true,
      onTap: _nothing,
    ),
  ),
  'plain': (_) => _box(
    const RefractionBrandNetworkCell(
      glyph: 'P',
      domain: 'plain.example',
      body: 'A cell that leads nowhere.',
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _box(_cell(current: true)),
  ),
};
