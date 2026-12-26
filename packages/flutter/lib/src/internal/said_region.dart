import 'package:flutter/widgets.dart';

import 'announce.dart';

/// Holds what [announce] was last asked to say, over [child], for a platform
/// that reads it from the screen. It draws nothing.
class SaidRegion extends StatelessWidget {
  /// What was said last. Empty before anything was.
  final String said;

  final Widget child;

  const SaidRegion({super.key, required this.said, required this.child});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      child,
      if (said.isNotEmpty && needsLiveRegion(context))
        PositionedDirectional(
          top: 0,
          start: 0,
          child: Semantics(
            container: true,
            liveRegion: true,
            label: said,
            child: const SizedBox.square(dimension: 1),
          ),
        ),
    ],
  );
}
