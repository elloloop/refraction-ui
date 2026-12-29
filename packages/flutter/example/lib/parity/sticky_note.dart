import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _row(List<Widget> children) =>
    Wrap(spacing: 16, runSpacing: 16, children: children);

class _Editable extends StatefulWidget {
  const _Editable(this.start);

  final String start;

  @override
  State<_Editable> createState() => _EditableState();
}

class _EditableState extends State<_Editable> {
  late String _text = widget.start;

  @override
  Widget build(BuildContext context) => _row([
    RefractionStickyNote(
      text: _text,
      onTextChange: (text) => setState(() => _text = text),
      author: 'Ada Lovelace',
    ),
  ]);
}

class _Board extends StatefulWidget {
  const _Board();

  @override
  State<_Board> createState() => _BoardState();
}

class _BoardState extends State<_Board> {
  Offset _at = const Offset(16, 16);

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 320,
    child: Stack(
      children: [
        RefractionStickyNote(
          x: _at.dx,
          y: _at.dy,
          draggable: true,
          onMove: (at) => setState(() => _at = at),
          color: StickyNoteColor.blue,
          text: 'Drag me',
          author: 'Grace Hopper',
        ),
        const RefractionStickyNote(
          x: 200,
          y: 100,
          color: StickyNoteColor.pink,
          text:
              'A note placed on a board stops at a width of its own, however long the line in it is.',
        ),
      ],
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'colors': (_) => _row([
    for (final color in StickyNoteColor.values)
      RefractionStickyNote(
        color: color,
        text: 'A ${color.name} note',
        author: 'Ada Lovelace',
      ),
  ]),
  'content': (_) => _row(const [
    RefractionStickyNote(text: 'Two lines,\none note.'),
    RefractionStickyNote(
      color: StickyNoteColor.green,
      text:
          'A long note that runs on for a while, so that it has to wrap onto several lines within the width it is given and grow taller than the shortest note there is.',
      author:
          'A very long name of an author that cannot fit at the foot of a narrow note and has to be cut',
    ),
    RefractionStickyNote(
      color: StickyNoteColor.orange,
      text:
          'Averylongwordwithoutasinglespaceinitthatcannotbreakanywhereatallandrunsonandonuntilitends',
    ),
  ]),
  'editable': (_) => const _Editable('Call Grace about the demo.'),
  'empty': (_) => _row([
    RefractionStickyNote(text: '', onTextChange: (_) {}),
    const RefractionStickyNote(color: StickyNoteColor.purple),
  ]),
  'board': (_) => const _Board(),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: _row(const [
        RefractionStickyNote(text: 'The first note', author: 'Ada Lovelace'),
        RefractionStickyNote(
          color: StickyNoteColor.blue,
          text: 'The second note',
          author: 'Grace Hopper',
        ),
      ]),
    ),
  ),
};
