import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the screen has to show.
enum WorkspaceLayoutState {
  /// The diagram is open.
  ready,

  /// The diagram is on its way.
  loading,

  /// A new diagram, without a step.
  empty,

  /// The diagram did not open.
  error,
}

/// A diagram editor whose canvas fills the window, between two panels that can
/// be resized and hidden.
class WorkspaceLayout extends StatefulWidget {
  /// What the screen has to show.
  final WorkspaceLayoutState state;

  /// Whether this is for somebody who may look and not change anything.
  final bool viewer;

  /// Called when a person wants to go back to all diagrams.
  final VoidCallback? onLeave;

  /// Creates the screen.
  const WorkspaceLayout({
    super.key,
    this.state = WorkspaceLayoutState.ready,
    this.viewer = false,
    this.onLeave,
  });

  @override
  State<WorkspaceLayout> createState() => _WorkspaceLayoutState();
}

class _WorkspaceLayoutState extends State<WorkspaceLayout> {
  late WorkspaceLayoutState _phase = widget.state;
  Timer? _opening;

  @override
  void didUpdateWidget(WorkspaceLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == oldWidget.state) return;
    _opening?.cancel();
    _phase = widget.state;
  }

  @override
  void dispose() {
    _opening?.cancel();
    super.dispose();
  }

  // Trying again works in this example.
  void _retry() {
    setState(() => _phase = WorkspaceLayoutState.loading);
    _opening = Timer(const Duration(milliseconds: 900), () {
      setState(() => _phase = WorkspaceLayoutState.ready);
    });
  }

  void _leave() => widget.onLeave?.call();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.refractionTheme.colors.background,
      body: SafeArea(
        child: switch (_phase) {
          WorkspaceLayoutState.loading => _Opening(onLeave: _leave),
          WorkspaceLayoutState.error => _NotOpened(
            onRetry: _retry,
            onLeave: _leave,
          ),
          WorkspaceLayoutState.ready || WorkspaceLayoutState.empty => _Editor(
            key: ValueKey(_phase),
            start: _phase == WorkspaceLayoutState.empty
                ? _newDiagram
                : _returns,
            viewer: widget.viewer,
            onLeave: _leave,
          ),
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- Data ---

enum _Kind {
  start('Start', Icons.play_arrow_outlined),
  step('Step', Icons.crop_16_9),
  decision('Decision', Icons.call_split),
  end('End', Icons.outlined_flag);

  const _Kind(this.label, this.icon);
  final String label;
  final IconData icon;
}

const _teams = ['Customer', 'Support', 'Warehouse', 'Payments'];
const _stepSize = Size(232, 76);

/// The sheet the diagram is drawn on. Steps sit around its middle, so that
/// there is room on every side.
const _sheet = Size(8000, 8000);

@immutable
class _Step {
  const _Step(
    this.id,
    this.x,
    this.y,
    this.kind,
    this.name,
    this.by,
    this.takes, [
    this.notes = '',
  ]);

  final String id;
  final double x;
  final double y;
  final _Kind kind;
  final String name;
  final String by;
  final String takes;
  final String notes;

  String get title => name.isEmpty ? 'Untitled step' : name;
  Rect get box => Offset(x, y) & _stepSize;

  _Step copyWith({
    String? id,
    double? x,
    double? y,
    _Kind? kind,
    String? name,
    String? by,
    String? takes,
    String? notes,
  }) => _Step(
    id ?? this.id,
    x ?? this.x,
    y ?? this.y,
    kind ?? this.kind,
    name ?? this.name,
    by ?? this.by,
    takes ?? this.takes,
    notes ?? this.notes,
  );
}

@immutable
class _Line {
  const _Line(this.from, this.to, [this.label]);
  final String from;
  final String to;
  final String? label;
}

@immutable
class _Diagram {
  const _Diagram({
    required this.name,
    this.about = '',
    this.steps = const [],
    this.lines = const [],
  });

  final String name;
  final String about;
  final List<_Step> steps;
  final List<_Line> lines;

  _Step? find(String? id) => steps.where((step) => step.id == id).firstOrNull;
  String get count => steps.length == 1 ? '1 step' : '${steps.length} steps';

  _Diagram copyWith({
    String? name,
    String? about,
    List<_Step>? steps,
    List<_Line>? lines,
  }) => _Diagram(
    name: name ?? this.name,
    about: about ?? this.about,
    steps: steps ?? this.steps,
    lines: lines ?? this.lines,
  );

  _Diagram without(Set<String> ids) => copyWith(
    steps: [...steps.where((step) => !ids.contains(step.id))],
    lines: [
      ...lines.where((l) => !ids.contains(l.from) && !ids.contains(l.to)),
    ],
  );
}

class _Remark {
  const _Remark(this.step, this.who, this.when, this.text);
  final String step;
  final String who;
  final String when;
  final String text;
}

const _newDiagram = _Diagram(name: 'Untitled diagram');

const _returns = _Diagram(
  name: 'Returns process',
  about:
      'What happens from the moment a customer sends something back until '
      'they have their money.',
  steps: [
    _Step(
      'ask',
      4128,
      4000,
      _Kind.start,
      'Customer asks for a return',
      'Customer',
      '5 minutes',
    ),
    _Step(
      'window',
      4128,
      4112,
      _Kind.decision,
      'Bought within 30 days?',
      'Support',
      '10 minutes',
      'Count from the day the parcel arrived, not from the day of the order.',
    ),
    _Step(
      'label',
      4000,
      4240,
      _Kind.step,
      'Send a prepaid label',
      'Support',
      '1 day',
    ),
    _Step(
      'credit',
      4256,
      4240,
      _Kind.step,
      'Offer store credit',
      'Support',
      '1 day',
      'Up to 90 days after the purchase. After that, say no and explain why.',
    ),
    _Step(
      'check',
      4000,
      4352,
      _Kind.step,
      'Unpack and check the item',
      'Warehouse',
      '2 days',
    ),
    _Step(
      'credited',
      4256,
      4352,
      _Kind.end,
      'Store credit added',
      'Payments',
      'Same day',
    ),
    _Step(
      'match',
      4000,
      4464,
      _Kind.decision,
      'Item as described?',
      'Warehouse',
      '10 minutes',
    ),
    _Step(
      'refund',
      3888,
      4592,
      _Kind.end,
      'Refund to the card',
      'Payments',
      '3 days',
    ),
    _Step(
      'write',
      4144,
      4592,
      _Kind.step,
      'Write to the customer',
      'Support',
      '1 day',
      'Attach the photo from the warehouse.',
    ),
  ],
  lines: [
    _Line('ask', 'window'),
    _Line('window', 'label', 'Yes'),
    _Line('window', 'credit', 'No'),
    _Line('label', 'check'),
    _Line('credit', 'credited'),
    _Line('check', 'match'),
    _Line('match', 'refund', 'Yes'),
    _Line('match', 'write', 'No'),
  ],
);

final _versions = [
  (
    when: 'Today, 09:12',
    who: 'Bea Lindqvist',
    what: 'Added the store credit path',
    diagram: _returns,
  ),
  (
    when: 'Monday, 15:40',
    who: 'Tomas Adeyemi',
    what: 'Added the check in the warehouse',
    diagram: _returns.without({'credit', 'credited'}),
  ),
];

const _remarks = [
  _Remark(
    'match',
    'Bea Lindqvist',
    'Today, 09:40',
    'Can we ask for a photo each time the answer is no?',
  ),
  _Remark(
    'label',
    'Tomas Adeyemi',
    'Yesterday',
    'The label now goes out by email and text message.',
  ),
];

/// Where the others point, on the sheet.
const _pointers = [
  (id: 'bea', name: 'Bea', at: Offset(4236, 4512)),
  (id: 'tomas', name: 'Tomas', at: Offset(4488, 4296)),
];

final _shortcuts = [
  for (final (keys, description, group) in const [
    (['V'], 'Select and move', 'Tools'),
    (['S'], 'Add a step', 'Tools'),
    (['C'], 'Connect two steps', 'Tools'),
    (['Mod', 'Z'], 'Undo', 'Edit'),
    (['Mod', 'Shift', 'Z'], 'Redo', 'Edit'),
    (['Delete'], 'Delete the selected step', 'Edit'),
    (['Escape'], 'Put the tool down, then clear the selection', 'Edit'),
    (['+'], 'Zoom in', 'View'),
    (['-'], 'Zoom out', 'View'),
    (['0'], 'Zoom to 100%', 'View'),
    (['1'], 'Fit the whole diagram', 'View'),
    (['Mod', r'\'], 'Show or hide both panels', 'View'),
  ])
    RefractionShortcutEntry(keys: keys, description: description, group: group),
];

// ---------------------------------------------------------------- Undo ---

/// Every version since the screen opened. Changes with the same gesture (one
/// drag, one visit to a field) are undone together.
class _Undo<T> {
  _Undo(this.now);

  T now;
  final List<T> _past = [];
  final List<T> _next = [];
  String _gesture = '';

  bool get canUndo => _past.isNotEmpty;
  bool get canRedo => _next.isNotEmpty;

  void change(T value, [String gesture = '']) {
    if (gesture.isEmpty || gesture != _gesture) _past.add(now);
    _gesture = gesture;
    _next.clear();
    now = value;
  }

  void settle() => _gesture = '';

  void undo() => _move(_past, _next);
  void redo() => _move(_next, _past);

  void _move(List<T> from, List<T> to) {
    settle();
    if (from.isEmpty) return;
    to.add(now);
    now = from.removeLast();
  }
}

// ------------------------------------------------------------ Geometry ---

const _minZoom = 0.25;
const _maxZoom = 3.0;

/// Below this the text of a step cannot be read, so a diagram never opens
/// smaller.
const _openingZoom = 0.75;

CanvasTransform _zoomAround(CanvasTransform view, double wanted, Offset at) {
  final zoom = wanted.clamp(_minZoom, _maxZoom);
  final corner = at - (at - Offset(view.x, view.y)) * (zoom / view.zoom);
  return CanvasTransform(zoom: zoom, x: corner.dx, y: corner.dy);
}

/// The view that shows every step, clear of the tools at the bottom.
CanvasTransform _fit(List<_Step> steps, Size size, [double least = _minZoom]) {
  final middle = _sheet.center(Offset.zero);
  if (steps.isEmpty) {
    return CanvasTransform(
      zoom: 1,
      x: size.width / 2 - middle.dx,
      y: size.height / 2 - middle.dy,
    );
  }
  final all = steps
      .map((step) => step.box)
      .reduce((one, other) => one.expandToInclude(other));
  final zoom = math
      .min((size.width - 32) / all.width, (size.height - 112) / all.height)
      .clamp(least, 1.0);
  return CanvasTransform(
    zoom: zoom,
    x: (size.width - all.width * zoom) / 2 - all.left * zoom,
    y:
        math.max(32, (size.height - 64 - all.height * zoom) / 2) -
        all.top * zoom,
  );
}

/// The lines, each from the foot of one step to the head of the next.
class _LinesPainter extends CustomPainter {
  const _LinesPainter({required this.diagram, required this.color});

  final _Diagram diagram;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5;
    for (final line in diagram.lines) {
      final from = diagram.find(line.from)?.box.bottomCenter;
      final to = diagram.find(line.to)?.box.topCenter;
      if (from == null || to == null) continue;
      final (x, y) = (to.dx, to.dy - 2);
      final bend = math.max((y - from.dy).abs() / 2, 28.0);
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..cubicTo(from.dx, from.dy + bend, x, y - bend, x, y)
          ..moveTo(x - 4, y - 6)
          ..lineTo(x, y)
          ..lineTo(x + 4, y - 6),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) =>
      old.diagram != diagram || old.color != color;
}

// -------------------------------------------------------------- Pieces ---

/// The bar at the top: 48 pixels, the full width.
class _Bar extends StatelessWidget {
  const _Bar({required this.onLeave, required this.children});

  final VoidCallback onLeave;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: EdgeInsets.symmetric(horizontal: theme.spacingXs),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: theme.colors.border,
            width: theme.borderWidth,
          ),
        ),
      ),
      child: Row(
        children: [
          RefractionIconButton(
            icon: const Icon(Icons.arrow_back),
            label: 'All diagrams',
            onPressed: onLeave,
          ),
          ...children,
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Semantics(
      header: true,
      headingLevel: 1,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.resolvedTypography.label.copyWith(
          color: theme.colors.foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// A text field that shows [value], also after an undo has changed it.
class _TextControl extends StatefulWidget {
  const _TextControl({
    required this.value,
    required this.onChanged,
    this.onDone,
    this.placeholder,
    this.autofocus = false,
    this.multiline = false,
    this.invalid = false,
  });

  final String value;
  final ValueChanged<String> onChanged;

  /// Called when the field is left, and on Enter.
  final VoidCallback? onDone;
  final String? placeholder;
  final bool autofocus;
  final bool multiline;
  final bool invalid;

  @override
  State<_TextControl> createState() => _TextControlState();
}

class _TextControlState extends State<_TextControl> {
  late final _text = TextEditingController(text: widget.value);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) widget.onDone?.call();
    });
    if (widget.autofocus) {
      _text.selection = TextSelection(
        baseOffset: 0,
        extentOffset: widget.value.length,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(_TextControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _text.text) _text.text = widget.value;
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.multiline
      ? RefractionTextarea(
          controller: _text,
          focusNode: _focus,
          placeholder: widget.placeholder,
          onChanged: widget.onChanged,
          maxLines: 8,
        )
      : RefractionInput(
          controller: _text,
          focusNode: _focus,
          placeholder: widget.placeholder,
          validationState: widget.invalid
              ? RefractionInputValidationState.invalid
              : null,
          onChanged: widget.onChanged,
          onSubmitted: (_) => widget.onDone?.call(),
        );
}

class _Fact extends StatelessWidget {
  const _Fact(this.term, this.value);
  final String term;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = theme.resolvedTypography.body;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              term,
              style: style.copyWith(color: theme.colors.mutedForeground),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: style.copyWith(color: theme.colors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// One step on the canvas.
class _StepCard extends StatefulWidget {
  const _StepCard({
    required this.step,
    required this.selected,
    required this.comments,
    required this.onPressed,
    this.onMove,
    this.onMoveStart,
    this.onNudge,
  });

  final _Step step;
  final bool selected;
  final int comments;
  final VoidCallback onPressed;
  final VoidCallback? onMoveStart;

  /// How far it has been dragged since the last call.
  final ValueChanged<Offset>? onMove;

  /// An arrow key asks for a small move.
  final ValueChanged<Offset>? onNudge;

  @override
  State<_StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<_StepCard> {
  bool _focused = false;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      widget.onPressed();
      return KeyEventResult.handled;
    }
    final way = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => const Offset(-8, 0),
      LogicalKeyboardKey.arrowRight => const Offset(8, 0),
      LogicalKeyboardKey.arrowUp => const Offset(0, -8),
      LogicalKeyboardKey.arrowDown => const Offset(0, 8),
      _ => null,
    };
    if (way == null || widget.onNudge == null) return KeyEventResult.ignored;
    widget.onNudge!(way);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final step = widget.step;
    final muted = type.caption.copyWith(color: colors.mutedForeground);
    final comments = widget.comments;
    final marked = widget.selected || _focused;
    final facts = [step.by, step.takes].where((text) => text.isNotEmpty);

    return Focus(
      onKeyEvent: _onKey,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: Semantics(
        button: true,
        selected: widget.selected,
        label: [
          step.title,
          ...facts,
          if (comments > 0) comments == 1 ? '1 comment' : '$comments comments',
        ].join(', '),
        onTap: widget.onPressed,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: widget.onPressed,
            onPanStart: widget.onMove == null
                ? null
                : (_) => widget.onMoveStart?.call(),
            onPanUpdate: widget.onMove == null
                ? null
                : (details) => widget.onMove!(details.delta),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: theme.spacingMd),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(theme.radiusMd),
                border: Border.all(
                  color: marked ? colors.primary : colors.border,
                  width: theme.borderWidth,
                ),
                boxShadow: marked
                    ? [
                        BoxShadow(
                          color: colors.primary,
                          spreadRadius: theme.borderWidth,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                spacing: theme.spacingSm,
                children: [
                  Icon(step.kind.icon, size: 16, color: colors.primary),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.label.copyWith(
                            color: colors.cardForeground,
                          ),
                        ),
                        Text(
                          facts.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                  if (comments > 0) ...[
                    Icon(
                      Icons.mode_comment_outlined,
                      size: 14,
                      color: colors.mutedForeground,
                    ),
                    Text('$comments', style: muted),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Who has access, and a way to give it to somebody else.
class _ShareForm extends StatefulWidget {
  const _ShareForm({required this.people});

  /// Kept by the editor, so that it is still there when this opens again.
  final List<(String, String)> people;

  @override
  State<_ShareForm> createState() => _ShareFormState();
}

class _ShareFormState extends State<_ShareForm> {
  String _email = '';
  String _access = 'Can view';
  String? _problem;

  void _invite() {
    final valid = RegExp(r'^\S+@\S+\.\S+$').hasMatch(_email);
    setState(() {
      _problem = valid
          ? null
          : 'Write a full email address, like sam@example.com.';
      if (!valid) return;
      widget.people.add((_email, _access));
      _email = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final body = theme.resolvedTypography.body;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacingMd,
      children: [
        Text(
          'People you invite get an email with a link.',
          style: body.copyWith(color: theme.colors.mutedForeground),
        ),
        RefractionField(
          label: 'Email',
          hint: _problem,
          child: _TextControl(
            value: _email,
            invalid: _problem != null,
            onChanged: (value) => setState(() => _email = value),
          ),
        ),
        RefractionField(
          label: 'Access',
          child: RefractionSelect<String>(
            value: _access,
            onChanged: (value) => setState(() => _access = value ?? _access),
            items: [
              for (final access in ['Can view', 'Can comment', 'Can edit'])
                DropdownMenuItem(value: access, child: Text(access)),
            ],
          ),
        ),
        RefractionButton(onPressed: _invite, child: const Text('Invite')),
        for (final (who, access) in widget.people)
          MergeSemantics(
            child: Row(
              spacing: theme.spacingMd,
              children: [
                Expanded(
                  child: Text(
                    who,
                    overflow: TextOverflow.ellipsis,
                    style: body.copyWith(color: theme.colors.foreground),
                  ),
                ),
                Text(
                  access,
                  style: body.copyWith(color: theme.colors.mutedForeground),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A line to write a comment on.
class _CommentBox extends StatefulWidget {
  const _CommentBox({required this.onSend});
  final ValueChanged<String> onSend;

  @override
  State<_CommentBox> createState() => _CommentBoxState();
}

class _CommentBoxState extends State<_CommentBox> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    _text.clear();
    widget.onSend(text);
  }

  @override
  Widget build(BuildContext context) => Row(
    spacing: context.refractionTheme.spacingSm,
    children: [
      Expanded(
        child: RefractionInput(
          controller: _text,
          placeholder: 'Add a comment',
          onSubmitted: (_) => _send(),
        ),
      ),
      RefractionButton(
        onPressed: _send,
        variant: RefractionButtonVariant.outline,
        child: const Text('Send'),
      ),
    ],
  );
}

// -------------------------------------------------------------- Editor ---

enum _Tool { select, step, connect }

class _Editor extends StatefulWidget {
  const _Editor({
    super.key,
    required this.start,
    required this.viewer,
    required this.onLeave,
  });

  final _Diagram start;
  final bool viewer;
  final VoidCallback onLeave;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  final _canvas = GlobalKey();
  final _keys = FocusNode(debugLabel: 'Workspace');

  late final _undo = _Undo(widget.start);
  late final _said = [if (widget.start.steps.isNotEmpty) ..._remarks];
  final _people = [
    ('You', 'Owner'),
    ('Bea Lindqvist', 'Can edit'),
    ('Tomas Adeyemi', 'Can edit'),
  ];

  /// Where the canvas is. Until somebody moves it, the diagram stays fitted
  /// while the window or a panel changes size.
  CanvasTransform? _moved;
  Size _size = Size.zero;

  Timer? _saving;
  String? _selected;
  String? _from;
  String? _fresh;
  _Tool _tool = _Tool.select;
  bool _stepsOpen = true;
  bool _detailsOpen = true;
  bool _besideOpen = false;
  bool _grid = true;

  /// The name being written, while somebody renames the diagram.
  String? _newName;
  bool _asked = false;
  bool _previewing = false;
  bool _wide = true;
  bool _phone = false;
  int _added = 0;
  int _drags = 0;
  Offset _dragged = Offset.zero;

  _Diagram get _diagram => _undo.now;
  bool get _readOnly => widget.viewer || _previewing;
  bool get _canEdit => !_readOnly && !_phone;
  CanvasTransform get _view =>
      _moved ?? _fit(widget.start.steps, _size, _openingZoom);

  @override
  void dispose() {
    _saving?.cancel();
    _keys.dispose();
    super.dispose();
  }

  // --- What can be done.

  void _save() {
    _saving?.cancel();
    _saving = Timer(const Duration(milliseconds: 900), () {
      setState(() => _saving = null);
    });
  }

  void _change(_Diagram next, [String gesture = '']) => setState(() {
    _undo.change(next, gesture);
    _save();
  });

  void _goBack() => setState(() {
    if (!_undo.canUndo) return;
    _undo.undo();
    _save();
  });

  void _goForward() => setState(() {
    if (!_undo.canRedo) return;
    _undo.redo();
    _save();
  });

  void _edit(_Step step, [String gesture = '']) => _change(
    _diagram.copyWith(
      steps: [
        for (final other in _diagram.steps) other.id == step.id ? step : other,
      ],
    ),
    gesture,
  );

  void _zoomTo(double zoom) => setState(() {
    _moved = _zoomAround(_view, zoom, _size.center(Offset.zero));
  });

  void _pickTool(_Tool tool) => setState(() {
    _tool = tool;
    _from = null;
  });

  void _select(String? id) => setState(() {
    _selected = id;
    _besideOpen = id != null;
  });

  void _addStep(Offset at) {
    final view = _view;
    final corner =
        (at - Offset(view.x, view.y)) / view.zoom -
        _stepSize.center(Offset.zero);
    final step = _Step(
      'new-${_added += 1}',
      corner.dx.roundToDouble(),
      corner.dy.roundToDouble(),
      _diagram.steps.isEmpty ? _Kind.start : _Kind.step,
      '',
      'Support',
      '',
    );
    _moved = view;
    _fresh = step.id;
    _detailsOpen = true;
    _change(_diagram.copyWith(steps: [..._diagram.steps, step]));
    _pickTool(_Tool.select);
    _select(step.id);
  }

  void _connect(String from, String to) {
    _pickTool(_Tool.select);
    _select(from);
    final lines = _diagram.lines;
    if (lines.any((line) => line.from == from && line.to == to)) return;
    final leaving = lines.where((line) => line.from == from).length;
    final label = _diagram.find(from)?.kind == _Kind.decision && leaving < 2
        ? ['Yes', 'No'][leaving]
        : null;
    _change(_diagram.copyWith(lines: [...lines, _Line(from, to, label)]));
  }

  void _press(_Step step) {
    if (_tool != _Tool.connect) return _phone ? _show(step) : _select(step.id);
    final from = _from;
    if (from == null) {
      setState(() => _from = step.id);
    } else if (from != step.id) {
      _connect(from, step.id);
    }
  }

  /// Selects a step and brings it into view: above the sheet on a phone.
  void _show(_Step step) {
    final zoom = _view.zoom;
    final middle = step.box.center * zoom;
    _moved = CanvasTransform(
      zoom: zoom,
      x: _size.width / 2 - middle.dx,
      y: _size.height * (_phone ? 0.2 : 0.5) - middle.dy,
    );
    _select(step.id);
  }

  void _startDrag() {
    _drags += 1;
    _dragged = Offset.zero;
  }

  void _drag(_Step step, Offset by) {
    // In whole steps of 8, so that what is lined up stays lined up.
    double whole(double value) => (value / 8).truncateToDouble() * 8;
    _dragged += by;
    final moved = Offset(whole(_dragged.dx), whole(_dragged.dy));
    if (moved == Offset.zero) return;
    _dragged -= moved;
    _selected = step.id;
    _edit(
      step.copyWith(x: step.x + moved.dx, y: step.y + moved.dy),
      'drag $_drags',
    );
  }

  void _delete(_Step step) {
    final lines = _diagram.lines.where(
      (line) => line.from == step.id || line.to == step.id,
    );
    _change(_diagram.without({step.id}));
    _select(null);
    _keys.requestFocus();
    _say('“${step.title}” deleted', () {
      _change(
        _diagram.copyWith(
          steps: [..._diagram.steps, step],
          lines: [..._diagram.lines, ...lines],
        ),
      );
    });
  }

  void _duplicate(_Step step) {
    final copy = step.copyWith(
      id: 'new-${_added += 1}',
      x: step.x + 24,
      y: step.y + 24,
    );
    _change(_diagram.copyWith(steps: [..._diagram.steps, copy]));
    _select(copy.id);
  }

  /// Says what has just been done, with a way back that keeps what came after.
  void _say(String message, VoidCallback onUndo) {
    unawaited(
      RefractionSnackbar.show(
        context: context,
        message: message,
        actionLabel: 'Undo',
        onAction: () {
          if (mounted) onUndo();
        },
        // Clear of the tools.
        style: const RefractionSnackbarStyle(
          margin: EdgeInsets.fromLTRB(16, 0, 16, 76),
        ),
      ),
    );
  }

  void _rename() {
    final name = _newName?.trim() ?? '';
    setState(() => _newName = null);
    if (name.isEmpty || name == _diagram.name) return;
    _change(_diagram.copyWith(name: name));
  }

  void _toggleBoth() => setState(() {
    _stepsOpen = _detailsOpen = !(_stepsOpen || _detailsOpen);
  });

  void _openShortcuts() {
    unawaited(
      RefractionShortcutsDialog.show(
        context,
        shortcuts: _shortcuts,
        groupOrder: const ['Tools', 'Edit', 'View'],
      ),
    );
  }

  void _openSteps() {
    unawaited(
      RefractionSheet.show<void>(
        context: context,
        side: RefractionSheetSide.left,
        width: 304,
        title: const Text('Steps'),
        description: Text(_diagram.count),
        content: Builder(
          builder: (context) => _stepList((step) {
            Navigator.of(context).pop();
            _show(step);
          }),
        ),
      ),
    );
  }

  void _openHistory() {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    final body = type.body.copyWith(color: theme.colors.foreground);
    unawaited(
      RefractionSheet.show<void>(
        context: context,
        title: const Text('Version history'),
        description: const Text('Going back keeps every later version.'),
        content: Builder(
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: theme.spacingLg,
            children: [
              for (final version in _versions)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: theme.spacingXs,
                  children: [
                    Text(
                      version.when,
                      style: body.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(version.what, style: body),
                    Text(
                      version.who,
                      style: type.caption.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                    if (_canEdit)
                      RefractionButton(
                        variant: RefractionButtonVariant.outline,
                        size: RefractionButtonSize.sm,
                        semanticLabel: 'Go back to ${version.when}',
                        onPressed: () {
                          Navigator.of(context).pop();
                          final before = _diagram;
                          _change(version.diagram);
                          _select(null);
                          _say(
                            'Went back to ${version.when}',
                            () => _change(before),
                          );
                        },
                        child: const Text('Go back to this'),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _share() {
    unawaited(
      RefractionDialog.show<void>(
        context: context,
        title: Text('Share “${_diagram.name}”'),
        content: _ShareForm(people: _people),
        actions: [
          Builder(
            builder: (context) => RefractionButton(
              variant: RefractionButtonVariant.ghost,
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  // --- Keys.

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused?.findAncestorWidgetOfExactType<EditableText>() != null) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    final selected = _diagram.find(_selected);
    VoidCallback? run;
    if (keyboard.isMetaPressed || keyboard.isControlPressed) {
      run = switch (event.logicalKey) {
        LogicalKeyboardKey.keyZ when _canEdit =>
          keyboard.isShiftPressed ? _goForward : _goBack,
        LogicalKeyboardKey.backslash => _toggleBoth,
        _ => null,
      };
    } else {
      run = switch (event.character) {
        '+' || '=' => () => _zoomTo(_view.zoom * 1.25),
        '-' => () => _zoomTo(_view.zoom / 1.25),
        '0' => () => _zoomTo(1),
        '1' => _fitAll,
        '?' => _openShortcuts,
        _ => null,
      };
      run ??= switch (event.logicalKey) {
        LogicalKeyboardKey.escape =>
          _tool == _Tool.select
              ? () => _select(null)
              : () => _pickTool(_Tool.select),
        LogicalKeyboardKey.keyV when _canEdit => () => _pickTool(_Tool.select),
        LogicalKeyboardKey.keyS when _canEdit => () => _pickTool(_Tool.step),
        LogicalKeyboardKey.keyC when _canEdit => () => _pickTool(_Tool.connect),
        LogicalKeyboardKey.enter when _canEdit && _tool == _Tool.step =>
          () => _addStep(_size.center(Offset.zero)),
        LogicalKeyboardKey.delete || LogicalKeyboardKey.backspace
            when _canEdit && selected != null =>
          () => _delete(selected),
        _ => null,
      };
    }
    if (run == null) return KeyEventResult.ignored;
    run();
    return KeyEventResult.handled;
  }

  void _fitAll() => setState(() => _moved = _fit(_diagram.steps, _size));

  // --- What it looks like.

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _wide = constraints.maxWidth >= 1024;
      _phone = constraints.maxWidth < 768;
      if (!_canEdit) _tool = _Tool.select;
      return Focus(
        focusNode: _keys,
        autofocus: true,
        onKeyEvent: _onKey,
        child: Column(
          children: [
            _bar(),
            Expanded(child: _wide ? _threePanes() : _oneAndASheet()),
          ],
        ),
      );
    },
  );

  Widget _bar() {
    final theme = context.refractionTheme;
    final muted = theme.resolvedTypography.caption.copyWith(
      color: theme.colors.mutedForeground,
    );
    final shown = _wide ? _detailsOpen : _besideOpen;
    return _Bar(
      onLeave: widget.onLeave,
      children: [
        if (!_phone)
          RefractionIconButton(
            icon: const Icon(Icons.view_sidebar_outlined),
            label: _wide && _stepsOpen ? 'Hide steps' : 'Show steps',
            pressed: _wide ? _stepsOpen : null,
            onPressed: _wide
                ? () => setState(() => _stepsOpen = !_stepsOpen)
                : _openSteps,
          ),
        Expanded(
          child: _phone
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Heading(_diagram.name),
                    Text(
                      _readOnly ? 'View only' : 'View and comment',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ],
                )
              : Row(
                  spacing: theme.spacingSm,
                  children: [
                    Flexible(child: _name()),
                    if (_readOnly)
                      const RefractionBadge(
                        variant: RefractionBadgeVariant.secondary,
                        child: Text('View only'),
                      )
                    else
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _saving == null ? 'Saved' : 'Saving…',
                          style: muted,
                        ),
                      ),
                  ],
                ),
        ),
        Semantics(
          label: 'Also here: Bea Lindqvist and Tomas Adeyemi',
          excludeSemantics: true,
          child: RefractionAvatarGroup(
            size: 24,
            max: _phone ? 1 : 3,
            avatars: const [
              RefractionAvatar(fallbackText: 'BL'),
              RefractionAvatar(fallbackText: 'TA'),
            ],
          ),
        ),
        SizedBox(width: theme.spacingXs),
        if (!_phone) ...[
          RefractionIconButton(
            icon: const Icon(Icons.history),
            label: 'Version history',
            onPressed: _openHistory,
          ),
          RefractionIconButton(
            icon: const Icon(Icons.info_outline),
            label: shown ? 'Hide details' : 'Show details',
            pressed: shown,
            onPressed: () => setState(() {
              if (_wide) {
                _detailsOpen = !_detailsOpen;
              } else {
                _besideOpen = !_besideOpen;
              }
            }),
          ),
        ],
        RefractionDropdownMenu(
          triggerBuilder: (context, toggle) => RefractionIconButton(
            icon: const Icon(Icons.more_horiz),
            label: 'More actions',
            onPressed: toggle,
          ),
          items: [
            if (_phone) ...[
              RefractionDropdownItem(
                label: 'List of steps',
                onSelected: _openSteps,
              ),
              RefractionDropdownItem(
                label: 'Version history',
                onSelected: _openHistory,
              ),
            ],
            RefractionDropdownItem(
              label: _grid ? 'Hide the grid' : 'Show the grid',
              onSelected: () => setState(() => _grid = !_grid),
            ),
            if (!widget.viewer)
              RefractionDropdownItem(
                label: _previewing ? 'Back to editing' : 'See it as a viewer',
                onSelected: () => setState(() => _previewing = !_previewing),
              ),
            if (!_phone)
              RefractionDropdownItem(
                label: 'Keyboard shortcuts',
                shortcut: '?',
                onSelected: _openShortcuts,
              ),
          ],
        ),
        SizedBox(width: theme.spacingXs),
        if (widget.viewer)
          RefractionButton(
            size: RefractionButtonSize.sm,
            onPressed: _asked ? null : () => setState(() => _asked = true),
            child: Text(_asked ? 'Asked to edit' : 'Ask to edit'),
          )
        else if (_previewing)
          RefractionButton(
            size: RefractionButtonSize.sm,
            onPressed: () => setState(() => _previewing = false),
            child: const Text('Back to editing'),
          )
        else
          RefractionButton(
            size: RefractionButtonSize.sm,
            onPressed: _share,
            child: const Text('Share'),
          ),
        SizedBox(width: theme.spacingXs),
      ],
    );
  }

  /// The name of the diagram, renamed where it stands.
  Widget _name() {
    final draft = _newName;
    if (_canEdit && draft != null) {
      return SizedBox(
        width: 240,
        child: _TextControl(
          value: draft,
          autofocus: true,
          onChanged: (name) => setState(() => _newName = name),
          onDone: _rename,
        ),
      );
    }
    if (!_canEdit) return _Heading(_diagram.name);
    return RefractionButton(
      variant: RefractionButtonVariant.ghost,
      size: RefractionButtonSize.sm,
      onPressed: () => setState(() => _newName = _diagram.name),
      child: _Heading(_diagram.name),
    );
  }

  Widget _threePanes() {
    // Both panels are given in percent of the window, and open again as wide
    // as they started.
    return RefractionResizableLayout(
      dividerLabel: 'Width of the panel',
      defaultSizes: [
        if (_stepsOpen) 18,
        if (_stepsOpen && _detailsOpen) 62 else if (_stepsOpen) 82,
        if (!_stepsOpen && _detailsOpen) 80 else if (!_stepsOpen) 100,
        if (_detailsOpen) 20,
      ],
      minSizes: [if (_stepsOpen) 16, 40, if (_detailsOpen) 20],
      maxSizes: [if (_stepsOpen) 30, 84, if (_detailsOpen) 32],
      children: [
        if (_stepsOpen)
          Column(
            children: [
              RefractionPaneHeader(
                title: const Text('Steps'),
                subtitle: Text(_diagram.count),
              ),
              Expanded(child: SingleChildScrollView(child: _stepList(_show))),
            ],
          ),
        _work(),
        if (_detailsOpen)
          Column(
            children: [
              RefractionPaneHeader(
                title: Text(_detailsTitle),
                subtitle: Text(_detailsSubtitle),
              ),
              Expanded(child: SingleChildScrollView(child: _details())),
            ],
          ),
      ],
    );
  }

  /// The canvas with the full width, and the details over it: at the side, or
  /// from the bottom on a phone. The diagram beside them can still be used.
  Widget _oneAndASheet() {
    final theme = context.refractionTheme;
    final line = BorderSide(
      color: theme.colors.border,
      width: theme.borderWidth,
    );
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          Positioned.fill(child: _work()),
          if (_besideOpen)
            Positioned(
              top: _phone ? null : 0,
              right: 0,
              bottom: 0,
              left: _phone ? 0 : null,
              width: _phone ? null : 304,
              child: Container(
                constraints: _phone
                    ? BoxConstraints(maxHeight: constraints.maxHeight * 0.6)
                    : null,
                decoration: BoxDecoration(
                  color: theme.colors.background,
                  boxShadow: theme.elevationMd,
                  border: Border(
                    top: _phone ? line : BorderSide.none,
                    left: _phone ? BorderSide.none : line,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RefractionPaneHeader(
                      title: Text(_detailsTitle),
                      subtitle: Text(_detailsSubtitle),
                      actions: [
                        RefractionIconButton(
                          icon: const Icon(Icons.close),
                          label: 'Close details',
                          onPressed: () => setState(() => _besideOpen = false),
                        ),
                      ],
                    ),
                    Flexible(
                      fit: _phone ? FlexFit.loose : FlexFit.tight,
                      child: SingleChildScrollView(child: _details()),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stepList(ValueChanged<_Step> onPressed) {
    final theme = context.refractionTheme;
    if (_diagram.steps.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(theme.spacingLg),
        child: Text(
          'Steps you add are listed here, so that you can find them in a '
          'large diagram.',
          style: theme.resolvedTypography.body.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.all(theme.spacingSm),
      child: RefractionListItemGroup(
        kind: RefractionListKind.navigation,
        children: [
          for (final step in _diagram.steps)
            RefractionListItem(
              density: RefractionListItemDensity.compact,
              // A step is found by its name, so it wraps and is not cut.
              title: Text(step.title, maxLines: 2),
              leading: Icon(
                step.kind.icon,
                size: 16,
                color: theme.colors.mutedForeground,
              ),
              selected: step.id == _selected,
              onTap: () => onPressed(step),
            ),
        ],
      ),
    );
  }

  Widget _work() {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final hint = switch (_tool) {
      _Tool.select => null,
      _Tool.step => 'Press where the step goes. Esc puts the tool down.',
      _Tool.connect when _from == null =>
        'Press the step the line starts from.',
      _Tool.connect => 'Now press the step it leads to.',
    };
    return LayoutBuilder(
      key: _canvas,
      builder: (context, constraints) {
        _size = constraints.biggest;
        final view = _view;
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTapUp: (details) {
                  if (_tool == _Tool.step) {
                    _addStep(details.localPosition);
                  } else {
                    _keys.requestFocus();
                    _select(null);
                  }
                },
                child: RefractionInfiniteCanvas(
                  zoom: view.zoom,
                  x: view.x,
                  y: view.y,
                  minZoom: _minZoom,
                  maxZoom: _maxZoom,
                  showGrid: _grid,
                  onTransformChange: (next) => setState(() => _moved = next),
                  child: SizedBox.fromSize(size: _sheet, child: _drawing()),
                ),
              ),
            ),
            if (_diagram.steps.isNotEmpty)
              RefractionLiveCursors(
                cursors: [
                  for (final (:id, :name, :at) in _pointers)
                    CursorData(
                      id: id,
                      name: name,
                      x: at.dx * view.zoom + view.x,
                      y: at.dy * view.zoom + view.y,
                    ),
                ],
              ),
            if (_diagram.steps.isEmpty && _tool == _Tool.select)
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 64),
                  child: RefractionEmptyState(
                    title: const Text(
                      'Start with the first thing that happens',
                    ),
                    description: Text(
                      _canEdit
                          ? 'Add a step, name it, then draw a line to what comes '
                                'next.'
                          : 'There is nothing here yet. Add the first step in a '
                                'wider window.',
                    ),
                    actions: [
                      if (_canEdit)
                        RefractionButton(
                          variant: RefractionButtonVariant.outline,
                          onPressed: () => _addStep(_size.center(Offset.zero)),
                          child: const Text('Add the first step'),
                        ),
                    ],
                  ),
                ),
              ),
            if (hint != null)
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.all(theme.spacingMd),
                  child: _floating(
                    padding: EdgeInsets.symmetric(
                      horizontal: theme.spacingMd,
                      vertical: theme.spacingSm,
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        hint,
                        style: type.caption.copyWith(
                          color: colors.popoverForeground,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.all(theme.spacingMd),
                child: _tools(view),
              ),
            ),
          ],
        );
      },
    );
  }

  /// A small bar over the canvas.
  Widget _floating({required EdgeInsets padding, required Widget child}) {
    final theme = context.refractionTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.popover,
        borderRadius: BorderRadius.circular(theme.radiusLg),
        border: Border.all(
          color: theme.colors.border,
          width: theme.borderWidth,
        ),
        boxShadow: theme.elevationMd,
      ),
      child: Padding(padding: padding, child: child),
    );
  }

  Widget _drawing() {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _LinesPainter(
              diagram: _diagram,
              color: colors.mutedForeground.withValues(alpha: 0.7),
            ),
          ),
        ),
        for (final line in _diagram.lines)
          if ((_diagram.find(line.from), _diagram.find(line.to), line.label)
              case (final from?, final to?, final label?))
            Positioned(
              left: (from.box.center.dx + to.box.center.dx) / 2 - 20,
              top: (from.box.bottom + to.box.top) / 2 - 10,
              width: 40,
              height: 20,
              child: Center(
                child: ColoredBox(
                  color: colors.background,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      label,
                      style: theme.resolvedTypography.caption.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        for (final step in _diagram.steps)
          Positioned.fromRect(
            key: ValueKey(step.id),
            rect: step.box,
            child: _StepCard(
              step: step,
              selected: step.id == _selected || step.id == _from,
              comments: _said.where((remark) => remark.step == step.id).length,
              onPressed: () => _press(step),
              onMoveStart: _startDrag,
              onMove: _canEdit && _tool == _Tool.select
                  ? (by) => _drag(step, by)
                  : null,
              onNudge: _canEdit
                  ? (by) => _edit(
                      step.copyWith(x: step.x + by.dx, y: step.y + by.dy),
                      'nudge ${step.id}',
                    )
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _tools(CanvasTransform view) {
    final theme = context.refractionTheme;
    final percent = '${(view.zoom * 100).round()}%';
    Widget button(IconData icon, String label, VoidCallback? run) =>
        RefractionIconButton(icon: Icon(icon), label: label, onPressed: run);
    Widget tool(IconData icon, String label, _Tool tool) =>
        RefractionIconButton(
          icon: Icon(icon),
          label: label,
          pressed: _tool == tool,
          onPressed: () => _pickTool(tool),
        );
    final line = Container(
      width: theme.borderWidth,
      height: 20,
      margin: EdgeInsets.symmetric(horizontal: theme.spacingXs),
      color: theme.colors.border,
    );
    return _floating(
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_canEdit) ...[
            tool(Icons.near_me_outlined, 'Select and move', _Tool.select),
            tool(Icons.add_box_outlined, 'Add a step', _Tool.step),
            tool(Icons.timeline, 'Connect two steps', _Tool.connect),
            line,
            button(Icons.undo, 'Undo', _undo.canUndo ? _goBack : null),
            button(Icons.redo, 'Redo', _undo.canRedo ? _goForward : null),
            line,
          ],
          button(
            Icons.remove,
            'Zoom out',
            view.zoom <= _minZoom ? null : () => _zoomTo(view.zoom / 1.25),
          ),
          SizedBox(
            width: 64,
            child: RefractionButton(
              variant: RefractionButtonVariant.ghost,
              size: RefractionButtonSize.sm,
              semanticLabel: 'Zoom is $percent. Set it to 100%',
              onPressed: () => _zoomTo(1),
              style: const RefractionButtonStyle(padding: EdgeInsets.zero),
              child: ExcludeSemantics(child: Text(percent)),
            ),
          ),
          button(
            Icons.add,
            'Zoom in',
            view.zoom >= _maxZoom ? null : () => _zoomTo(view.zoom * 1.25),
          ),
          button(Icons.fit_screen, 'Fit the whole diagram', _fitAll),
        ],
      ),
    );
  }

  // --- The details of what is selected, or of the diagram.

  String get _detailsTitle => _diagram.find(_selected)?.kind.label ?? 'Diagram';
  String get _detailsSubtitle =>
      _diagram.find(_selected)?.title ?? 'Nothing selected';

  Widget _details() {
    final theme = context.refractionTheme;
    final step = _diagram.find(_selected);
    return Padding(
      key: ValueKey('details of ${step?.id}'),
      padding: EdgeInsets.all(theme.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacingLg,
        children: step == null ? _aboutDiagram() : _aboutStep(step),
      ),
    );
  }

  List<Widget> _aboutDiagram() {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    return [
      if (_canEdit)
        RefractionField(
          label: 'What it shows',
          child: _TextControl(
            multiline: true,
            value: _diagram.about,
            placeholder: 'Who is this for, and where does it start and end?',
            onChanged: (about) =>
                _change(_diagram.copyWith(about: about), 'about'),
            onDone: _undo.settle,
          ),
        )
      else if (_diagram.about.isNotEmpty)
        Text(
          _diagram.about,
          style: type.body.copyWith(color: theme.colors.foreground),
        ),
      _Fact('Steps', '${_diagram.steps.length}'),
      _Fact('Lines', '${_diagram.lines.length}'),
      const _Fact('Owner', 'You'),
      RefractionField(
        label: 'Show the grid',
        layout: RefractionFieldLayout.inline,
        child: RefractionSwitch(
          value: _grid,
          onChanged: (shown) => setState(() => _grid = shown),
        ),
      ),
      Text(
        _canEdit
            ? 'Select a step to see and change its details here.'
            : 'Select a step to see its details here.',
        style: type.caption.copyWith(color: theme.colors.mutedForeground),
      ),
    ];
  }

  List<Widget> _aboutStep(_Step step) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    final body = type.body.copyWith(color: theme.colors.foreground);
    final muted = type.caption.copyWith(color: theme.colors.mutedForeground);
    final leaving = _diagram.lines.where((line) => line.from == step.id);
    final said = _said.where((remark) => remark.step == step.id);
    Widget heading(String text) => Semantics(
      header: true,
      headingLevel: 3,
      child: Text(text, style: body.copyWith(fontWeight: FontWeight.w600)),
    );

    return [
      if (_canEdit) ...[
        RefractionField(
          label: 'Name',
          child: _TextControl(
            value: step.name,
            placeholder: 'Untitled step',
            autofocus: _fresh == step.id,
            onChanged: (name) =>
                _edit(step.copyWith(name: name), 'name ${step.id}'),
            onDone: _undo.settle,
          ),
        ),
        RefractionField(
          label: 'Kind',
          child: RefractionSelect<_Kind>(
            value: step.kind,
            onChanged: (kind) => _edit(step.copyWith(kind: kind)),
            items: [
              for (final kind in _Kind.values)
                DropdownMenuItem(value: kind, child: Text(kind.label)),
            ],
          ),
        ),
        RefractionField(
          label: 'Done by',
          child: RefractionSelect<String>(
            value: step.by,
            onChanged: (team) => _edit(step.copyWith(by: team)),
            items: [
              for (final team in _teams)
                DropdownMenuItem(value: team, child: Text(team)),
            ],
          ),
        ),
        RefractionField(
          label: 'Takes',
          child: _TextControl(
            value: step.takes,
            placeholder: '1 day',
            onChanged: (takes) =>
                _edit(step.copyWith(takes: takes), 'takes ${step.id}'),
            onDone: _undo.settle,
          ),
        ),
        RefractionField(
          label: 'Notes',
          child: _TextControl(
            multiline: true,
            value: step.notes,
            onChanged: (notes) =>
                _edit(step.copyWith(notes: notes), 'notes ${step.id}'),
            onDone: _undo.settle,
          ),
        ),
      ] else ...[
        _Fact('Done by', step.by),
        _Fact('Takes', step.takes.isEmpty ? 'Not filled in' : step.takes),
        if (step.notes.isNotEmpty) _Fact('Notes', step.notes),
      ],
      if (leaving.isNotEmpty) ...[
        heading('Leads to'),
        for (final line in leaving)
          Row(
            children: [
              Expanded(
                child: Text(
                  [?line.label, _diagram.find(line.to)?.title ?? ''].join(': '),
                  style: body,
                ),
              ),
              if (_canEdit)
                RefractionIconButton(
                  icon: const Icon(Icons.close),
                  label: 'Remove the line to ${_diagram.find(line.to)?.title}',
                  size: RefractionIconButtonSize.xs,
                  onPressed: () => _change(
                    _diagram.copyWith(
                      lines: [
                        ..._diagram.lines.where((other) => other != line),
                      ],
                    ),
                  ),
                ),
            ],
          ),
      ],
      heading('Comments'),
      for (final remark in said)
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${remark.who}, ${remark.when}', style: muted),
              Text(remark.text, style: body),
            ],
          ),
        ),
      if (_readOnly)
        if (said.isEmpty)
          Text('No comments on this step.', style: muted)
        else
          const SizedBox.shrink()
      else
        _CommentBox(
          onSend: (text) => setState(
            () => _said.add(_Remark(step.id, 'You', 'Just now', text)),
          ),
        ),
      if (_canEdit)
        Wrap(
          spacing: theme.spacingSm,
          runSpacing: theme.spacingSm,
          children: [
            RefractionButton(
              variant: RefractionButtonVariant.outline,
              size: RefractionButtonSize.sm,
              onPressed: () => _duplicate(step),
              child: const Text('Duplicate'),
            ),
            RefractionButton(
              variant: RefractionButtonVariant.outline,
              size: RefractionButtonSize.sm,
              onPressed: () => _delete(step),
              child: const Text('Delete'),
            ),
          ],
        )
      else if (_phone && !_readOnly)
        Text(
          'To change this step, open the diagram in a wider window.',
          style: muted,
        ),
    ];
  }
}

// ----------------------------------------------------- Before the diagram ---

class _Opening extends StatelessWidget {
  const _Opening({required this.onLeave});
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    Widget lines(List<double> widths) => Padding(
      padding: EdgeInsets.all(theme.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: theme.spacingLg,
        children: [
          for (final width in widths)
            RefractionSkeleton(
              shape: SkeletonShape.text,
              width: width,
              height: 16,
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1024;
        return Column(
          children: [
            _Bar(
              onLeave: onLeave,
              children: [
                Semantics(
                  header: true,
                  headingLevel: 1,
                  label: 'Opening the diagram',
                  child: const RefractionSkeleton(
                    shape: SkeletonShape.text,
                    width: 160,
                    height: 16,
                  ),
                ),
                const Spacer(),
                const RefractionSkeleton(
                  shape: SkeletonShape.circular,
                  width: 24,
                  height: 24,
                ),
                SizedBox(width: theme.spacingSm),
                const RefractionSkeleton(width: 64, height: 32),
                SizedBox(width: theme.spacingXs),
              ],
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (wide)
                    SizedBox(
                      width: 240,
                      child: lines(const [168, 128, 144, 112, 160]),
                    ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          spacing: 48,
                          children: [
                            for (var i = 0; i < 4; i += 1)
                              const RefractionSkeleton(width: 232, height: 76),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (wide)
                    SizedBox(width: 272, child: lines(const [208, 208, 208])),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NotOpened extends StatelessWidget {
  const _NotOpened({required this.onRetry, required this.onLeave});
  final VoidCallback onRetry;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _Bar(
        onLeave: onLeave,
        children: [Expanded(child: _Heading(_returns.name))],
      ),
      Expanded(
        child: Center(
          child: SingleChildScrollView(
            child: Semantics(
              liveRegion: true,
              child: RefractionEmptyState(
                icon: const Icon(Icons.warning_amber_rounded),
                tone: RefractionEmptyStateTone.danger,
                title: const Text('This diagram did not open'),
                description: const Text(
                  'The connection dropped before it arrived. Your diagram is '
                  'safe: nothing was changed.',
                ),
                actions: [
                  RefractionButton(
                    onPressed: onRetry,
                    child: const Text('Try again'),
                  ),
                  RefractionButton(
                    variant: RefractionButtonVariant.outline,
                    onPressed: onLeave,
                    child: const Text('All diagrams'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
