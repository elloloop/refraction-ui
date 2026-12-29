import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 320),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: children,
  ),
);

/// A search bar that holds [text] at first.
class _Search extends StatefulWidget {
  const _Search(
    this.placeholder, {
    this.text = '',
    this.size = RefractionInputSize.defaultSize,
    this.loading = false,
    this.readOnly = false,
    this.disabled = false,
  });

  final String placeholder;
  final String text;
  final RefractionInputSize size;
  final bool loading;
  final bool readOnly;
  final bool disabled;

  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefractionSearchBar(
    controller: _controller,
    placeholder: widget.placeholder,
    size: widget.size,
    loading: widget.loading,
    readOnly: widget.readOnly,
    disabled: widget.disabled,
  );
}

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column(const [
    _Search('Search guides'),
    _Search('Filled', text: 'Refunds'),
    _Search(
      'Long',
      text:
          'A search that is much longer than the room there is for it in this bar',
    ),
    _Search('Loading', loading: true, text: 'Refunds'),
    _Search('Read-only', readOnly: true, text: 'Read-only value'),
    _Search('Disabled', disabled: true, text: 'Disabled value'),
    _Search('Disabled and empty', disabled: true),
  ]),
  'sizes': (_) => _column(const [
    _Search('Small', size: RefractionInputSize.sm, text: 'Small'),
    _Search('Default', text: 'Default'),
    _Search('Large', size: RefractionInputSize.lg, text: 'Large'),
  ]),
  'results': (_) => _column([
    RefractionSearchBar(
      placeholder: 'Search help',
      results: RefractionSearchResults(
        children: [
          for (final found in const [
            'Refunds',
            'Delivery times',
            'Returns by post, and what to do when the parcel comes back',
          ])
            RefractionSearchResultItem(onPressed: () {}, child: Text(found)),
        ],
      ),
    ),
    const Padding(
      padding: EdgeInsets.only(top: 192),
      child: Text('Below the bar', style: TextStyle(fontSize: 14)),
    ),
  ]),
  'recent': (_) => _column(const [
    RefractionSearchBar(
      placeholder: 'Search orders',
      recentSearches: [
        'Refunds',
        'Opening hours',
        'A very long earlier search about parcels sent abroad in winter',
      ],
    ),
  ]),
  'searching': (_) => _column([
    RefractionSearchBar(
      placeholder: 'Search parcels',
      debounceDuration: const Duration(seconds: 60),
      onSearch: (_) {},
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [
      _Search('Search guides'),
      _Search('Filled', text: 'Refunds'),
    ]),
  ),
};
