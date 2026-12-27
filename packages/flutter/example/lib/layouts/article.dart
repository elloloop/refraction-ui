import 'dart:async';

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the screen has to show.
enum ArticleLayoutState {
  /// The article is there.
  ready,

  /// The title is known, the text is on its way.
  loading,

  /// There is no article at this address.
  empty,

  /// The text did not load; the navigation did.
  error,
}

/// From this width on, the section navigation has a column of its own.
const _navigationFrom = 1024.0;

/// From this width on, so have the contents.
const _contentsFrom = 1280.0;

const _headerHeight = 56.0;
const _navigationWidth = 256.0;
const _contentsWidth = 224.0;

/// Some 70 characters of text of 16.
const _textWidth = 576.0;

/// A heading is being read once it is above this part of the window.
const _readingLine = 0.2;

/// How long the sample takes to load after "Try again".
const _reloadTime = Duration(milliseconds: 900);

typedef _Page = ({String path, String title, String about});

/// Every page of the docs, in reading order.
const List<({String title, List<_Page> pages})> _sections = [
  (
    title: 'Start here',
    pages: [
      (
        path: '/start/quickstart',
        title: 'Quickstart',
        about: 'Take a first test payment in ten minutes',
      ),
      (
        path: '/start/api-keys',
        title: 'API keys',
        about: 'Create, limit and replace the keys of your account',
      ),
      (
        path: '/start/test-mode',
        title: 'Test mode',
        about: 'Card numbers that succeed, fail or ask for a code',
      ),
    ],
  ),
  (
    title: 'Payments',
    pages: [
      (
        path: '/payments/take',
        title: 'Take a payment',
        about: 'Create an order and show the payment form',
      ),
      (
        path: '/payments/refund',
        title: 'Refund a payment',
        about: 'Give back all or part of a payment',
      ),
      (
        path: '/payments/webhooks',
        title: 'Receive events with webhooks',
        about: 'Learn on your server that something happened',
      ),
      (
        path: '/payments/payouts',
        title: 'Match payouts to orders',
        about: 'See which orders a bank transfer is made of',
      ),
    ],
  ),
  (
    title: 'Reference',
    pages: [
      (
        path: '/reference/events',
        title: 'Event types',
        about: 'Every event, with an example of its data',
      ),
      (
        path: '/reference/errors',
        title: 'Errors',
        about: 'What each code means and what to do about it',
      ),
      (
        path: '/reference/limits',
        title: 'Rate limits',
        about: 'How many requests an account can make',
      ),
    ],
  ),
];

final List<_Page> _pages = [for (final section in _sections) ...section.pages];
final int _current = _pages.indexWhere(
  (page) => page.path == '/payments/webhooks',
);
final _Page _article = _pages[_current];

const _mostRead = {'/start/quickstart', '/payments/take', '/reference/events'};

/// The headings of the article, which the text, the contents and the search
/// share.
const _headings = [
  RefractionTocItem(id: 'before-you-start', text: 'Before you start'),
  RefractionTocItem(id: 'how', text: 'How an event reaches you'),
  RefractionTocItem(id: 'create', text: 'Create an endpoint'),
  RefractionTocItem(
    id: 'five-seconds',
    text: 'Answer within five seconds',
    level: 3,
  ),
  RefractionTocItem(id: 'verify', text: 'Verify the signature'),
  RefractionTocItem(id: 'retries', text: 'Retries and order'),
  RefractionTocItem(id: 'twice', text: 'Handle the same event twice', level: 3),
  RefractionTocItem(id: 'test', text: 'Test on your computer'),
  RefractionTocItem(id: 'go-live', text: 'Go live'),
];

const _retries = [
  ('1', 'none', 'at once'),
  ('2', '1 minute', '1 min'),
  ('3', '10 minutes', '11 min'),
  ('4', '1 hour', '1 h 11 min'),
  ('5', '6 hours', '7 h 11 min'),
];

const _serverCode = '''
import express from 'express'
import { readEvent } from './events.js'
import { queue } from './queue.js'

const app = express()
const rawBody = express.raw({ type: 'application/json' })

app.post('/webhooks', rawBody, async (request, response) => {
  const event = readEvent(request)
  if (!event) return response.sendStatus(400)

  await queue.add(event)
  response.sendStatus(200)
})

app.listen(3000)''';

const _signatureCode = '''
import { createHmac, timingSafeEqual } from 'node:crypto'

// Returns the event, or null when somebody else sent it.
export function readEvent(request) {
  const header = request.get('Larkspur-Signature') ?? ''
  const sent = Buffer.from(header, 'hex')
  const expected = createHmac('sha256', process.env.SIGNING_KEY)
    .update(request.body)
    .digest()

  if (sent.length !== expected.length) return null
  if (!timingSafeEqual(sent, expected)) return null
  return JSON.parse(request.body)
}''';

const _listenCommand = '''
larkspur listen --forward-to localhost:3000/webhooks
larkspur trigger order.paid''';

/// One long article of a product's documentation.
class ArticleLayout extends StatefulWidget {
  /// What the screen has to show.
  final ArticleLayoutState state;

  /// Called with the address of the page a person wants to open.
  final ValueChanged<String>? onOpen;

  /// Creates the screen.
  const ArticleLayout({
    super.key,
    this.state = ArticleLayoutState.ready,
    this.onOpen,
  });

  @override
  State<ArticleLayout> createState() => _ArticleLayoutState();
}

class _ArticleLayoutState extends State<ArticleLayout> {
  late ArticleLayoutState _state = widget.state;
  Timer? _reload;

  final _scroll = ScrollController();
  final _main = FocusNode(debugLabel: 'Article');
  final _window = GlobalKey();
  final _anchors = {for (final heading in _headings) heading.id: GlobalKey()};

  /// The heading of the section being read.
  final _reading = ValueNotifier<String?>(null);

  bool get _ready => _state == ArticleLayoutState.ready;

  String? get _path =>
      _state == ArticleLayoutState.empty ? null : _article.path;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_follow);
  }

  @override
  void didUpdateWidget(ArticleLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == oldWidget.state) return;
    _reload?.cancel();
    _state = widget.state;
  }

  @override
  void dispose() {
    _reload?.cancel();
    _scroll.dispose();
    _main.dispose();
    _reading.dispose();
    super.dispose();
  }

  /// Marks the last heading above the reading line. At the end of the page that
  /// is the last one, which a short section may never bring that far up.
  void _follow() {
    final window = _window.currentContext?.findRenderObject() as RenderBox?;
    if (window == null || !_ready) return;
    if (_scroll.position.extentAfter < 1) {
      _reading.value = _headings.last.id;
      return;
    }
    final line = window.size.height * _readingLine;
    String? reading;
    for (final heading in _headings) {
      final box =
          _anchors[heading.id]!.currentContext?.findRenderObject()
              as RenderBox?;
      if (box == null) return;
      if (box.localToGlobal(Offset.zero, ancestor: window).dy > line) break;
      reading = heading.id;
    }
    _reading.value = reading;
  }

  void _goTo(String heading) {
    final target = _anchors[heading]?.currentContext;
    if (target == null) return;
    final theme = context.refractionTheme;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : theme.motionDuration,
      curve: theme.motionCurve,
    );
  }

  void _open(String path) => widget.onOpen?.call(path);

  void _retry() {
    setState(() => _state = ArticleLayoutState.loading);
    _reload = Timer(
      _reloadTime,
      () => setState(() => _state = ArticleLayoutState.ready),
    );
  }

  /// The headings of this article, then the pages, that have every word.
  List<RefractionCommandDialogGroup> _find(String query) {
    final words = query.toLowerCase().split(RegExp(r'\s+'))
      ..removeWhere((word) => word.isEmpty);
    bool matches(String text) => words.every(text.toLowerCase().contains);

    // Before anything is typed, the pages are more use than the headings on
    // screen.
    final headings = [
      if (_ready && words.isNotEmpty)
        for (final heading in _headings)
          if (matches(heading.text))
            RefractionCommandDialogItem(
              id: '#${heading.id}',
              label: heading.text,
            ),
    ];
    final pages = [
      for (final page in _pages)
        if (matches('${page.title} ${page.about}'))
          RefractionCommandDialogItem(
            id: page.path,
            label: page.title,
            description: page.about,
          ),
    ];
    return [
      if (headings.isNotEmpty)
        RefractionCommandDialogGroup(heading: 'On this page', items: headings),
      if (pages.isNotEmpty)
        RefractionCommandDialogGroup(heading: 'Pages', items: pages),
    ];
  }

  void _choose(RefractionCommandDialogItem item) =>
      item.id.startsWith('#') ? _goTo(item.id.substring(1)) : _open(item.id);

  static const _searchWords = RefractionCommandDialogMessages(
    title: 'Search the docs',
    placeholder: 'Search the docs',
    empty: 'Nothing found. Try one word, or a word from an error message.',
  );

  void _search() => RefractionCommandDialog.show(
    context,
    onSearch: _find,
    onSelected: _choose,
    messages: _searchWords,
  );

  void _showNavigation() => RefractionSheet.show<void>(
    context: context,
    side: RefractionSheetSide.left,
    title: const Text('Larkspur Docs'),
    content: Builder(
      builder: (sheet) => _NavigationList(
        current: _path,
        onOpen: (path) {
          Navigator.of(sheet).pop();
          _open(path);
        },
      ),
    ),
  );

  void _showContents() => RefractionSheet.show<void>(
    context: context,
    side: RefractionSheetSide.bottom,
    // Room for most of the headings without scrolling.
    height: MediaQuery.sizeOf(context).height * 0.7,
    showDragHandle: true,
    title: const Text('On this page'),
    content: Builder(
      builder: (sheet) => Align(
        alignment: AlignmentDirectional.topStart,
        child: _Contents(
          reading: _reading,
          // Entries as high as a finger needs.
          entryPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 13,
          ),
          onChosen: (heading) {
            Navigator.of(sheet).pop();
            _goTo(heading);
          },
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return RefractionCommandDialog(
      onSearch: _find,
      onSelected: _choose,
      messages: _searchWords,
      child: Scaffold(
        backgroundColor: context.refractionColors.background,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(context, constraints.maxWidth),
                Expanded(child: _body(context, constraints.maxWidth)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, double width) {
    final theme = context.refractionTheme;
    final wide = width >= _navigationFrom;
    return Container(
      height: _headerHeight,
      padding: EdgeInsets.symmetric(
        horizontal: wide ? theme.spacingLg : theme.spacingXs,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colors.border)),
      ),
      child: Row(
        children: [
          RefractionSkipToContent(
            targetNode: _main,
            label: 'Skip to the article',
          ),
          if (!wide)
            RefractionIconButton(
              icon: const Icon(Icons.menu),
              label: 'Open the navigation',
              onPressed: _showNavigation,
            ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: RefractionButton(
                variant: RefractionButtonVariant.ghost,
                style: RefractionButtonStyle(
                  height: theme.controlHeightLg,
                  padding: EdgeInsets.symmetric(horizontal: theme.spacingSm),
                  textStyle: const TextStyle(fontWeight: FontWeight.w600),
                ),
                onPressed: () => _open('/'),
                child: const Text(
                  'Larkspur Docs',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          if (wide)
            _SearchField(onPressed: _search)
          else
            RefractionIconButton(
              icon: const Icon(Icons.search),
              label: 'Search the docs',
              onPressed: _search,
            ),
          if (_ready && width < _contentsFrom)
            RefractionButton(
              variant: RefractionButtonVariant.ghost,
              style: RefractionButtonStyle(
                height: theme.controlHeightLg,
                padding: EdgeInsets.symmetric(horizontal: theme.spacingMd),
              ),
              onPressed: _showContents,
              child: const Text('On this page'),
            ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, double width) {
    final theme = context.refractionTheme;
    final showContents = width >= _contentsFrom;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (width >= _navigationFrom)
          RefractionSidebar(
            width: _navigationWidth,
            currentPath: _path,
            onNavigate: _open,
            style: RefractionSidebarStyle(
              background: theme.colors.background,
              itemHeight: theme.controlHeightMd,
            ),
            sections: [
              for (final section in _sections)
                SidebarSection(
                  title: section.title,
                  items: [
                    for (final page in section.pages)
                      SidebarItem(label: page.title, href: page.path),
                  ],
                ),
            ],
          ),
        Expanded(
          child: Stack(
            key: _window,
            children: [
              // Under the contents as well, so that the scroll bar is at the
              // edge of the window.
              Positioned.fill(
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: EdgeInsetsDirectional.only(
                    end: showContents ? _contentsWidth : 0,
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                  child: Focus(focusNode: _main, child: _page(context, width)),
                ),
              ),
              if (_ready && showContents)
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  width: _contentsWidth,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 48,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: theme.spacingMd,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'On this page',
                            style: theme.resolvedTypography.label.copyWith(
                              color: theme.colors.foreground,
                            ),
                          ),
                        ),
                        _Contents(reading: _reading, onChosen: _goTo),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _page(BuildContext context, double width) {
    final phone = width < _navigationFrom;
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, phone ? 32 : 48, 16, 64),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _textWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _state == ArticleLayoutState.empty
                ? [_NotFound(onSearch: _search, onOpen: _open)]
                : [
                    RefractionBreadcrumbs(
                      onNavigate: _open,
                      items: const [
                        BreadcrumbItem(label: 'Docs', href: '/'),
                        BreadcrumbItem(label: 'Payments', href: '/payments'),
                        BreadcrumbItem(label: 'Webhooks'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // The navigation knows the title, so it is here before the
                    // text is.
                    _Title(_article.title),
                    const SizedBox(height: 16),
                    ...switch (_state) {
                      ArticleLayoutState.loading => const [_LoadingText()],
                      ArticleLayoutState.error => [
                        _LoadError(
                          onRetry: _retry,
                          onStatus: () => _open('/status'),
                        ),
                      ],
                      _ => [
                        SelectionArea(
                          child: _ArticleText(
                            anchors: _anchors,
                            onOpen: _open,
                            onGoTo: _goTo,
                          ),
                        ),
                        const SizedBox(height: 28),
                        _ArticleEnd(onOpen: _open),
                      ],
                    },
                  ],
          ),
        ),
      ),
    );
  }
}

/// A button that looks like the field it opens.
class _SearchField extends StatelessWidget {
  final VoidCallback onPressed;

  const _SearchField({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final muted = context.refractionColors.mutedForeground;
    return RefractionButton(
      variant: RefractionButtonVariant.outline,
      semanticLabel: 'Search the docs',
      style: const RefractionButtonStyle(
        padding: EdgeInsets.symmetric(horizontal: 12),
      ),
      onPressed: onPressed,
      child: SizedBox(
        width: 232,
        child: Row(
          spacing: 8,
          children: [
            Icon(Icons.search, color: muted),
            Expanded(
              child: Text(
                'Search the docs',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: muted, fontWeight: FontWeight.w400),
              ),
            ),
            const Row(
              spacing: 4,
              children: [
                RefractionKeycap(
                  legend: RefractionKeyLegend('Mod'),
                  size: RefractionKeycapSize.sm,
                ),
                RefractionKeycap(
                  legend: RefractionKeyLegend('K'),
                  size: RefractionKeycapSize.sm,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The section navigation in its sheet.
class _NavigationList extends StatelessWidget {
  final String? current;
  final ValueChanged<String> onOpen;

  const _NavigationList({required this.current, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final section in _sections) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
            child: Semantics(
              header: true,
              child: Text(
                section.title,
                style: theme.resolvedTypography.label.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ),
          ),
          for (final page in section.pages)
            RefractionNavItem(
              label: page.title,
              selected: page.path == current,
              onTap: () => onOpen(page.path),
            ),
        ],
      ],
    );
  }
}

/// The headings, with a mark at the one being read.
class _Contents extends StatelessWidget {
  final ValueNotifier<String?> reading;
  final ValueChanged<String> onChosen;
  final EdgeInsetsGeometry? entryPadding;

  const _Contents({
    required this.reading,
    required this.onChosen,
    this.entryPadding,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: reading,
      builder: (context, heading, _) => RefractionTableOfContents(
        items: _headings,
        activeId: heading,
        onActiveIdChange: onChosen,
        style: RefractionTableOfContentsStyle(padding: entryPadding),
      ),
    );
  }
}

/// The one title of the page.
class _Title extends StatelessWidget {
  final String text;

  const _Title(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final phone = MediaQuery.sizeOf(context).width < 640;
    return Semantics(
      header: true,
      headingLevel: 1,
      child: Text(
        text,
        style: theme.resolvedTypography.display.copyWith(
          color: theme.colors.foreground,
          fontSize: phone ? 30 : 36,
        ),
      ),
    );
  }
}

/// The text of an article: 16 high, with lines far enough apart to follow.
TextStyle _readingStyle(BuildContext context) {
  final theme = context.refractionTheme;
  return theme.resolvedTypography.body.copyWith(
    color: theme.colors.foreground,
    fontSize: 16,
    height: 1.625,
  );
}

class _ArticleText extends StatelessWidget {
  final Map<String, GlobalKey> anchors;
  final ValueChanged<String> onOpen;
  final ValueChanged<String> onGoTo;

  const _ArticleText({
    required this.anchors,
    required this.onOpen,
    required this.onGoTo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final muted = theme.colors.mutedForeground;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'A webhook tells your server that something happened, such as an '
          'order being paid, within a few seconds. At the end of this guide '
          'your server receives events and can prove who sent them.',
          style: _readingStyle(context).copyWith(fontSize: 18, color: muted),
        ),
        const SizedBox(height: 16),
        Text(
          'Updated 12 May 2026 · 6 minutes to read',
          style: theme.resolvedTypography.body.copyWith(color: muted),
        ),
        const SizedBox(height: 24),
        const RefractionSeparator(),

        _heading('before-you-start'),
        const _Paragraph(
          'You need three things. All examples use test data, so no money '
          'moves.',
        ),
        _Item(
          '•',
          'An {keys} in test mode.',
          inline: {
            'keys': _TextLink(
              'API key',
              onPressed: () => onOpen('/start/api-keys'),
            ),
          },
        ),
        const _Item(
          '•',
          'A server that answers requests over HTTPS. The examples use Node 22 '
              'with Express, and any language works.',
        ),
        const _Item(
          '•',
          'A queue, or a table in your database, where work can wait.',
        ),

        _heading('how'),
        const _Paragraph(
          'When an order is paid, refunded or cancelled, we send a `POST` '
          'request to an address that you choose. Your server answers `200` to '
          'say that it has the event. Without that answer we send the event '
          'again.',
        ),
        const _Insert(child: _DeliveryFigure()),

        _heading('create'),
        _Paragraph(
          'An endpoint is one route on your server. It checks the event, puts '
          'it in your queue and answers. You write `readEvent` in {verify}.',
          inline: {
            'verify': _TextLink(
              'Verify the signature',
              onPressed: () => onGoTo('verify'),
            ),
          },
        ),
        const _Insert(
          child: RefractionCodeBlock(language: 'server.js', code: _serverCode),
        ),
        const _Paragraph(
          'Then add its address in the dashboard under **Developers**, '
          '**Webhooks**, and choose the events you want. Choose only those you '
          'use: each one is a request that your server has to answer.',
        ),

        _heading('five-seconds'),
        const _Paragraph(
          'Answer first and do the work afterwards. Sending a receipt or '
          'updating stock in the route itself is fine on a quiet day and too '
          'slow on a busy one.',
        ),
        const _Insert(
          child: RefractionCallout(
            variant: RefractionCalloutVariant.warning,
            title: 'A slow answer counts as no answer',
            description:
                'After 5 seconds we close the request and send the event '
                'again, even if your server was about to finish. The work is '
                'then done twice.',
          ),
        ),

        _heading('verify'),
        const _Paragraph(
          'Anybody can send a request to a public address. Each event from us '
          'has a signature in the `Larkspur-Signature` header, made with a key '
          'that only you and we have. Compute it yourself and compare the two.',
        ),
        const _Insert(
          child: RefractionCodeBlock(
            language: 'events.js',
            code: _signatureCode,
          ),
        ),
        const _Insert(
          child: RefractionCallout(
            variant: RefractionCalloutVariant.info,
            title: 'Use the body exactly as it arrived',
            description:
                'Most frameworks turn the body into an object before your code '
                'sees it. Written out again, it has other spaces, and the '
                'signature never matches.',
          ),
        ),

        _heading('retries'),
        const _Paragraph(
          'An event that gets no `200` is sent up to five times over about '
          'seven hours.',
        ),
        _Insert(
          child: RefractionTable(
            semanticLabel: 'Attempts to send an event',
            columns: const [
              RefractionTableColumn(label: 'Attempt'),
              RefractionTableColumn(label: 'Wait before it'),
              RefractionTableColumn(label: 'Since the event'),
            ],
            rows: [
              for (final (attempt, wait, since) in _retries)
                RefractionTableRow(
                  cells: [Text(attempt), Text(wait), Text(since)],
                ),
            ],
          ),
        ),
        const _Paragraph(
          'After the fifth attempt the event is marked as failed. You can send '
          'it again from the dashboard for 30 days. Because of these waits a '
          'refund can arrive before its payment, so read the time in '
          '`event.created` and don’t rely on the order of arrival.',
        ),

        _heading('twice'),
        const _Paragraph(
          'The same event can arrive more than once, for example when your '
          'answer was lost on the way. Save each `event.id` with a unique '
          'index, and skip an event whose id you already have.',
        ),

        _heading('test'),
        const _Paragraph(
          'The command line tool passes test events on to your own computer, '
          'without a public address. Run the first line in one window and the '
          'second in another.',
        ),
        const _Insert(
          child: RefractionCodeBlock(
            language: 'Terminal',
            code: _listenCommand,
          ),
        ),
        const _Paragraph(
          'The first window shows each event with the answer your server gave. '
          'You should see `200` next to `order.paid`.',
        ),

        _heading('go-live'),
        const _Paragraph(
          'Before you add the address of your live server, check these four '
          'things:',
        ),
        const _Item(
          '1.',
          'The route answers in less than a second with 50 events at once.',
        ),
        const _Item(
          '2.',
          'A request with a wrong signature gets a 400 and changes nothing.',
        ),
        const _Item('3.', 'The same event sent twice does the work once.'),
        const _Item(
          '4.',
          'Somebody gets a message when an event has failed five times.',
        ),
        const SizedBox(height: 12),
        const _Paragraph(
          'Live events are signed with another key than test events. Copy it '
          'from the dashboard into the settings of your live server.',
        ),
      ],
    );
  }

  Widget _heading(String id) => _Heading(
    key: anchors[id],
    _headings.firstWhere((heading) => heading.id == id),
  );
}

/// More room above a heading than below it: it belongs to what follows. The
/// text before it already leaves 20.
class _Heading extends StatelessWidget {
  final RefractionTocItem heading;

  const _Heading(this.heading, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final section = heading.level == 2;
    return Padding(
      padding: section
          ? const EdgeInsets.only(top: 28, bottom: 24)
          : const EdgeInsets.only(top: 12, bottom: 12),
      child: Semantics(
        header: true,
        headingLevel: heading.level,
        child: Text(
          heading.text,
          style: theme.resolvedTypography.headline.copyWith(
            color: theme.colors.foreground,
            fontSize: section ? 24 : 20,
          ),
        ),
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  final String text;
  final Map<String, Widget> inline;

  const _Paragraph(this.text, {this.inline = const {}});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: RefractionMarkupText(
      text,
      inline: inline,
      style: _readingStyle(context),
    ),
  );
}

/// An entry of a list, behind its bullet or number.
class _Item extends StatelessWidget {
  final String mark;
  final String text;
  final Map<String, Widget> inline;

  const _Item(this.mark, this.text, {this.inline = const {}});

  @override
  Widget build(BuildContext context) {
    final style = _readingStyle(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 26),
            child: Text(
              mark,
              style: style.copyWith(
                color: context.refractionColors.mutedForeground,
              ),
            ),
          ),
          Expanded(
            child: RefractionMarkupText(text, inline: inline, style: style),
          ),
        ],
      ),
    );
  }
}

/// A link in a line of text.
class _TextLink extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const _TextLink(this.text, {required this.onPressed});

  @override
  Widget build(BuildContext context) => RefractionButton(
    variant: RefractionButtonVariant.link,
    style: RefractionButtonStyle(
      height: 0,
      padding: EdgeInsets.zero,
      textStyle: DefaultTextStyle.of(
        context,
      ).style.copyWith(fontSize: 16, decoration: TextDecoration.underline),
    ),
    onPressed: onPressed,
    child: Text(text),
  );
}

/// Code, a callout, a table or a figure between two paragraphs.
class _Insert extends StatelessWidget {
  final Widget child;

  const _Insert({required this.child});

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(top: 4, bottom: 24), child: child);
}

/// How far the line under each party is from the side of the figure.
const _lifeline = 60.0;

/// Made of text and lines rather than a picture, so it takes the colours of the
/// theme and the text size of the reader.
class _DeliveryFigure extends StatelessWidget {
  const _DeliveryFigure();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Semantics(
          image: true,
          label:
              'Larkspur sends order.paid to your server and gets no answer for '
              '5 seconds. It sends the event a second time, and your server '
              'answers 200 OK.',
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colors.card,
              borderRadius: BorderRadius.circular(theme.radiusLg),
              border: Border.all(color: theme.colors.border),
            ),
            child: const Center(
              child: SizedBox(
                width: 448,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [_Party('Larkspur'), _Party('Your server')],
                    ),
                    _Message('order.paid', _Direction.toServer),
                    _Message('No answer for 5 seconds', _Direction.none),
                    _Message('order.paid, second attempt', _Direction.toServer),
                    _Message('200 OK', _Direction.back),
                  ],
                ),
              ),
            ),
          ),
        ),
        Text(
          'An event that gets no answer the first time. The second attempt is '
          'one minute later.',
          style: theme.resolvedTypography.body.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

class _Party extends StatelessWidget {
  final String name;

  const _Party(this.name);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Container(
      width: _lifeline * 2,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colors.muted,
        borderRadius: BorderRadius.circular(theme.radiusMd),
        border: Border.all(color: theme.colors.border),
      ),
      child: Text(
        name,
        textAlign: TextAlign.center,
        style: theme.resolvedTypography.label.copyWith(
          color: theme.colors.foreground,
        ),
      ),
    );
  }
}

enum _Direction { toServer, back, none }

class _Message extends StatelessWidget {
  final String text;
  final _Direction direction;

  const _Message(this.text, this.direction);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return CustomPaint(
      painter: _MessagePainter(
        direction: direction,
        lifeline: colors.border,
        arrow: colors.primary,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          _lifeline + 8,
          14,
          _lifeline + 8,
          _MessagePainter.arrowRoom,
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: theme.resolvedTypography.caption.copyWith(
            color: direction == _Direction.none
                ? colors.mutedForeground
                : colors.foreground,
          ),
        ),
      ),
    );
  }
}

/// The two lifelines, and the arrow between them under the text.
class _MessagePainter extends CustomPainter {
  /// The room under the text that the arrow is drawn in.
  static const arrowRoom = 14.0;
  static const _head = Size(7, 5.5);

  final _Direction direction;
  final Color lifeline;
  final Color arrow;

  const _MessagePainter({
    required this.direction,
    required this.lifeline,
    required this.arrow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final right = size.width - _lifeline;
    final line = Paint()
      ..color = lifeline
      ..strokeWidth = 1.5;
    for (final x in [_lifeline, right]) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    if (direction == _Direction.none) return;

    final y = size.height - arrowRoom / 2;
    final toServer = direction == _Direction.toServer;
    final from = toServer ? _lifeline + 4 : right - 4;
    final to = toServer ? right - 4 : _lifeline + 4;
    final back = to + (toServer ? -_head.width : _head.width);
    canvas.drawPath(
      Path()
        ..moveTo(from, y)
        ..lineTo(to, y)
        ..moveTo(back, y - _head.height)
        ..lineTo(to, y)
        ..lineTo(back, y + _head.height),
      Paint()
        ..color = arrow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_MessagePainter oldDelegate) =>
      direction != oldDelegate.direction ||
      lifeline != oldDelegate.lifeline ||
      arrow != oldDelegate.arrow;
}

/// What follows the text: the question, the neighbours, the way to report.
class _ArticleEnd extends StatelessWidget {
  final ValueChanged<String> onOpen;

  const _ArticleEnd({required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final previous = _pages[_current - 1];
    final next = _pages[_current + 1];
    final neighbours = [
      RefractionLinkCard(
        title: previous.title,
        description: 'Previous',
        icon: const Icon(Icons.arrow_back),
        onTap: () => onOpen(previous.path),
      ),
      RefractionLinkCard(
        title: next.title,
        description: 'Next',
        icon: const Icon(Icons.arrow_forward),
        onTap: () => onOpen(next.path),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 32,
      children: [
        const _Helpful(),
        LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth < 480
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: neighbours,
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    for (final page in neighbours) Expanded(child: page),
                  ],
                ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Something wrong on this page?',
              style: theme.resolvedTypography.body.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            RefractionButton(
              variant: RefractionButtonVariant.link,
              style: const RefractionButtonStyle(
                padding: EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: () => onOpen('/support/report'),
              child: const Text('Report a mistake'),
            ),
          ],
        ),
      ],
    );
  }
}

enum _HelpfulStep { ask, explain, done }

class _Helpful extends StatefulWidget {
  const _Helpful();

  @override
  State<_Helpful> createState() => _HelpfulState();
}

class _HelpfulState extends State<_Helpful> {
  _HelpfulStep _step = _HelpfulStep.ask;
  final _missing = TextEditingController();
  final _missingFocus = FocusNode();

  @override
  void dispose() {
    _missing.dispose();
    _missingFocus.dispose();
    super.dispose();
  }

  void _done() => setState(() => _step = _HelpfulStep.done);

  void _explain() {
    setState(() => _step = _HelpfulStep.explain);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _missingFocus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(theme.radiusLg),
        border: Border.all(color: theme.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              Semantics(
                header: true,
                headingLevel: 2,
                child: Text(
                  'Was this page helpful?',
                  style: type.title.copyWith(
                    color: theme.colors.foreground,
                    fontSize: 16,
                  ),
                ),
              ),
              if (_step == _HelpfulStep.ask)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [_answer('Yes', _done), _answer('No', _explain)],
                ),
              if (_step == _HelpfulStep.done)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    'Thank you. We read every answer.',
                    style: type.body.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ),
            ],
          ),
          if (_step == _HelpfulStep.explain) ...[
            RefractionField(
              label: 'What was missing or wrong?',
              hint: 'Optional. Please leave out keys and customer data.',
              child: RefractionTextarea(
                controller: _missing,
                focusNode: _missingFocus,
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: RefractionButton(
                onPressed: _done,
                child: const Text('Send'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _answer(String text, VoidCallback onPressed) => RefractionButton(
    variant: RefractionButtonVariant.outline,
    style: RefractionButtonStyle(
      height: context.refractionTheme.controlHeightLg,
      padding: const EdgeInsets.symmetric(horizontal: 20),
    ),
    onPressed: onPressed,
    child: Text(text),
  );
}

class _LoadingText extends StatelessWidget {
  const _LoadingText();

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: 'Loading the page',
    excludeSemantics: true,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 32,
      children: [
        RefractionSkeletonText(lines: 2),
        RefractionSkeletonText(lines: 4),
        RefractionSkeleton(height: 224),
        RefractionSkeletonText(lines: 5),
      ],
    ),
  );
}

class _LoadError extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onStatus;

  const _LoadError({required this.onRetry, required this.onStatus});

  @override
  Widget build(BuildContext context) => RefractionEmptyState(
    bordered: true,
    tone: RefractionEmptyStateTone.danger,
    icon: const Icon(Icons.error_outline),
    title: const Text('The text of this page didn’t load'),
    description: const Text(
      'Check your connection and try again. If it still fails, our status page '
      'says whether the problem is ours.',
    ),
    actions: [
      RefractionButton(onPressed: onRetry, child: const Text('Try again')),
      RefractionButton(
        variant: RefractionButtonVariant.outline,
        onPressed: onStatus,
        child: const Text('Open the status page'),
      ),
    ],
  );
}

/// No article at this address.
class _NotFound extends StatelessWidget {
  final VoidCallback onSearch;
  final ValueChanged<String> onOpen;

  const _NotFound({required this.onSearch, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Title('We can’t find that page'),
        const SizedBox(height: 16),
        Text(
          'It may have been renamed when we rewrote the payment guides in May. '
          'Search for a word from its title, or start from one of the pages '
          'below.',
          style: _readingStyle(
            context,
          ).copyWith(color: theme.colors.mutedForeground),
        ),
        const SizedBox(height: 24),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: RefractionButton(
            onPressed: onSearch,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [Icon(Icons.search), Text('Search for it')],
            ),
          ),
        ),
        const SizedBox(height: 48),
        Semantics(
          header: true,
          headingLevel: 2,
          child: Text(
            'Most read',
            style: theme.resolvedTypography.title.copyWith(
              color: theme.colors.foreground,
              fontSize: 16,
            ),
          ),
        ),
        for (final page in _pages)
          if (_mostRead.contains(page.path))
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: RefractionLinkCard(
                title: page.title,
                description: page.about,
                onTap: () => onOpen(page.path),
              ),
            ),
      ],
    );
  }
}
