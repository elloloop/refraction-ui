import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

class _Example extends StatefulWidget {
  const _Example({required this.message, this.action});

  final String message;
  final String? action;

  @override
  State<_Example> createState() => _ExampleState();
}

class _ExampleState extends State<_Example> {
  String _result = '';

  Future<void> _show() async {
    final reason = await RefractionSnackbar.show(
      context: context,
      message: widget.message,
      actionLabel: widget.action,
      onAction: widget.action == null ? null : () {},
    );
    if (mounted) setState(() => _result = 'Closed: ${reason.name}');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RefractionButton(
        variant: RefractionButtonVariant.outline,
        onPressed: _show,
        child: const Text('Show'),
      ),
      Text(_result),
    ],
  );
}

Widget _show(String label, String message) => Builder(
  builder: (context) => RefractionButton(
    variant: RefractionButtonVariant.outline,
    onPressed: () =>
        RefractionSnackbar.show(context: context, message: message),
    child: Text(label),
  ),
);

/// What an app in a right-to-left language has: an overlay over the whole
/// window, under that direction.
class _Rtl extends StatefulWidget {
  const _Rtl({required this.child});

  final Widget child;

  @override
  State<_Rtl> createState() => _RtlState();
}

class _RtlState extends State<_Rtl> {
  final _portal = OverlayPortalController()..show();
  late final _page = OverlayEntry(
    builder: (context) => Material(
      type: MaterialType.transparency,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: Padding(padding: const EdgeInsets.all(24), child: widget.child),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) =>
          Positioned.fill(child: Overlay(initialEntries: [_page])),
      child: const SizedBox.shrink(),
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'plain': (context) => const _Example(message: 'Draft saved.'),
  'action': (context) =>
      const _Example(message: 'Message moved to the archive.', action: 'Undo'),
  'long': (context) => const _Example(
    message:
        'Ada Lovelace moved the quarterly planning documents and everything linked from them to another workspace.',
    action: 'Undo the move',
  ),
  'replaced': (context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _show('Show', 'First message.'),
      const SizedBox(width: 8),
      _show('Show another', 'Second message.'),
    ],
  ),
  'rtl': (context) => const _Rtl(
    child: _Example(message: 'Message moved to the archive.', action: 'Undo'),
  ),
};
