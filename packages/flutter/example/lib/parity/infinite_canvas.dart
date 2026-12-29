import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

class _Box extends StatelessWidget {
  final String label;

  const _Box(this.label);

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Container(
      width: 120,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.colors.card,
        border: Border.all(color: theme.colors.border),
        borderRadius: BorderRadius.circular(theme.radiusMd),
      ),
      child: Text(
        label,
        style: theme.resolvedTypography.body.copyWith(
          color: theme.colors.cardForeground,
        ),
      ),
    );
  }
}

const _boxes = SizedBox(
  width: 320,
  height: 268,
  child: Stack(
    children: [
      Positioned(left: 60, top: 40, child: _Box('Idea')),
      Positioned(left: 200, top: 130, child: _Box('Draft')),
      Positioned(left: 90, top: 220, child: _Box('Publish')),
    ],
  ),
);

Widget _frame(Widget canvas) => Builder(
  builder: (context) {
    final theme = context.refractionTheme;
    final radius = BorderRadius.circular(theme.radiusLg);
    return Container(
      height: 320,
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(borderRadius: radius),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: theme.colors.border),
      ),
      child: canvas,
    );
  },
);

final Map<String, WidgetBuilder> examples = {
  'full': (_) => _frame(
    const RefractionInfiniteCanvas(
      showGrid: true,
      showControls: true,
      child: _boxes,
    ),
  ),
  'plain': (_) => _frame(const RefractionInfiniteCanvas(child: _boxes)),
  'limits': (_) => _frame(
    const RefractionInfiniteCanvas(
      showGrid: true,
      showControls: true,
      minZoom: 1,
      maxZoom: 1.5,
      child: _boxes,
    ),
  ),
  'held': (_) => _frame(
    const RefractionInfiniteCanvas(
      showGrid: true,
      showControls: true,
      zoom: 0.5,
      x: 40,
      y: 20,
      child: _boxes,
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _frame(
      const RefractionInfiniteCanvas(
        showGrid: true,
        showControls: true,
        child: _boxes,
      ),
    ),
  ),
};
