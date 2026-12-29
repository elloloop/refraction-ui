import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What an app has for a bar that stands over its page: the whole window.
class _Window extends StatefulWidget {
  const _Window({required this.child, this.direction = TextDirection.ltr});

  final Widget child;
  final TextDirection direction;

  @override
  State<_Window> createState() => _WindowState();
}

class _WindowState extends State<_Window> {
  final _portal = OverlayPortalController()..show();

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _portal,
    overlayChildBuilder: (context) => Positioned.fill(
      child: Directionality(
        textDirection: widget.direction,
        child: Material(
          type: MaterialType.transparency,
          child: Align(alignment: Alignment.bottomCenter, child: widget.child),
        ),
      ),
    ),
    child: const SizedBox.shrink(),
  );
}

final Map<String, WidgetBuilder> examples = {
  'default': (context) =>
      const _Window(child: RefractionInstallPrompt(delay: Duration.zero)),
  'long': (context) => const _Window(
    child: RefractionInstallPrompt(
      delay: Duration.zero,
      message:
          "Install Ada Lovelace's notebook to keep reading your notes and drafts while you are away from any network.",
    ),
  ),
  'words': (context) => const _Window(
    child: RefractionInstallPrompt(
      delay: Duration.zero,
      message: 'Add it to your home screen.',
      installLabel: 'Add to home screen',
      dismissLabel: 'Not now',
    ),
  ),
  'rtl': (context) => const _Window(
    direction: TextDirection.rtl,
    child: RefractionInstallPrompt(delay: Duration.zero),
  ),
};
