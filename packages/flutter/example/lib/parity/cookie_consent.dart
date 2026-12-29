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
        child: Material(type: MaterialType.transparency, child: widget.child),
      ),
    ),
    child: const SizedBox.shrink(),
  );
}

class _Example extends StatefulWidget {
  const _Example({
    this.position = RefractionCookieConsentPosition.bottom,
    this.policyUrl,
  });

  final RefractionCookieConsentPosition position;
  final String? policyUrl;

  @override
  State<_Example> createState() => _ExampleState();
}

class _ExampleState extends State<_Example> {
  final _controller = CookieConsentController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefractionCookieConsent(
    controller: _controller,
    position: widget.position,
    policyUrl: widget.policyUrl,
  );
}

class _Words extends StatefulWidget {
  const _Words();

  @override
  State<_Words> createState() => _WordsState();
}

class _WordsState extends State<_Words> {
  final _controller = CookieConsentController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefractionCookieConsent(
    controller: _controller,
    title:
        'Before you carry on reading, a word about what we keep on this device',
    description:
        "Ada Lovelace's notebook keeps a few small files in your browser so that you stay signed in, your drafts survive a reload and we can tell which pages are slow. You decide which of them we may use, and you can change your mind later.",
    labels: const RefractionCookieConsentLabels(
      customize: 'Choose',
      rejectAll: 'Only what is needed',
      acceptAll: 'Accept everything',
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'bottom': (context) => const _Window(child: _Example()),
  'top': (context) => const _Window(
    child: _Example(position: RefractionCookieConsentPosition.top),
  ),
  'policy': (context) => const _Window(child: _Example(policyUrl: '#policy')),
  'words': (context) => const _Window(child: _Words()),
  'rtl': (context) =>
      const _Window(direction: TextDirection.rtl, child: _Example()),
};
