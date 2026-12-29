import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

import '../theme/refraction_theme_data.dart';
import 'theme_measures.dart';
import 'words_and_control.dart';

/// The colors of a notice: its fill, its icon and title, and its outline.
typedef NoticeColors = ({Color background, Color foreground, Color border});

/// A notice that has no status.
NoticeColors plainNotice(RefractionThemeData data) => (
  background: data.colors.muted.withValues(alpha: 0.5),
  foreground: data.colors.foreground,
  border: data.colors.border,
);

/// A notice in the color of a status: a tint of [status] behind words in
/// [text], which is the shade of it that can be read.
NoticeColors statusNotice(Color status, Color text) => (
  background: status.withValues(alpha: 0.08),
  foreground: text,
  border: status.withValues(alpha: 0.25),
);

/// The panel that a callout and an alert are drawn with: an icon on the first
/// line of the text (beside an action, only where there are a title and a
/// description, and else in the middle of the text), and an action in the middle beside it, or below it where
/// the text would get too little room.
///
/// With [announced], a screen reader says all of it when it appears or changes:
/// in a browser it is an alert whose title stays a heading, elsewhere one text.
/// Without, the title is a heading.
class NoticePanel extends StatelessWidget {
  /// Creates the panel. What is left out comes from [data].
  const NoticePanel({
    super.key,
    required this.data,
    required this.background,
    required this.foreground,
    required this.borderColor,
    this.descriptionColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
    this.titleGap,
    this.iconSize,
    this.titleStyle,
    this.descriptionStyle,
    required this.announced,
    this.web = kIsWeb,
    this.headingLevel = 5,
    this.icon,
    this.title,
    this.description,
    this.action,
    this.child,
  });

  final RefractionThemeData data;
  final Color background;

  /// The icon and the title.
  final Color foreground;
  final Color borderColor;
  final Color? descriptionColor;
  final double? borderWidth;
  final BorderRadius? borderRadius;
  final List<BoxShadow>? shadow;
  final EdgeInsetsGeometry? padding;
  final double? gap;
  final double? titleGap;
  final double? iconSize;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final bool announced;

  /// Whether a browser shows it, which has an alert of its own.
  final bool web;
  final int headingLevel;
  final Widget? icon;
  final String? title;
  final String? description;
  final Widget? action;

  /// What stands in the place of [description].
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final body = data.resolvedTypography.body;
    final titleText = body
        .copyWith(fontWeight: FontWeight.w600)
        .merge(titleStyle)
        .copyWith(color: foreground);
    final descriptionText = body
        .merge(descriptionStyle)
        .copyWith(
          color:
              descriptionColor ?? data.colors.foreground.withValues(alpha: 0.8),
        );
    final first = title == null ? descriptionText : titleText;
    final line =
        MediaQuery.textScalerOf(context).scale(first.fontSize ?? 14) *
        (first.height ?? 1.2);
    final outline = borderWidth ?? data.lineWidth;
    final room = gap ?? data.spacingMd;
    final iconRoom = iconSize ?? 18;
    final alert = announced && web;
    final heading = title != null && (!announced || alert);
    final below = description != null
        ? Text(description!, style: descriptionText)
        : child == null
        ? null
        // Bare content is the notice's own text, in the color of its status.
        : DefaultTextStyle(
            style: descriptionText.copyWith(
              color: descriptionColor ?? foreground,
            ),
            child: child!,
          );

    // Beside an action the icon is in the middle of the words, except where a
    // title and a description give it a first line to stand by.
    final centred = action != null && (title == null || description == null);
    final words = Row(
      crossAxisAlignment: centred
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          // As high as the line beside it, so an icon of any size is in the
          // middle of that line.
          SizedBox(
            height: line,
            child: OverflowBox(
              fit: OverflowBoxFit.deferToChild,
              minHeight: 0,
              maxHeight: double.infinity,
              child: IconTheme(
                data: IconThemeData(color: foreground, size: iconRoom),
                child: icon!,
              ),
            ),
          ),
          SizedBox(width: room),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: titleGap ?? 2,
            children: [
              if (title != null)
                Semantics(
                  header: heading ? true : null,
                  headingLevel: heading ? headingLevel : null,
                  child: Text(title!, style: titleText),
                ),
              ?below,
            ],
          ),
        ),
      ],
    );

    final panel = Container(
      width: double.infinity,
      padding:
          padding ??
          EdgeInsets.symmetric(horizontal: data.spacingLg, vertical: 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: borderRadius ?? BorderRadius.circular(data.radiusLg),
        border: outline > 0
            ? Border.all(color: borderColor, width: outline)
            : null,
        boxShadow: shadow,
      ),
      child: action == null
          ? words
          : WordsAndControl(
              wordsMinWidth: 192,
              wordsMinShare: 0.6,
              wordsLead: icon == null ? 0 : iconRoom + room,
              gap: room,
              belowGap: room,
              belowAtEnd: true,
              words: words,
              control: action!,
            ),
    );
    return Semantics(
      container: true,
      // An alert is live by itself, and may not be told it is a second time.
      role: alert ? SemanticsRole.alert : null,
      liveRegion: announced && !alert,
      explicitChildNodes: heading,
      child: panel,
    );
  }
}
