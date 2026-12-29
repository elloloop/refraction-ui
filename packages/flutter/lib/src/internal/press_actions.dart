import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'link_address.dart';

/// What the keys that press a control do: [onPressed].
///
/// In a browser Flutter gives Enter an intent of its own, so a control that
/// answers only [ActivateIntent] cannot be pressed with it there.
Map<Type, Action<Intent>> pressActions(VoidCallback? onPressed) => {
  ActivateIntent: CallbackAction<ActivateIntent>(
    onInvoke: (_) => onPressed?.call(),
  ),
  ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
    onInvoke: (_) => onPressed?.call(),
  ),
};

/// For a [Focus] around a control that Space presses: a held Space presses it
/// once, as in a browser, and not again and again. The app's own shortcuts
/// would repeat it.
///
/// Only the control's own focus, the [node]'s child, counts: a text field
/// inside it keeps its repeats.
KeyEventResult onceForHeldSpace(FocusNode node, KeyEvent event) =>
    event is KeyRepeatEvent &&
        event.logicalKey == LogicalKeyboardKey.space &&
        node.children.any((child) => child.hasPrimaryFocus)
    ? KeyEventResult.handled
    : KeyEventResult.ignored;

/// The keys of a link: Enter only, as in a browser, where Space scrolls the
/// page. With [linkActions].
const linkShortcuts = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.enter): ButtonActivateIntent(),
  SingleActivator(LogicalKeyboardKey.numpadEnter): ButtonActivateIntent(),
};

/// What the keys that follow a link do.
Map<Type, Action<Intent>> linkActions(VoidCallback? onPressed) => {
  ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
    onInvoke: (_) {
      linkBrowser?.pressedByKey();
      onPressed?.call();
      return null;
    },
  ),
};
