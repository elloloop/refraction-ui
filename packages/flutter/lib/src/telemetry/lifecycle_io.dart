/// Non-web lifecycle hook (android / ios / macos / windows / linux): the
/// callback runs when the app leaves the screen, the counterpart of a hidden
/// page. Process signals are not watched: listening to them would stop them
/// ending the process.
library;

import 'package:flutter/widgets.dart';

import 'lifecycle.dart';

class _LifecycleObserver with WidgetsBindingObserver {
  _LifecycleObserver(this._onExit);

  final void Function() _onExit;
  bool _left = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Once per leaving: hidden, paused and detached follow each other. An
    // inactive app is still on screen, as a page that only lost focus is.
    switch (state) {
      case AppLifecycleState.resumed:
        _left = false;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        if (_left) return;
        _left = true;
        _onExit();
    }
  }
}

class _IoSubscription implements LifecycleSubscription {
  _IoSubscription(this._observer);

  final _LifecycleObserver _observer;

  @override
  void cancel() => WidgetsBinding.instance.removeObserver(_observer);
}

class _IoLifecycleHook implements LifecycleHook {
  const _IoLifecycleHook();

  @override
  LifecycleSubscription onExit(void Function() onExit) {
    final observer = _LifecycleObserver(onExit);
    // Telemetry is usually created before `runApp`, so the binding is made here.
    WidgetsFlutterBinding.ensureInitialized().addObserver(observer);
    return _IoSubscription(observer);
  }
}

/// Non-web factory.
LifecycleHook createLifecycleHook() => const _IoLifecycleHook();
