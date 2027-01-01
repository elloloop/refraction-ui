import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _people = [
  ComposerCandidate(id: 'ada', display: 'Ada Lovelace', subtitle: 'ada'),
  ComposerCandidate(id: 'grace', display: 'Grace Hopper', subtitle: 'grace'),
  ComposerCandidate(id: 'alan', display: 'Alan Turing', subtitle: 'alan'),
];
const _commands = [
  ComposerCandidate(
    id: 'summarise',
    display: 'summarise',
    subtitle: 'Say it in short',
  ),
  ComposerCandidate(id: 'fix', display: 'fix', subtitle: 'Correct the words'),
];

List<ComposerCandidate> _find(List<ComposerCandidate> list, String query) => [
  for (final item in list)
    if (item.display.toLowerCase().contains(query.toLowerCase())) item,
];

final _triggers = [
  ComposerTrigger(
    id: 'mention',
    symbol: '@',
    resolve: (query) => _find(_people, query),
  ),
  ComposerTrigger(
    id: 'slash',
    symbol: '/',
    scope: ComposerTriggerScope.startOfMessage,
    resolve: (query) => _find(_commands, query),
  ),
];

Widget _column(List<Widget> children) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 16,
  children: children,
);

final _log = [for (var i = 1; i <= 12; i++) 'line $i'].join('\n');

Widget _agent(void Function(RefractionComposerController) run) =>
    _WithController(
      create: () => RefractionComposerController(
        prefixModes: const [
          ComposerPrefixMode(
            id: 'shell',
            symbol: '!',
            label: 'Shell command',
            placeholder: 'Run a command',
          ),
        ],
        history: const [
          ComposerHistoryEntry(text: 'Explain the failing test'),
          ComposerHistoryEntry(text: 'git status', prefixMode: 'shell'),
          ComposerHistoryEntry(text: 'Fix the login page'),
        ],
        collapsePastes: const ComposerPasteCollapse(),
      ),
      run: run,
      builder: (controller) => RefractionComposer(
        controller: controller,
        placeholder: 'Ask for a change',
      ),
    );

class _WithController extends StatefulWidget {
  const _WithController({
    required this.run,
    required this.builder,
    this.create = RefractionComposerController.new,
  });

  final RefractionComposerController Function() create;

  final void Function(RefractionComposerController) run;
  final Widget Function(RefractionComposerController) builder;

  @override
  State<_WithController> createState() => _WithControllerState();
}

class _WithControllerState extends State<_WithController> {
  late final RefractionComposerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.create();
    widget.run(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}

Widget _with(
  void Function(RefractionComposerController) run, {
  VoidCallback? onRetry,
}) => _WithController(
  run: run,
  builder: (controller) =>
      RefractionComposer(controller: controller, onRetry: onRetry),
);

class _Limited extends StatefulWidget {
  const _Limited(this.value, [this.maxLength]);

  final String value;
  final int? maxLength;

  @override
  State<_Limited> createState() => _LimitedState();
}

class _LimitedState extends State<_Limited> {
  late final _controller = RefractionComposerController(
    initialValue: widget.value,
    maxLength: widget.maxLength,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RefractionComposer(controller: _controller, maxLength: widget.maxLength);
}

final Map<String, WidgetBuilder> examples = {
  'states': (context) => _column([
    const RefractionComposer(placeholder: 'Write a message'),
    const _Limited('The draft is ready.'),
    const RefractionComposer(
      disabled: true,
      placeholder: 'Write a message',
      disabledPlaceholder: 'You cannot write here',
    ),
    _WithController(
      run: (controller) =>
          controller.insertTextAtCursor('This one can only be read.'),
      builder: (controller) =>
          RefractionComposer(controller: controller, readOnly: true),
    ),
  ]),
  'surfaces': (context) => _column(const [
    RefractionComposer(
      surface: ComposerSurface.outlined,
      placeholder: 'Outlined',
    ),
    RefractionComposer(surface: ComposerSurface.filled, placeholder: 'Filled'),
  ]),
  'long': (context) => _column([
    const _Limited('One\nTwo\nThree\nFour\nFive\nSix\nSeven\nEight'),
    const _Limited('This message is close to the limit of sixty.', 60),
    const _Limited('Exactly at the limit now', 24),
  ]),
  'attachments': (context) => _with((controller) {
    controller
      ..insertTextAtCursor('Here are the files.')
      ..addAttachment(
        const ComposerAttachment(
          kind: ComposerAttachmentKind.file,
          name: 'figures.pdf',
          status: ComposerAttachmentStatus.ready,
        ),
      )
      ..addAttachment(
        const ComposerAttachment(
          kind: ComposerAttachmentKind.image,
          name: 'a-very-long-name-of-a-picture-of-the-engine.png',
          status: ComposerAttachmentStatus.uploading,
          progress: 0.4,
        ),
      )
      ..addAttachment(
        const ComposerAttachment(
          kind: ComposerAttachmentKind.audio,
          name: 'notes.m4a',
          status: ComposerAttachmentStatus.error,
          errorMessage: 'Too large',
        ),
      )
      ..addAttachment(
        const ComposerAttachment(
          kind: ComposerAttachmentKind.video,
          name: 'demo.mp4',
        ),
      );
  }),
  'banners': (context) => _column([
    _with(
      (controller) =>
          controller.beginEdit(value: 'The old words.', messageId: 'm1'),
    ),
    _with((controller) {
      controller
        ..insertTextAtCursor('Hello')
        ..setError('The message was not sent.');
    }, onRetry: () {}),
    _WithController(
      run: (controller) => controller.setBusy(true),
      builder: (controller) =>
          RefractionComposer(controller: controller, placeholder: 'Answering'),
    ),
  ]),
  'menu': (context) => Padding(
    padding: const EdgeInsets.only(top: 280),
    child: RefractionComposer(triggers: _triggers, placeholder: 'Type @ or /'),
  ),
  'panel': (context) => _WithController(
    run: (controller) => controller.openAccessoryPanel(),
    builder: (controller) => RefractionComposer(
      controller: controller,
      accessoryPanelHeight: 80,
      accessoryPanelBuilder: (context) => const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Emoji go here'),
      ),
    ),
  ),
  'agent': (context) => Padding(
    padding: const EdgeInsets.only(top: 200),
    child: _column([
      _agent((controller) => controller.openHistorySearch()),
      _agent((controller) {
        controller.core
          ..setPrefixMode('shell')
          ..insertTextAtCursor('npm test');
      }),
      _agent((controller) => controller.core.collapsePaste(_log)),
    ]),
  ),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      const RefractionComposer(placeholder: 'اكتب رسالة'),
      const _Limited('المسودة جاهزة.'),
    ]),
  ),
};
