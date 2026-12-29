import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _prose = '''# Release notes

A paragraph with **bold**, *italic*, ~~struck~~ and `code` words, and [a link](#x).

## Second level

### Third level

---

The end.''';

const _blocks = '''- Apples
- Pears
  - Conference
- Plums

1. First
2. Second

- [x] Written
- [ ] Reviewed

> A quote that says something worth keeping,
> over two lines of the source.''';

const _code = '''```ts
const total = items.reduce((sum, item) => sum + item.price * item.count, 0) // the whole basket
```

| Name | Role | Count |
| :--- | :---: | ---: |
| Ada Lovelace | Author | 12 |
| Grace Hopper | Reviewer | 3 |''';

const _sample = '''## Title

Some **text** with `code`.

- One item''';

const _edges =
    '''An address that does not fit: https://example.com/a/very/long/path/that/goes/on/and/on/without/any/space/to/break

<b>HTML is shown</b> as written.

A claim with a footnote.[^1]

![A chart of sales](chart.png)

[^1]: The source of the claim.''';

void _open(String text, String? href, String title) {}

Widget _markdown(
  String content, {
  RefractionMarkdownRendererSize size =
      RefractionMarkdownRendererSize.defaultSize,
  bool images = true,
}) => RefractionMarkdownRenderer(
  content: content,
  size: size,
  images: images,
  onTapLink: _open,
);

final Map<String, WidgetBuilder> examples = {
  'prose': (_) => _markdown(_prose),
  'blocks': (_) => _markdown(_blocks),
  'code': (_) => _markdown(_code),
  'sizes': (_) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      _markdown(_sample, size: RefractionMarkdownRendererSize.sm),
      _markdown(_sample),
      _markdown(_sample, size: RefractionMarkdownRendererSize.lg),
    ],
  ),
  'edges': (_) => _markdown(_edges, images: false),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _markdown(_blocks),
  ),
};
