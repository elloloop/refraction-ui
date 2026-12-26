import 'package:flutter/widgets.dart';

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
