import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'frame_safe_notifier.dart';

/// Marks a bar that can stand at the bottom of the window, so that a message
/// over the page stands above it.
class DockedBar extends StatefulWidget {
  final Widget child;

  const DockedBar({super.key, required this.child});

  /// Tells when a bar comes, goes or changes its size.
  static final Listenable changes = _bars;

  static final _Bars _bars = _Bars();

  /// How much of the bottom of [area] lies behind a bar. A bar counts when it
  /// reaches down to the edge of [area], or to the [keyboard] over it.
  ///
  /// It measures what is on screen, so it is not for a build.
  static double coverOf(RenderBox area, {double keyboard = 0}) {
    final bottom = area.localToGlobal(Offset(0, area.size.height)).dy;
    var cover = 0.0;
    for (final bar in _bars._all) {
      final box = bar.context.findRenderObject();
      if (!bar._shown ||
          box is! RenderBox ||
          !box.hasSize ||
          // Another window has its own places.
          box.owner != area.owner) {
        continue;
      }
      final top = box.localToGlobal(Offset.zero).dy;
      if (top + box.size.height < bottom - keyboard - 1) continue;
      cover = math.max(cover, bottom - top);
    }
    return cover;
  }

  @override
  State<DockedBar> createState() => _DockedBarState();
}

class _DockedBarState extends State<DockedBar> {
  /// Whether its page is on screen, and not one below or beside it.
  bool _shown = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shown = TickerMode.valuesOf(context).enabled && Visibility.of(context);
    DockedBar._bars.changed(this, there: true);
  }

  @override
  void deactivate() {
    DockedBar._bars.changed(this, there: false);
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<SizeChangedLayoutNotification>(
        onNotification: (_) {
          DockedBar._bars.changed(this, there: true);
          return false;
        },
        child: SizeChangedLayoutNotifier(child: widget.child),
      );
}

class _Bars extends FrameSafeNotifier {
  final _all = <_DockedBarState>{};

  void changed(_DockedBarState bar, {required bool there}) {
    if (there) {
      _all.add(bar);
    } else {
      _all.remove(bar);
    }
    notifyListeners();
  }
}
