import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

final _picture = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAHgAAAA/CAIAAACkW5tRAAAAkElEQVR42u3SMQ0AIBAEwe/RgTJ8YZCa/lVQXJhkBVwmV3OduO4ecRVo0KBBgwYNGjRo0KBBgwYNGjRo0KBBgwYNGjRo0KBBgwYNGjRo0KBBgwYNGjRo0KCfQyeOTjwHaNCgQYMGDRo0aNCgQYMGDRo0aNCgQYMGDRo0aNCgQYMGDRo0aNCgQYMGDRo06J+hG8KhSagLUTkWAAAAAElFTkSuQmCC',
  ),
);
final _siteIcon = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAAAFklEQVR42mMQW+xFEmIY1TCqYfhqAAB+RAMQac+IlwAAAABJRU5ErkJggg==',
  ),
);
final _bad = MemoryImage(base64Decode('AAAA'));

void _nothing() {}
void _open(Uri uri) {}

Widget _page({
  ImageProvider? siteIcon,
  ImageProvider? image,
  bool sized = true,
  RefractionLinkPreviewVariant variant = RefractionLinkPreviewVariant.full,
  VoidCallback? onDismiss,
}) => RefractionLinkPreview(
  variant: variant,
  onOpen: _open,
  onDismiss: onDismiss,
  metadata: RefractionLinkMetadata(
    url: 'https://www.example.com/notes',
    siteName: 'The Workshop',
    siteIcon: siteIcon,
    title: 'Notes on the analytical engine',
    description:
        'What Ada Lovelace saw that the machine could do beyond numbers.',
    image: image,
    imageWidth: image != null && sized ? 120 : null,
    imageHeight: image != null && sized ? 63 : null,
  ),
);

Widget _column(List<Widget> children) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 12,
  children: children,
);

final Map<String, WidgetBuilder> examples = {
  'full': (_) => _page(siteIcon: _siteIcon, image: _picture),
  'compact': (_) => _page(
    siteIcon: _siteIcon,
    image: _picture,
    variant: RefractionLinkPreviewVariant.compact,
    onDismiss: _nothing,
  ),
  'noimage': (_) => _page(onDismiss: _nothing),
  'address': (_) => _column(const [
    RefractionLinkPreview(
      onOpen: _open,
      metadata: RefractionLinkMetadata(
        url: 'https://www.example.com:8443/a/path',
      ),
    ),
    RefractionLinkPreview(
      onOpen: _open,
      metadata: RefractionLinkMetadata(
        url: 'https://münchen.example/brief',
        title: 'A title without a site name',
      ),
    ),
    RefractionLinkPreview(
      onOpen: _open,
      variant: RefractionLinkPreviewVariant.compact,
      metadata: RefractionLinkMetadata(
        url: 'https://example.org',
        siteName: 'Only a site name',
      ),
    ),
  ]),
  'long': (_) => _column([
    for (final variant in const [
      RefractionLinkPreviewVariant.full,
      RefractionLinkPreviewVariant.compact,
    ])
      RefractionLinkPreview(
        variant: variant,
        onOpen: _open,
        onDismiss: _nothing,
        metadata: const RefractionLinkMetadata(
          url:
              'https://a-very-long-subdomain-of-the-workshop.example.com/notes',
          siteName:
              'The Society for the Study of Analytical Engines and Their Uses',
          title:
              'Notes on the analytical engine, with every table that was drawn for it and a long account of each of the steps',
          description:
              'A long description that goes on to a second, a third and a fourth line, and says in full what the page holds, who wrote it, when it was written, why it still matters, and what came of it in the years that followed.',
        ),
      ),
  ]),
  'broken': (_) => _page(siteIcon: _bad, image: _bad, sized: false),
  'invalid': (_) => const Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RefractionLinkPreview(
        onOpen: _open,
        metadata: RefractionLinkMetadata(
          url: 'javascript:alert(1)',
          title: 'Never shown',
        ),
      ),
      Text('Nothing above this line.'),
    ],
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _page(
      siteIcon: _siteIcon,
      image: _picture,
      variant: RefractionLinkPreviewVariant.compact,
      onDismiss: _nothing,
    ),
  ),
};
