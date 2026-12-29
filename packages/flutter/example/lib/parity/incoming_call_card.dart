import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _none() {}

/// The app puts the overlay at the top end of its own box.
Widget _frame(Widget card) => SizedBox(
  height: 420,
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Align(alignment: AlignmentDirectional.topEnd, child: card),
  ),
);

Widget _video(int left) => _frame(
  RefractionIncomingCallCard(
    callerName: 'Ada Lovelace',
    kind: RefractionIncomingCallKind.video,
    detail: 'Design review',
    timeout: const Duration(seconds: 30),
    remaining: Duration(seconds: left),
    autofocus: false,
    onAccept: _none,
    onDecline: _none,
  ),
);

final Map<String, WidgetBuilder> examples = {
  'video': (context) => _video(25),
  'audio': (context) => _frame(
    const RefractionIncomingCallCard(
      callerName: 'Ada Lovelace',
      autofocus: false,
      onAccept: _none,
      onDecline: _none,
    ),
  ),
  'ringing': (context) => _frame(
    const RefractionIncomingCallCard(
      callerName: 'Ada Lovelace',
      kind: RefractionIncomingCallKind.audio,
      kindLabel: 'Huddle',
      timeout: Duration(seconds: 90),
      remaining: Duration(seconds: 65),
      acceptLabel: 'Join',
      declineLabel: 'Not now',
      onAccept: _none,
      onDecline: _none,
    ),
  ),
  'ended': (context) => _frame(
    const RefractionIncomingCallCard(
      callerName: 'Ada Lovelace',
      timeout: Duration(seconds: 30),
      remaining: Duration.zero,
      autofocus: false,
      onAccept: _none,
      onDecline: _none,
    ),
  ),
  'window': (context) => const SizedBox(
    height: 460,
    child: RefractionIncomingCallCard(
      layout: RefractionIncomingCallLayout.window,
      callerName: 'Grace Hopper',
      kind: RefractionIncomingCallKind.video,
      detail: 'Weekly sync',
      timeout: Duration(seconds: 30),
      remaining: Duration(seconds: 12),
      autofocus: false,
      onAccept: _none,
      onDecline: _none,
    ),
  ),
  'long': (context) => _frame(
    const RefractionIncomingCallCard(
      callerName:
          'Augusta Ada King, Countess of Lovelace and Mistress of the Analytical Engine',
      kind: RefractionIncomingCallKind.video,
      detail:
          'Quarterly review of the notes on the engine, with everybody who has ever read them',
      autofocus: false,
      onAccept: _none,
      onDecline: _none,
    ),
  ),
  'rtl': (context) =>
      Directionality(textDirection: TextDirection.rtl, child: _video(20)),
};
