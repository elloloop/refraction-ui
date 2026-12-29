import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _ada = RefractionThreadMessageAuthor(id: 'u1', name: 'Ada Lovelace');
const _grace = RefractionThreadMessageAuthor(id: 'u2', name: 'Grace Hopper');
const _alan = RefractionThreadMessageAuthor(id: 'u3', name: 'Alan Turing');

DateTime _at(int hour, int minute) => DateTime.utc(2026, 1, 15, hour, minute);

final _first = RefractionThreadMessageData(
  id: 'm1',
  author: _ada,
  content: 'Here is the first draft of the plan. Please read it before Friday.',
  timestamp: _at(9, 30),
  reactions: const [
    RefractionThreadMessageReaction(emoji: '👍', count: 2, userReacted: true),
    RefractionThreadMessageReaction(emoji: '🎉', count: 1, userReacted: false),
  ],
  replies: [
    RefractionThreadMessageData(
      id: 'r1',
      author: _grace,
      content: 'Looks good to me.',
      timestamp: _at(9, 42),
    ),
    RefractionThreadMessageData(
      id: 'r2',
      author: _alan,
      content: 'I added two notes.',
      timestamp: _at(10, 5),
      edited: true,
    ),
  ],
);
final _second = RefractionThreadMessageData(
  id: 'm2',
  author: _grace,
  content: 'Thank you. I will look this afternoon.',
  timestamp: _at(11, 15),
  edited: true,
);
final _files = RefractionThreadMessageData(
  id: 'm3',
  author: _alan,
  content: 'The files are attached.',
  timestamp: _at(14, 20),
  attachments: const [
    RefractionThreadMessageAttachment(
      id: 'a1',
      name: 'release-plan.pdf',
      url: 'https://example.com/release-plan.pdf',
      type: 'application/pdf',
      size: 245760,
    ),
    RefractionThreadMessageAttachment(
      id: 'a2',
      name: 'a-very-long-file-name-for-the-meeting-notes-of-january-final.txt',
      url: 'https://example.com/notes.txt',
      type: 'text/plain',
      size: 900,
    ),
  ],
);
final _long = RefractionThreadMessageData(
  id: 'm4',
  author: const RefractionThreadMessageAuthor(
    id: 'u4',
    name:
        'Augusta Ada King, Countess of Lovelace and writer of the first program',
  ),
  content:
      'A long message that has to wrap over several lines, to see how the text sits under the name and how much room is left at the side for the reply button.\nIt also has a second line.\nAndonewordthatisfartoolongtofitonanylineofthethreadandmustbreaksomewhere.',
  timestamp: _at(16, 45),
  edited: true,
);

Widget _thread(List<RefractionThreadMessageData> messages) =>
    RefractionThreadView(
      messages: messages,
      currentUserId: 'u1',
      onReply: (id) {},
      onReact: (id, emoji) {},
      onAttachmentTap: (attachment) {},
    );

final Map<String, WidgetBuilder> examples = {
  'thread': (_) => _thread([_first, _second]),
  'attachments': (_) => _thread([_files]),
  'long': (_) => _thread([_long]),
  'single': (_) => _thread([
    RefractionThreadMessageData(
      id: 's',
      author: _ada,
      content: 'Just one message.',
      timestamp: _at(9, 0),
    ),
  ]),
  'empty': (_) => _thread(const []),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _thread([_first, _second]),
  ),
};
