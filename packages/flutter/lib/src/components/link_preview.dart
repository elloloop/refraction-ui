import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../internal/link_address.dart';
import '../internal/pressable.dart';
import '../internal/punycode.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'icon_button.dart';
import '../internal/line_icons.dart';
import 'card/fill_width.dart';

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

/// The look of a [RefractionLinkPreview].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionLinkPreviewStyle
    extends RefractionComponentStyle<RefractionLinkPreviewStyle> {
  /// The fill.
  final Color? background;

  /// The fill under the pointer.
  final Color? hoverBackground;

  /// The outline, and the line under a wide picture.
  final Color? borderColor;

  /// The outline under the pointer.
  final Color? hoverBorderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow. There is none by default: a preview belongs to its message.
  final List<BoxShadow>? shadow;

  /// The shadow under the pointer. There is none by default.
  final List<BoxShadow>? hoverShadow;

  /// How long the change under the pointer takes.
  final Duration? duration;

  /// The greatest width.
  final double? maxWidth;

  /// The room around the text.
  final EdgeInsets? padding;

  /// The room around the picture and the text of a
  /// [RefractionLinkPreviewVariant.compact] one. Defaults to [padding].
  final EdgeInsets? compactPadding;

  /// Behind a picture that is loading or could not be loaded.
  final Color? mediaBackground;

  /// The width and height of the picture of a
  /// [RefractionLinkPreviewVariant.compact] one.
  final double? mediaWidth;

  /// The corners of that picture.
  final BorderRadius? mediaRadius;

  /// The width and height of the site's icon.
  final double? siteIconSize;

  /// The corners of that icon.
  final BorderRadius? siteIconRadius;

  /// The name and address of the site, on top of the theme's caption.
  final TextStyle? siteStyle;

  /// The title, on top of the theme's text.
  final TextStyle? titleStyle;

  /// The title of a [RefractionLinkPreviewVariant.compact] one, on top of
  /// [titleStyle].
  final TextStyle? compactTitleStyle;

  /// The description, on top of the theme's text.
  final TextStyle? descriptionStyle;

  /// The focus ring.
  final Color? focusRingColor;

  /// The button that removes the preview.
  final RefractionIconButtonStyle? dismissButton;

  /// Creates a style. Everything is optional.
  const RefractionLinkPreviewStyle({
    this.background,
    this.hoverBackground,
    this.borderColor,
    this.hoverBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.hoverShadow,
    this.duration,
    this.maxWidth,
    this.padding,
    this.compactPadding,
    this.mediaBackground,
    this.mediaWidth,
    this.mediaRadius,
    this.siteIconSize,
    this.siteIconRadius,
    this.siteStyle,
    this.titleStyle,
    this.compactTitleStyle,
    this.descriptionStyle,
    this.focusRingColor,
    this.dismissButton,
  });

  @override
  RefractionLinkPreviewStyle merge(RefractionLinkPreviewStyle? other) {
    if (other == null) return this;
    return RefractionLinkPreviewStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor: hoverBorderColor ?? other.hoverBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      hoverShadow: hoverShadow ?? other.hoverShadow,
      duration: duration ?? other.duration,
      maxWidth: maxWidth ?? other.maxWidth,
      padding: padding ?? other.padding,
      compactPadding: compactPadding ?? other.compactPadding,
      mediaBackground: mediaBackground ?? other.mediaBackground,
      mediaWidth: mediaWidth ?? other.mediaWidth,
      mediaRadius: mediaRadius ?? other.mediaRadius,
      siteIconSize: siteIconSize ?? other.siteIconSize,
      siteIconRadius: siteIconRadius ?? other.siteIconRadius,
      siteStyle: other.siteStyle?.merge(siteStyle) ?? siteStyle,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      compactTitleStyle:
          other.compactTitleStyle?.merge(compactTitleStyle) ??
          compactTitleStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      dismissButton:
          dismissButton?.merge(other.dismissButton) ?? other.dismissButton,
    );
  }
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

  /// Said after the link's name in a web page, where it opens a new tab. Empty
  /// for none, for an [onOpen] that stays in this one.
  final String newTabLabel;

  /// Adds a button that removes the preview.
  final VoidCallback? onDismiss;

  /// The name of that button.
  final String dismissLabel;

  /// The picture on that button. Defaults to a cross.
  final Widget dismissIcon;

  /// The look of this one preview. What it leaves out comes from the
  /// [RefractionLinkPreviewStyle] of the theme, and then from its tokens.
  final RefractionLinkPreviewStyle? style;

  /// Creates a link preview.
  const RefractionLinkPreview({
    super.key,
    required this.metadata,
    this.variant = RefractionLinkPreviewVariant.full,
    this.onOpen,
    this.newTabLabel = 'opens in a new tab',
    this.onDismiss,
    this.dismissLabel = 'Remove preview',
    this.dismissIcon = const RefractionIcon(RefractionIcons.close),
    this.style,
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
    final RefractionThemeData(:colors, resolvedTypography: type) = theme;
    final look = RefractionComponentStyle.resolve(context, style);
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
    final padding =
        (compact ? look?.compactPadding : null) ??
        look?.padding ??
        EdgeInsets.all(compact ? theme.spacingMd : theme.spacingLg);
    // The dismiss button sits in this corner: keep the text out from under it.
    final covered = dismiss != null && (compact || image == null);
    final background = look?.background ?? colors.card;
    final borderColor = look?.borderColor ?? colors.border;
    final borderWidth = look?.borderWidth ?? theme.lineWidth;
    final radius = look?.borderRadius ?? BorderRadius.circular(theme.radiusLg);

    Widget siteText(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: type.caption
          .copyWith(color: colors.mutedForeground, height: 16 / 12)
          .merge(look?.siteStyle),
    );

    Widget body(bool hovered) {
      final text = Padding(
        padding: covered
            ? EdgeInsetsDirectional.fromSTEB(
                padding.left,
                padding.top,
                48,
                padding.bottom,
              )
            : padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: theme.spacingXs,
          children: [
            if (site != null || metadata.siteIcon != null)
              Row(
                children: [
                  if (metadata.siteIcon != null)
                    Image(
                      image: metadata.siteIcon!,
                      width: look?.siteIconSize ?? 16,
                      height: look?.siteIconSize ?? 16,
                      // The gap goes with the icon when it cannot be shown.
                      frameBuilder: (_, icon, _, _) => Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: ClipRRect(
                          borderRadius:
                              look?.siteIconRadius ??
                              BorderRadius.circular(
                                math.min(theme.spacingXs, theme.radiusLg),
                              ),
                          child: icon,
                        ),
                      ),
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  if (site != null) Flexible(child: siteText(site)),
                  // By itself, so that a long name cannot push it out.
                  if (showHost) ...[
                    const SizedBox(width: 6),
                    siteText('·'),
                    const SizedBox(width: 6),
                    Flexible(child: siteText(host)),
                  ],
                ],
              ),
            Text(
              title,
              maxLines: compact ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: type.title
                  // A step above the text, and as large as it in a small one.
                  .apply(fontSizeFactor: compact ? 0.7 : 0.8)
                  .copyWith(
                    color: colors.cardForeground,
                    height: 1.375,
                    letterSpacing: 0,
                  )
                  .merge(look?.titleStyle)
                  .merge(compact ? look?.compactTitleStyle : null)
                  .copyWith(
                    decoration: hovered ? TextDecoration.underline : null,
                  ),
            ),
            if (description != null)
              Text(
                description,
                maxLines: compact ? 1 : 3,
                overflow: TextOverflow.ellipsis,
                style: type.body
                    .copyWith(color: colors.mutedForeground, height: 1.375)
                    .merge(look?.descriptionStyle),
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
          color: look?.mediaBackground ?? colors.muted,
          child: Image(
            image: image,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
      );
      if (compact) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: padding.left,
                top: padding.top,
                bottom: padding.bottom,
              ),
              child: ClipRRect(
                borderRadius:
                    look?.mediaRadius ?? BorderRadius.circular(theme.radiusSm),
                child: SizedBox(width: look?.mediaWidth ?? 64, child: picture),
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
              border: borderWidth > 0
                  ? Border(
                      bottom: BorderSide(
                        color: borderColor,
                        width: borderWidth,
                      ),
                    )
                  : null,
            ),
            child: picture,
          ),
          text,
        ],
      );
    }

    Widget card(BuildContext context, bool hovered, bool focused) {
      final line = hovered
          ? look?.hoverBorderColor ??
                look?.borderColor ??
                cardHoverBorder(theme)
          : borderColor;
      return DecoratedBox(
        position: DecorationPosition.foreground,
        decoration:
            cardFocusRing(
              theme,
              shown: focused,
              color: look?.focusRingColor,
              borderRadius: radius,
            ) ??
            const BoxDecoration(),
        child: AnimatedContainer(
          duration: motionOf(context, look?.duration),
          curve: theme.motionCurve,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: hovered
                ? look?.hoverBackground ?? cardHover(theme, background)
                : background,
            borderRadius: radius,
            boxShadow: hovered ? look?.hoverShadow : look?.shadow,
            // The picture and the words stand inside the line.
            border: borderWidth > 0
                ? Border.all(color: line, width: borderWidth)
                : null,
          ),
          child: ExcludeSemantics(child: body(hovered)),
        ),
      );
    }

    final from = siteName ?? host;
    final named = from == title ? title : '$title, $from';
    final newTab =
        open != null && linkBrowser != null && newTabLabel.isNotEmpty;
    final name = newTab ? '$named, $newTabLabel' : named;
    // The host is the one part of a preview that its page cannot make up.
    final about = [if (showHost) host, ?description].join(', ');
    final hint = about.isEmpty ? null : about;
    final Widget main = open == null
        ? Semantics(
            container: true,
            label: name,
            hint: hint,
            child: card(context, false, false),
          )
        : Pressable(
            // The host as a browser writes it, never in look-alike letters.
            linkUrl: uri.replace(host: asciiHost(_letters(uri))),
            onPressed: () => open(uri),
            builder: (context, hovered, focused) => Semantics(
              label: name,
              hint: hint,
              child: card(context, hovered, focused),
            ),
          );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: look?.maxWidth ?? 448),
      child: FillWidth(
        child: dismiss == null
            ? main
            : Semantics(
                container: true,
                explicitChildNodes: true,
                child: Stack(
                  children: [
                    // The link is read first, on whichever side the button is.
                    Semantics(sortKey: const OrdinalSortKey(0), child: main),
                    PositionedDirectional(
                      top: 8,
                      end: 8,
                      child: Semantics(
                        sortKey: const OrdinalSortKey(1),
                        child: RefractionIconButton(
                          icon: dismissIcon,
                          label: dismissLabel,
                          variant: RefractionButtonVariant.secondary,
                          size: RefractionIconButtonSize.sm,
                          minTapTarget: 36,
                          onPressed: dismiss,
                          style: look?.dismissButton,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
