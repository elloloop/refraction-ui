import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

DateTime _at(int minute) => DateTime(2024, 3, 5, 9, minute);

Widget _face(String letters) => RefractionAvatar(fallbackText: letters);

final _thread = <RefractionMessage>[
  const RefractionMessage(
    id: '0',
    role: RefractionMessageRole.system,
    content: 'Ada Lovelace joined the conversation',
  ),
  RefractionMessage(
    id: '1',
    role: RefractionMessageRole.user,
    content: 'Are the figures ready?',
    createdAt: _at(5),
  ),
  RefractionMessage(
    id: '2',
    role: RefractionMessageRole.assistant,
    content: 'Nearly. Give me ten minutes.',
    createdAt: _at(6),
    authorName: 'Grace Hopper',
    avatar: _face('GH'),
  ),
  RefractionMessage(
    id: '3',
    role: RefractionMessageRole.user,
    content:
        'I checked every table twice and the totals now agree with the ledger, so you can send it to the whole team whenever you like.',
    createdAt: _at(8),
    avatar: _face('AL'),
  ),
  const RefractionMessage(
    id: '4',
    role: RefractionMessageRole.assistant,
    content: 'First line\nSecond line',
  ),
];

final _attachments = <RefractionMessage>[
  RefractionMessage(
    id: '1',
    role: RefractionMessageRole.assistant,
    authorName: 'Grace Hopper',
    content: 'The report.',
    createdAt: _at(5),
    attachments: const [
      RefractionChatAttachment(
        id: 'a',
        url: '#report',
        name: 'Quarterly report.pdf',
        type: 'application/pdf',
        size: 1258291,
      ),
    ],
  ),
  RefractionMessage(
    id: '2',
    role: RefractionMessageRole.user,
    createdAt: _at(6),
    attachments: const [
      RefractionChatAttachment(
        id: 'b',
        url: '#ledger',
        name: 'ledger.xlsx',
        type:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        size: 48230,
      ),
    ],
  ),
];

final _long = <RefractionMessage>[
  const RefractionMessage(
    id: '0',
    role: RefractionMessageRole.system,
    content:
        'This conversation is kept for thirty days and then it is removed for everybody who took part in it.',
  ),
  RefractionMessage(
    id: '1',
    role: RefractionMessageRole.assistant,
    authorName:
        'Ada Augusta King, Countess of Lovelace, writing from the old library',
    avatar: _face('AL'),
    content:
        'https://example.com/a/very/long/address/that/has/no/space/anywhere/in/it/at/all',
    createdAt: _at(5),
  ),
];

Widget _list(List<RefractionMessage> messages, {bool loading = false}) =>
    SizedBox(
      height: 752,
      child: RefractionConversation(messages: messages, isLoading: loading),
    );

final Map<String, WidgetBuilder> examples = {
  'thread': (context) => _list(_thread),
  'attachments': (context) => _list(_attachments),
  'long': (context) => _list(_long),
  'loading': (context) => _list([_thread[1]], loading: true),
  'empty': (context) => const SizedBox(
    height: 752,
    child: RefractionConversation(
      messages: [],
      emptyState: Text('No messages yet'),
    ),
  ),
  'custom': (context) => _list([
    RefractionMessage(
      id: '1',
      role: RefractionMessageRole.assistant,
      avatar: _face('GH'),
      customContent: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: context.refractionColors.border),
        ),
        child: const Text('A card of your own'),
      ),
      createdAt: _at(5),
    ),
  ]),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _list([
      RefractionMessage(
        id: '1',
        role: RefractionMessageRole.user,
        content: 'هل الأرقام جاهزة؟',
        createdAt: _at(5),
      ),
      RefractionMessage(
        id: '2',
        role: RefractionMessageRole.assistant,
        authorName: 'Ada Lovelace',
        avatar: _face('AL'),
        content: 'نعم، تقريبا.',
        createdAt: _at(6),
      ),
    ]),
  ),
};
