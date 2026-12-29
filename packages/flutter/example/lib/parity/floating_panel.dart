import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What an app has for a panel that stands over its page: the whole window.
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

Widget _panel({
  int lines = 3,
  Widget? header = const Text('Build log'),
  RefractionFloatingPanelCorner corner =
      RefractionFloatingPanelCorner.bottomRight,
  bool collapsed = false,
  TextDirection direction = TextDirection.ltr,
}) => _Window(
  direction: direction,
  child: RefractionFloatingPanel(
    label: 'Build log',
    header: header,
    defaultCorner: corner,
    defaultCollapsed: collapsed,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < lines; i++) Text('Step ${i + 1} finished.'),
        ],
      ),
    ),
  ),
);

final Map<String, WidgetBuilder> examples = {
  'default': (context) => _panel(),
  'collapsed': (context) => _panel(collapsed: true),
  'top-left': (context) =>
      _panel(corner: RefractionFloatingPanelCorner.topLeft),
  'no-header': (context) => _panel(header: null),
  'long-header': (context) => _panel(
    header: const Text(
      'Build log of the quarterly planning documents for every workspace',
    ),
  ),
  'scrolling': (context) => _panel(lines: 60),
  'rtl': (context) => _panel(direction: TextDirection.rtl),
};
