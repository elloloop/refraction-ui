import 'package:flutter/material.dart';

import '../internal/pressable.dart';
import '../internal/punycode.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'icon_button.dart';

/// How much of a page a [RefractionLinkPreview] shows.
enum RefractionLinkPreviewVariant {
  /// A thumbnail beside one line of title and one of description.
  compact,

  /// The picture above the title and the description.
  full,
}

/// What is known about the page behind a link. The app fetches it.
class RefractionLinkMetadata {
  /// The address. Only an absolute `http` or `https` address is previewed.
  final String url;

  /// The name of the site.
  final String? siteName;

  /// The site's icon.
  final ImageProvider? siteIcon;

  /// The title of the page.
  final String? title;

  /// A line or two about the page.
  final String? description;

  /// The picture of the page.
  final ImageProvider? image;

  /// The picture's width, when known, to keep its place before it loads.
  final double? imageWidth;

  /// The picture's height, when known.
  final double? imageHeight;

  /// Creates what is known about a page.
  const RefractionLinkMetadata({
    required this.url,
    this.siteName,
    this.siteIcon,
    this.title,
    this.description,
    this.image,
    this.imageWidth,
    this.imageHeight,
  });
}

/// A card that shows where a link leads before it is opened.
///
/// It names the site by its host, so that a title cannot pass one site off as
/// another: letters outside ASCII are written as `xn--`. An address that is not
/// an absolute `http` or `https` one shows nothing at all.
///
/// ```dart
/// RefractionLinkPreview(
///   metadata: const RefractionLinkMetadata(
///     url: 'https://example.com/notes',
///     title: 'Notes on the engine',
///   ),
///   onOpen: launch,
/// )
/// ```
class RefractionLinkPreview extends StatelessWidget {
  /// The page.
  final RefractionLinkMetadata metadata;

  /// How much of it to show.
  final RefractionLinkPreviewVariant variant;

  /// Opens the address. Without it the card is not a link.
  final ValueChanged<Uri>? onOpen;

  /// Adds a button that removes the preview.
  final VoidCallback? onDismiss;

  /// The name of that button.
  final String dismissLabel;

  /// Creates a link preview.
  const RefractionLinkPreview({
    super.key,
    required this.metadata,
    this.variant = RefractionLinkPreviewVariant.full,
    this.onOpen,
    this.onDismiss,
    this.dismissLabel = 'Remove preview',
  });

  static String? _text(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static Uri? _address(String url) {
    final uri = Uri.tryParse(url.trim());
    final web = uri != null && (uri.isScheme('http') || uri.isScheme('https'));
    return web && _letters(uri).isNotEmpty ? uri : null;
  }

  /// The host with its escaped letters written out. Empty for one no browser
  /// opens: it is not text, or an escape hides a mark that would let one host
  /// read as another, as "bank.example%2F.evil.example" would.
  static String _letters(Uri uri) {
    final host = uri.host;
    if (!host.contains('%')) return host.toLowerCase();
    try {
      final plain = Uri.decodeComponent(host);
      return _notInHost.hasMatch(plain) ? '' : plain.toLowerCase();
    } on FormatException {
      return '';
    }
  }

  static final _notInHost = RegExp(r'[\x00-\x20\x7f"#%/:<>?@\[\\\]^`{|}]');

  static String _host(Uri uri) {
    final ascii = asciiHost(_letters(uri));
    final bare = ascii.startsWith('www.') ? ascii.substring(4) : ascii;
    return uri.hasPort ? '$bare:${uri.port}' : bare;
  }

  @override
  Widget build(BuildContext context) {
    final uri = _address(metadata.url);
    if (uri == null) return const SizedBox.shrink();
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final compact = variant == RefractionLinkPreviewVariant.compact;

    final host = _host(uri);
    final givenTitle = _text(metadata.title);
    final siteName = _text(metadata.siteName);
    final title = givenTitle ?? host;
    final description = _text(metadata.description);
    final site = siteName ?? (givenTitle != null ? host : null);
    final showHost = siteName != null && givenTitle != null;
    final open = onOpen;
    final dismiss = onDismiss;
    final image = metadata.image;
    // The dismiss button sits in this corner: keep the text out from under it.
    final endRoom = dismiss != null && (compact || image == null) ? 48.0 : 0.0;

    Widget body(bool hovered) {
      final small = theme.textStyle.copyWith(
        fontSize: 12,
        color: colors.mutedForeground,
      );
      final text = Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          compact ? 12 : 16,
          compact ? 12 : 16,
          (compact ? 12 : 16) + endRoom,
          compact ? 12 : 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            if (site != null || metadata.siteIcon != null)
              Row(
                spacing: 6,
                children: [
                  if (metadata.siteIcon != null)
                    Image(
                      image: metadata.siteIcon!,
                      width: 16,
                      height: 16,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  if (site != null)
                    Flexible(
                      child: Text(
                        showHost ? '$site · $host' : site,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: small,
                      ),
                    ),
                ],
              ),
            Text(
              title,
              maxLines: compact ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textStyle.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.cardForeground,
                decoration: hovered ? TextDecoration.underline : null,
              ),
            ),
            if (description != null)
              Text(
                description,
                maxLines: compact ? 1 : 3,
                overflow: TextOverflow.ellipsis,
                style: small,
              ),
          ],
        ),
      );
      if (image == null) return text;

      final width = metadata.imageWidth ?? 0;
      final height = metadata.imageHeight ?? 0;
      final picture = AspectRatio(
        aspectRatio: compact
            ? 1
            : width > 0 && height > 0
            ? (width / height).clamp(1, 4)
            : 1200 / 630,
        child: ColoredBox(
          color: colors.muted,
          child: Image(
            image: image,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
      );
      if (compact) {
        return Row(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(theme.radiusSm),
                child: SizedBox(width: 64, child: picture),
              ),
            ),
            Expanded(child: text),
          ],
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.border)),
            ),
            child: picture,
          ),
          text,
        ],
      );
    }

    final radius = BorderRadius.circular(theme.radiusLg);
    Widget card(bool hovered, bool focused) => Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: hovered
            ? Color.alphaBlend(
                colors.accent.withValues(alpha: 0.5),
                colors.card,
              )
            : colors.card,
        borderRadius: radius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: focused ? colors.ring : colors.border,
          width: focused ? 2 : 1,
        ),
      ),
      child: ExcludeSemantics(child: body(hovered)),
    );

    final from = siteName ?? host;
    final name = from == title ? title : '$title, $from';
    final Widget main = open == null
        ? Semantics(
            container: true,
            label: name,
            hint: description,
            child: card(false, false),
          )
        : Pressable(
            link: true,
            onPressed: () => open(uri),
            builder: (context, hovered, focused) => Semantics(
              label: name,
              hint: description,
              link: true,
              linkUrl: uri,
              child: card(hovered, focused),
            ),
          );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 448),
      child: dismiss == null
          ? main
          : Stack(
              children: [
                main,
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: RefractionIconButton(
                    icon: const Icon(Icons.close),
                    label: dismissLabel,
                    variant: RefractionButtonVariant.secondary,
                    size: RefractionIconButtonSize.sm,
                    minTapTarget: 36,
                    onPressed: dismiss,
                  ),
                ),
              ],
            ),
    );
  }
}
