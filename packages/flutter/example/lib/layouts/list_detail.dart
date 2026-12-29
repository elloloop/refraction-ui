import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the screen has to show.
enum ListDetailLayoutState {
  /// There are requests to answer.
  ready,

  /// The requests are on their way.
  loading,

  /// Every request is answered.
  empty,

  /// The requests did not load.
  error,
}

/// A list beside the item that is open, for working through many one after
/// another. On a phone it is one column: the list, or the item over it.
class ListDetailLayout extends StatefulWidget {
  /// What the screen has to show.
  final ListDetailLayoutState state;

  /// Creates the screen.
  const ListDetailLayout({super.key, this.state = ListDetailLayoutState.ready});

  @override
  State<ListDetailLayout> createState() => _ListDetailLayoutState();
}

class _ListDetailLayoutState extends State<ListDetailLayout> {
  /// Below this width there is one column.
  static const double _twoColumns = 768;

  /// From this width the details stand beside the item.
  static const double _threeColumns = 1280;

  static const double _listWidth = 320;
  static const double _leastListWidth = 280;
  static const double _detailsWidth = 320;

  /// How long an item stays open before it counts as read, so passing by does
  /// not mark it.
  static const _readAfter = Duration(seconds: 1);

  List<_Request> _requests = _sampleRequests;
  _Status _status = _Status.open;
  String _query = '';
  String? _selectedId = _sampleRequests.first.id;
  final _drafts = <String, String>{};

  /// On a phone, whether the item is on screen rather than the list.
  bool _isReading = false;
  bool _isNarrow = false;
  bool _areDetailsShown = true;
  bool _hasRetried = false;

  /// The search bar empties only when it is made anew.
  int _searches = 0;
  Timer? _reading;

  // They keep their place when the window goes from one column to two.
  final _listKey = GlobalKey();
  final _itemKey = GlobalKey();
  final _itemFocus = FocusNode(debugLabel: 'open request');

  /// Around each row, to tell when it has the focus and to give it back.
  final _rowFocus = {
    for (final request in _sampleRequests)
      request.id: FocusNode(canRequestFocus: false, skipTraversal: true),
  };

  @override
  void didUpdateWidget(ListDetailLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) _hasRetried = false;
  }

  @override
  void dispose() {
    _reading?.cancel();
    _itemFocus.dispose();
    for (final node in _rowFocus.values) {
      node.dispose();
    }
    super.dispose();
  }

  ListDetailLayoutState get _state =>
      widget.state == ListDetailLayoutState.error && _hasRetried
      ? ListDetailLayoutState.ready
      : widget.state;

  bool get _isReady => _state == ListDetailLayoutState.ready;

  List<_Request> get _visible => [
    if (_isReady)
      for (final request in _requests)
        if (request.status == _status && request.matches(_query)) request,
  ];

  _Request? get _selected => _isReady
      ? _requests.where((request) => request.id == _selectedId).firstOrNull
      : null;

  /// Puts [changed] in the place of the request with the same id.
  void _replace(_Request changed) => _requests = [
    for (final request in _requests)
      request.id == changed.id ? changed : request,
  ];

  /// Opens a request. On a phone it takes the place of the list only when
  /// [read] is true.
  void _select(String id, {bool read = false}) {
    setState(() {
      _selectedId = id;
      _isReading = read || _isReading;
    });
    _reading?.cancel();
    _reading = Timer(_readAfter, () {
      final request = _selected;
      if (request == null || !request.isUnread) return;
      if (_isNarrow && !_isReading) return;
      setState(() => _replace(request.copyWith(isUnread: false)));
    });
  }

  /// Opens a request and moves the focus into it.
  void _goInto(String id) {
    _select(id, read: true);
    _afterBuild(_itemFocus.requestFocus);
  }

  void _pressRow(String id) {
    final hadFocus = _rowFocus[id]!.hasFocus;
    if (_isNarrow || hadFocus) return _goInto(id);
    _select(id, read: true);
    _focusRow(id);
  }

  void _backToList() {
    setState(() => _isReading = false);
    if (_selectedId case final id?) _afterBuild(() => _focusRow(id));
  }

  void _focusRow(String id) => _rowFocus[id]?.descendants
      .where((node) => node.canRequestFocus)
      .firstOrNull
      ?.requestFocus();

  /// On a phone only the next frame has the target of the focus on screen.
  void _afterBuild(VoidCallback action) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) action();
      });

  /// Opens the item [by] places further down, and keeps its row in sight.
  void _step(int by) {
    final visible = _visible;
    final at = visible.indexWhere((request) => request.id == _selectedId) + by;
    if (at < 0 || at >= visible.length) return;
    final id = visible[at].id;
    final wasInList = _rowFocus.values.any((node) => node.hasFocus);
    _select(id);
    if (wasInList) _focusRow(id);
    if (_rowFocus[id]?.context case final row?) {
      Scrollable.ensureVisible(
        row,
        alignmentPolicy: by < 0
            ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
            : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    }
  }

  /// Changes a request. Where that takes it out of the list, the one below it
  /// opens.
  void _moveOn(_Request before, _Request after, String message) {
    final draft = _drafts[before.id];
    final visible = _visible;
    final at = visible.indexOf(before);
    setState(() => _replace(after));
    if (at != -1 && after.status != _status) {
      final left = [...visible]..removeAt(at);
      if (left.isEmpty) {
        setState(() {
          _selectedId = null;
          _isReading = false;
        });
      } else {
        _goInto(left[math.min(at, left.length - 1)].id);
      }
    }
    unawaited(
      RefractionSnackbar.show(
        context: context,
        message: message,
        actionLabel: 'Undo',
        // On a phone it stays clear of the reply box.
        style: _isNarrow
            ? RefractionSnackbarStyle(
                margin: EdgeInsets.all(
                  context.refractionTheme.spacingLg,
                ).copyWith(bottom: 192),
              )
            : null,
        onAction: () {
          if (!mounted) return;
          setState(() {
            _replace(before);
            if (draft != null) _drafts[before.id] = draft;
          });
          _goInto(before.id);
        },
      ),
    );
  }

  void _sendReply(_Request request, String text) {
    _moveOn(
      request,
      request.copyWith(
        status: _Status.waiting,
        waited: 'Just now',
        isUnread: false,
        messages: [
          ...request.messages,
          _Message.team('Ines Duarte', 'Just now', text),
        ],
      ),
      'Reply sent to ${request.person}',
    );
    _drafts.remove(request.id);
  }

  void _toggleClosed(_Request request) {
    final isClosed = request.status == _Status.closed;
    _moveOn(
      request,
      request.copyWith(status: isClosed ? _Status.open : _Status.closed),
      isClosed ? 'Request reopened' : 'Request closed',
    );
  }

  void _assign(String id, String assignee) => setState(
    () => _replace(
      _requests
          .firstWhere((request) => request.id == id)
          .copyWith(assignee: assignee),
    ),
  );

  void _openDetails(_Request request) => unawaited(
    RefractionSheet.show<void>(
      context: context,
      title: const Text('Details'),
      description: Text(request.person),
      // The sheet is not a part of this screen, so it redraws itself.
      content: StatefulBuilder(
        builder: (context, redraw) => _Details(
          request: _requests.firstWhere((other) => other.id == request.id),
          onAssign: (assignee) {
            _assign(request.id, assignee);
            redraw(() {});
          },
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionTheme.colors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            _isNarrow = width < _twoColumns;
            final hasRoomForDetails = width >= _threeColumns;
            final list = KeyedSubtree(key: _listKey, child: _list());
            final item = KeyedSubtree(
              key: _itemKey,
              child: _item(hasRoomForDetails: hasRoomForDetails),
            );
            if (_isNarrow) return _oneColumn(list, item);
            final showsDetails =
                hasRoomForDetails &&
                _areDetailsShown &&
                (_selected != null || _state == ListDetailLayoutState.loading);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _twoPanes(
                    list,
                    item,
                    width: width - (showsDetails ? _detailsWidth : 0),
                  ),
                ),
                if (showsDetails)
                  SizedBox(width: _detailsWidth, child: _detailsPane()),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Both stay in the tree, so the list is where it was on the way back.
  Widget _oneColumn(Widget list, Widget item) => PopScope(
    canPop: !_isReading,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _backToList();
    },
    child: IndexedStack(
      index: _isReading ? 1 : 0,
      sizing: StackFit.expand,
      children: [
        ExcludeFocus(excluding: _isReading, child: list),
        ExcludeFocus(excluding: !_isReading, child: item),
      ],
    ),
  );

  /// To keep the width of the list between visits, save what `onResize` gives
  /// and start with it.
  Widget _twoPanes(Widget list, Widget item, {required double width}) {
    double share(double pixels) => pixels / width * 100;
    return RefractionResizableLayout(
      dividerLabel: 'Width of the list',
      defaultSizes: [share(_listWidth), 100 - share(_listWidth)],
      minSizes: [share(_leastListWidth), 50],
      maxSizes: [50, 100 - share(_leastListWidth)],
      children: [list, item],
    );
  }

  Widget _list() {
    final theme = context.refractionTheme;
    final openCount = _requests
        .where((request) => request.status == _Status.open)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RefractionPaneHeader(
          headingLevel: 1,
          title: const Text('Requests'),
          subtitle: _isReady
              ? Text('$openCount to answer, longest wait first')
              : null,
        ),
        Padding(
          padding: EdgeInsets.all(theme.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: theme.spacingSm,
            children: [
              RefractionSearchBar(
                key: ValueKey(_searches),
                placeholder: 'Name, subject or order',
                onChanged: (query) => setState(() => _query = query),
              ),
              RefractionSegmentedControl<_Status>(
                value: _status,
                onChanged: (status) => setState(() => _status = status),
                items: [
                  for (final status in _Status.values)
                    RefractionSegmentedControlItem(
                      value: status,
                      label: status.tab,
                    ),
                ],
              ),
            ],
          ),
        ),
        const RefractionSeparator(),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(theme.spacingSm),
            child: _rows(),
          ),
        ),
      ],
    );
  }

  Widget _rows() {
    final visible = _visible;
    if (visible.isNotEmpty) {
      return _StepKeys(
        onStep: _step,
        child: RefractionListItemGroup(
          kind: RefractionListKind.choice,
          children: [
            for (final request in visible)
              Focus(
                key: ValueKey(request.id),
                focusNode: _rowFocus[request.id],
                includeSemantics: false,
                // The arrow keys move the focus, and the focus opens the item.
                onFocusChange: (hasFocus) {
                  if (hasFocus) _select(request.id);
                },
                child: _RequestRow(
                  request: request,
                  selected: request.id == _selectedId,
                  hasDraft: _drafts[request.id]?.isNotEmpty ?? false,
                  onTap: () => _pressRow(request.id),
                ),
              ),
          ],
        ),
      );
    }
    return switch (_state) {
      ListDetailLayoutState.loading => const _ListSkeleton(),
      ListDetailLayoutState.error => Semantics(
        liveRegion: true,
        child: RefractionEmptyState(
          tone: RefractionEmptyStateTone.danger,
          icon: const Icon(Icons.error_outline),
          title: const Text('Requests could not be loaded'),
          description: const Text('Check your connection and try again.'),
          actions: [
            RefractionButton(
              variant: RefractionButtonVariant.outline,
              onPressed: () => setState(() => _hasRetried = true),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
      ListDetailLayoutState.empty || ListDetailLayoutState.ready => _EmptyList(
        status: _status,
        query: _isReady ? _query.trim() : '',
        onClearSearch: () => setState(() {
          _query = '';
          _searches++;
        }),
      ),
    };
  }

  Widget _item({required bool hasRoomForDetails}) {
    if (_state == ListDetailLayoutState.loading) return const _ItemSkeleton();
    final visible = _visible;
    final request = _selected;
    if (request == null) {
      if (visible.isEmpty) return const SizedBox.expand();
      return const Center(
        child: SingleChildScrollView(
          child: RefractionEmptyState(
            icon: Icon(Icons.inbox_outlined),
            title: Text('No request is open'),
            description: Text(
              'Choose one from the list. The arrow keys go through them one '
              'by one.',
            ),
          ),
        ),
      );
    }
    final at = visible.indexOf(request);
    return Actions(
      actions: {
        // Escape.
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) => _backToList(),
        ),
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StepKeys(
              onStep: _step,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RefractionPaneHeader(
                    leading: _isNarrow
                        ? RefractionIconButton(
                            icon: const Icon(Icons.arrow_back),
                            label: 'Back to requests',
                            onPressed: _backToList,
                          )
                        : null,
                    title: Text(request.person),
                    subtitle: Text(
                      at == -1
                          ? request.status.label
                          : '${at + 1} of ${visible.length} in ${_status.tab}',
                    ),
                    actions: [
                      RefractionIconButton(
                        icon: const Icon(Icons.keyboard_arrow_up),
                        label: 'Previous request',
                        onPressed: at < 1 ? null : () => _step(-1),
                      ),
                      RefractionIconButton(
                        icon: const Icon(Icons.keyboard_arrow_down),
                        label: 'Next request',
                        onPressed: at == visible.length - 1
                            ? null
                            : () => _step(1),
                      ),
                      if (hasRoomForDetails)
                        RefractionIconButton(
                          icon: const Icon(Icons.view_sidebar_outlined),
                          label: 'Details beside the request',
                          pressed: _areDetailsShown,
                          onPressed: () => setState(
                            () => _areDetailsShown = !_areDetailsShown,
                          ),
                        )
                      else
                        RefractionIconButton(
                          icon: const Icon(Icons.view_sidebar_outlined),
                          label: 'Show details',
                          onPressed: () => _openDetails(request),
                        ),
                    ],
                  ),
                  Expanded(
                    child: _Thread(
                      key: ValueKey(request.id),
                      request: request,
                      focusNode: _itemFocus,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const RefractionSeparator(),
          _ReplyBox(
            // A reply that was sent or taken back leaves another draft.
            key: ValueKey((request.id, request.messages.length)),
            request: request,
            draft: _drafts[request.id] ?? '',
            onDraftChanged: (draft) =>
                setState(() => _drafts[request.id] = draft),
            onSend: (text) => _sendReply(request, text),
            onToggleClosed: () => _toggleClosed(request),
          ),
        ],
      ),
    );
  }

  Widget _detailsPane() {
    final theme = context.refractionTheme;
    final request = _selected;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(
            color: theme.colors.border,
            width: theme.borderWidth,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const RefractionPaneHeader(title: Text('Details')),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(theme.spacingLg),
              child: request == null
                  ? const RefractionSkeletonText(lines: 8)
                  : _Details(
                      request: request,
                      onAssign: (assignee) => _assign(request.id, assignee),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `j` opens the next item and `k` the one before. It goes around the parts
/// that hold no text field, where they are letters.
class _StepKeys extends StatelessWidget {
  final ValueChanged<int> onStep;
  final Widget child;

  const _StepKeys({required this.onStep, required this.child});

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const CharacterActivator('j'): () => onStep(1),
      const CharacterActivator('k'): () => onStep(-1),
    },
    child: child,
  );
}

class _RequestRow extends StatelessWidget {
  final _Request request;
  final bool selected;
  final bool hasDraft;
  final VoidCallback onTap;

  const _RequestRow({
    required this.request,
    required this.selected,
    required this.hasDraft,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => RefractionListItem(
    leading: _PersonAvatar(request.person),
    title: Text(request.person),
    meta: Text(request.waited),
    subtitle: Text(request.subject),
    trailing: hasDraft ? const Text('Draft') : null,
    emphasized: request.isUnread,
    selected: selected,
    onTap: onTap,
    semanticLabel: [
      if (request.isUnread) 'Unread',
      request.person,
      request.waited,
      request.subject,
      if (hasDraft) 'Draft',
    ].join(', '),
  );
}

class _ListSkeleton extends StatelessWidget {
  static const int _rows = 6;

  const _ListSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Semantics(
      liveRegion: true,
      label: 'Loading requests',
      child: Column(
        children: [
          for (var row = 0; row < _rows; row++)
            Container(
              height: theme.controlHeightLg + theme.spacingMd,
              padding: EdgeInsets.symmetric(horizontal: theme.spacingMd),
              child: Row(
                spacing: theme.spacingMd,
                children: [
                  const RefractionSkeleton(
                    shape: SkeletonShape.circular,
                    width: _PersonAvatar.size,
                    height: _PersonAvatar.size,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: theme.spacingSm,
                      children: const [
                        FractionallySizedBox(
                          widthFactor: 0.45,
                          child: RefractionSkeleton(
                            shape: SkeletonShape.text,
                            height: 12,
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: 0.8,
                          child: RefractionSkeleton(
                            shape: SkeletonShape.text,
                            height: 12,
                          ),
                        ),
                      ],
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

class _EmptyList extends StatelessWidget {
  final _Status status;
  final String query;
  final VoidCallback onClearSearch;

  const _EmptyList({
    required this.status,
    required this.query,
    required this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = status == _Status.open;
    return Semantics(
      liveRegion: true,
      child: query.isEmpty
          ? RefractionEmptyState(
              tone: isDone
                  ? RefractionEmptyStateTone.success
                  : RefractionEmptyStateTone.neutral,
              icon: const Icon(Icons.check),
              title: Text(status.none),
              description: isDone
                  ? const Text('New requests show up here as they arrive.')
                  : null,
            )
          : RefractionEmptyState(
              title: Text('No requests match “$query”'),
              description: Text(
                'You searched “${status.tab}”. Check the spelling, or look in '
                'another tab.',
              ),
              actions: [
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  onPressed: onClearSearch,
                  child: const Text('Clear search'),
                ),
              ],
            ),
    );
  }
}

/// The widest a line of text gets, so that it stays easy to read.
class _Readable extends StatelessWidget {
  static const double _maxWidth = 768;

  final Widget child;

  const _Readable({required this.child});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: child,
    ),
  );
}

class _Thread extends StatelessWidget {
  final _Request request;
  final FocusNode focusNode;

  const _Thread({super.key, required this.request, required this.focusNode});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    final colors = theme.colors;
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, child) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border:
              focusNode.hasPrimaryFocus &&
                  FocusManager.instance.highlightMode ==
                      FocusHighlightMode.traditional
              ? Border.all(color: colors.ring, width: theme.focusRingWidth)
              : null,
        ),
        child: child,
      ),
      // An item opens at its newest message, the one to answer: the end is
      // where a reversed view starts. A short one still begins at the top.
      child: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          reverse: true,
          padding: EdgeInsets.all(theme.spacingLg),
          child: Focus(
            focusNode: focusNode,
            child: _Readable(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: theme.spacingLg,
                children: [
                  Semantics(
                    header: true,
                    headingLevel: 3,
                    child: Text(
                      request.subject,
                      style: type.title.copyWith(color: colors.foreground),
                    ),
                  ),
                  Wrap(
                    spacing: theme.spacingMd,
                    runSpacing: theme.spacingXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      RefractionStatusBadge(
                        label: request.status.label,
                        dotColor: request.status.dot(colors),
                      ),
                      Text(
                        'Order ${request.order.number}',
                        style: type.body.copyWith(
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                  for (final message in request.messages) _Bubble(message),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final _Message message;

  const _Bubble(this.message);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    final colors = theme.colors;
    final text = type.body.copyWith(color: colors.foreground);
    return MergeSemantics(
      child: Container(
        padding: EdgeInsets.all(theme.spacingLg),
        decoration: BoxDecoration(
          color: message.isFromTeam ? colors.muted : colors.card,
          borderRadius: BorderRadius.circular(theme.radiusLg),
          border: Border.all(color: colors.border, width: theme.borderWidth),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: theme.spacingMd,
          children: [
            _PersonAvatar(message.author),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: theme.spacingXs,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: theme.spacingMd,
                    children: [
                      Text(
                        message.author,
                        style: text.copyWith(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        message.time,
                        style: type.caption.copyWith(
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                  Text(message.text, style: text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplyBox extends StatefulWidget {
  final _Request request;
  final String draft;
  final ValueChanged<String> onDraftChanged;
  final ValueChanged<String> onSend;
  final VoidCallback onToggleClosed;

  const _ReplyBox({
    super.key,
    required this.request,
    required this.draft,
    required this.onDraftChanged,
    required this.onSend,
    required this.onToggleClosed,
  });

  @override
  State<_ReplyBox> createState() => _ReplyBoxState();
}

class _ReplyBoxState extends State<_ReplyBox> {
  late final _controller = TextEditingController(text: widget.draft);
  final _focusNode = FocusNode();
  bool _isMissing = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) return widget.onSend(text);
    setState(() => _isMissing = true);
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Padding(
      padding: EdgeInsets.all(theme.spacingLg),
      child: _Readable(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacingMd,
          children: [
            RefractionField(
              label: 'Reply to ${widget.request.firstName}',
              child: RefractionTextarea(
                controller: _controller,
                focusNode: _focusNode,
                minLines: 2,
                maxLines: 6,
                onChanged: (draft) {
                  if (_isMissing) setState(() => _isMissing = false);
                  widget.onDraftChanged(draft);
                },
              ),
            ),
            if (_isMissing)
              Semantics(
                liveRegion: true,
                child: Text(
                  'Write a reply before you send it.',
                  style: theme.resolvedTypography.caption.copyWith(
                    color: theme.colors.destructiveText,
                  ),
                ),
              ),
            // Side by side, or one above the other where the text is large.
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: theme.spacingSm,
              children: [
                IntrinsicWidth(
                  child: RefractionButton(
                    variant: RefractionButtonVariant.outline,
                    onPressed: widget.onToggleClosed,
                    child: Text(
                      widget.request.status == _Status.closed
                          ? 'Reopen request'
                          : 'Close request',
                    ),
                  ),
                ),
                IntrinsicWidth(
                  child: RefractionButton(
                    onPressed: _send,
                    child: const Text('Send reply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemSkeleton extends StatelessWidget {
  const _ItemSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const RefractionPaneHeader(
          title: RefractionSkeleton(
            shape: SkeletonShape.text,
            width: 144,
            height: 12,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(theme.spacingLg),
            child: _Readable(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: theme.spacingXl,
                children: const [
                  RefractionSkeleton(shape: SkeletonShape.text, height: 24),
                  RefractionSkeletonText(lines: 4),
                  RefractionSkeletonText(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  final _Request request;
  final ValueChanged<String> onAssign;

  const _Details({required this.request, required this.onAssign});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: context.refractionTheme.spacingXl,
    children: [
      RefractionField(
        label: 'Assigned to',
        child: RefractionSelect<String>(
          value: request.assignee,
          onChanged: (assignee) {
            if (assignee != null) onAssign(assignee);
          },
          items: [
            for (final name in _team)
              DropdownMenuItem(value: name, child: Text(name)),
          ],
        ),
      ),
      _Facts('Order', {
        'Number': request.order.number,
        'Item': request.order.item,
        'Total': request.order.total,
        'Delivery': request.order.delivery,
      }),
      _Facts('Customer', {
        'Email': request.email,
        'Customer since': request.customerSince,
        'Orders': '${request.orderCount}',
      }),
    ],
  );
}

class _Facts extends StatelessWidget {
  final String title;
  final Map<String, String> facts;

  const _Facts(this.title, this.facts);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final text = theme.resolvedTypography.body.copyWith(
      color: colors.foreground,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacingSm,
      children: [
        Semantics(
          header: true,
          headingLevel: 3,
          child: Text(title, style: text.copyWith(fontWeight: FontWeight.w600)),
        ),
        for (final (index, fact) in facts.entries.indexed) ...[
          if (index > 0) const RefractionSeparator(),
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: theme.spacingLg,
              children: [
                Text(
                  fact.key,
                  style: text.copyWith(color: colors.mutedForeground),
                ),
                Expanded(
                  child: Text(
                    fact.value,
                    textAlign: TextAlign.end,
                    style: text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The name is always written beside it, so a screen reader skips the initials.
class _PersonAvatar extends StatelessWidget {
  static const double size = 32;

  final String name;

  const _PersonAvatar(this.name);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RefractionAvatar(
      size: size,
      fallbackText: name.split(' ').map((part) => part[0]).join(),
    ),
  );
}

enum _Status {
  open('To answer', 'To answer', 'You’re all caught up'),
  waiting('Waiting', 'Waiting for customer', 'Nobody owes you a reply'),
  closed('Closed', 'Closed', 'No closed requests yet');

  /// Its name above the list.
  final String tab;

  /// Its name on an item.
  final String label;

  /// What the list says when no request has it.
  final String none;

  const _Status(this.tab, this.label, this.none);

  Color dot(RefractionColors colors) => switch (this) {
    open => colors.warning,
    waiting => colors.info,
    closed => colors.success,
  };
}

class _Message {
  final String author;
  final String time;
  final String text;
  final bool isFromTeam;

  const _Message(this.author, this.time, this.text) : isFromTeam = false;
  const _Message.team(this.author, this.time, this.text) : isFromTeam = true;
}

typedef _Order = ({String number, String item, String total, String delivery});

class _Request {
  final String id;
  final String person;
  final String email;
  final String subject;
  final _Status status;
  final bool isUnread;

  /// How long the person has waited, in words.
  final String waited;
  final String assignee;
  final _Order order;
  final String customerSince;
  final int orderCount;
  final List<_Message> messages;

  const _Request({
    required this.id,
    required this.person,
    required this.email,
    required this.subject,
    this.status = _Status.open,
    this.isUnread = false,
    required this.waited,
    this.assignee = _nobody,
    required this.order,
    required this.customerSince,
    required this.orderCount,
    required this.messages,
  });

  String get firstName => person.split(' ').first;

  bool matches(String query) => '$person $subject ${order.number}'
      .toLowerCase()
      .contains(query.trim().toLowerCase());

  _Request copyWith({
    _Status? status,
    bool? isUnread,
    String? waited,
    String? assignee,
    List<_Message>? messages,
  }) => _Request(
    id: id,
    person: person,
    email: email,
    subject: subject,
    status: status ?? this.status,
    isUnread: isUnread ?? this.isUnread,
    waited: waited ?? this.waited,
    assignee: assignee ?? this.assignee,
    order: order,
    customerSince: customerSince,
    orderCount: orderCount,
    messages: messages ?? this.messages,
  );
}

const _nobody = 'Nobody yet';
const _team = [_nobody, 'Ines Duarte', 'Oskar Lund', 'Priya Nair'];

const _sampleRequests = [
  _Request(
    id: 'r1',
    person: 'Maya Lindqvist',
    email: 'maya.lindqvist@example.com',
    subject: 'Desk lamp arrived with a cracked shade',
    waited: '2 days',
    assignee: 'Ines Duarte',
    order: (
      number: '48213',
      item: 'Arc desk lamp, sand',
      total: '€89.00',
      delivery: 'Delivered 12 May',
    ),
    customerSince: 'March 2023',
    orderCount: 6,
    messages: [
      _Message(
        'Maya Lindqvist',
        '12 May, 18:42',
        'Hello, my lamp came today and the glass shade has a crack from the '
            'rim to the base. The box had no dents, so it may have been packed '
            'that way.\n\n'
            'Can I get a new shade, or do I have to send the whole lamp back?',
      ),
      _Message.team(
        'Ines Duarte',
        '13 May, 09:10',
        'Hi Maya, I’m sorry about that. Could you send a photo of the crack '
            'and of the label on the base? Then I can order the right shade.',
      ),
      _Message(
        'Maya Lindqvist',
        '13 May, 12:27',
        'The label says A-140, sand. The crack is about 6 cm long, on the '
            'side of the switch. I’m at home all week if you send a new one.',
      ),
    ],
  ),
  _Request(
    id: 'r2',
    person: 'Tomás Rivera',
    email: 'tomas.rivera@example.com',
    subject: 'Change the delivery address before Friday',
    isUnread: true,
    waited: '1 day',
    order: (
      number: '48377',
      item: 'Oak shelf, 90 cm (2)',
      total: '€156.00',
      delivery: 'Leaves on 16 May',
    ),
    customerSince: 'May 2025',
    orderCount: 1,
    messages: [
      _Message(
        'Tomás Rivera',
        '13 May, 16:05',
        'We are moving on Friday. Can you send the shelves to 14 Mill Lane '
            'instead of 3 Station Road? The postcode stays the same.',
      ),
    ],
  ),
  _Request(
    id: 'r3',
    person: 'Aiko Tanaka',
    email: 'aiko.tanaka@example.com',
    subject: 'Invoice with our company tax number',
    isUnread: true,
    waited: '22 hours',
    assignee: 'Oskar Lund',
    order: (
      number: '48102',
      item: 'Meeting chair, grey (8)',
      total: '€1,192.00',
      delivery: 'Delivered 6 May',
    ),
    customerSince: 'January 2022',
    orderCount: 14,
    messages: [
      _Message(
        'Aiko Tanaka',
        '13 May, 17:31',
        'Our accountant needs the invoice for the eight chairs with our tax '
            'number on it. Could you issue it again? I can send the number in '
            'a reply.',
      ),
    ],
  ),
  _Request(
    id: 'r4',
    person: 'Samuel Okoro',
    email: 'samuel.okoro@example.com',
    subject: 'One screw short for the bed frame',
    waited: '19 hours',
    assignee: 'Priya Nair',
    order: (
      number: '48290',
      item: 'Pine bed frame, 160 cm',
      total: '€329.00',
      delivery: 'Delivered 13 May',
    ),
    customerSince: 'August 2024',
    orderCount: 3,
    messages: [
      _Message(
        'Samuel Okoro',
        '13 May, 20:12',
        'The bag marked C has 11 long screws, and the plan asks for 12. '
            'Everything else is there. Can you post me one?',
      ),
    ],
  ),
  _Request(
    id: 'r5',
    person: 'Elena Petrova',
    email: 'elena.petrova@example.com',
    subject: 'Return a rug that is too large',
    isUnread: true,
    waited: '5 hours',
    order: (
      number: '48155',
      item: 'Wool rug, 200 × 300 cm',
      total: '€248.00',
      delivery: 'Delivered 8 May',
    ),
    customerSince: 'November 2024',
    orderCount: 2,
    messages: [
      _Message(
        'Elena Petrova',
        '14 May, 10:20',
        'I measured wrong and the rug does not fit under the table. It has '
            'not been walked on. How do I send it back, and can I swap it for '
            'the 160 × 230 one?',
      ),
    ],
  ),
  _Request(
    id: 'r6',
    person: 'Noah Fischer',
    email: 'noah.fischer@example.com',
    subject: 'Is the corner sofa back in stock in June?',
    isUnread: true,
    waited: '40 minutes',
    order: (
      number: '47020',
      item: 'Side table, walnut',
      total: '€74.00',
      delivery: 'Delivered 2 February',
    ),
    customerSince: 'February 2025',
    orderCount: 1,
    messages: [
      _Message(
        'Noah Fischer',
        '14 May, 14:44',
        'The page says the green corner sofa is sold out. Do you know yet '
            'when it comes back? I would wait until the end of June.',
      ),
    ],
  ),
  _Request(
    id: 'r7',
    person: 'Grace Mbeki',
    email: 'grace.mbeki@example.com',
    subject: 'Refund for the second mirror',
    status: _Status.waiting,
    waited: '3 days',
    assignee: 'Oskar Lund',
    order: (
      number: '47961',
      item: 'Round mirror, 60 cm (2)',
      total: '€118.00',
      delivery: 'Delivered 2 May',
    ),
    customerSince: 'June 2021',
    orderCount: 9,
    messages: [
      _Message(
        'Grace Mbeki',
        '10 May, 11:15',
        'I sent one of the two mirrors back last week. When will I see the '
            'refund?',
      ),
      _Message.team(
        'Oskar Lund',
        '11 May, 08:50',
        'Hi Grace, the mirror reached us yesterday. Would you like the '
            '€59.00 back on your card, or as credit for your next order?',
      ),
    ],
  ),
  _Request(
    id: 'r8',
    person: 'Liam Doyle',
    email: 'liam.doyle@example.com',
    subject: 'Which wall plugs fit plasterboard?',
    status: _Status.closed,
    waited: '6 days',
    assignee: 'Priya Nair',
    order: (
      number: '47888',
      item: 'Coat rack, black',
      total: '€42.00',
      delivery: 'Delivered 5 May',
    ),
    customerSince: 'April 2025',
    orderCount: 1,
    messages: [
      _Message(
        'Liam Doyle',
        '7 May, 19:02',
        'The plugs in the box are for brick. My wall is plasterboard. Which '
            'ones do I need?',
      ),
      _Message.team(
        'Priya Nair',
        '8 May, 09:35',
        'Hi Liam, use hollow-wall anchors for 5 mm screws, rated for 15 kg or '
            'more. Any hardware shop has them.',
      ),
    ],
  ),
];
