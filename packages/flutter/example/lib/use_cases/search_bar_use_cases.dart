import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default', type: RefractionSearchBar)
Widget defaultSearchBar(BuildContext context) {
  return SizedBox(
    width: 360,
    child: RefractionSearchBar(
      placeholder: 'Search components...',
      onSearch: (_) {},
    ),
  );
}

@widgetbook.UseCase(name: 'Loading', type: RefractionSearchBar)
Widget loadingSearchBar(BuildContext context) {
  return const SizedBox(
    width: 360,
    child: RefractionSearchBar(placeholder: 'Searching...', loading: true),
  );
}

@widgetbook.UseCase(name: 'Sizes and states', type: RefractionSearchBar)
Widget searchBarSizesAndStates(BuildContext context) {
  return SizedBox(
    width: 360,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        for (final size in RefractionInputSize.values)
          RefractionSearchBar(size: size, placeholder: 'Search guides'),
        const RefractionSearchBar(
          placeholder: 'You cannot search now',
          disabled: true,
        ),
        const RefractionSearchBar(
          placeholder: 'You can only read this',
          readOnly: true,
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Results', type: RefractionSearchBar)
Widget searchBarResults(BuildContext context) => const _GuideSearch();

class _GuideSearch extends StatefulWidget {
  const _GuideSearch();

  @override
  State<_GuideSearch> createState() => _GuideSearchState();
}

class _GuideSearchState extends State<_GuideSearch> {
  static const _guides = ['Calendar', 'Cards', 'Charts', 'Checkboxes'];

  final _text = TextEditingController();
  List<String> _found = const [];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _pick(String guide) {
    _text.text = guide;
    setState(() => _found = const []);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 360,
    child: RefractionSearchBar(
      controller: _text,
      placeholder: 'Try the letter c',
      recentSearches: const ['Calendar', 'Charts'],
      onSearch: (query) => setState(
        () => _found = [
          for (final guide in _guides)
            if (guide.toLowerCase().contains(query.toLowerCase())) guide,
        ],
      ),
      results: RefractionSearchResults(
        semanticLabel: 'Guides',
        children: [
          for (final guide in _found)
            RefractionSearchResultItem(
              icon: const Icon(Icons.article_outlined),
              onPressed: () => _pick(guide),
              child: Text(guide),
            ),
        ],
      ),
    ),
  );
}
