import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _example(
  BuildContext context, {
  required String trigger,
  required Widget content,
  String? title,
  String? description,
  String? main,
  RefractionSheetSide side = RefractionSheetSide.right,
  bool handle = false,
}) => RefractionButton(
  variant: RefractionButtonVariant.outline,
  onPressed: () => RefractionSheet.show<void>(
    context: context,
    side: side,
    showDragHandle: handle,
    title: title == null ? null : Text(title),
    description: description == null ? null : Text(description),
    content: content,
    actions: main == null
        ? null
        : [
            RefractionButton(
              variant: RefractionButtonVariant.outline,
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            RefractionButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(main),
            ),
          ],
  ),
  child: Text(trigger),
);

const _fields = Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 16,
  children: [
    RefractionInput(placeholder: 'Owner'),
    RefractionInput(placeholder: 'Label'),
  ],
);

final Map<String, WidgetBuilder> examples = {
  'right': (context) => _example(
    context,
    trigger: 'Filters',
    title: 'Filters',
    description: 'Only what matches is listed.',
    main: 'Apply filters',
    content: _fields,
  ),
  'left': (context) => _example(
    context,
    trigger: 'Open menu',
    title: 'Workspace',
    side: RefractionSheetSide.left,
    content: const Text('Projects, members and settings of Ada Lovelace.'),
  ),
  'top': (context) => _example(
    context,
    trigger: 'Show notice',
    title: 'Planned maintenance',
    description: 'Saturday from 02:00 to 03:00 UTC.',
    side: RefractionSheetSide.top,
    handle: true,
    main: 'Remind me',
    content: const Text('Editing is paused for that hour.'),
  ),
  'bottom': (context) => _example(
    context,
    trigger: 'Share',
    title: 'Share this project',
    description: 'Anyone with the link can read it.',
    side: RefractionSheetSide.bottom,
    handle: true,
    main: 'Copy link',
    content: _fields,
  ),
  'long': (context) => _example(
    context,
    trigger: 'Read terms',
    title: 'Terms of the workspace and everything that is kept in it',
    side: RefractionSheetSide.bottom,
    main: 'Accept',
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 1; i <= 32; i++) Text('$i. Members keep what they write.'),
      ],
    ),
  ),
  'bare': (context) => _example(
    context,
    trigger: 'Details',
    content: const Text('Grace Hopper joined on 9 December 2025.'),
  ),
};
