import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _button(List<void Function(BuildContext)> toasts) => Builder(
  builder: (context) => RefractionButton(
    variant: RefractionButtonVariant.outline,
    onPressed: () {
      for (final toast in toasts) {
        toast(context);
      }
    },
    child: const Text('Show'),
  ),
);

void _saved(BuildContext context, {bool action = false}) =>
    RefractionToast.show(
      context: context,
      variant: RefractionToastVariant.success,
      title: 'Saved',
      description: 'Your changes are on every device.',
      actionLabel: action ? 'View' : null,
      onAction: action ? () {} : null,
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
    builder: (context) => Align(
      alignment: AlignmentDirectional.topStart,
      child: Padding(padding: const EdgeInsets.all(24), child: widget.child),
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
  'plain': (context) => _button([
    (context) => RefractionToast.show(
      context: context,
      description: 'Link copied to the clipboard.',
    ),
  ]),
  'success': (context) => _button([_saved]),
  'warning': (context) => _button([
    (context) => RefractionToast.show(
      context: context,
      variant: RefractionToastVariant.warning,
      title: 'Almost full',
      description: 'You have 200 MB of storage left.',
    ),
  ]),
  'error': (context) => _button([
    (context) => RefractionToast.show(
      context: context,
      variant: RefractionToastVariant.error,
      title: 'Upload failed',
      description: 'The file could not be uploaded.',
      actionLabel: 'Try again',
      onAction: () {},
    ),
  ]),
  'long': (context) => _button([
    (context) => RefractionToast.show(
      context: context,
      description:
          'Ada Lovelace moved the quarterly planning documents and everything linked from them to another workspace. People who could open them keep their access.',
      duration: Duration.zero,
      actionLabel: 'Undo the whole move',
      onAction: () {},
    ),
  ]),
  'stack': (context) => _button([
    (context) => RefractionToast.show(
      context: context,
      variant: RefractionToastVariant.success,
      description: 'First file uploaded.',
    ),
    (context) => RefractionToast.show(
      context: context,
      variant: RefractionToastVariant.warning,
      description: 'Second file is large.',
    ),
    (context) => RefractionToast.show(
      context: context,
      variant: RefractionToastVariant.error,
      description: 'Third file was refused.',
    ),
  ]),
  'rtl': (context) =>
      _Rtl(child: _button([(context) => _saved(context, action: true)])),
};
