import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _reply(Path path) => path
  ..moveTo(9, 17)
  ..relativeLineTo(-5, -5)
  ..relativeLineTo(5, -5)
  ..moveTo(4, 12)
  ..lineTo(20, 12)
  ..lineTo(20, 18);

void _edit(Path path) => path
  ..moveTo(4, 20)
  ..lineTo(8, 20)
  ..lineTo(20, 8)
  ..lineTo(16, 4)
  ..lineTo(4, 16)
  ..close();

void _plus(Path path) => path
  ..moveTo(5, 12)
  ..lineTo(19, 12)
  ..moveTo(12, 5)
  ..lineTo(12, 19);

void _square(Path path) => path.addRect(const Rect.fromLTWH(4, 4, 16, 16));

void _trash(Path path) => path
  ..moveTo(4, 7)
  ..lineTo(20, 7)
  ..moveTo(6, 7)
  ..lineTo(7, 20)
  ..lineTo(17, 20)
  ..lineTo(18, 7)
  ..moveTo(9, 7)
  ..lineTo(9, 4)
  ..lineTo(15, 4)
  ..lineTo(15, 7);

void _nothing() {}

const _actions = [
  RefractionMessageAction(
    icon: ParityIcon(_reply),
    label: 'Reply',
    onSelected: _nothing,
  ),
  RefractionMessageAction(
    icon: ParityIcon(_edit),
    label: 'Edit',
    onSelected: _nothing,
  ),
  RefractionMessageAction(
    icon: ParityIcon(_plus),
    label: 'Add to notes',
    onSelected: _nothing,
  ),
  RefractionMessageAction(
    icon: ParityIcon(_square),
    label: 'Save for later',
    onSelected: _nothing,
  ),
  RefractionMessageAction(
    icon: ParityIcon(_trash),
    label: 'Delete',
    onSelected: _nothing,
    destructive: true,
  ),
];

Widget _face(String initials) => RefractionAvatar(fallbackText: initials);

Widget _column(List<Widget> children, {double top = 0}) => Padding(
  padding: EdgeInsets.only(top: top),
  child: Column(mainAxisSize: MainAxisSize.min, children: children),
);

final Map<String, WidgetBuilder> examples = {
  'states': (context) => _column(top: 16, [
    RefractionMessageRow(
      authorName: 'Ada Lovelace',
      avatar: _face('AL'),
      timestamp: '10:42',
      body: const Text('The draft is ready for you.'),
      actions: _actions,
    ),
    const RefractionMessageRow(
      authorName: 'Ada Lovelace',
      timestamp: '10:43',
      continuation: true,
      body: Text('I put the figures at the end.'),
      actions: _actions,
    ),
    RefractionMessageRow(
      authorName: 'Grace Hopper',
      avatar: _face('GH'),
      timestamp: '10:45',
      outgoing: true,
      body: const Text('Thank you, reading it now.'),
      actions: _actions,
    ),
  ]),
  'extras': (context) => _column([
    RefractionMessageRow(
      authorName: 'Ada Lovelace',
      avatar: _face('AL'),
      timestamp: '10:42',
      labels: const [Text('Forwarded')],
      quote: const Text('Can we move the review to Friday?'),
      body: const Text('Friday works for me.'),
      editedLabel: '(edited)',
      status: const Text('Read'),
      footer: const Text('3 replies'),
    ),
    RefractionMessageRow(
      authorName: 'Grace Hopper',
      avatar: _face('GH'),
      timestamp: '10:45',
      outgoing: true,
      quote: const Text('Friday works for me.'),
      body: const Text('Booked.'),
      editedLabel: '(edited)',
      status: const Text('Sent'),
      footer: const Text('1 reply'),
    ),
  ]),
  'removed': (context) => _column([
    RefractionMessageRow(
      authorName: 'Ada Lovelace',
      avatar: _face('AL'),
      timestamp: '10:42',
      tombstone: true,
      actions: _actions,
    ),
    RefractionMessageRow(
      authorName: 'Grace Hopper',
      avatar: _face('GH'),
      timestamp: '10:45',
      highlighted: true,
      body: const Text('This is the message you jumped to.'),
    ),
  ]),
  'tappable': (context) => _column([
    RefractionMessageRow(
      authorName: 'Ada Lovelace',
      avatar: _face('AL'),
      timestamp: '10:42',
      body: const Text('Open the minutes'),
      onTap: _nothing,
    ),
  ]),
  'long': (context) => _column(top: 16, [
    RefractionMessageRow(
      authorName:
          'Ada Augusta King, Countess of Lovelace, of the analytical engine',
      avatar: _face('AL'),
      timestamp: '10:42',
      body: const Text(
        'A long message that has to go onto several lines, because it says a great many things about the engine.\nAnd a second line.\nhttps://example.com/averyveryveryveryveryveryveryveryveryveryveryverylongaddress',
      ),
    ),
    RefractionMessageRow(
      authorName: 'Grace Hopper',
      timestamp: '10:45',
      body: const Text('no avatar here'),
      actions: _actions.sublist(0, 2),
    ),
  ]),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(top: 16, [
      RefractionMessageRow(
        authorName: 'Ada Lovelace',
        avatar: _face('AL'),
        timestamp: '10:42',
        quote: const Text('متى؟'),
        body: const Text('المسودة جاهزة.'),
        actions: _actions,
      ),
      RefractionMessageRow(
        authorName: 'Grace Hopper',
        avatar: _face('GH'),
        timestamp: '10:45',
        outgoing: true,
        body: const Text('شكرا.'),
        actions: _actions,
      ),
    ]),
  ),
};
