import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/clock_text.dart';
import '../internal/file_info.dart';
import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/link_address.dart';
import '../internal/press_actions.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../internal/upload_bar.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'icon_button.dart';
import '../internal/line_icons.dart';
import '../internal/line_icon_file_kind.dart';

export '../internal/file_info.dart' show RefractionFileKind;

/// Where the upload of a [RefractionFileCard]'s file is.
enum RefractionFileCardStatus { uploading, failed, done }

/// The words a [RefractionFileCard] shows and says.
class RefractionFileCardLabels {
  /// The name of each kind of file. A kind left out has its English name.
  final Map<RefractionFileKind, String> kinds;

  /// Said while the file uploads.
  final String uploading;

  /// Said when the upload failed and no reason is given.
  final String failed;

  /// The name of the button that stops an upload.
  final String cancel;

  /// The name of the button that tries an upload again.
  final String retry;

  /// The name of the button that downloads.
  final String download;

  /// The name of the progress bar.
  final String Function(String name) progress;

  static const Map<RefractionFileKind, String> _english = {
    RefractionFileKind.image: 'Image',
    RefractionFileKind.video: 'Video',
    RefractionFileKind.audio: 'Audio',
    RefractionFileKind.pdf: 'PDF',
    RefractionFileKind.archive: 'Archive',
    RefractionFileKind.code: 'Code',
    RefractionFileKind.spreadsheet: 'Spreadsheet',
    RefractionFileKind.document: 'Document',
    RefractionFileKind.presentation: 'Presentation',
    RefractionFileKind.text: 'Text',
    RefractionFileKind.other: 'File',
  };

  /// Creates the words of a file card.
  const RefractionFileCardLabels({
    this.kinds = _english,
    this.uploading = 'Uploading',
    this.failed = 'Upload failed',
    this.cancel = 'Cancel upload',
    this.retry = 'Retry upload',
    this.download = 'Download',
    this.progress = _progress,
  });

  static String _progress(String name) => 'Uploading $name';
}

/// How a [RefractionFileCard] looks. What is left out follows the theme.
class RefractionFileCardStyle
    extends RefractionComponentStyle<RefractionFileCardStyle> {
  /// The fill of the card.
  final Color? background;

  /// The fill of a card that opens, under the pointer.
  final Color? hoverBackground;

  /// The fill of a card that opens, while it is held down.
  final Color? pressedBackground;

  /// The line around the card.
  final Color? borderColor;

  /// That line when the upload failed.
  final Color? failedBorderColor;

  /// The width of that line.
  final double? borderWidth;

  /// The corners of the card.
  final BorderRadius? borderRadius;

  /// The shadow of the card. None by default.
  final List<BoxShadow>? shadow;

  /// The room inside the card.
  final double? padding;

  /// The room between the icon, the text and the buttons.
  final double? gap;

  /// The greatest width of the card.
  final double? maxWidth;

  /// The icon.
  final Color? iconColor;

  /// The tile behind the icon.
  final Color? iconBackground;

  /// That tile when the upload failed.
  final Color? failedIconBackground;

  /// The corners of that tile.
  final BorderRadius? iconBorderRadius;

  /// The width and height of that tile. The icon is half as large.
  final double? iconSize;

  /// The name. Merged over the theme's body text.
  final TextStyle? nameStyle;

  /// What the file is and how its upload goes. Merged over the theme's
  /// caption.
  final TextStyle? detailsStyle;

  /// The icon and the reason of an upload that failed.
  final Color? errorColor;

  /// The filled part of the progress bar.
  final Color? progressColor;

  /// The track of the progress bar.
  final Color? progressBackground;

  /// The height of the progress bar.
  final double? progressHeight;

  /// The focus ring, around the whole card.
  final Color? focusRingColor;

  /// The width of that ring.
  final double? focusRingWidth;

  /// How long the fill takes to change.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionFileCardStyle({
    this.background,
    this.hoverBackground,
    this.pressedBackground,
    this.borderColor,
    this.failedBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
    this.maxWidth,
    this.iconColor,
    this.iconBackground,
    this.failedIconBackground,
    this.iconBorderRadius,
    this.iconSize,
    this.nameStyle,
    this.detailsStyle,
    this.errorColor,
    this.progressColor,
    this.progressBackground,
    this.progressHeight,
    this.focusRingColor,
    this.focusRingWidth,
    this.duration,
  });

  @override
  RefractionFileCardStyle merge(RefractionFileCardStyle? other) {
    if (other == null) return this;
    return RefractionFileCardStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      borderColor: borderColor ?? other.borderColor,
      failedBorderColor: failedBorderColor ?? other.failedBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      maxWidth: maxWidth ?? other.maxWidth,
      iconColor: iconColor ?? other.iconColor,
      iconBackground: iconBackground ?? other.iconBackground,
      failedIconBackground: failedIconBackground ?? other.failedIconBackground,
      iconBorderRadius: iconBorderRadius ?? other.iconBorderRadius,
      iconSize: iconSize ?? other.iconSize,
      nameStyle: other.nameStyle?.merge(nameStyle) ?? nameStyle,
      detailsStyle: other.detailsStyle?.merge(detailsStyle) ?? detailsStyle,
      errorColor: errorColor ?? other.errorColor,
      progressColor: progressColor ?? other.progressColor,
      progressBackground: progressBackground ?? other.progressBackground,
      progressHeight: progressHeight ?? other.progressHeight,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
      duration: duration ?? other.duration,
    );
  }
}

/// A file in a message or a list: what it is, how big, and how its upload goes.
///
/// A long name is shortened in the middle, so that its extension stays; a
/// screen reader and the tooltip have all of it. Pressing the card calls
/// [onOpen]; its buttons are apart from that, and tell a screen reader which
/// file they belong to.
///
/// ```dart
/// RefractionFileCard(
///   name: 'quarterly-report.pdf',
///   mimeType: 'application/pdf',
///   sizeBytes: 2400000,
///   onOpen: open,
///   onDownload: save,
/// )
/// ```
class RefractionFileCard extends StatefulWidget {
  /// The file's name.
  final String name;

  /// The file's media type. With the name it tells the [kind].
  final String? mimeType;

  /// The kind, when the type and the name would tell it wrongly.
  final RefractionFileKind? kind;

  /// The size in bytes.
  final int? sizeBytes;

  /// How long an audio or video file plays.
  final Duration? duration;

  /// The size in pixels of a picture or a video.
  final Size? dimensions;

  /// Where the upload is.
  final RefractionFileCardStatus status;

  /// How much is uploaded, from 0 to 1. Leave it out when that is not known.
  final double? progress;

  /// Why the upload failed.
  final String? error;

  /// Drawn in place of the icon of the kind, such as a thumbnail.
  final Widget? icon;

  /// The earlier name of [icon].
  @Deprecated('Use icon')
  final Widget? thumbnail;

  /// Opens the file.
  final VoidCallback? onOpen;

  /// The file's address, which makes the card a link to it. A press does
  /// [onOpen], or without one follows the address; in a web page Ctrl,
  /// Command, Shift and the middle button open it in a new tab. An address
  /// that runs a script or holds data is not followed.
  final String? href;

  /// Stops the upload. Shown while uploading.
  final VoidCallback? onCancel;

  /// Tries the upload again. Shown once it has failed.
  final VoidCallback? onRetry;

  /// Downloads the file. Shown once it is uploaded.
  final VoidCallback? onDownload;

  /// More buttons, after the card's own.
  final List<Widget> actions;

  /// The longest name shown, in characters. Null shows all of it.
  final int? maxNameLength;

  /// Writes [sizeBytes] in place of the default, `2.4 MB` in steps of 1024.
  final String Function(int bytes)? formatSize;

  /// The words the card shows and says.
  final RefractionFileCardLabels labels;

  /// How the card looks, before the theme.
  final RefractionFileCardStyle? style;

  /// Creates a file card.
  const RefractionFileCard({
    super.key,
    required this.name,
    this.mimeType,
    this.kind,
    this.sizeBytes,
    this.duration,
    this.dimensions,
    this.status = RefractionFileCardStatus.done,
    this.progress,
    this.error,
    this.icon,
    @Deprecated('Use icon') this.thumbnail,
    this.onOpen,
    this.href,
    this.onCancel,
    this.onRetry,
    this.onDownload,
    this.actions = const [],
    this.maxNameLength = 32,
    this.formatSize,
    this.labels = const RefractionFileCardLabels(),
    this.style,
  });

  @override
  State<RefractionFileCard> createState() => _RefractionFileCardState();
}

class _RefractionFileCardState extends State<RefractionFileCard>
    with PressReport {
  bool _hovered = false;
  bool _focused = false;
  bool _held = false;

  @override
  ValueChanged<bool> get onPressedChanged =>
      (held) => setState(() => _held = held);

  RefractionFileKind get _kind =>
      widget.kind ?? fileKind(widget.name, widget.mimeType);

  String get _facts {
    final size = widget.sizeBytes;
    final length = widget.duration;
    final pixels = widget.dimensions;
    return [
      widget.labels.kinds[_kind] ?? RefractionFileCardLabels._english[_kind]!,
      if (size != null && size >= 0)
        widget.formatSize?.call(size) ?? fileSizeText(size),
      if (length != null && !length.isNegative) clockText(length),
      if (pixels != null && pixels.width > 0 && pixels.height > 0)
        '${pixels.width.round()} × ${pixels.height.round()}',
    ].where((fact) => fact.isNotEmpty).join(' · ');
  }

  /// The part that opens the file: one button, named by the file and described
  /// by what the card says of it.
  Widget _opens(
    VoidCallback onOpen,
    Widget child, {
    required String description,
    required bool announces,
    required bool link,
    required Uri? url,
  }) => MergeSemantics(
    child: Semantics(
      button: !link,
      link: link,
      linkUrl: url,
      identifier: url == null ? null : linkIdentifier,
      enabled: true,
      label: widget.name,
      hint: description,
      liveRegion: announces,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: FocusableActionDetector(
          mouseCursor: MouseCursor.defer,
          onShowFocusHighlight: (shown) => setState(() => _focused = shown),
          // Space opens a file too, as on the web, so a link keeps the keys
          // of a button.
          actions: {...pressActions(onOpen), if (link) ...linkActions(onOpen)},
          child: _pressOpens(onOpen, ExcludeSemantics(child: child), url: url),
        ),
      ),
    ),
  );

  /// A press on [child] opens the file, and the card shows that it is held.
  Widget _pressOpens(
    VoidCallback onOpen,
    Widget child, {
    bool excludeFromSemantics = false,
    Uri? url,
  }) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: excludeFromSemantics,
    onTap: onOpen,
    // The middle button opens a link in a new tab.
    onTertiaryTapUp: url == null
        ? null
        : (_) => linkBrowser?.follow(url, newTab: true),
    onTapDown: (_) => reportPress(true),
    onTapUp: (_) => reportPress(false),
    onTapCancel: () => reportPress(false),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final look = RefractionComponentStyle.resolve(context, widget.style);
    final labels = widget.labels;
    final name = widget.name;
    final failed = widget.status == RefractionFileCardStatus.failed;
    final uploading = widget.status == RefractionFileCardStatus.uploading;
    final share = UploadBar.shareOf(widget.progress);
    final percent = UploadBar.percentOf(share);
    final facts = _facts;
    final reason = widget.error?.trim() ?? '';
    final limit = widget.maxNameLength;
    final shown = limit == null ? name : truncateFileName(name, limit);

    final padding = look?.padding ?? theme.spacingMd;
    final gap = look?.gap ?? theme.spacingMd;
    final radius = look?.borderRadius ?? BorderRadius.circular(theme.radiusMd);
    final errorColor = look?.errorColor ?? colors.destructiveText;
    final details = type.caption
        .copyWith(
          height: 1.5,
          color: colors.mutedForeground,
          fontFeatures: const [FontFeature.tabularFigures()],
        )
        .merge(look?.detailsStyle);
    final tile = look?.iconSize ?? 40;
    final borderWidth = look?.borderWidth ?? theme.lineWidth;

    Widget button(
      RefractionIconShape icon,
      String label,
      VoidCallback onPressed,
    ) => MergeSemantics(
      child: Semantics(
        // A list has a button of this name for every file.
        hint: name,
        child: RefractionIconButton(
          icon: RefractionIcon(icon),
          label: label,
          size: RefractionIconButtonSize.sm,
          onPressed: onPressed,
        ),
      ),
    );
    final buttons = [
      if (uploading && widget.onCancel != null)
        button(RefractionIcons.closeThin, labels.cancel, widget.onCancel!),
      if (failed && widget.onRetry != null)
        button(RefractionIcons.retry, labels.retry, widget.onRetry!),
      if (widget.status == RefractionFileCardStatus.done &&
          widget.onDownload != null)
        button(RefractionIcons.download, labels.download, widget.onDownload!),
      ...widget.actions,
    ];

    final information = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        padding,
        padding,
        buttons.isEmpty ? padding : gap,
        // The bar below stands a gap away.
        uploading ? gap : padding,
      ),
      child: Row(
        spacing: gap,
        children: [
          ExcludeSemantics(
            child: Container(
              width: tile,
              height: tile,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: failed
                    ? look?.failedIconBackground ??
                          colors.destructiveText.withValues(alpha: 0.08)
                    : look?.iconBackground ?? colors.muted,
                borderRadius:
                    look?.iconBorderRadius ??
                    BorderRadius.circular(theme.radiusSm),
              ),
              child:
                  widget.icon ??
                  // ignore: deprecated_member_use_from_same_package
                  widget.thumbnail ??
                  RefractionIcon(
                    fileKindShape(_kind),
                    size: tile / 2,
                    color: failed
                        ? errorColor
                        : look?.iconColor ?? colors.mutedForeground,
                  ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 2,
              children: [
                Text(
                  shown,
                  semanticsLabel: name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.body
                      .copyWith(
                        height: 1.375,
                        fontWeight: FontWeight.w500,
                        color: colors.cardForeground,
                      )
                      .merge(look?.nameStyle),
                ),
                if (facts.isNotEmpty || uploading)
                  // Beside each other while there is room.
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: theme.spacingMd,
                    runSpacing: 2,
                    children: [
                      if (facts.isNotEmpty) Text(facts, style: details),
                      if (uploading)
                        Text(
                          [labels.uploading, ?percent].join(' · '),
                          style: details,
                        ),
                    ],
                  ),
                if (failed)
                  _Reason(
                    text: reason.isEmpty ? labels.failed : reason,
                    style: details.copyWith(color: errorColor),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    final browser = linkBrowser;
    final address = linkAddress(widget.href);
    final follows = browser != null && address != null;
    final own = widget.onOpen;
    final VoidCallback? open = own == null && !follows
        ? null
        : () {
            if (follows && (own == null || opensElsewhere)) {
              browser.follow(address, newTab: opensElsewhere);
            } else {
              own!();
            }
          };
    final url = follows ? address : null;
    if (url != null) browser?.holdClicks();
    Widget main = open == null
        ? MergeSemantics(child: information)
        : _opens(
            open,
            information,
            description: [
              facts,
              if (uploading) [labels.uploading, ?percent].join(' · '),
              if (failed) reason.isEmpty ? labels.failed : reason,
            ].join(' '),
            announces: failed,
            link: address != null,
            url: url,
          );
    if (shown != name) main = LabelTooltip(label: name, child: main);

    final card = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: radius, boxShadow: look?.shadow),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: failed
              ? look?.failedBorderColor ??
                    colors.destructiveText.withValues(alpha: 0.4)
              : look?.borderColor ?? colors.border,
          width: borderWidth,
        ),
      ),
      child: AnimatedContainer(
        duration: motionOf(context, look?.duration),
        curve: theme.motionCurve,
        decoration: BoxDecoration(
          // The hover fill takes the place of the resting one, as on the web,
          // and does not lie over it.
          color: open == null
              ? look?.background ?? colors.card
              : _held
              ? look?.pressedBackground ??
                    look?.hoverBackground ??
                    colors.muted.withValues(alpha: 0.8)
              : _hovered
              ? look?.hoverBackground ?? colors.muted.withValues(alpha: 0.5)
              : look?.background ?? colors.card,
        ),
        // The line takes room, as a border does.
        child: Padding(
          padding: EdgeInsets.all(borderWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The buttons are direct children, so that the area to press of
              // each reaches over the whole height of the line.
              Row(
                children: [
                  Expanded(child: main),
                  for (final (index, button) in buttons.indexed) ...[
                    if (index > 0) SizedBox(width: theme.spacingXs),
                    button,
                  ],
                  if (buttons.isNotEmpty)
                    SizedBox(width: math.max(0.0, padding - theme.spacingXs)),
                ],
              ),
              if (uploading) _bar(open, share, look, labels, padding),
            ],
          ),
        ),
      ),
    );

    final bounded = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: look?.maxWidth ?? 384),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration:
            focusRing(
              shown: open != null && _focused,
              color: look?.focusRingColor ?? colors.ring,
              width: look?.focusRingWidth ?? theme.focusRingWidth,
              borderRadius: radius,
            ) ??
            const BoxDecoration(),
        child: card,
      ),
    );

    // A parent that stretches its children must not widen the card beyond its
    // greatest width.
    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        // The whole card shows the pointer, also under its buttons. The
        // detector of a control reports hover only after a key press on a
        // touch device, so a mouse on a tablet needs its own region.
        child: open == null
            ? bounded
            : MouseRegion(
                onEnter: (_) => setState(() => _hovered = true),
                onExit: (_) => setState(() => _hovered = false),
                child: bounded,
              ),
      ),
    );
  }

  /// The bar of an upload, below the name. A press beside it opens the file, as
  /// anywhere on the card.
  Widget _bar(
    VoidCallback? open,
    double? share,
    RefractionFileCardStyle? look,
    RefractionFileCardLabels labels,
    double padding,
  ) {
    final bar = Padding(
      padding: EdgeInsets.fromLTRB(padding, 0, padding, padding),
      child: UploadBar(
        share: share,
        label: labels.progress(widget.name),
        color: look?.progressColor,
        background: look?.progressBackground,
        height: look?.progressHeight,
      ),
    );
    if (open == null) return bar;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: _pressOpens(open, bar, excludeFromSemantics: true),
    );
  }
}

/// Why an upload failed, after a sign that says so without colour.
class _Reason extends StatelessWidget {
  final String text;
  final TextStyle style;

  const _Reason({required this.text, required this.style});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        ExcludeSemantics(
          // In a line of the same text, the sign stands level with the first.
          child: Text.rich(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: RefractionIcon(
                RefractionIcons.fileAlert,
                size: 14,
                color: style.color,
              ),
            ),
            style: style,
          ),
        ),
        Expanded(child: Text(text, style: style)),
      ],
    ),
  );
}
