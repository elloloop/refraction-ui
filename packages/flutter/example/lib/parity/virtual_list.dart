import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

final _many = List.generate(200, (i) => i + 1);

String _plain(int i) => 'Message $i';

String _uneven(int i) => i % 3 == 0
    ? 'Message $i. This one is much longer than the others, so that it wraps over more than one line in the list.'
    : 'Message $i';

Widget _list({
  List<int>? items,
  String Function(int) text = _plain,
  RefractionVirtualListAnchor anchor = RefractionVirtualListAnchor.start,
}) => SizedBox(
  height: 320,
  child: RefractionVirtualList<int>(
    semanticLabel: 'Messages',
    items: items ?? _many,
    itemKey: (i) => i,
    anchor: anchor,
    itemBuilder: (context, i, index) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: RefractionTheme.of(context).data.colors.border,
          ),
        ),
      ),
      child: Text(text(i)),
    ),
  ),
);

final Map<String, WidgetBuilder> examples = {
  'start': (_) => _list(),
  'end': (_) => _list(anchor: RefractionVirtualListAnchor.end),
  'uneven': (_) => _list(text: _uneven),
  'short': (_) =>
      _list(anchor: RefractionVirtualListAnchor.end, items: const [1, 2, 3]),
  'empty': (_) => _list(items: const []),
  'rtl': (_) =>
      Directionality(textDirection: TextDirection.rtl, child: _list()),
};
