import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// A notifier that may be changed while the widgets are being built, such as
/// from `didUpdateWidget`: its listeners then hear of it after the frame,
/// because they may not rebuild before.
abstract class FrameSafeNotifier extends ChangeNotifier {
  bool _disposed = false;
  bool _waiting = false;

  @protected
  bool get isDisposed => _disposed;

  @override
  @protected
  void notifyListeners() {
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      super.notifyListeners();
    } else if (!_waiting) {
      _waiting = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _waiting = false;
        if (!_disposed) super.notifyListeners();
      });
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
