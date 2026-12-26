import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/clock_text.dart';
import '../internal/file_info.dart';
import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/press_actions.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../internal/upload_bar.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'icon_button.dart';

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

  /// How far the area to press of a small button reaches beyond its drawing.
  static const double _reach = 6;

  static IconData _icon(RefractionFileKind kind) => switch (kind) {
    RefractionFileKind.image => Icons.image_outlined,
    RefractionFileKind.video => Icons.movie_outlined,
    RefractionFileKind.audio => Icons.audiotrack_outlined,
    RefractionFileKind.pdf => Icons.picture_as_pdf_outlined,
    RefractionFileKind.archive => Icons.folder_zip_outlined,
    RefractionFileKind.code => Icons.code,
    RefractionFileKind.spreadsheet => Icons.table_chart_outlined,
    RefractionFileKind.document => Icons.article_outlined,
    RefractionFileKind.presentation => Icons.slideshow_outlined,
    RefractionFileKind.text => Icons.notes,
    RefractionFileKind.other => Icons.insert_drive_file_outlined,
  };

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

  /// The part that opens the file: one button, whose state the card shows.
  Widget _opens(VoidCallback onOpen, Widget child) => MergeSemantics(
    child: Semantics(
      button: true,
      enabled: true,
      // The detector reports hover only after a key press on a touch device,
      // so a mouse on a tablet needs its own region.
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: FocusableActionDetector(
          mouseCursor: MouseCursor.defer,
          onShowFocusHighlight: (shown) => setState(() => _focused = shown),
          actions: pressActions(onOpen),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onOpen,
            onTapDown: (_) => reportPress(true),
            onTapUp: (_) => reportPress(false),
            onTapCancel: () => reportPress(false),
            child: child,
          ),
        ),
      ),
    ),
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

    Widget button(IconData icon, String label, VoidCallback onPressed) =>
        MergeSemantics(
          child: Semantics(
            // A list has a button of this name for every file.
            hint: name,
            child: RefractionIconButton(
              icon: Icon(icon),
              label: label,
              size: RefractionIconButtonSize.sm,
              onPressed: onPressed,
            ),
          ),
        );
    final buttons = [
      if (uploading && widget.onCancel != null)
        button(Icons.close, labels.cancel, widget.onCancel!),
      if (failed && widget.onRetry != null)
        button(Icons.refresh, labels.retry, widget.onRetry!),
      if (widget.status == RefractionFileCardStatus.done &&
          widget.onDownload != null)
        button(Icons.download, labels.download, widget.onDownload!),
      ...widget.actions,
    ];

    final information = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        padding,
        padding,
        buttons.isEmpty ? padding : math.max(0.0, gap - _reach),
        padding,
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
                  Icon(
                    _icon(_kind),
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

    final open = widget.onOpen;
    Widget main = open == null
        ? MergeSemantics(child: information)
        : _opens(open, information);
    if (shown != name) main = LabelTooltip(label: name, child: main);

    final card = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: look?.background ?? colors.card,
        borderRadius: radius,
        boxShadow: look?.shadow,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: failed
              ? look?.failedBorderColor ??
                    colors.destructiveText.withValues(alpha: 0.4)
              : look?.borderColor ?? colors.border,
          width: look?.borderWidth ?? theme.lineWidth,
        ),
      ),
      child: AnimatedContainer(
        duration: motionOf(context, look?.duration),
        curve: theme.motionCurve,
        decoration: BoxDecoration(
          color: open == null
              ? null
              : _held
              ? look?.pressedBackground ??
                    look?.hoverBackground ??
                    colors.muted.withValues(alpha: 0.8)
              : _hovered
              ? look?.hoverBackground ?? colors.muted.withValues(alpha: 0.5)
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: main),
                if (buttons.isNotEmpty)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: math.max(0.0, padding - theme.spacingXs - _reach),
                    ),
                    child: Row(children: buttons),
                  ),
              ],
            ),
            if (uploading)
              Padding(
                padding: EdgeInsets.fromLTRB(padding, 0, padding, padding),
                child: UploadBar(
                  share: share,
                  label: labels.progress(name),
                  color: look?.progressColor,
                  background: look?.progressBackground,
                  height: look?.progressHeight,
                ),
              ),
          ],
        ),
      ),
    );

    return ConstrainedBox(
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
              child: Icon(Icons.error_outline, size: 14, color: style.color),
            ),
            style: style,
          ),
        ),
        Expanded(child: Text(text, style: style)),
      ],
    ),
  );
}
