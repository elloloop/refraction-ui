import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/* ---------------------------------------------------------------- data ---- */

enum _Kind {
  project('Projects', 'Project', Icons.folder_outlined),
  document('Documents', 'Document', Icons.description_outlined),
  message('Messages', 'Message', Icons.chat_bubble_outline),
  person('People', 'Person', Icons.person_outline);

  const _Kind(this.many, this.one, this.icon);

  final String many;
  final String one;
  final IconData icon;
}

class _Item {
  const _Item(
    this.kind,
    this.id,
    this.title,
    this.excerpt, {
    this.source,
    this.place,
    this.by,
    this.days,
    this.archived = false,
  });

  final _Kind kind;
  final String id;
  final String title;

  /// The words around the match, cut by the search service so that the match
  /// comes early.
  final String excerpt;

  /// Where the excerpt is from, when the row does not show that part of the
  /// object anyway.
  final String? source;

  /// What it belongs to.
  final String? place;

  /// Who wrote or leads it. People have nobody here, and no date.
  final String? by;

  /// Days since it last changed.
  final int? days;
  final bool archived;
}

const _people = [
  'Ada Ferreira',
  'Mina Okafor',
  'Ruben Castell',
  'Tomas Lindqvist',
];

const _library = 'Harbour Street library';
const _terminal = 'North quay ferry terminal';

const _items = [
  _Item(
    _Kind.project,
    'harbour-street-library',
    _library,
    'New public library with a reading room on the water side. Planning '
        'decision expected in January.',
    by: 'Mina Okafor',
    days: 0,
  ),
  _Item(
    _Kind.project,
    'north-quay-ferry-terminal',
    _terminal,
    'Waiting hall and ticket office at the harbour’s north quay, built while '
        'the ferries keep running.',
    by: 'Tomas Lindqvist',
    days: 9,
  ),
  _Item(
    _Kind.project,
    'orchard-lane-housing',
    'Orchard Lane housing',
    'Twenty-four homes around a shared garden. On site since September.',
    by: 'Ada Ferreira',
    days: 2,
  ),
  _Item(
    _Kind.document,
    'site-survey',
    'Harbour Street site survey',
    'Levels, trees and drains, with the flood line from last winter marked on '
        'sheet 3.',
    place: _library,
    by: 'Ruben Castell',
    days: 3,
  ),
  _Item(
    _Kind.document,
    'cost-plan',
    'Stage 2 cost plan',
    'Repairs to the harbour wall went from £36,000 to £48,000 after the '
        'second survey.',
    place: _library,
    by: 'Ada Ferreira',
    days: 1,
  ),
  _Item(
    _Kind.document,
    'planning-statement',
    'Planning statement, draft 4',
    'The reading room faces the harbour, so the south windows need shading '
        'from May to August.',
    place: _library,
    by: 'Mina Okafor',
    days: 6,
  ),
  _Item(
    _Kind.document,
    'wind-study',
    'Wind and spray study',
    'Spray from the outer harbour reaches the entrance on about 40 days a '
        'year.',
    place: _terminal,
    by: 'Tomas Lindqvist',
    days: 40,
  ),
  _Item(
    _Kind.document,
    'meeting-notes',
    'Meeting notes, 14 November',
    'The harbour master wants the crane moved before the first ferry on '
        'Monday.',
    source: 'Comment',
    place: _terminal,
    by: 'Ada Ferreira',
    days: 24,
  ),
  _Item(
    _Kind.document,
    'lighting-study',
    'Reading room lighting study',
    'Three options for the ceiling, measured at desk height at four in the '
        'afternoon.',
    place: _library,
    by: 'Tomas Lindqvist',
    days: 12,
  ),
  _Item(
    _Kind.document,
    'fee-proposal',
    'Harbour Street fee proposal',
    'Fees for stages 1 to 4, agreed with the client and closed.',
    place: _library,
    by: 'Mina Okafor',
    days: 400,
    archived: true,
  ),
  _Item(
    _Kind.message,
    'message-ruben',
    'Ruben Castell in Site team',
    'Deliveries go through the harbour gate this week, the street side is '
        'closed.',
    by: 'Ruben Castell',
    days: 0,
  ),
  _Item(
    _Kind.message,
    'message-ada',
    'Ada Ferreira to you',
    'Can you check the harbour wall figure before I send the cost plan out?',
    by: 'Ada Ferreira',
    days: 1,
  ),
  _Item(
    _Kind.message,
    'message-tomas',
    'Tomas Lindqvist in Ferry terminal',
    'The harbour office asked for one more drawing of the ramp.',
    by: 'Tomas Lindqvist',
    days: 5,
  ),
  _Item(
    _Kind.message,
    'message-mina',
    'Mina Okafor in Harbour Street library',
    'Draft 4 is ready to read. Comments by Thursday, please.',
    by: 'Mina Okafor',
    days: 12,
  ),
  _Item(
    _Kind.message,
    'message-orchard',
    'Ada Ferreira in Orchard Lane housing',
    'The bricks arrive on Tuesday morning, two pallets short.',
    by: 'Ada Ferreira',
    days: 2,
  ),
  _Item(
    _Kind.person,
    'mina-okafor',
    'Mina Okafor',
    'Project lead, Harbour Street library',
    place: 'Marram Studio',
  ),
  _Item(
    _Kind.person,
    'joana-brandt',
    'Joana Brandt',
    'Harbour master, North quay ferry terminal',
    place: 'Outside contact',
  ),
  _Item(
    _Kind.person,
    'ruben-castell',
    'Ruben Castell',
    'Site architect',
    place: 'Marram Studio',
  ),
  _Item(
    _Kind.person,
    'ada-ferreira',
    'Ada Ferreira',
    'Cost consultant',
    place: 'Marram Studio',
  ),
  _Item(
    _Kind.person,
    'tomas-lindqvist',
    'Tomas Lindqvist',
    'Architect',
    place: 'Marram Studio',
  ),
];

const _recentlyOpened = [
  'cost-plan',
  'harbour-street-library',
  'message-ruben',
];

/// A search service brings its own; this one knows three.
const _spellings = {
  'harbor': 'harbour',
  'libary': 'library',
  'lightning': 'lighting',
};

/* -------------------------------------------------------------- search ---- */

const _page = 10;
const _recentMax = 5;

enum _Sort {
  best('Best match'),
  newest('Newest first'),
  name('Name, A to Z');

  const _Sort(this.label);

  final String label;
}

/// The least age in days, and what it is called.
const _updated = {
  null: 'Any time',
  7: 'Past week',
  30: 'Past month',
  365: 'Past year',
};

class _Filters {
  const _Filters({this.days, this.people = const {}, this.archived = false});

  final int? days;
  final Set<String> people;
  final bool archived;

  int get count => (days == null ? 0 : 1) + people.length + (archived ? 1 : 0);

  _Filters since(int? days) =>
      _Filters(days: days, people: people, archived: archived);

  _Filters from(String name, {required bool chosen}) => _Filters(
    days: days,
    people: chosen ? {...people, name} : people.difference({name}),
    archived: archived,
  );

  _Filters withArchive(bool archived) =>
      _Filters(days: days, people: people, archived: archived);

  bool passes(_Item item) {
    if (item.archived && !archived) return false;
    if (days case final days?) {
      if ((item.days ?? days + 1) > days) return false;
    }
    return people.isEmpty || people.contains(item.by);
  }
}

typedef _Match = ({_Item item, int score});

List<String> _terms(String query) =>
    RefractionHighlightText.splitQuery(query.toLowerCase());

/// 0 when a term is missing; a match in the title counts three times one in
/// the text.
int _score(_Item item, List<String> terms) {
  final title = item.title.toLowerCase();
  final text = item.excerpt.toLowerCase();
  var sum = 0;
  for (final term in terms) {
    final points =
        (title.contains(term) ? 3 : 0) + (text.contains(term) ? 1 : 0);
    if (points == 0) return 0;
    sum += points;
  }
  return sum;
}

List<_Match> _find(String query) {
  final terms = _terms(query);
  return [
    for (final item in _items)
      if (_score(item, terms) case final score when score > 0)
        (item: item, score: score),
  ];
}

/// Other searches that do find something: the words spelled right, then each
/// word alone.
List<({String query, int count})> _suggestionsFor(String query) {
  final terms = _terms(query);
  final spelled = [for (final term in terms) _spellings[term] ?? term];
  return [
    for (final suggestion in {spelled.join(' '), ...spelled})
      if (suggestion != terms.join(' '))
        (
          query: suggestion,
          count: _find(
            suggestion,
          ).where((match) => const _Filters().passes(match.item)).length,
        ),
  ].where((suggestion) => suggestion.count > 0).take(3).toList();
}

String _ago(int days) => switch (days) {
  0 => 'Today',
  1 => 'Yesterday',
  < 14 => '$days days ago',
  < 60 => '${days ~/ 7} weeks ago',
  < 365 => '${days ~/ 30} months ago',
  _ => 'Over a year ago',
};

String _results(int count) => '$count ${count == 1 ? 'result' : 'results'}';

/* -------------------------------------------------------------- screen ---- */

/// What the screen has to show.
enum SearchLayoutState {
  /// The results are there.
  ready,

  /// The first results are on their way.
  loading,

  /// Nobody has typed yet.
  empty,

  /// The results did not load.
  error,
}

/// Results across projects, documents, messages and people, in one ranked
/// list.
class SearchLayout extends StatelessWidget {
  /// What the screen has to show.
  final SearchLayoutState state;

  /// Called with the address of the result a person wants to open.
  final ValueChanged<String>? onOpen;

  /// Creates the screen.
  const SearchLayout({
    super.key,
    this.state = SearchLayoutState.ready,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) =>
      _SearchScreen(key: ValueKey(state), state: state, onOpen: onOpen);
}

class _SearchScreen extends StatefulWidget {
  const _SearchScreen({super.key, required this.state, required this.onOpen});

  final SearchLayoutState state;
  final ValueChanged<String>? onOpen;

  @override
  State<_SearchScreen> createState() => _SearchScreenState();
}

// In a product the query, the kind, the filters and the sort belong in the
// route, so that a search can be shared and Back returns to it. Give the field
// the focus when the page opens without a query. Ask the server 200 ms after
// the last key, and keep the old results on the screen until the new ones are
// there.
class _SearchScreenState extends State<_SearchScreen> {
  late final _query = TextEditingController(
    text: widget.state == SearchLayoutState.empty ? '' : 'harbour',
  );
  final _field = FocusNode();
  final _scroll = ScrollController();

  /// The sheet has a route of its own, and changes with these too.
  final _filters = ValueNotifier(const _Filters());
  _Kind? _kind;
  _Sort _sort = _Sort.best;
  int _limit = _page;
  List<String> _recent = ['harbour', 'cost plan', 'lighting', 'mina okafor'];
  late bool _failed = widget.state == SearchLayoutState.error;

  String get _words => _query.text.trim();
  bool get _loading => widget.state == SearchLayoutState.loading;

  @override
  void initState() {
    super.initState();
    _filters.addListener(() => setState(() => _limit = _page));
    FocusManager.instance.addEarlyKeyEventHandler(_onKey);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    _query.dispose();
    _field.dispose();
    _scroll.dispose();
    _filters.dispose();
    super.dispose();
  }

  /// "/" goes to the field from anywhere on the page.
  KeyEventResult _onKey(KeyEvent event) {
    if (event.character != '/' ||
        _field.hasFocus ||
        ModalRoute.isCurrentOf(context) == false) {
      return KeyEventResult.ignored;
    }
    _query.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _query.text.length,
    );
    _field.requestFocus();
    return KeyEventResult.handled;
  }

  void _changeQuery(String query) => setState(() {
    if (_query.text != query) _query.text = query;
    _limit = _page;
  });

  void _clearQuery() {
    _changeQuery('');
    _field.requestFocus();
  }

  void _remember(String search) {
    if (search.isEmpty) return;
    setState(
      () => _recent = [
        search,
        ..._recent.where(
          (other) => other.toLowerCase() != search.toLowerCase(),
        ),
      ].take(_recentMax).toList(),
    );
  }

  /// Runs a search that was offered, and puts the keyboard of a phone away.
  void _run(String query) {
    _changeQuery(query);
    _remember(query);
    _field.unfocus();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _open(_Item item) {
    _remember(_words);
    widget.onOpen?.call('/${item.kind.name}/${item.id}');
  }

  List<_Item> _shown(List<_Match> found, _Filters filters) {
    int age(_Match match) => match.item.days ?? 1 << 30;
    // The place in the list breaks ties, as List.sort does not keep it.
    final ranked =
        found.indexed
            .where((entry) => filters.passes(entry.$2.item))
            .where((entry) => _kind == null || entry.$2.item.kind == _kind)
            .toList()
          ..sort((a, b) {
            final (placeA, matchA) = a;
            final (placeB, matchB) = b;
            final order = switch (_sort) {
              _Sort.name => matchA.item.title.compareTo(matchB.item.title),
              _Sort.best => matchB.score.compareTo(matchA.score),
              _Sort.newest => 0,
            };
            if (order != 0) return order;
            final younger = age(matchA).compareTo(age(matchB));
            return younger != 0 ? younger : placeA.compareTo(placeB);
          });
    return [for (final (_, match) in ranked) match.item];
  }

  void _openFilters({required bool phone}) {
    final height = RefractionButtonStyle(
      height: context.refractionTheme.controlHeightLg,
    );
    RefractionSheet.show<void>(
      context: context,
      side: phone ? RefractionSheetSide.bottom : RefractionSheetSide.right,
      height: phone ? MediaQuery.sizeOf(context).height * 0.85 : null,
      title: const Text('Filters'),
      description: const Text('The results change as you choose.'),
      content: _Refinements(filters: _filters, touch: true),
      actions: [
        ValueListenableBuilder(
          valueListenable: _filters,
          builder: (context, filters, _) => filters.count == 0
              ? const SizedBox.shrink()
              : RefractionButton(
                  variant: RefractionButtonVariant.ghost,
                  style: height,
                  onPressed: _clearFilters,
                  child: const Text('Clear filters'),
                ),
        ),
        ValueListenableBuilder(
          valueListenable: _filters,
          builder: (context, filters, _) {
            final count = _shown(_find(_words), filters).length;
            return RefractionButton(
              style: height,
              onPressed: () => Navigator.of(context).pop(),
              child: Text(count == 0 ? 'Close' : 'Show ${_results(count)}'),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Scaffold(
      backgroundColor: theme.colors.background,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Column(
              children: [
                _header(theme, width),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: EdgeInsets.only(
                      top: theme.spacingXl,
                      bottom: theme.spacingXl * 2,
                    ),
                    child: _frame(
                      theme,
                      width,
                      outset: theme.spacingMd,
                      child: _body(theme, width),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The same edges for the header and for the page under it. The page begins
  /// [outset] further out, see [_Inset].
  Widget _frame(
    RefractionThemeData theme,
    double width, {
    double outset = 0,
    required Widget child,
  }) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1152),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: (width < 640 ? theme.gutter : theme.spacingXl) - outset,
        ),
        child: child,
      ),
    ),
  );

  Widget _header(RefractionThemeData theme, double width) => Container(
    height: 64,
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: theme.colors.border,
          width: theme.borderWidth,
        ),
      ),
    ),
    child: _frame(
      theme,
      width,
      child: Row(
        children: [
          if (width >= 1024) ...[
            SizedBox(
              width: _filterWidth,
              child: Text(
                'Marram Studio',
                overflow: TextOverflow.ellipsis,
                style: theme.resolvedTypography.body.copyWith(
                  color: theme.colors.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: _columnGap),
          ],
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _resultsWidth),
                child: _searchField(theme, width),
              ),
            ),
          ),
          if (width >= 640) ...[
            SizedBox(width: theme.spacingLg),
            Semantics(
              label: 'Signed in as Mina Okafor',
              excludeSemantics: true,
              child: const RefractionAvatar(fallbackText: 'MO', size: 32),
            ),
          ],
        ],
      ),
    ),
  );

  Widget _searchField(RefractionThemeData theme, double width) => Semantics(
    label: 'Search projects, documents, messages and people',
    child: RefractionInput(
      controller: _query,
      focusNode: _field,
      placeholder: 'Search projects, documents, messages, people',
      leadingIcon: const Icon(Icons.search),
      onChanged: _changeQuery,
      onSubmitted: (_) => _remember(_words),
      style: RefractionInputStyle(
        height: theme.controlHeightLg,
        textStyle: const TextStyle(fontSize: 16),
        padding: EdgeInsetsDirectional.only(
          start: theme.spacingMd,
          end: _query.text.isEmpty ? theme.spacingMd : 0,
        ),
      ),
      suffix: _query.text.isNotEmpty
          ? RefractionIconButton(
              icon: const Icon(Icons.close),
              label: 'Clear search',
              size: RefractionIconButtonSize.sm,
              showTooltip: false,
              onPressed: _clearQuery,
            )
          : width >= 1024
          ? const ExcludeSemantics(
              child: RefractionKeycap(
                legend: Text('/'),
                size: RefractionKeycapSize.sm,
              ),
            )
          : null,
    ),
  );

  Widget _body(RefractionThemeData theme, double width) {
    final before = _words.isEmpty;
    final main = Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: _resultsWidth + 2 * theme.spacingMd,
        ),
        child: _main(theme, width),
      ),
    );
    if (width < 1024) return main;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _columnGap - 2 * theme.spacingMd,
      children: [
        SizedBox(
          width: _filterWidth + 2 * theme.spacingMd,
          child: before
              ? null
              : _Inset(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: theme.spacingLg,
                    children: [
                      _SectionHeading(
                        'Filters',
                        action: _filters.value.count == 0
                            ? null
                            : ('Clear filters', _clearFilters),
                      ),
                      _Refinements(filters: _filters),
                    ],
                  ),
                ),
        ),
        Expanded(child: main),
      ],
    );
  }

  void _clearFilters() => _filters.value = const _Filters();

  Widget _main(RefractionThemeData theme, double width) {
    final type = theme.resolvedTypography;
    final before = _words.isEmpty;
    final results = !before && !_loading && !_failed;
    final filters = _filters.value;

    final found = _find(_words);
    // Archived things are left out until somebody asks for them, so they are
    // not in the total.
    final total = found
        .where((match) => !match.item.archived || filters.archived)
        .length;
    final refined = found.where((match) => filters.passes(match.item)).toList();
    final shown = _shown(found, filters);

    final status = before
        ? 'Projects, documents, messages and people in Marram Studio'
        : _loading
        ? 'Searching…'
        : _failed
        ? ''
        : shown.length == total
        ? _results(total)
        : '${shown.length} of ${_results(total)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Inset(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                headingLevel: 1,
                child: Text(
                  before ? 'Search' : 'Results for “$_words”',
                  style: type.title.copyWith(color: theme.colors.foreground),
                ),
              ),
              SizedBox(height: theme.spacingXs),
              Semantics(
                liveRegion: true,
                child: Text(
                  status,
                  style: type.body.copyWith(
                    color: theme.colors.mutedForeground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (before)
          Padding(
            padding: EdgeInsets.only(top: theme.spacingXl),
            child: _BeforeTyping(
              recent: _recent,
              onRun: _run,
              onRemove: (gone) => setState(
                () => _recent = [
                  for (final other in _recent)
                    if (other != gone) other,
                ],
              ),
              onClear: () => setState(() => _recent = []),
              onOpen: _open,
            ),
          )
        else ...[
          SizedBox(height: theme.spacingLg),
          _Inset(
            child: _controls(
              theme,
              width,
              counts: results
                  ? {
                      null: refined.length,
                      for (final kind in _Kind.values)
                        kind: refined
                            .where((match) => match.item.kind == kind)
                            .length,
                    }
                  : null,
              sortable: results && shown.length > 1,
            ),
          ),
          SizedBox(height: theme.spacingLg),
          if (_loading)
            const _Inset(child: _LoadingRows())
          else if (_failed)
            Semantics(
              liveRegion: true,
              child: RefractionEmptyState(
                icon: const Icon(Icons.warning_amber_rounded),
                tone: RefractionEmptyStateTone.danger,
                title: const Text('Results could not be loaded'),
                description: const Text(
                  'Your words and filters are still here. Check your '
                  'connection and try again.',
                ),
                actions: [
                  RefractionButton(
                    variant: RefractionButtonVariant.outline,
                    onPressed: () => setState(() => _failed = false),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            )
          else if (shown.isEmpty)
            _noResults(hidden: total, archived: found.length - total)
          else
            _list(theme, shown, phone: width < 640),
        ],
      ],
    );
  }

  Widget _controls(
    RefractionThemeData theme,
    double width, {
    required Map<_Kind?, int>? counts,
    required bool sortable,
  }) {
    final wide = width >= 1024;
    String label(_Kind? kind) {
      final name = kind?.many ?? 'All';
      return counts == null ? name : '$name ${counts[kind]}';
    }

    final kinds = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Semantics(
        label: 'Kind',
        container: true,
        explicitChildNodes: true,
        // A null value would leave the control to choose for itself.
        child: RefractionSegmentedControl<String>(
          value: _kind?.name ?? 'all',
          onChanged: (name) => setState(() {
            _kind = _Kind.values.where((kind) => kind.name == name).firstOrNull;
            _limit = _page;
          }),
          style: wide
              ? null
              : RefractionSegmentedControlStyle(
                  segmentHeight: theme.controlHeightLg,
                ),
          items: [
            for (final kind in [null, ..._Kind.values])
              RefractionSegmentedControlItem(
                value: kind?.name ?? 'all',
                label: label(kind),
              ),
          ],
        ),
      ),
    );

    final sort = SizedBox(
      width: wide ? 152 : 168,
      child: Semantics(
        label: 'Sort by',
        child: RefractionSelect<_Sort>(
          value: _sort,
          size: wide ? null : RefractionSelectSize.lg,
          disabled: !sortable,
          onChanged: (sort) => setState(() {
            _sort = sort ?? _Sort.best;
            _limit = _page;
          }),
          items: [
            for (final sort in _Sort.values)
              DropdownMenuItem(value: sort, child: Text(sort.label)),
          ],
        ),
      ),
    );

    if (wide) {
      return Row(
        spacing: theme.spacingMd,
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: kinds,
            ),
          ),
          sort,
        ],
      );
    }

    final active = _filters.value.count;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacingMd,
      children: [
        Align(alignment: AlignmentDirectional.centerStart, child: kinds),
        // With larger text the two do not fit beside each other.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: theme.spacingSm,
          runSpacing: theme.spacingSm,
          children: [
            IntrinsicWidth(
              child: RefractionButton(
                variant: RefractionButtonVariant.outline,
                semanticLabel: active == 0 ? null : 'Filters, $active on',
                style: RefractionButtonStyle(height: theme.controlHeightLg),
                onPressed: () => _openFilters(phone: width < 768),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: theme.spacingSm,
                  children: [
                    const Icon(Icons.filter_list, size: 16),
                    const Text('Filters'),
                    if (active > 0)
                      RefractionBadge(
                        variant: RefractionBadgeVariant.secondary,
                        child: Text('$active'),
                      ),
                  ],
                ),
              ),
            ),
            sort,
          ],
        ),
      ],
    );
  }

  Widget _list(
    RefractionThemeData theme,
    List<_Item> shown, {
    required bool phone,
  }) {
    final more = RefractionButton(
      variant: RefractionButtonVariant.outline,
      size: phone ? RefractionButtonSize.lg : RefractionButtonSize.defaultSize,
      onPressed: () => setState(() => _limit += _page),
      child: Text('Show ${(shown.length - _limit).clamp(0, _page)} more'),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacingLg,
      children: [
        _ResultList(
          items: shown.take(_limit).toList(),
          terms: _terms(_words),
          showKind: _kind == null,
          onOpen: _open,
        ),
        if (shown.length > _limit)
          _Inset(
            child: phone
                ? more
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: IntrinsicWidth(child: more),
                  ),
          ),
      ],
    );
  }

  /// [hidden] match the words and are held back by the filters or the kind;
  /// [archived] more match in the archive.
  Widget _noResults({required int hidden, required int archived}) {
    RefractionButton button(String label, VoidCallback onPressed) =>
        RefractionButton(
          variant: RefractionButtonVariant.outline,
          onPressed: onPressed,
          child: Text(label),
        );
    // Shows all kinds, with these filters.
    void widen(_Filters filters) {
      setState(() => _kind = null);
      _filters.value = filters;
    }

    if (hidden > 0) {
      // The chosen kind, when it is all that holds them back.
      final kind = _filters.value.count == 0 ? _kind : null;
      return RefractionEmptyState(
        icon: Icon(kind?.icon ?? Icons.filter_list),
        title: Text(
          kind == null
              ? 'Nothing matches with these filters'
              : 'No ${kind.many.toLowerCase()} match “$_words”',
        ),
        description: Text(
          '“$_words” has ${_results(hidden)} '
          '${kind == null ? 'without them' : 'of other kinds'}.',
        ),
        actions: [
          button(
            kind == null ? 'Clear filters' : 'Show all kinds',
            () => widen(const _Filters()),
          ),
        ],
      );
    }
    if (archived > 0) {
      return RefractionEmptyState(
        icon: const Icon(Icons.search),
        title: Text('Only the archive matches “$_words”'),
        description: Text(
          '${_results(archived)} ${archived == 1 ? 'is' : 'are'} archived and '
          'left out until you ask.',
        ),
        actions: [
          button(
            'Include archived',
            () => widen(const _Filters(archived: true)),
          ),
        ],
      );
    }
    final suggestions = _suggestionsFor(_words);
    return RefractionEmptyState(
      icon: const Icon(Icons.search),
      title: Text('Nothing matches “$_words”'),
      description: Text(
        suggestions.isEmpty
            ? 'Check the spelling, or use fewer words. Things you cannot open '
                  'are not listed here.'
            : 'These searches do find something:',
      ),
      actions: [
        if (suggestions.isEmpty) button('Clear search', _clearQuery),
        for (final (:query, :count) in suggestions)
          button('$query, ${_results(count)}', () => _run(query)),
      ],
    );
  }
}

const double _filterWidth = 224;
const double _columnGap = 40;
const double _resultsWidth = 768;

/// A heading over a part of the page, with the one thing to do to all of it.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text, {this.action});

  final String text;
  final (String, VoidCallback)? action;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: theme.controlHeightSm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              headingLevel: 2,
              child: Text(
                text,
                style: theme.resolvedTypography.body.copyWith(
                  color: theme.colors.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (action case (final label, final onPressed))
            IntrinsicWidth(
              child: RefractionButton(
                variant: RefractionButtonVariant.ghost,
                size: RefractionButtonSize.sm,
                onPressed: onPressed,
                child: Text(label),
              ),
            ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------------- filters ---- */

class _Refinements extends StatelessWidget {
  const _Refinements({required this.filters, this.touch = false});

  final ValueNotifier<_Filters> filters;

  /// Rows 44 high, for a finger.
  final bool touch;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final row = touch ? theme.controlHeightLg : theme.controlHeightSm;
    final line = theme.resolvedTypography.body;
    final lineHeight = line.fontSize! * (line.height ?? 1.4);

    Widget group(String name, Widget child) => Semantics(
      label: name,
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacingXs,
        children: [
          ExcludeSemantics(
            child: Text(
              name,
              style: line.copyWith(
                color: theme.colors.foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          child,
        ],
      ),
    );

    return ValueListenableBuilder(
      valueListenable: filters,
      builder: (context, now, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacingXl,
        children: [
          group(
            'Updated',
            Padding(
              // The rows of the group are as high as their text.
              padding: EdgeInsets.symmetric(vertical: (row - lineHeight) / 2),
              child: RefractionRadioGroup<int?>(
                groupValue: now.days,
                onChanged: (days) => filters.value = now.since(days),
                style: RefractionRadioGroupStyle(
                  gap: theme.spacingSm,
                  itemGap: row - lineHeight,
                  textStyle: const TextStyle(fontWeight: FontWeight.w400),
                ),
                items: [
                  for (final MapEntry(key: days, value: label)
                      in _updated.entries)
                    RefractionRadioItem(value: days, label: label),
                ],
              ),
            ),
          ),
          group(
            'From',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final name in _people)
                  _CheckRow(
                    label: name,
                    height: row,
                    value: now.people.contains(name),
                    onChanged: (chosen) =>
                        filters.value = now.from(name, chosen: chosen),
                  ),
              ],
            ),
          ),
          group(
            'Archive',
            _CheckRow(
              label: 'Include archived',
              height: row,
              value: now.archived,
              onChanged: (chosen) => filters.value = now.withArchive(chosen),
            ),
          ),
        ],
      ),
    );
  }
}

/// A checkbox whose whole row answers to a press.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.label,
    required this.height,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double height;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return MergeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Row(
            spacing: theme.spacingSm,
            children: [
              RefractionCheckbox(
                value: value,
                onChanged: (next) => onChanged(next ?? false),
              ),
              Expanded(
                child: Text(
                  label,
                  style: theme.resolvedTypography.body.copyWith(
                    color: theme.colors.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------- results ---- */

class _ResultList extends StatelessWidget {
  const _ResultList({
    required this.items,
    required this.onOpen,
    this.terms = const [],
    this.showKind = true,
  });

  final List<_Item> items;
  final ValueChanged<_Item> onOpen;
  final List<String> terms;

  /// Off while one kind is chosen, as every row is then the same.
  final bool showKind;

  @override
  Widget build(BuildContext context) => RefractionListItemGroup(
    kind: RefractionListKind.navigation,
    style: RefractionListItemStyle(
      padding: EdgeInsets.all(context.refractionTheme.spacingMd),
    ),
    children: [for (final item in items) _row(context, item)],
  );

  Widget _row(BuildContext context, _Item item) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final mark = TextStyle(
      backgroundColor: colors.warning.withValues(alpha: 0.28),
      color: colors.foreground,
    );
    final facts = [
      if (showKind) item.kind.one,
      ?item.place,
      // A message has its author in the title.
      if (item.kind != _Kind.message) ?item.by,
      if (item.archived) 'Archived',
      if (item.days case final days?) _ago(days),
    ];

    return RefractionListItem(
      key: ValueKey(item.id),
      onTap: () => onOpen(item),
      leading: _KindMark(item),
      title: RefractionHighlightText(
        item.title,
        terms: terms,
        style: const TextStyle(fontSize: 16),
        markStyle: mark.copyWith(fontWeight: FontWeight.w600),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RefractionHighlightText(
            item.source == null
                ? item.excerpt
                : '${item.source}: ${item.excerpt}',
            terms: terms,
            markStyle: mark.copyWith(fontWeight: FontWeight.w500),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: theme.spacingXs),
          Text(
            facts.join(' · '),
            maxLines: 2,
            style: type.caption.copyWith(color: colors.mutedForeground),
          ),
        ],
      ),
    );
  }
}

/// Everything beside the lists. Their rows have this much padding of their own,
/// so that what is in them lines up with the rest of the page and only the fill
/// under the pointer sticks out.
class _Inset extends StatelessWidget {
  const _Inset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: context.refractionTheme.spacingMd,
    ),
    child: child,
  );
}

class _KindMark extends StatelessWidget {
  const _KindMark(this.item);

  final _Item item;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return ExcludeSemantics(
      child: item.kind == _Kind.person
          ? RefractionAvatar(
              size: 40,
              fallbackText: [
                for (final name in item.title.split(' ')) name[0],
              ].join(),
            )
          : Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.colors.muted,
                borderRadius: BorderRadius.circular(theme.radiusMd),
              ),
              child: Icon(
                item.kind.icon,
                size: 20,
                color: theme.colors.mutedForeground,
              ),
            ),
    );
  }
}

class _LoadingRows extends StatelessWidget {
  const _LoadingRows();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    Widget line(double share) => FractionallySizedBox(
      widthFactor: share,
      child: const RefractionSkeleton(shape: SkeletonShape.text, height: 12),
    );
    // The line under the heading says that the search is running.
    return ExcludeSemantics(
      child: Column(
        children: [
          for (final share in [0.58, 0.42, 0.66, 0.5, 0.38, 0.61])
            Padding(
              padding: EdgeInsets.symmetric(vertical: theme.spacingMd),
              child: Row(
                spacing: theme.spacingMd,
                children: [
                  const RefractionSkeleton(width: 40, height: 40),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: theme.spacingSm,
                      children: [line(share), line(0.92), line(0.3)],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/* ------------------------------------------------------- before typing ---- */

class _BeforeTyping extends StatelessWidget {
  const _BeforeTyping({
    required this.recent,
    required this.onRun,
    required this.onRemove,
    required this.onClear,
    required this.onOpen,
  });

  final List<String> recent;
  final ValueChanged<String> onRun;
  final ValueChanged<String> onRemove;
  final VoidCallback onClear;
  final ValueChanged<_Item> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Inset(
          child: _SectionHeading(
            'Recent searches',
            action: recent.isEmpty ? null : ('Clear all', onClear),
          ),
        ),
        if (recent.isEmpty)
          _Inset(
            child: Text(
              'Searches you run show up here.',
              style: theme.resolvedTypography.body.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          )
        else
          RefractionListItemGroup(
            kind: RefractionListKind.navigation,
            children: [
              for (final query in recent)
                RefractionListItem(
                  key: ValueKey(query),
                  density: RefractionListItemDensity.compact,
                  leading: Icon(
                    Icons.history,
                    size: 16,
                    color: theme.colors.mutedForeground,
                  ),
                  title: Text(query),
                  onTap: () => onRun(query),
                  action: RefractionIconButton(
                    icon: const Icon(Icons.close),
                    label: 'Remove “$query” from recent searches',
                    size: RefractionIconButtonSize.sm,
                    showTooltip: false,
                    onPressed: () => onRemove(query),
                  ),
                ),
            ],
          ),
        SizedBox(height: theme.spacingXl),
        const _Inset(child: _SectionHeading('Recently opened')),
        _ResultList(
          items: [
            for (final id in _recentlyOpened)
              _items.firstWhere((item) => item.id == id),
          ],
          onOpen: onOpen,
        ),
      ],
    );
  }
}
