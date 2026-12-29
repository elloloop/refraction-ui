import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/dashed_border.dart';
import '../internal/file_info.dart';
import '../internal/focus_ring.dart';
import '../internal/press_look.dart';
import '../internal/theme_measures.dart';
import '../internal/name_text.dart';
import '../internal/upload_bar.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import 'icon_button.dart';
import '../internal/line_icons.dart';

/// The current status of a [RefractionFileEntry].
enum RefractionFileStatus {
  /// The file is waiting to be uploaded.
  pending,

  /// The file is currently being uploaded.
  uploading,

  /// The upload has finished successfully.
  complete,

  /// The upload failed or the file was invalid.
  error,
}

/// Represents a single file tracked by [RefractionFileUpload].
class RefractionFileEntry {
  /// Unique identifier for this file.
  final String id;

  /// Original name of the file (e.g. `document.pdf`).
  final String name;

  /// File size in bytes.
  final int size;

  /// MIME type or extension of the file.
  final String type;

  /// Upload progress from `0.0` to `1.0`.
  final double progress;

  /// The current state of this file's upload.
  final RefractionFileStatus status;

  /// Why it failed, shown while [status] is [RefractionFileStatus.error].
  final String? error;

  /// Creates a [RefractionFileEntry].
  const RefractionFileEntry({
    required this.id,
    required this.name,
    required this.size,
    required this.type,
    this.progress = 0.0,
    this.status = RefractionFileStatus.pending,
    this.error,
  });

  /// Creates a copy of this entry with the given fields replaced.
  RefractionFileEntry copyWith({
    String? id,
    String? name,
    int? size,
    String? type,
    double? progress,
    RefractionFileStatus? status,
    String? error,
  }) {
    return RefractionFileEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      size: size ?? this.size,
      type: type ?? this.type,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      error: error ?? this.error,
    );
  }
}

/// The words of a [RefractionFileUpload].
class RefractionFileUploadLabels {
  /// What to do.
  final String title;

  /// The types it takes, named as people call them: `Images, PDF`.
  final String Function(String types) accepted;

  /// The largest file it takes: `10.0 MB`.
  final String Function(String size) maxSize;

  /// A file that is up.
  final String uploaded;

  /// A failed file that says no reason of its own.
  final String failed;

  /// The name of a progress bar.
  final String Function(String name) uploading;

  /// The name of the button that tries a file again.
  final String Function(String name) retry;

  /// The name of the button that takes a file off the list.
  final String Function(String name) remove;

  /// Creates the words of a file upload.
  const RefractionFileUploadLabels({
    this.title = 'Drop files here or click to upload',
    this.accepted = _accepted,
    this.maxSize = _maxSize,
    this.uploaded = 'Uploaded',
    this.failed = 'Upload failed',
    this.uploading = _uploading,
    this.retry = _retry,
    this.remove = _remove,
  });

  static String _accepted(String types) => 'Accepted: $types';
  static String _maxSize(String size) => 'Max size: $size';
  static String _uploading(String name) => 'Uploading $name';
  static String _retry(String name) => 'Retry $name';
  static String _remove(String name) => 'Remove $name';
}

/// The look of a [RefractionFileUpload].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionFileUploadStyle
    extends RefractionComponentStyle<RefractionFileUploadStyle> {
  /// The drop zone.
  final Color? background;

  /// The drop zone under the pointer.
  final Color? hoverBackground;

  /// The drop zone while it is held down.
  final Color? pressedBackground;

  /// The drop zone while files are held over it.
  final Color? draggingBackground;

  /// The dashed line around the drop zone.
  final Color? borderColor;

  /// That line under the pointer.
  final Color? hoverBorderColor;

  /// That line while files are held over it.
  final Color? draggingBorderColor;

  /// The width of that line.
  final double? borderWidth;

  /// The corners of the drop zone.
  final BorderRadius? borderRadius;

  /// The room inside the drop zone.
  final EdgeInsetsGeometry? padding;

  /// The upload icon and the icon of a file.
  final Color? iconColor;

  /// The tile behind those icons.
  final Color? iconBackground;

  /// The corners of that tile.
  final BorderRadius? iconBorderRadius;

  /// The size of the upload icon.
  final double? iconSize;

  /// What to do. Merged over the theme's label text.
  final TextStyle? titleStyle;

  /// What is taken, and a file's size. Merged over the theme's caption.
  final TextStyle? hintStyle;

  /// The name of a file. Merged over the theme's label text.
  final TextStyle? nameStyle;

  /// A chosen file.
  final Color? itemBackground;

  /// The line around a chosen file.
  final Color? itemBorderColor;

  /// The corners of a chosen file.
  final BorderRadius? itemBorderRadius;

  /// The room inside a chosen file.
  final EdgeInsets? itemPadding;

  /// The room between the icon, the name and the buttons of a file.
  final double? itemGap;

  /// The buttons of a file: try again, and take it off the list.
  final RefractionIconButtonStyle? buttonStyle;

  /// The tick of a file that is up.
  final Color? successColor;

  /// The icon and message of a file that failed.
  final Color? errorColor;

  /// The filled part of the progress bar.
  final Color? progressColor;

  /// The track of the progress bar.
  final Color? progressBackground;

  /// The height of the progress bar.
  final double? progressHeight;

  /// The focus ring of the drop zone and of a file.
  final Color? focusRingColor;

  /// The width of that ring.
  final double? focusRingWidth;

  /// How see-through a disabled drop zone is.
  final double? disabledOpacity;

  /// How long the hover and drag changes take.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionFileUploadStyle({
    this.background,
    this.hoverBackground,
    this.pressedBackground,
    this.draggingBackground,
    this.borderColor,
    this.hoverBorderColor,
    this.draggingBorderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding,
    this.iconColor,
    this.iconBackground,
    this.iconBorderRadius,
    this.iconSize,
    this.titleStyle,
    this.hintStyle,
    this.nameStyle,
    this.itemBackground,
    this.itemBorderColor,
    this.itemBorderRadius,
    this.itemPadding,
    this.itemGap,
    this.buttonStyle,
    this.successColor,
    this.errorColor,
    this.progressColor,
    this.progressBackground,
    this.progressHeight,
    this.focusRingColor,
    this.focusRingWidth,
    this.disabledOpacity,
    this.duration,
  });

  @override
  RefractionFileUploadStyle merge(RefractionFileUploadStyle? other) {
    if (other == null) return this;
    return RefractionFileUploadStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      draggingBackground: draggingBackground ?? other.draggingBackground,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor: hoverBorderColor ?? other.hoverBorderColor,
      draggingBorderColor: draggingBorderColor ?? other.draggingBorderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      iconColor: iconColor ?? other.iconColor,
      iconBackground: iconBackground ?? other.iconBackground,
      iconBorderRadius: iconBorderRadius ?? other.iconBorderRadius,
      iconSize: iconSize ?? other.iconSize,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      hintStyle: other.hintStyle?.merge(hintStyle) ?? hintStyle,
      nameStyle: other.nameStyle?.merge(nameStyle) ?? nameStyle,
      itemBackground: itemBackground ?? other.itemBackground,
      itemBorderColor: itemBorderColor ?? other.itemBorderColor,
      itemBorderRadius: itemBorderRadius ?? other.itemBorderRadius,
      itemPadding: itemPadding ?? other.itemPadding,
      itemGap: itemGap ?? other.itemGap,
      buttonStyle: buttonStyle?.merge(other.buttonStyle) ?? other.buttonStyle,
      successColor: successColor ?? other.successColor,
      errorColor: errorColor ?? other.errorColor,
      progressColor: progressColor ?? other.progressColor,
      progressBackground: progressBackground ?? other.progressBackground,
      progressHeight: progressHeight ?? other.progressHeight,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      duration: duration ?? other.duration,
    );
  }
}

/// A drop zone for files, and the list of the files chosen.
///
/// Handles the visual representation of an upload dropzone and its selected files.
/// This component is purely presentational: it does not open OS file pickers
/// or manage real drag-and-drop itself. The parent widget is responsible for
/// invoking pickers, managing the list of [RefractionFileEntry] objects, and
/// determining the drag state.
///
/// ```dart
/// RefractionFileUpload(
///   accept: 'image/*,.pdf',
///   maxSize: 10 * 1024 * 1024,
///   files: _myFiles,
///   isDragging: _isDragging,
///   onTapDropZone: () => _pickFiles(),
///   onFilesChange: (files) => setState(() => _myFiles = files),
///   onRetryFile: (id) => _upload(id),
/// )
/// ```
class RefractionFileUpload extends StatefulWidget {
  /// The list of files to display below the dropzone.
  final List<RefractionFileEntry> files;

  /// Whether a file is currently being dragged over the zone.
  /// Modifies the dropzone appearance.
  final bool isDragging;

  /// Whether the dropzone is disabled. Files on the list can still be removed.
  final bool disabled;

  /// The files it takes, such as `image/*,.pdf`: said below the title. The
  /// parent, which picks the files, is the one that keeps to it.
  final String? accept;

  /// The largest file it takes, in bytes: said below the title, like [accept].
  final int? maxSize;

  /// The words it says.
  final RefractionFileUploadLabels labels;

  /// Invoked when the user taps the dropzone.
  /// Typically used to open a file picker.
  final VoidCallback? onTapDropZone;

  /// Invoked when the user clicks the remove ('X') icon on a file entry.
  final ValueChanged<String>? onRemoveFile;

  /// Invoked with the new list when the user removes a file or tries a failed
  /// one again. Show it by handing it back as [files].
  final ValueChanged<List<RefractionFileEntry>>? onFilesChange;

  /// Invoked with the id of a failed file that is to be uploaded again. Gives
  /// such a file its button.
  final ValueChanged<String>? onRetryFile;

  /// Optional widget displayed inside the dropzone.
  /// If null, a default icon and instruction text are shown.
  final Widget? dropZoneChild;

  /// The tooltip of the dropzone. Without one, a [dropZoneChild] has the title
  /// of [labels], and the default text, which says it, has none. An empty text
  /// takes it away.
  final String? tooltipMessage;

  /// The look of this one upload. What it leaves out comes from the
  /// [RefractionFileUploadStyle] of the theme, and then from its tokens.
  final RefractionFileUploadStyle? style;

  /// Creates a [RefractionFileUpload] widget.
  const RefractionFileUpload({
    super.key,
    required this.files,
    this.isDragging = false,
    this.disabled = false,
    this.accept,
    this.maxSize,
    this.labels = const RefractionFileUploadLabels(),
    this.onTapDropZone,
    this.onRemoveFile,
    this.onFilesChange,
    this.onRetryFile,
    this.dropZoneChild,
    this.tooltipMessage,
    this.style,
  });

  @override
  State<RefractionFileUpload> createState() => _RefractionFileUploadState();

  void _remove(RefractionFileEntry file) {
    onFilesChange?.call([
      for (final other in files)
        if (other.id != file.id) other,
    ]);
    onRemoveFile?.call(file.id);
  }

  void _retry(RefractionFileEntry file) {
    onFilesChange?.call([
      for (final other in files)
        if (other.id == file.id)
          RefractionFileEntry(
            id: file.id,
            name: file.name,
            size: file.size,
            type: file.type,
          )
        else
          other,
    ]);
    onRetryFile?.call(file.id);
  }

  String _formatFileSize(int bytes) {
    if (bytes == 0) return '0 B';
    const units = ['B', 'KB', 'MB', 'GB'];
    var i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < units.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(i == 0 ? 0 : 1)} ${units[i]}';
  }
}

class _RefractionFileUploadState extends State<RefractionFileUpload> {
  final _zone = FocusNode(debugLabel: 'RefractionFileUpload');

  /// Where the keyboard goes on from when the button it was on goes away.
  final _rows = <String, FocusNode>{};

  @override
  void didUpdateWidget(RefractionFileUpload oldWidget) {
    super.didUpdateWidget(oldWidget);
    final gone = _rows.keys.toSet().difference({
      for (final file in widget.files) file.id,
    });
    for (final id in gone) {
      final node = _rows.remove(id)!;
      WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
    }
  }

  @override
  void dispose() {
    _zone.dispose();
    for (final node in _rows.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _row(RefractionFileEntry file) => _rows.putIfAbsent(
    file.id,
    () => FocusNode(debugLabel: file.name, skipTraversal: true),
  );

  void _remove(RefractionFileEntry file) {
    if (_row(file).hasFocus) {
      final files = widget.files;
      final at = files.indexOf(file);
      final next = at + 1 < files.length
          ? _row(files[at + 1])
          : at > 0
          ? _row(files[at - 1])
          : _zone;
      next.requestFocus();
    }
    widget._remove(file);
  }

  void _retry(RefractionFileEntry file) {
    final row = _row(file);
    if (row.hasFocus) row.requestFocus();
    widget._retry(file);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look = RefractionComponentStyle.resolve(context, widget.style);
    final files = widget.files;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacingSm,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: files.isEmpty ? 0 : theme.spacingSm),
          child: _dropZone(theme, look),
        ),
        if (files.isNotEmpty)
          Semantics(
            role: SemanticsRole.list,
            explicitChildNodes: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: theme.spacingSm,
              children: [
                for (final file in files)
                  Semantics(
                    key: ValueKey(file.id),
                    container: true,
                    role: SemanticsRole.listItem,
                    explicitChildNodes: true,
                    child: _item(theme, look, file),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _dropZone(RefractionThemeData theme, RefractionFileUploadStyle? look) {
    final colors = theme.colors;
    final disabled = widget.disabled;
    final child = widget.dropZoneChild;
    final radius = look?.borderRadius ?? BorderRadius.circular(theme.radiusLg);
    final hover = look?.hoverBackground ?? colors.muted.withValues(alpha: 0.5);
    final dragging =
        look?.draggingBackground ?? colors.primary.withValues(alpha: 0.06);

    final width = look?.borderWidth ?? theme.lineWidth.clamp(1.0, 4.0);
    final room =
        look?.padding ??
        EdgeInsets.symmetric(
          horizontal: theme.spacingXl,
          vertical: theme.spacingXl + theme.spacingSm,
        );
    final limits = _limits();

    final zone = PressLook(
      focusNode: _zone,
      onPressed: disabled ? null : widget.onTapDropZone,
      // Under the name, as its description.
      semanticHint: child == null && limits.isNotEmpty
          ? limits.join(' ')
          : null,
      builder: (context, hovered, focused, pressed) {
        final active = widget.isDragging && !disabled;
        return CustomPaint(
          foregroundPainter: DashedBorderPainter(
            color: active
                ? look?.draggingBorderColor ?? colors.primary
                : hovered || pressed
                ? look?.hoverBorderColor ??
                      colors.mutedForeground.withValues(alpha: 0.7)
                : look?.borderColor ??
                      colors.mutedForeground.withValues(alpha: 0.4),
            width: width,
            borderRadius: radius,
          ),
          child: AnimatedContainer(
            duration: motionOf(context, look?.duration),
            curve: theme.motionCurve,
            width: double.infinity,
            // The line takes room, as a border does.
            padding: room.add(EdgeInsets.all(width)),
            decoration: BoxDecoration(
              color: active
                  ? dragging
                  : pressed
                  ? look?.pressedBackground ??
                        look?.hoverBackground ??
                        colors.muted
                  : hovered
                  ? hover
                  : look?.background ?? hover.withValues(alpha: 0),
              borderRadius: radius,
            ),
            foregroundDecoration: focusRing(
              shown: focused,
              color: look?.focusRingColor ?? colors.ring,
              width: look?.focusRingWidth ?? theme.focusRingWidth,
              borderRadius: radius,
            ),
            // The zone has one name, whatever it shows.
            child: Semantics(
              label: widget.labels.title,
              excludeSemantics: true,
              child: child ?? _instructions(theme, look, limits),
            ),
          ),
        );
      },
    );

    if (disabled) {
      return MouseRegion(
        cursor: SystemMouseCursors.forbidden,
        child: Opacity(
          opacity: look?.disabledOpacity ?? theme.disabledOpacity,
          child: zone,
        ),
      );
    }
    final tooltip =
        widget.tooltipMessage ?? (child == null ? '' : widget.labels.title);
    if (tooltip.isEmpty) return zone;
    return Tooltip(
      message: tooltip,
      // The zone is named by the title already.
      excludeFromSemantics: tooltip == widget.labels.title,
      child: zone,
    );
  }

  /// What is said of the files it takes.
  List<String> _limits() {
    final accept = acceptText(widget.accept ?? '');
    final maxSize = widget.maxSize ?? 0;
    return [
      if (accept.isNotEmpty) widget.labels.accepted(accept),
      if (maxSize > 0) widget.labels.maxSize(widget._formatFileSize(maxSize)),
    ];
  }

  Widget _instructions(
    RefractionThemeData theme,
    RefractionFileUploadStyle? look,
    List<String> limits,
  ) {
    final labels = widget.labels;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _tile(
          theme,
          look,
          RefractionIcons.upload,
          extent: 40,
          iconSize: look?.iconSize ?? 20,
        ),
        SizedBox(height: theme.spacingMd),
        Text(
          labels.title,
          style: theme.resolvedTypography.label
              .copyWith(color: theme.colors.foreground, height: 1.375)
              .merge(look?.titleStyle),
          textAlign: TextAlign.center,
        ),
        if (limits.isNotEmpty) ...[
          SizedBox(height: theme.spacingXs),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: theme.spacingLg,
            children: [
              for (final limit in limits)
                Text(
                  limit,
                  style: _hint(theme, look),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ],
      ],
    );
  }

  TextStyle _hint(RefractionThemeData theme, RefractionFileUploadStyle? look) =>
      theme.resolvedTypography.caption
          .copyWith(color: theme.colors.mutedForeground, height: 1.5)
          .merge(look?.hintStyle);

  Widget _tile(
    RefractionThemeData theme,
    RefractionFileUploadStyle? look,
    RefractionIconShape icon, {
    required double extent,
    required double iconSize,
    Color? color,
  }) => Container(
    width: extent,
    height: extent,
    decoration: BoxDecoration(
      color: look?.iconBackground ?? theme.colors.muted,
      borderRadius:
          look?.iconBorderRadius ?? BorderRadius.circular(theme.radiusSm),
    ),
    child: RefractionIcon(
      icon,
      size: iconSize,
      color: color ?? look?.iconColor ?? theme.colors.mutedForeground,
    ),
  );

  Widget _item(
    RefractionThemeData theme,
    RefractionFileUploadStyle? look,
    RefractionFileEntry file,
  ) {
    final colors = theme.colors;
    final labels = widget.labels;
    final isError = file.status == RefractionFileStatus.error;
    final isComplete = file.status == RefractionFileStatus.complete;
    final isUploading = file.status == RefractionFileStatus.uploading;
    final errorColor = look?.errorColor ?? colors.destructiveText;
    final padding =
        look?.itemPadding ??
        EdgeInsets.symmetric(
          horizontal: theme.spacingMd,
          vertical: theme.spacingSm + 2,
        );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final above = EdgeInsets.only(top: padding.top, bottom: padding.bottom);
    final gap = look?.itemGap ?? theme.spacingMd;
    final hint = _hint(theme, look);
    final number = hint.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final canRemove =
        widget.onRemoveFile != null || widget.onFilesChange != null;
    final canRetry = isError && widget.onRetryFile != null;
    final radius =
        look?.itemBorderRadius ?? BorderRadius.circular(theme.radiusMd);
    final node = _row(file);

    final buttonStyle = RefractionIconButtonStyle(
      iconSize: 16,
      button: RefractionButtonStyle(
        foreground: colors.mutedForeground,
        hoverForeground: colors.foreground,
        hoverBackground: colors.muted,
        focusRingColor: look?.focusRingColor,
        borderRadius: BorderRadius.circular(theme.buttonRadius),
      ),
    );
    final buttons = look?.buttonStyle?.merge(buttonStyle) ?? buttonStyle;
    Widget button(
      RefractionIconShape icon,
      String label,
      VoidCallback onPressed,
    ) => RefractionIconButton(
      icon: RefractionIcon(icon),
      label: label,
      size: RefractionIconButtonSize.xs,
      showTooltip: false,
      style: buttons,
      onPressed: onPressed,
    );

    final row = Row(
      children: [
        Padding(
          padding: above,
          child: Semantics(
            label: isComplete ? labels.uploaded : null,
            child: _tile(
              theme,
              look,
              isError
                  ? RefractionIcons.uploadError
                  : isComplete
                  ? RefractionIcons.uploadComplete
                  : RefractionIcons.uploadFile,
              extent: 32,
              iconSize: 16,
              color: isError
                  ? errorColor
                  : isComplete
                  ? look?.successColor ?? colors.successText
                  : null,
            ),
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: Padding(
            padding: above,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  sortKey: const OrdinalSortKey(0),
                  child: NameText(
                    file.name,
                    style: theme.resolvedTypography.label
                        .copyWith(color: colors.foreground, height: 1.375)
                        .merge(look?.nameStyle),
                  ),
                ),
                Semantics(
                  sortKey: const OrdinalSortKey(1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(widget._formatFileSize(file.size), style: number),
                      if (isUploading)
                        ExcludeSemantics(
                          child: Text(
                            UploadBar.percentOf(
                                  UploadBar.shareOf(file.progress),
                                ) ??
                                '',
                            style: number,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isError) ...[
                  const SizedBox(height: 2),
                  Semantics(
                    container: true,
                    // An alert in a web page. Elsewhere there is no such
                    // role, and a live region says it.
                    role: kIsWeb ? SemanticsRole.alert : null,
                    liveRegion: !kIsWeb,
                    child: Text(
                      file.error ?? labels.failed,
                      style: hint.copyWith(color: errorColor),
                    ),
                  ),
                ],
                if (isUploading) ...[
                  const SizedBox(height: 6),
                  UploadBar(
                    share: UploadBar.shareOf(file.progress),
                    label: labels.uploading(file.name),
                    color: look?.progressColor,
                    background: look?.progressBackground,
                    height: look?.progressHeight,
                  ),
                ],
              ],
            ),
          ),
        ),
        // Direct children of the row, so that the area to press of each reaches
        // beyond its drawing. The keys keep the two apart: without them the focus of a retry
        // button that goes away would land on the one that removes the file.
        if (canRetry) ...[
          SizedBox(key: const ValueKey('before retry'), width: gap),
          KeyedSubtree(
            key: const ValueKey('retry'),
            child: button(
              RefractionIcons.uploadRetry,
              labels.retry(file.name),
              () => _retry(file),
            ),
          ),
        ],
        if (canRemove) ...[
          SizedBox(
            key: const ValueKey('before remove'),
            width: canRetry ? theme.spacingXs : gap,
          ),
          KeyedSubtree(
            key: const ValueKey('remove'),
            child: button(
              RefractionIcons.removeThin,
              labels.remove(file.name),
              () => _remove(file),
            ),
          ),
        ],
      ],
    );

    final end = rtl ? padding.left : padding.right;
    return Focus(
      focusNode: node,
      includeSemantics: false,
      child: ListenableBuilder(
        listenable: node,
        builder: (context, row) => Container(
          padding: EdgeInsetsDirectional.only(
            start: rtl ? padding.right : padding.left,
            end: canRemove || canRetry
                ? math.max(0.0, end - theme.spacingXs)
                : end,
          ),
          decoration: BoxDecoration(
            color: look?.itemBackground ?? colors.card,
            borderRadius: radius,
            border: Border.all(
              color: look?.itemBorderColor ?? colors.border,
              width: theme.lineWidth,
            ),
          ),
          foregroundDecoration: focusRing(
            shown:
                node.hasPrimaryFocus &&
                FocusManager.instance.highlightMode ==
                    FocusHighlightMode.traditional,
            color: look?.focusRingColor ?? colors.ring,
            width: look?.focusRingWidth ?? theme.focusRingWidth,
            borderRadius: radius,
          ),
          child: row,
        ),
        child: row,
      ),
    );
  }
}
