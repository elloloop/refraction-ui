import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

DateTime _at(int minute) => DateTime(2024, 3, 5, 9, minute);
const _picture =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAgAAAAFCAIAAAD38zoCAAAAEUlEQVR42mMIaDqBFTHQQQIAkoZAEdbA2ioAAAAASUVORK5CYII=';
void _open(RefractionChatAttachment attachment) {}

Widget _shade(BuildContext context, RefractionChatAttachment attachment) =>
    const ColoredBox(color: Color(0xFF5082C8), child: SizedBox.expand());

RefractionChatAttachment _photo(int id) => RefractionChatAttachment(
  id: 'p$id',
  name: 'Photo $id',
  url: 'https://example.com/$id.png',
  type: 'image/png',
);

Widget _column(List<Widget> children) =>
    Column(mainAxisSize: MainAxisSize.min, children: children);

final Map<String, WidgetBuilder> examples = {
  'states': (context) => _column([
    RefractionChatBubble(
      authorName: 'Ada Lovelace',
      text: 'Are the figures ready?',
      createdAt: _at(5),
    ),
    RefractionChatBubble(
      outgoing: true,
      text: 'Nearly. Give me ten minutes.',
      createdAt: _at(6),
      status: RefractionChatMessageStatus.read,
    ),
    RefractionChatBubble(text: 'Great.', createdAt: _at(7)),
    RefractionChatBubble(
      outgoing: true,
      text:
          'I checked every table twice and the totals now agree with the ledger, so you can send it to the whole team whenever you like.',
      createdAt: _at(8),
      status: RefractionChatMessageStatus.delivered,
    ),
    const RefractionChatBubble(text: 'First line\nSecond line'),
  ]),
  'statuses': (context) => _column([
    for (final (i, status) in RefractionChatMessageStatus.values.indexed)
      RefractionChatBubble(
        outgoing: true,
        text: 'Message ${status.name}',
        createdAt: _at(10 + i),
        status: status,
      ),
  ]),
  'emoji': (context) => _column([
    RefractionChatBubble(text: '🎉', createdAt: _at(5)),
    RefractionChatBubble(
      outgoing: true,
      text: '👍🔥',
      createdAt: _at(6),
      status: RefractionChatMessageStatus.read,
    ),
    const RefractionChatBubble(text: '😀😀😀'),
    const RefractionChatBubble(outgoing: true, text: '🇮🇳'),
    const RefractionChatBubble(text: 'Well done 🎉'),
  ]),
  'files': (context) => _column([
    RefractionChatBubble(
      authorName: 'Grace Hopper',
      attachments: const [
        RefractionChatAttachment(
          id: 'f',
          name: 'Quarterly report.pdf',
          url: 'https://example.com/report.pdf',
          type: 'application/pdf',
          size: 1258291,
        ),
      ],
      createdAt: _at(5),
      onAttachmentTap: _open,
    ),
    RefractionChatBubble(
      outgoing: true,
      text: 'And the numbers behind it.',
      attachments: const [
        RefractionChatAttachment(
          id: 's',
          name: 'ledger.xlsx',
          url: 'https://example.com/ledger.xlsx',
          type: 'application/vnd.ms-excel',
          size: 48200,
        ),
      ],
      createdAt: _at(6),
      status: RefractionChatMessageStatus.sent,
      onAttachmentTap: _open,
    ),
    RefractionChatBubble(
      attachments: const [
        RefractionChatAttachment(
          id: 'a',
          name: 'note.m4a',
          url: 'https://example.com/note.m4a',
          type: 'audio/mp4',
          size: 204800,
        ),
      ],
      createdAt: _at(7),
      onAttachmentTap: _open,
    ),
    RefractionChatBubble(
      outgoing: true,
      attachments: const [
        RefractionChatAttachment(
          id: 'b',
          name: 'reply.m4a',
          url: 'https://example.com/reply.m4a',
          type: 'audio/mp4',
        ),
      ],
      createdAt: _at(8),
      onAttachmentTap: _open,
    ),
  ]),
  'pictures': (context) => _column([
    RefractionChatBubble(
      authorName: 'Ada Lovelace',
      text: 'The harbour this morning.',
      attachments: const [
        RefractionChatAttachment(
          id: 'd',
          name: 'Harbour',
          url: _picture,
          type: 'image/png',
        ),
      ],
      createdAt: _at(5),
    ),
    RefractionChatBubble(
      outgoing: true,
      attachments: const [
        RefractionChatAttachment(
          id: 'm',
          name: 'Missing picture',
          url: '',
          type: 'image/png',
        ),
      ],
      createdAt: _at(6),
      status: RefractionChatMessageStatus.sent,
    ),
    RefractionChatBubble(
      attachments: const [
        RefractionChatAttachment(
          id: 'v',
          name: 'Clip',
          url: '',
          type: 'video/mp4',
          size: 5242880,
        ),
      ],
      createdAt: _at(7),
    ),
  ]),
  'grid': (context) => _column([
    RefractionChatBubble(
      attachments: [
        for (final id in [1, 2, 3]) _photo(id),
      ],
      imageBuilder: _shade,
      createdAt: _at(5),
    ),
    RefractionChatBubble(
      outgoing: true,
      attachments: [
        for (final id in [1, 2, 3, 4, 5, 6]) _photo(id),
      ],
      imageBuilder: _shade,
      createdAt: _at(6),
      status: RefractionChatMessageStatus.read,
    ),
  ]),
  'long': (context) => _column([
    RefractionChatBubble(
      authorName:
          'Ada Augusta King, Countess of Lovelace, writing from the analytical engine room',
      text:
          'https://example.com/a/very/long/address/that/has/no/space/anywhere/in/it/at/all',
      createdAt: _at(5),
    ),
    RefractionChatBubble(
      outgoing: true,
      attachments: const [
        RefractionChatAttachment(
          id: 'l',
          name:
              'Minutes of the meeting about the second quarter forecast, final version.docx',
          url: '',
          type: 'application/msword',
          size: 900,
        ),
      ],
      createdAt: _at(6),
    ),
  ]),
  'sticker': (context) => _column([
    RefractionChatBubble(
      sticker: EmojiSticker(
        id: 'dot',
        label: 'Green dot',
        builder: (context, size) => Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: Color(0xFF2E9E5B),
            shape: BoxShape.circle,
          ),
        ),
      ),
      createdAt: _at(5),
    ),
    RefractionChatBubble(
      outgoing: true,
      text: 'Nice one',
      createdAt: _at(6),
      status: RefractionChatMessageStatus.sent,
    ),
  ]),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      RefractionChatBubble(
        authorName: 'Ada Lovelace',
        text: 'مرحبا، هل الأرقام جاهزة؟',
        createdAt: _at(5),
      ),
      RefractionChatBubble(
        outgoing: true,
        text: 'نعم، تقريبا.',
        createdAt: _at(6),
        status: RefractionChatMessageStatus.read,
      ),
      const RefractionChatBubble(
        attachments: [
          RefractionChatAttachment(
            id: 'r',
            name: 'report.pdf',
            url: 'https://example.com/report.pdf',
            type: 'application/pdf',
            size: 1258291,
          ),
        ],
        onAttachmentTap: _open,
      ),
    ]),
  ),
};
