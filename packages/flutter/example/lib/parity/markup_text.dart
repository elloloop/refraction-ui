import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _message =
    'Ask @Grace Hopper about **the plan** at https://example.com/plan and run `npm test` first.';
const _mentions = [
  RefractionMention(id: 'grace', start: 4, end: 17, type: 'user'),
];
const _long =
    'The long one: https://example.com/a/very/long/path/that/goes/on/and/on/without/any/space/to/break and `a.very.long.identifier.that.does.not.break.anywhere_at_all_in_the_line` too.';

void _open(Uri uri) {}

Widget _text({TextStyle? style}) => RefractionMarkupText(
  _message,
  mode: RefractionMarkupMode.message,
  mentions: _mentions,
  onLinkTap: _open,
  style: style,
);

Widget _column(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 16,
  children: children,
);

final Map<String, WidgetBuilder> examples = {
  'marks': (_) => _column(const [
    RefractionMarkupText(
      'Press **Save** to keep it, or run `git status` to **see `what` changed**.',
    ),
    RefractionMarkupText(
      'Write to us at {mail} any time.',
      inline: {
        'mail': IconTheme(data: IconThemeData(size: 16), child: _Mail()),
      },
    ),
    RefractionMarkupText(
      'Two lines of text,\nthe second one here. An unclosed **mark stays.',
    ),
  ]),
  'message': (_) => RefractionMarkupText(
    _message,
    mode: RefractionMarkupMode.message,
    mentions: _mentions,
    onMentionTap: (_) {},
    onLinkTap: _open,
  ),
  'static': (_) => const RefractionMarkupText(
    _message,
    mode: RefractionMarkupMode.message,
    mentions: _mentions,
  ),
  'wrapping': (_) => const SizedBox(
    width: 288,
    child: RefractionMarkupText(
      _long,
      mode: RefractionMarkupMode.message,
      onLinkTap: _open,
    ),
  ),
  'sizes': (_) => _column([
    _text(style: const TextStyle(fontSize: 12, height: 16 / 12)),
    _text(style: const TextStyle(fontSize: 14, height: 20 / 14)),
    _text(style: const TextStyle(fontSize: 24, height: 32 / 24)),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(width: double.infinity, child: _text()),
  ),
};

/// The shared envelope in the colour of the text around it.
class _Mail extends StatelessWidget {
  const _Mail();

  @override
  Widget build(BuildContext context) => IconTheme.merge(
    data: IconThemeData(color: DefaultTextStyle.of(context).style.color),
    child: const MailIcon(),
  );
}
