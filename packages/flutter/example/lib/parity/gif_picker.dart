import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _pictures = [
  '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',
  'iVBORw0KGgoAAAANSUhEUgAAAKAAAADICAIAAADgCn1NAAACJElEQVR42u3dW1FFURBDwQhAA0JQgiakogIRwJ2ZnK5aCtK/+5HvzzcVFxMAFmABFmABFmABBizAAizAAizAAgxYgAVYgAVYgAVYgAELsAALsAALsAADFmABFmABFmABBizAAizAAizAAizAgAVYgF/e+8fXbwJciFqMHa7d0uHaLR203cxB280ctN3ModttHLTdzKHbbRy03cyh220cut3GodttHLrdxqHbbRy63cah220cut3GodttHLrdxoAB071sHLrdxoAB071sHLrdxoAB071sDBgw3cvGgAHTvWwMGDBgwHTXGgMGDBgw3bXGgAEDBgz4WcCo9hgDBgwYMGDAAizAgAEDBgwYMGDAgAVYgAEDBgwYMGDAgAEDBizAgJ2qpAsYMGDAgAEzdn1UgOWNDrqAAQMGzLhHFzBgxpd1AQNmfFkXMGDGl3X9m1SuCxgw48u6fh8t1wUMmPFl3THgZxqP7DwG/DTjqZEngZ9jPLjwMPATjGfnnQfuNh7fdgVwq/GGYbcA9xkvWXURcJPxnkl3AXcYr9pzHfBp5oVLLgW+aLxzxr3Ah5g3D7gdeL/x8vUOAK9lPrHbGeBVzIcWOwY8znxuq5PAr5e+O9Ft4P+WLlimBPgPscvWKAQWYMACLMACLMACLMCABViABViABViABRiwAAuwAAuwAAswYAEWYAEWYAEWYMACLMACLMACLMACDFiABViABViABRiw2voBVXyfcYwCj2cAAAAASUVORK5CYII=',
];

RefractionGifItem _gif(
  int index,
  double width,
  double height,
  String alt, {
  String? title,
  String? badge,
}) {
  final picture = MemoryImage(base64Decode(_pictures[index]));
  return RefractionGifItem(
    id: 'g$index',
    preview: picture,
    animated: picture,
    width: width,
    height: height,
    alt: alt,
    title: title,
    badge: badge,
  );
}

final _gifs = [
  _gif(0, 200, 150, 'Waving hand'),
  _gif(1, 200, 200, 'Confetti'),
  _gif(2, 150, 200, 'Thumbs up'),
  _gif(3, 200, 100, 'Dancing'),
  _gif(4, 200, 200, 'Applause', badge: 'In review'),
  _gif(5, 200, 160, 'Party parrot', title: 'Party parrot'),
  _gif(6, 160, 200, 'High five'),
];

void _select(RefractionGifItem gif) {}
void _nothing() {}

const _attribution = Text('Powered by Example GIFs');

final Map<String, WidgetBuilder> examples = {
  'popular': (_) => RefractionGifPicker(
    results: _gifs,
    attribution: _attribution,
    onSelected: _select,
  ),
  'more': (_) => RefractionGifPicker(
    results: _gifs.sublist(0, 3),
    hasMore: true,
    onLoadMore: _nothing,
    onSelected: _select,
  ),
  'loading-more': (_) => RefractionGifPicker(
    results: _gifs.sublist(0, 3),
    status: RefractionGifStatus.loading,
    hasMore: true,
    onLoadMore: _nothing,
    onSelected: _select,
  ),
  'loading': (_) => RefractionGifPicker(
    results: const [],
    status: RefractionGifStatus.loading,
    onSelected: _select,
  ),
  'error': (_) => RefractionGifPicker(
    results: const [],
    status: RefractionGifStatus.error,
    onRetry: _nothing,
    onSelected: _select,
  ),
  'empty': (_) => RefractionGifPicker(
    results: const [],
    initialTab: RefractionGifTab.recent,
    onSelected: _select,
  ),
  'no-matches': (_) => RefractionGifPicker(
    results: const [],
    initialQuery: 'zebra',
    tabs: [RefractionGifTab.popular],
    onSelected: _select,
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RefractionGifPicker(
          results: _gifs.sublist(0, 4),
          attribution: _attribution,
          onSelected: _select,
        ),
      ),
    ),
  ),
};
